export request_guild_members,
    request_soundboard_sounds,
    request_channel_info,
    update_voice_state,
    update_presence

const CONN_PROPERTIES = Dict(
    "os"      => string(Sys.KERNEL),
    "browser" => "Discord.jl",
    "device"  => "Discord.jl",
)

# Gateway opcodes. More details [here](https://discord.com/developers/docs/topics/opcodes-and-status-codes#gateway-gateway-opcodes).
@enum Opcode begin
    OP_DISPATCH = 0
    OP_HEARTBEAT = 1
    OP_IDENTIFY = 2
    OP_PRESENCE_UPDATE = 3
    OP_VOICE_STATE_UPDATE = 4
    OP_RESUME = 6
    OP_RECONNECT = 7
    OP_REQUEST_GUILD_MEMBERS = 8
    OP_INVALID_SESSION = 9
    OP_HELLO = 10
    OP_HEARTBEAT_ACK = 11
    OP_REQUEST_SOUNDBOARD_SOUNDS = 31
    OP_REQUEST_CHANNEL_INFO = 43
end

# A gateway payload to send.
payload(op::Opcode, d) = Dict("op" => Int(op), "d" => d)

# Gateway sends allowed per connection per minute. Discord allows 120; heartbeats and
# the handshake skip the limiter, so leave some room for them.
const GATEWAY_SEND_LIMIT = 110
const GATEWAY_SEND_WINDOW = 60.0

struct Empty <: Exception end

const WebSocket = HTTP.WebSockets.WebSocket
const WebSocketError = HTTP.WebSockets.WebSocketError

# Connection.

"""
    open(c::Client; delay::Period=Second(7))

Connect a [`Client`](@ref) to the Discord gateway.

The `delay` keyword is the time between shards connecting. It can be increased from its
default if you are using multiple shards and frequently experiencing invalid sessions upon
connection.
"""
function Base.open(c::Client; resume::Bool=false, delay::Period=Second(7))
    isopen(c) && throw(ArgumentError("Client is already connected"))
    c.ready = false
    c.conn.closing = false
    reset(c.conn.closed)
    resume = resume && !isempty(c.state.session_id) && c.state.resume_gateway_url !== nothing

    # Shards must not identify at the same time.
    resume || sleep(c.shard * delay)

    base = resume ? c.state.resume_gateway_url : gateway_url(c)
    url = "$base?v=$(c.version)&encoding=json"
    c.conn.v += 1
    @debug "Connecting to gateway" logkws(c; conn=c.conn.v, url=url)...
    c.conn.io = HTTP.WebSockets.open(url)
    empty!(c.conn.sent)
    try
        handshake(c, resume)
    catch
        # Don't leave the socket open: reconnecting retries this until it works.
        try
            closeio(c.conn.io, 4000)
        catch e
            @debug "Closing the connection failed" logkws(c; exception=e)...
        end
        rethrow()
    end

    c.last_hb = c.last_ack = DateTime(0)
    c.ready = true

    @debug "Starting background maintenance tasks" logkws(c)...
    v = c.conn.v
    errormonitor(@async heartbeat_loop(c, v))
    errormonitor(@async read_loop(c, v))

    return c
end

# Receive HELLO, then identify or resume.
function handshake(c::Client, resume::Bool)
    @debug "Receiving HELLO" logkws(c)...
    data, e = readjson(c.conn.io)
    e === nothing || throw(e)
    op = enumvalue(Opcode, data[:op])
    op === OP_HELLO || error("Expected opcode HELLO, received $op")
    hello(c, data)

    if !resume
        # A new session starts its sequence from scratch.
        c.hb_seq = nothing
    end
    data = resume ? resume_payload(c) : identify_payload(c)

    @debug "Writing $(resume ? OP_RESUME : OP_IDENTIFY)" logkws(c)...
    writejson(c.conn.io, data)
end

"""
    isopen(c::Client) -> Bool

Determine whether the [`Client`](@ref) is connected to the gateway.
"""
Base.isopen(c::Client) = c.ready && c.conn.io !== nothing && isopenio(c.conn.io)

"""
    close(c::Client)

Disconnect the [`Client`](@ref) from the gateway. The session ends and the bot goes offline.
"""
function Base.close(c::Client)
    c.conn.closing = true
    notify(c.conn.closed)
    disconnect(c, 1000)
end

# Close the connection without marking the client as closed on purpose.
# Closing with 1000 or 1001 ends the session; any other code keeps it resumable.
function disconnect(c::Client, code::Int)
    was_open = isopen(c)
    c.ready = false
    was_open || return
    try
        closeio(c.conn.io, code)
    catch e
        @debug "Closing the connection failed" logkws(c; exception=e)...
    end
end

"""
    wait(c::Client)

Wait until a [`Client`](@ref) is closed, either with [`close`](@ref) or because of an error
that it can't recover from. Reconnections happen transparently.
"""
function Base.wait(c::Client)
    c.conn.closing || wait(c.conn.closed)
    return
end

# Get the gateway URL, from the cache or from the API.
function gateway_url(c::Client)
    c.gateway_url === nothing || return c.gateway_url
    resp = HTTP.get(
        "$DISCORD_API/v$(c.version)/gateway/bot",
        ["Authorization" => c.token, "User-Agent" => USER_AGENT];
        status_exception=false,
        retries=0,
    )
    if resp.status == 401
        throw(ArgumentError("Discord rejected the bot token (401 Unauthorized)"))
    elseif resp.status != 200
        error("Getting the gateway URL failed: HTTP $(resp.status): $(String(resp.body))")
    end
    data = JSON.parse(String(resp.body))
    shards = get(data, "shards", 1)
    if c.shards < shards
        @warn string(
            "Discord recommends $shards shards for this bot, but it uses $(c.shards): ",
            "see the `shard` keyword of Client",
        ) logkws(c)... maxlog=1
    end
    limit = get(data, "session_start_limit", Dict())
    if get(limit, "remaining", 1) == 0
        reset = Millisecond(get(limit, "reset_after", 0))
        @warn "No session starts remaining; identifying will fail" logkws(c; reset)...
    end
    c.gateway_url = data["url"]
    return c.gateway_url
end

# The IDENTIFY payload, which starts a new session.
function identify_payload(c::Client)
    d = Dict(
        "token" => gateway_token(c),
        "intents" => c.intents,
        "properties" => CONN_PROPERTIES,
        "presence" => c.presence,
    )
    c.shards > 1 && (d["shard"] = [c.shard, c.shards])
    return payload(OP_IDENTIFY, d)
end

# The RESUME payload, which continues the previous session.
function resume_payload(c::Client)
    return payload(OP_RESUME, Dict(
        "token" => gateway_token(c),
        "session_id" => c.state.session_id,
        "seq" => c.hb_seq,
    ))
end

# The gateway takes the raw token, without the "Bot " prefix used by the REST API.
gateway_token(c::Client) = chopprefix(c.token, "Bot ")

# Gateway commands.

"""
    request_guild_members(
        c::Client,
        guild::Integer;
        query::Nullable{AbstractString}=nothing,
        limit::Int=0,
        presences::Bool=false,
        user_ids::Nullable{Vector{<:Integer}}=nothing,
        nonce::Nullable{AbstractString}=nothing,
    ) -> Bool

Request members of a [`Guild`](@ref), by username prefix (`query`) or by ID (`user_ids`).
With neither, all members are requested, which needs `INTENT_GUILD_MEMBERS`.
[`GuildMembersChunk`](@ref) events are sent by the gateway in response.
More details [here](https://discord.com/developers/docs/events/gateway-events#request-guild-members).
"""
function request_guild_members(
    c::Client,
    guild::Integer;
    query::Union{AbstractString, Nothing}=nothing,
    limit::Int=0,
    presences::Bool=false,
    user_ids::Union{AbstractVector{<:Integer}, Nothing}=nothing,
    nonce::Union{AbstractString, Nothing}=nothing,
)
    d = Dict{String, Any}("guild_id" => guild, "limit" => limit, "presences" => presences)
    if user_ids === nothing || query !== nothing
        d["query"] = something(query, "")
    end
    user_ids === nothing || (d["user_ids"] = user_ids)
    nonce === nothing || (d["nonce"] = nonce)
    return send_command(c, OP_REQUEST_GUILD_MEMBERS, d)
end

"""
    request_soundboard_sounds(c::Client, guilds::AbstractVector{<:Integer}) -> Bool

Request the [`SoundboardSound`](@ref)s of [`Guild`](@ref)s. The gateway sends a
[`SoundboardSounds`](@ref) event in response, for each guild.
More details [here](https://discord.com/developers/docs/events/gateway-events#request-soundboard-sounds).
"""
function request_soundboard_sounds(c::Client, guilds::AbstractVector{<:Integer})
    return send_command(c, OP_REQUEST_SOUNDBOARD_SOUNDS, Dict("guild_ids" => string.(guilds)))
end

"""
    request_channel_info(
        c::Client,
        guild::Integer;
        fields::AbstractVector{<:AbstractString}=["status", "voice_start_time"],
    ) -> Bool

Request the ephemeral data of a [`Guild`](@ref)'s voice channels: their status and the time
their call started. The gateway sends a [`ChannelInfo`](@ref) event in response.
More details [here](https://discord.com/developers/docs/events/gateway-events#request-channel-info).
"""
function request_channel_info(
    c::Client,
    guild::Integer;
    fields::AbstractVector{<:AbstractString}=["status", "voice_start_time"],
)
    return send_command(c, OP_REQUEST_CHANNEL_INFO, Dict("guild_id" => string(guild), "fields" => fields))
end

"""
    update_voice_state(
        c::Client,
        guild::Integer,
        channel::Nullable{Integer},
        mute::Bool=false,
        deaf::Bool=false,
    ) -> Bool

Join, move, or disconnect from (with `channel=nothing`) a voice channel. A
[`VoiceStateUpdate`](@ref) event is sent by the gateway in response.
More details [here](https://discord.com/developers/docs/events/gateway-events#update-voice-state).
"""
function update_voice_state(
    c::Client,
    guild::Integer,
    channel::Union{Integer, Nothing},
    mute::Bool=false,
    deaf::Bool=false,
)
    return send_command(c, OP_VOICE_STATE_UPDATE, Dict(
        "guild_id" => guild,
        "channel_id" => channel,
        "self_mute" => mute,
        "self_deaf" => deaf,
    ))
end

"""
    update_presence(
        c::Client;
        status::Union{PresenceStatus, AbstractString}=c.presence["status"],
        activities=c.presence["activities"],
        since::Nullable{Int}=c.presence["since"],
        afk::Bool=c.presence["afk"],
    ) -> Bool

Update the bot's presence. `activities` is a vector of [`Activity`](@ref)s (or `Dict`s or
`NamedTuple`s with the same fields), a single activity, or `nothing` for none. Unspecified
values are kept from the previous update, or from the `presence` keyword of the
[`Client`](@ref). See also [`set_game`](@ref).
More details [here](https://discord.com/developers/docs/events/gateway-events#update-presence).
"""
function update_presence(
    c::Client;
    status::Union{PresenceStatus, AbstractString}=c.presence["status"],
    activities=c.presence["activities"],
    since::Union{Int, Nothing}=c.presence["since"],
    afk::Bool=c.presence["afk"],
)
    activities = if activities === nothing
        []
    elseif activities isa AbstractVector
        activities
    else
        [activities]
    end

    # Keep these for the next update, and the next IDENTIFY.
    c.presence["status"] = status
    c.presence["activities"] = activities
    c.presence["since"] = since
    c.presence["afk"] = afk

    return send_command(c, OP_PRESENCE_UPDATE, c.presence)
end

# Send a gateway command, within the gateway rate limit.
function send_command(c::Client, op::Opcode, d)
    wait_send_limit(c)
    e, bt = trywritejson(c.conn.io, payload(op, d))
    show_gateway_error(c, e, bt)
    return e === nothing
end

# Wait until another send fits in the gateway rate limit, and record it.
function wait_send_limit(c::Client)
    lock(c.conn.lock) do
        sent = c.conn.sent
        t = time()
        filter!(s -> t - s < GATEWAY_SEND_WINDOW, sent)
        if length(sent) >= GATEWAY_SEND_LIMIT
            wait = GATEWAY_SEND_WINDOW - (t - first(sent))
            @debug "Waiting for gateway rate limit" logkws(c; sleep=wait)...
            sleep(wait)
            popfirst!(sent)
        end
        push!(sent, time())
    end
end

# Client maintenance.

# Send heartbeats until the connection changes or closes.
function heartbeat_loop(c::Client, v::Int)
    try
        # The first heartbeat is sent after a random fraction of the interval.
        sleep(rand() * c.hb_interval / 1000)
        while c.conn.v == v && isopen(c)
            if c.last_hb > c.last_ack
                # The previous heartbeat was never acknowledged: the connection is a zombie.
                @warn "No heartbeat ACK received; reconnecting" logkws(c)...
                reconnect(c; zombie=true)
                break
            end
            heartbeat(c) || (isopen(c) && @error "Writing HEARTBEAT failed" logkws(c)...)
            sleep(c.hb_interval / 1000)
        end
        @debug "Heartbeat loop exited" logkws(c; conn=v)...
    catch e
        kws = logkws(c; conn=v, exception=(e, catch_backtrace()))
        @warn "Heartbeat loop exited unexpectedly" kws...
    end
end

# Read and respond to messages until the connection changes or closes.
function read_loop(c::Client, v::Int)
    try
        while c.conn.v == v && isopen(c)
            data, e = readjson(c.conn.io)
            if e !== nothing
                if c.conn.v == v
                    handle_read_exception(c, e)
                else
                    @debug "Read failed, but the connection is outdated" logkws(c; error=e)...
                end
            else
                handle_payload(c, data)
            end
        end
        @debug "Read loop exited" logkws(c; conn=v)...
    catch e
        kws = logkws(c; conn=v, exception=(e, catch_backtrace()))
        @warn "Read loop exited unexpectedly" kws...
        c.conn.v == v && !c.conn.closing && reconnect(c; zombie=true)
    end
end

# Handle one gateway payload. Control opcodes are handled in order, right away; events are
# dispatched to handlers in the background.
function handle_payload(c::Client, data::Dict)
    op = enumvalue(Opcode, data[:op])
    if op === OP_DISPATCH
        s = get(data, :s, nothing)
        s === nothing || (c.hb_seq = s)
        if data[:t] == "READY"
            # Needed for resuming, so store them even if the event fails to parse.
            d = data[:d]
            c.state.session_id = d[:session_id]
            c.state.resume_gateway_url = d[:resume_gateway_url]
        end
        errormonitor(@async dispatch(c, data))
    elseif op === OP_HEARTBEAT
        heartbeat(c)
    elseif op === OP_HEARTBEAT_ACK
        c.last_ack = now(UTC)
    elseif op === OP_RECONNECT
        @debug "Received RECONNECT" logkws(c)...
        reconnect(c; resume=true)
    elseif op === OP_INVALID_SESSION
        invalid_session(c, data)
    elseif op === OP_HELLO
        hello(c, data)
    else
        @warn "Unknown opcode" logkws(c; op=data[:op])...
    end
end

# Send a heartbeat.
function heartbeat(c::Client)
    isopen(c) || return false
    e, bt = trywritejson(c.conn.io, payload(OP_HEARTBEAT, c.hb_seq))
    show_gateway_error(c, e, bt)
    ok = e === nothing
    # UTC: local time can go back (daylight saving), which would look like a missed ACK.
    ok && (c.last_hb = now(UTC))
    return ok
end

# Reconnect to the gateway, resuming the session if possible. Retries with backoff, and
# starts a new session if resuming fails.
function reconnect(c::Client; resume::Bool=true, zombie::Bool=false)
    # Tasks share one thread, so this check-and-set can't be interleaved.
    (c.conn.closing || c.conn.reconnecting) && return
    c.conn.reconnecting = true
    try
        @info "Reconnecting" logkws(c; resume=resume, zombie=zombie)...
        # Code 1006 closes without a close frame. Either way, the session stays resumable.
        disconnect(c, zombie ? 1006 : 4000)

        backoff = 1
        while !c.conn.closing
            try
                open(c; resume=resume)
                return
            catch e
                kws = logkws(c; resume=resume, exception=(e, catch_backtrace()))
                @warn "Reconnecting failed; retrying in $backoff seconds" kws...
                # Discord: if resuming fails, start a new session.
                resume = false
                sleep(backoff)
                backoff = min(2backoff, 60)
            end
        end
    finally
        c.conn.reconnecting = false
    end
end

# React to an invalid session.
function invalid_session(c::Client, data::Dict)
    resumable = data[:d] === true
    @warn "Received INVALID_SESSION" logkws(c; resumable=resumable)...
    sleep(1 + 4rand())
    reconnect(c; resume=resumable)
end

# React to a hello message.
hello(c::Client, data::Dict) = c.hb_interval = data[:d][:heartbeat_interval]

# Error handling.

# Close codes: name, and what to do. Anything else is resumable.
const CLOSE_CODES = Dict(
    4000 => (:UNKNOWN_ERROR, :resume),
    4001 => (:UNKNOWN_OPCODE, :resume),         # Probably a library bug.
    4002 => (:DECODE_ERROR, :resume),           # Probably a library bug.
    4003 => (:NOT_AUTHENTICATED, :resume),      # Probably a library bug.
    4004 => (:AUTHENTICATION_FAILED, :fatal),
    4005 => (:ALREADY_AUTHENTICATED, :resume),  # Probably a library bug.
    4007 => (:INVALID_SEQ, :identify),
    4008 => (:RATE_LIMITED, :resume),
    4009 => (:SESSION_TIMED_OUT, :identify),
    4010 => (:INVALID_SHARD, :fatal),
    4011 => (:SHARDING_REQUIRED, :fatal),
    4012 => (:INVALID_API_VERSION, :fatal),
    4013 => (:INVALID_INTENTS, :fatal),
    4014 => (:DISALLOWED_INTENTS, :fatal),
)

const FATAL_MESSAGES = Dict(
    :AUTHENTICATION_FAILED => "Authentication failed: the bot token is invalid",
    :INVALID_SHARD => "Invalid shard",
    :SHARDING_REQUIRED => "Sharding is required for this bot",
    :INVALID_API_VERSION => "Invalid API version",
    :INVALID_INTENTS => "Invalid intents",
    :DISALLOWED_INTENTS => string(
        "Disallowed intents: enable the privileged intents you requested ",
        "(members, presences, message content) in the Developer Portal, ",
        "or remove them from the Client's intents",
    ),
)

# Deal with an error from reading a message.
function handle_read_exception(c::Client, e::Exception)
    @debug "Handling a $(typeof(e))" logkws(c; error=e)...
    c.ready && !c.conn.closing && handle_specific_exception(c, e)
end

handle_specific_exception(::Client, ::Empty) = nothing
function handle_specific_exception(c::Client, e::WebSocketError)
    code = e.message.code
    name, action = get(CLOSE_CODES, code, (:CLOSED, :resume))
    if action === :fatal
        @error FATAL_MESSAGES[name] logkws(c; code=code)...
        close(c)
    else
        @debug "Gateway connection was closed" logkws(c; code=code, error=name)...
        reconnect(c; resume=action === :resume)
    end
end
function handle_specific_exception(c::Client, e::Exception)
    @warn "Gateway connection failed" logkws(c; exception=e)...
    reconnect(c)
end

# Event handlers.

# Dispatch an event to its handlers.
# Handlers are user functions that may be defined after the client connected, so they are
# called with invokelatest: tasks spawned from the read loop run in the world it started in.
function dispatch(c::Client, data::Dict)
    T = get(EVENT_TYPES, data[:t], UnknownEvent)
    handlers = allhandlers(c, T)
    # If there are no handlers to call, don't bother parsing the event.
    isempty(handlers) && return

    evt = if T === UnknownEvent
        UnknownEvent(data)
    else
        val, e = tryparseval(c, T, data[:d])
        if e === nothing
            val
        else
            T = UnknownEvent
            handlers = allhandlers(c, T)
            UnknownEvent(data)
        end
    end

    for (t, h) in sort(handlers; by=p -> priority(p.second), rev=true)
        # Earlier handlers may have taken a while: the handler can have expired since.
        if isexpired(h)
            retire!(c, t, h)
            continue
        end

        pred = try
            Base.invokelatest(predicate(h), c, evt)
        catch e
            kws = logkws(c; event=T, handler=t, exception=(e, catch_backtrace()))
            @warn "Predicate function threw an exception" kws...
            continue  # Predicate throws -> skip this handler.
        end

        if pred === true
            # The predicate can yield (e.g. commands make REST calls): check again.
            if isexpired(h)
                retire!(c, t, h)
                continue
            end
            dec!(h)  # The count is the number of times the handler runs.
            try
                result = Base.invokelatest(handler(h), c, evt)
                iscollecting(h) && push!(results(h), result)
            catch e
                kws = logkws(c; event=T, handler=t, exception=(e, catch_backtrace()))
                @warn "Handler function threw an exception" kws...
            end
            isexpired(h) && retire!(c, t, h)
        else
            reason = pred in instances(FallbackReason) ? pred : FB_PREDICATE
            try
                Base.invokelatest(fallback(h, reason), c, evt)
            catch e
                kws = logkws(c; event=T, handler=t, exception=(e, catch_backtrace()))
                @warn "Fallback function threw an exception" kws...
            end
        end
    end
end

# Helpers.

# Read one raw message: a whole WebSocket message, or whatever is available on other IO.
readmsg(ws::WebSocket) = HTTP.WebSockets.receive(ws)
readmsg(io) = readavailable(io)

# Connection state and closing, for WebSockets and other IO.
isopenio(ws::WebSocket) = !HTTP.WebSockets.isclosed(ws)
isopenio(io) = isopen(io)
closeio(ws::WebSocket, code::Int) = close(ws, HTTP.WebSockets.CloseFrameBody(code, ""))
closeio(io, ::Int) = close(io)

# Read a JSON message.
function readjson(io)
    return try
        data = readmsg(io)
        if isempty(data)
            nothing, Empty()
        else
            JSON.parse(String(data); dicttype=Dict{Symbol, Any}), nothing
        end
    catch e
        nothing, e
    end
end

# Write a JSON message.
writejson(::Nothing, body) = error("Tried to write to an uninitialized connection")
writejson(ws::WebSocket, body) = HTTP.WebSockets.send(ws, json(body))
writejson(io, body) = write(io, json(body))

# Write a JSON message, but don't throw an exception.
function trywritejson(io, body)
    return try
        writejson(io, body)
        nothing, nothing
    catch e
        e, catch_backtrace()
    end
end

# Display a gateway error.
show_gateway_error(c::Client, ::Nothing, ::Nothing) = nothing
function show_gateway_error(c::Client, e::Exception, bt)
    kws = logkws(c; exception=(e, bt))
    if isopen(c)
        @error "Gateway error" kws...
    else
        @debug "Gateway error" kws...
    end
end
