export Client,
    me,
    enable_cache!,
    disable_cache!,
    add_handler!,
    delete_handler!,
    DEFAULT_HANDLER_TAG

include("intents.jl")
include("limiter.jl")
include("ttl.jl")
include("state.jl")
include("handlers.jl")

"""
Tag assigned to default handlers, which you can use to delete them.
"""
const DEFAULT_HANDLER_TAG = :DJL_DEFAULT

# Messages are created regularly, and lose relevance quickly.
const DEFAULT_STRATEGIES = Dict{DataType, CacheStrategy}(
    Guild          => CacheForever(),
    DiscordChannel => CacheForever(),
    User           => CacheForever(),
    Member         => CacheForever(),
    Presence       => CacheForever(),
    Message        => CacheTTL(Hour(6)),
)

# The functions that handle interactions: application commands by type, name and guild
# (`nothing` for global commands), components and modals by custom ID or by `Regex`.
const CommandKey = Tuple{ApplicationCommandType, String, Nullable{Snowflake}}
struct InteractionRoutes
    commands::Dict{CommandKey, Function}
    autocompletes::Dict{CommandKey, Function}
    components::Dict{String, Function}
    component_patterns::Vector{Pair{Regex, Function}}
    modals::Dict{String, Function}
    modal_patterns::Vector{Pair{Regex, Function}}
end
InteractionRoutes() = InteractionRoutes(Dict(), Dict(), Dict(), [], Dict(), [])

# A versioned WebSocket connection.
mutable struct Conn
    io
    v::Int
    closing::Bool           # Closed on purpose (or never opened): don't reconnect.
    closed::Base.Event      # Notified when closing is set.
    reconnecting::Bool      # A reconnect is in progress.
    sent::Vector{Float64}   # Times of recent sends, for the gateway rate limit.
    lock::ReentrantLock     # Guards sent.
end
Conn(io, v::Int) = Conn(io, v, true, Base.Event(), false, Float64[], ReentrantLock())

"""
    Client(
        token::String;
        intents=INTENTS_DEFAULT,
        prefix::String="",
        presence::Union{Dict, NamedTuple}=Dict(),
        strategies::Dict{DataType, <:CacheStrategy}=Dict(),
        version::Int=$API_VERSION,
        shard::Tuple{Int, Int}=(myid() - 1, nprocs()),
    ) -> Client

A Discord bot. `Client`s can connect to the gateway, respond to events, and make REST API
calls to perform actions such as sending/deleting messages, kicking/banning users, etc.

### Bot Token
A bot token can be acquired by creating a new application
[here](https://discord.com/developers/applications). Make sure not to hardcode the token
into your Julia code! Use an environment variable or configuration file instead.

### Intents
The `intents` keyword chooses which [`Intent`](@ref)s the bot asks the gateway for, which
determines the events it receives. It accepts an integer bitfield, a single `Intent`, or a
vector or tuple of them, e.g. `intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT`. The default,
[`INTENTS_DEFAULT`](@ref), is every intent that isn't privileged. Privileged intents
([`INTENTS_PRIVILEGED`](@ref)) must also be enabled in the Developer Portal. Note that
prefix commands added with [`add_command!`](@ref) need `INTENT_MESSAGE_CONTENT` to see the
content of most messages.

### Command Prefix
The `prefix` keyword specifies the command prefix, which is used by commands added with
[`add_command!`](@ref). It can be changed later, both globally and on a per-guild basis,
with [`set_prefix!`](@ref).

### Presence
The `presence` keyword sets the bot's presence upon connection. It also sets defaults
for future calls to [`update_presence`](@ref) and [`set_game`](@ref). The schema
[here](https://discord.com/developers/docs/events/gateway-events#update-presence)
must be followed, e.g. `presence=(status="idle", activities=[(name="chess", type=0)])`.

### Cache Control
By default, most data that comes from Discord is cached for later use. However, to avoid
memory leakage, not all of it is kept forever. The default settings are to keep everything
but [`Message`](@ref)s, which are deleted after 6 hours, forever. Although the default
settings are sufficient for most workloads, you can specify your own strategies per type
with the `strategies` keyword. Keys can be any of the following:

- [`Guild`](@ref)
- [`DiscordChannel`](@ref)
- [`Message`](@ref)
- [`User`](@ref)
- [`Member`](@ref)
- [`Presence`](@ref)

For potential values, see [`CacheStrategy`](@ref).

The cache can also be disabled/enabled permanently and temporarily as a whole with
[`enable_cache!`](@ref) and [`disable_cache!`](@ref).

### API Version
The `version` keyword chooses the Version of the Discord API to use. Using anything but
`$API_VERSION` is not officially supported by the Discord.jl developers.

### Sharding
Big bots split their guilds between several connections, or shards. The `shard` keyword is
the client's shard index (from 0) and the number of shards. By default, there is one shard
per Julia process (see `Distributed`), so sharding needs no code: start one `Client` in each
process. See the
[sharding example](https://github.com/Xh4H/Discord.jl/blob/master/examples/sharding.jl)
for more details. If you start worker processes for something else, pass `shard=(0, 1)` to
use a single connection. A warning is logged when Discord recommends more shards.
"""
mutable struct Client
    token::String          # Bot token, always with a leading "Bot ".
    intents::UInt32        # Gateway intents.
    gateway_url::Nullable{String}  # Cached gateway URL, for connecting from scratch.
    hb_interval::Int       # Milliseconds between heartbeats.
    hb_seq::Nullable{Int}  # Sequence value sent by Discord for resuming.
    last_hb::DateTime      # Last heartbeat sent, in UTC.
    last_ack::DateTime     # Last heartbeat ACK, in UTC.
    version::Int           # Discord API version.
    state::State           # Client state, cached data, etc.
    shards::Int            # Number of shards in use.
    shard::Int             # Client's shard index.
    limiter::Limiter       # Rate limiter.
    ready::Bool            # Client is connected and authenticated.
    use_cache::Bool        # Whether or not to use the cache.
    presence::Dict         # Default presence options.
    conn::Conn             # WebSocket connection.
    p_global::String       # Default command prefix.
    p_guilds::Dict{Snowflake, String}  # Command prefix overrides.
    handlers::Dict{Type{<:AbstractEvent}, Dict{Symbol, AbstractHandler}}  # Event handlers.
    application_id::Nullable{Snowflake}  # The bot's application, from READY or the API.
    app_commands::Dict{Nullable{Snowflake}, Dict{Tuple{String, ApplicationCommandType}, Any}}  # Defined application commands, by guild (nothing: global).
    interactions::InteractionRoutes  # Interaction handlers.

    function Client(
        token::String;
        intents=INTENTS_DEFAULT,
        prefix::StringOrChar="",
        presence::Union{Dict, NamedTuple}=Dict(),
        strategies::Dict{DataType, <:CacheStrategy}=Dict{DataType, CacheStrategy}(),
        version::Int=API_VERSION,
        shard::Tuple{Int, Int}=(myid() - 1, nprocs()),
    )
        0 <= shard[1] < shard[2] || throw(ArgumentError("Invalid shard: $shard"))
        token = startswith(token, "Bot ") ? token : "Bot $token"
        state = State(merge(DEFAULT_STRATEGIES, strategies))
        conn = Conn(nothing, 0)
        prefix = string(prefix)
        presence = merge(Dict(
            "since" => nothing,
            "activities" => [],
            "status" => PS_ONLINE,
            "afk" => false,
        ), Dict(string(k) => v for (k, v) in Dict(pairs(presence))))

        c = new(
            token,        # token
            intent_bits(intents),  # intents
            nothing,      # gateway_url
            0,            # hb_interval
            nothing,      # hb_seq
            DateTime(0),  # last_hb
            DateTime(0),  # last_ack
            version,      # version
            state,        # state
            shard[2],     # shards
            shard[1],     # shard
            Limiter(),    # limiter
            false,        # ready
            true,         # use_cache
            presence,     # presence
            conn,         # conn
            prefix,       # p_global
            Dict(),       # p_guilds
            Dict(),       # handlers
            nothing,      # application_id
            Dict(),       # app_commands
            InteractionRoutes(),  # interactions
        )

        add_handler!(c, Defaults; tag=DEFAULT_HANDLER_TAG, priority=typemax(Int) - 10)
        return c
    end
end

mock(::Type{Client}; kwargs...) = Client("token")

function Base.show(io::IO, c::Client)
    print(io, "Discord.Client(shard=$(c.shard + 1)/$(c.shards), api=$(c.version), ")
    isempty(c.p_global) || print(io, """prefix="$(c.p_global)", """)
    isopen(c) || print(io, "not ")
    print(io, "logged in)")
end

"""
    me(c::Client) -> Nullable{User}

Get the [`Client`](@ref)'s bot user.
"""
me(c::Client) = c.state.user

"""
    enable_cache!(c::Client)
    enable_cache!(f::Function c::Client)

Enable the cache. `do` syntax is also accepted.
"""
enable_cache!(c::Client) = c.use_cache = true
enable_cache!(f::Function, c::Client) = set_cache(f, c, true)

"""
    disable_cache!(c::Client)
    disable_cache!(f::Function, c::Client)

Disable the cache. `do` syntax is also accepted.
"""
disable_cache!(c::Client) = c.use_cache = false
disable_cache!(f::Function, c::Client) = set_cache(f, c, false)

"""
    add_handler!(
        c::Client,
        [T::Type{<:AbstractEvent}],
        handler::Function;
        tag::Symbol=gensym(),
        predicate::Function=alwaystrue,
        fallback::Function=donothing,
        priority::Int=$DEFAULT_PRIORITY,
        count::Nullable{Int}=nothing,
        timeout::Nullable{Period}=nothing,
        until::Function=alwaysfalse,
        wait::Bool=false,
        compile::Bool=false,
        kwargs...,
    ) -> Nullable{Vector{Any}}

Add an event handler. `do` syntax is also accepted.

### Handler Function
The handler function does the real work and must take two arguments: A [`Client`](@ref) and
an [`AbstractEvent`](@ref) (or a subtype). If an event type `T` is supplied, then the
handler is registered for that event. Otherwise, the second argument of the handler
must be annotated, and the type annotation determines what events will invoke the
handler. `Union` types are also accepted to register handlers for multiple events.

### Handler Tag
The `tag` keyword gives a label to the handler, which can be used to remove it with
[`delete_handler!`](@ref).

### Predicate/Fallback Functions
The `predicate` keyword specifies a predicate function. The handler will only run if this
function returns `true`. Otherwise, a fallback function, specified by the `fallback`
keyword, is run. Their signatures should match that of the handler.

### Handler Priority
The `priority` keyword indicates the handler's priority relative to other handlers for the
same event. Handlers with higher values execute before those with lower ones.

Events are received in order, but each one is handled in its own task: while a handler
waits (e.g. for a REST call), the handlers of later events can run. Use a lock if your
handlers share state that must change in the order of the events.

### Handler Expiry
Handlers can have multiple types of expiries. The `count` keyword sets the number of times
a handler is run before expiring (events that fail the predicate don't count). The `timeout` keyword determines how long the handler
remains active. The `until` keyword takes a function which is called on the handler's
previous results (in a `Vector`), and if it returns `true`, the handler expires. These
keywords can be combined; the first condition to be met causes the handler to expire.

### Blocking Handlers + Result Collection
To collect results from a handler, set the `wait` keyword along with `count`, `timeout`, and/or
`until`. The call will block until the handler expires, at which point the return value of
each invocation is returned in a `Vector`.

### Forcing Precompilation
Handler functions are precompiled without running them, but it's not always
successful, especially if your functions are not type-safe. If the `compile` keyword is
set, precompilation is forced by running the predicate and handler on a randomized input.
Any trailing keywords are passed to the constructors of the event and its fields.

## Examples
Basic "hello world" with explicit event type:
```julia
add_handler!(c, MessageCreate, (c, e) -> println(e.message.content); tag=:print)
```
Adding a handler with a predicate and fallback:
```julia
handler(::Client, e::ChannelCreate) = println(e.channel.name)
predicate(::Client, e::ChannelCreate) = length(e.channel.name) < 10
fallback(::Client, ::ChannelCreate) = println("channel name too long")
add_handler!(c, handler; predicate=predicate, fallback=fallback)
```
Assigning maximum priority to a handler:
```julia
handler(::Client, ::MessageCreate) = println("this runs before any other handlers!")
add_handler!(c, handler; priority=typemax(Int))
```
Adding a handler with various expiry conditions:
```julia
handler(::Client, e::ChannelCreate) = e.channel.name
until(results::Vector{Any}) = "foo" in results
add_handler!(c, handler; count=10, timeout=Minute(1), until=until)
```
Aggregating results of a handler:
```julia
handler(::Client, e::MessageCreate) = e.message.content
msgs = add_handler!(c, handler; count=5, wait=true)
```
Forcing precompilation:
```julia
handler(::Client, e::MessageDelete) = @show e
add_handler!(c, handler; compile=true, id=0xff)
```
"""
function add_handler!(c::Client, handler::Function; wait::Bool=false, kwargs...)
    sigs = map(m -> m.sig.types[2:end], methods(handler).ms)

    if isempty(sigs)
        throw(ArgumentError("Must specify at least one event type"))
    elseif any(s -> length(s) !== 2, sigs)
        throw(ArgumentError("Handlers must only accept 2 arguments"))
    elseif any(s -> s[1] !== Client, sigs)
        throw(ArgumentError("First argument to handler must be a Client"))
    elseif !all(s -> s[2] <: AbstractEvent, sigs)
        throw(ArgumentError("Second argument to handler must be <: AbstractEvent"))
    end

    Ts = unique(mapreduce(s -> Base.uniontypes(s[2]), vcat, sigs))
    if wait
        length(Ts) > 1 && throw(ArgumentError("Can only wait for one event type at a time"))
        return add_handler!(c, only(Ts), handler; wait=true, kwargs...)
    end
    foreach(T -> add_handler!(c, T, handler; kwargs...), Ts)
end

function add_handler!(
    c::Client,
    T::Type{<:AbstractEvent},
    handler::Function;
    tag::Symbol=gensym(),
    predicate::Function=alwaystrue,
    fallback::Function=donothing,
    priority::Int=DEFAULT_PRIORITY,
    count::Nullable{Int}=nothing,
    timeout::Nullable{Period}=nothing,
    until::Function=alwaysfalse,
    wait::Bool=false,
    compile::Bool=false,
    kwargs...,
)
    if wait && !isopen(c)
        throw(ArgumentError("Can't wait for a handler with a disconnected Client"))
    elseif wait && T isa Union
        throw(ArgumentError("Can only wait for one event at a time"))
    elseif wait && count === nothing && timeout === nothing && until === alwaysfalse
        throw(ArgumentError("Can't wait for a handler with no expiry"))
    end

    if T isa Union
        for U in Base.uniontypes(T)
            add_handler!(
                c, U, handler;
                tag, predicate, fallback, priority, count, timeout, until, compile, kwargs...,
            )
        end
        return
    end

    col = wait || until !== alwaysfalse
    h = Handler{T}(predicate, handler, fallback, priority, count, timeout, until, col)
    puthandler!(c, h, tag, compile; kwargs...)

    wait || return nothing
    vals = take!(h)
    retire!(c, tag, h)
    return vals
end

add_handler!(handler::Function, c::Client; kwargs...) = add_handler!(c, handler; kwargs...)
function add_handler!(handler::Function, c::Client, T::Type{<:AbstractEvent}; kwargs...)
    return add_handler!(c, T, handler; kwargs...)
end

"""
    add_handler!(c::Client, m::Module; kwargs...)

Add all of the event handlers defined in a module. Any function you wish to use as a
handler must be exported. Only functions with correct, annotated type signatures (see
above) are used.

!!! note
    If you set keywords, they are applied to all of the handlers in the module. For
    example, if you add two handlers for the same event type with the same tag, one of them
    will be immediately overwritten.
"""
function add_handler!(c::Client, m::Module; kwargs...)
    for f in filter(f -> f isa Function, map(n -> getfield(m, n), names(m)))
        for m in methods(f)
            length(m.sig.types) == 3 || continue
            if m.sig.types[2] === Client && m.sig.types[3] <: AbstractEvent
                add_handler!(c, m.sig.types[3], f; kwargs...)
            end
        end
    end
end

"""
    delete_handler!(c::Client, T::Type{<:AbstractEvent}, tag::Symbol)
    delete_handler!(c::Client, T::Type{<:AbstractEvent})

Delete event handlers. If no `tag` is supplied, all handlers for the event are deleted.
Using the tagless method is generally not recommended because it also clears default
handlers which maintain the client state. If you do want to delete a default handler, use
[`DEFAULT_HANDLER_TAG`](@ref).
"""
function delete_handler!(c::Client, T::Type{<:AbstractEvent}, tag::Symbol)
    h = get(get(c.handlers, T, Dict()), tag, nothing)
    h === nothing || retire!(c, tag, h)
end
function delete_handler!(c::Client, T::Type{<:AbstractEvent})
    foreach(tag -> delete_handler!(c, T, tag), collect(keys(get(c.handlers, T, Dict()))))
    delete!(c.handlers, T)
end

# Remove a handler, unless another one took its tag, and send its results to anyone waiting.
function retire!(c::Client, tag::Symbol, h::AbstractHandler)
    hs = get(c.handlers, eltype(h), nothing)
    hs !== nothing && get(hs, tag, nothing) === h && delete!(hs, tag)
    put!(h, results(h))
end

# Get all handlers for a specific event. Expired handlers are removed on the way.
function handlers(c::Client, T::Type{<:AbstractEvent})
    hs = collect(get(c.handlers, T, Dict()))
    foreach(p -> isexpired(p.second) && retire!(c, p.first, p.second), hs)
    return filter(p -> !isexpired(p.second), hs)
end

# Get all handlers that should be run for an event, including catch-alls and fallbacks.
function allhandlers(c::Client, T::Type{<:AbstractEvent})
    catchalls = T === AbstractEvent ? Handler[] : handlers(c, AbstractEvent)
    specifics = handlers(c, T)
    fallbacks = T === FallbackEvent ? Handler[] : handlers(c, FallbackEvent)

    return if isempty(catchalls) && isempty(specifics)
        fallbacks
    elseif isempty(catchalls) && all(h -> h.first === DEFAULT_HANDLER_TAG, specifics)
        [specifics; fallbacks]
    else
        [catchalls; specifics]
    end
end

# Determine whether a default handler exists for an event.
function hasdefault(c::Client, T::Type{<:AbstractEvent})
    return haskey(get(c.handlers, T, Dict()), DEFAULT_HANDLER_TAG)
end

# Compute some contextual keywords for log messages.
function logkws(c::Client; kwargs...)
    kws = Pair[:time => now()]
    c.shards > 1 && push!(kws, :shard => c.shard)
    c.conn.io === nothing || push!(kws, :conn => c.conn.v)

    for kw in kwargs
        if kw.second === undef  # Delete any keys overridden with undef.
            filter!(p -> p.first !== kw.first, kws)
        else
            # Replace any overridden keys.
            idx = findfirst(p -> p.first === kw.first, kws)
            if idx === nothing
                push!(kws, kw)
            else
                kws[idx] = kw
            end
        end
    end

    return kws
end

# Parse a value of a response or an event (usually a Dict from JSON).
parseval(T::Type, data) = T(data)
parseval(::Type{Vector{T}}, data) where T = map(x -> parseval(T, x), data)
parseval(::Type{Permissions}, data) = permissions(data)
parseval(::Type{Dict{Symbol, Any}}, data::AbstractDict) = Dict{Symbol, Any}(data)
parseval(::Type{T}, data::AbstractString) where T <: AbstractString = T(data)
# A CSV file of IDs, with a header.
function parseval(::Type{Vector{Snowflake}}, data::AbstractString)
    return [snowflake(l) for l in strip.(split(data, '\n')) if occursin(r"^\d+$", l)]
end
function parseval(::Type{Dict{Snowflake, Int}}, data::AbstractDict)
    return Dict{Snowflake, Int}(snowflake(string(k)) => v for (k, v) in data)
end

# Parse a value, or return the thrown error (which is logged).
function tryparseval(c::Client, T::Type, data)
    return try
        parseval(T, data), nothing
    catch e
        kws = logkws(c; T=T, exception=(e, catch_backtrace()))
        @error "Parsing failed" kws...
        nothing, e
    end
end

# Run some function with the cache enabled or disabled. REST calls read the flag when they
# are made, so the calls in `f` see the temporary value.
function set_cache(f::Function, c::Client, use_cache::Bool)
    old = c.use_cache
    c.use_cache = use_cache
    try
        f()
    finally
        c.use_cache = old
    end
end

# Add a handler to the client.
function puthandler!(c::Client, h::AbstractHandler, tag::Symbol, force::Bool; kwargs...)
    T = eltype(h)

    if !hasmethod(handler(h), (Client, T))
        throw(ArgumentError("Handler function must accept (::Client, ::$T)"))
    end
    if !hasmethod(predicate(h), (Client, T))
        throw(ArgumentError("Predicate function must accept (::Client, ::$T)"))
    end
    if any(r -> !hasmethod(fallback(h, r), (Client, T)), instances(FallbackReason))
        throw(ArgumentError("Fallback functions must accept (::Client, ::$T)"))
    end
    if isexpired(h)
        throw(ArgumentError("Can't add a handler that's already expired"))
    end

    compile(predicate(h), force; kwargs...)
    compile(handler(h), force; kwargs...)
    foreach(r -> compile(fallback(h, r), force; kwargs...), instances(FallbackReason))

    if haskey(c.handlers, T)
        c.handlers[T][tag] = h
    else
        c.handlers[T] = Dict(tag => h)
    end
end
