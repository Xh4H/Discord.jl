export fetchval,
    DiscordError,
    ResponseFuture

"""
An error response from the Discord REST API, stored in the `exception` field of a
[`Response`](@ref).
More details [here](https://discord.com/developers/docs/topics/opcodes-and-status-codes#json).

## Fields
- `status::Int`: The HTTP status code.
- `code::Nullable{Int}`: Discord's JSON error code, e.g. `50013` (missing permissions).
- `message::String`: A description of the error.
- `errors::Nullable{Dict{String, Any}}`: Per-field errors, for invalid request bodies.
"""
struct DiscordError <: Exception
    status::Int
    code::Nullable{Int}
    message::String
    errors::Nullable{Dict{String, Any}}
end

function DiscordError(r::HTTP.Response)
    text = bodytext(r)
    body = try
        JSON.parse(text; dicttype=Dict{String, Any})
    catch
        nothing
    end
    body isa AbstractDict || return DiscordError(r.status, nothing, text, nothing)
    code = get(body, "code", nothing)
    errors = get(body, "errors", nothing)
    return DiscordError(
        r.status,
        code isa Integer ? Int(code) : nothing,
        string(get(body, "message", "")),
        errors isa AbstractDict ? errors : nothing,
    )
end

function Base.showerror(io::IO, e::DiscordError)
    print(io, "DiscordError: HTTP ", e.status)
    e.code === nothing || print(io, ", code ", e.code)
    isempty(e.message) || print(io, ": ", e.message)
    e.errors === nothing && return
    for (path, msg) in flatten_errors(e.errors)
        print(io, "\n  ", isempty(path) ? "(request)" : path, ": ", msg)
    end
end

# Get the body of a response as a string.
bodytext(r::HTTP.Response) = r.body isa AbstractVector{UInt8} ? String(copy(r.body)) : string(something(r.body, ""))

# Flatten nested form errors into ("path.to.field", "CODE: message") pairs.
function flatten_errors(d::AbstractDict, prefix::AbstractString="")
    out = Pair{String, String}[]
    for (k, v) in d
        if k == "_errors" && v isa AbstractVector
            for err in v
                push!(out, prefix => "$(get(err, "code", "")): $(get(err, "message", ""))")
            end
        elseif v isa AbstractDict
            append!(out, flatten_errors(v, isempty(prefix) ? k : "$prefix.$k"))
        end
    end
    return out
end

# Methods that send a body.
const BODY_METHODS = (:PATCH, :POST, :PUT)

# Lists of events fired by sending a request to each endpoint.
const EVENTS_FIRED = Dict(
    :DELETE => [
        (r"^/channels/\d+$", ChannelDelete),
        (r"^/channels/\d+$", ChannelUpdate),
        (r"^/channels/\d+/messages/\d+/reactions/.+/@me$", MessageReactionRemove),
        (r"^/channels/\d+/messages/\d+/reactions/.+/\d+$", MessageReactionRemove),
        (r"^/channels/\d+/messages/\d+/reactions$", MessageReactionRemoveAll),
        (r"^/channels/\d+/messages/\d+$", MessageDelete),
        (r"^/channels/\d+/messages/bulk-delete$", MessageDeleteBulk),
        (r"^/channels/\d+/permissions/\d+$", ChannelUpdate),
        (r"^/channels/\d+/pins/\d+$", ChannelPinsUpdate),
        (r"^/channels/\d+/pins/\d+$", MessageUpdate),
        (r"^/channels/\d+/recipients/\d+$", ChannelUpdate),  # Untested.
        (r"^/guilds/\d+/emojis/\d+$", GuildEmojisUpdate),
        (r"^/channels/\d+/messages/pins/\d+$", ChannelPinsUpdate),
        (r"^/channels/\d+/messages/pins/\d+$", MessageUpdate),
        (r"^/channels/\d+/messages/\d+/reactions/[^/]+$", MessageReactionRemoveEmoji),
        (r"^/guilds/\d+/stickers/\d+$", GuildStickersUpdate),
        (r"^/guilds/\d+/members/\d+/roles/\d+$", GuildMemberUpdate),
        (r"^/guilds/\d+/members/\d+$", GuildMemberRemove),
        (r"^/guilds/\d+/bans/\d+$", GuildBanRemove),
        (r"^/guilds/\d+/roles/\d+$", GuildRoleDelete),
        (r"^/guilds/\d+/integrations$", GuildIntegrationsUpdate),
        (r"^/users/@me/guilds/\d+$", GuildMemberRemove),
        (r"^/users/@me/guilds/\d+$", PresenceUpdate),
        (r"^/webhooks/\d+$", WebhooksUpdate),
        (r"^/webhooks/\d+/.+$", WebhooksUpdate),
    ],
    :POST => [
        (r"^/channels/\d+/messages$", MessageCreate),
        (r"^/channels/\d+/typing$", TypingStart),
        (r"^/guilds/\d+/emojis$", GuildEmojisUpdate),
        (r"^/channels/\d+/threads$", ThreadCreate),
        (r"^/channels/\d+/messages/\d+/threads$", ThreadCreate),
        (r"^/guilds/\d+/stickers$", GuildStickersUpdate),
        (r"^/guilds/\d+/bulk-ban$", GuildBanAdd),
        (r"^/guilds/\d+/channels$", ChannelCreate),
        (r"^/guilds/\d+/roles$", GuildRoleCreate),
        (r"^/guilds/\d+/prune$", GuildMemberRemove),
        (r"^/guilds/\d+/integrations$", GuildIntegrationsUpdate),
        (r"^/users/@me/channels$", ChannelCreate),
        (r"^/channels/\d+/webhooks$", WebhooksUpdate),
    ],
    :PUT => [
        (r"^/channels/\d+$", ChannelUpdate),
        (r"^/channels/\d+/messages/\d+/reactions/.+/@me$", MessageReactionAdd),
        (r"^/channels/\d+/permissions/\d+$", ChannelUpdate),
        (r"^/channels/\d+/pins/\d+$", ChannelPinsUpdate),
        (r"^/channels/\d+/pins/\d+$", MessageUpdate),
        (r"^/channels/\d+/recipients/\d+$", ChannelUpdate),  # Untested.
        (r"^/guilds/\d+/members/\d+$", GuildMemberAdd),
        (r"^/guilds/\d+/members/\d+/roles/\d+$", GuildMemberUpdate),
        (r"^/guilds/\d+/bans/\d+$", GuildBanAdd),
        (r"^/channels/\d+/messages/pins/\d+$", ChannelPinsUpdate),
        (r"^/channels/\d+/messages/pins/\d+$", MessageUpdate),
    ],
    :PATCH => [
        (r"^/channels/\d+$", ChannelUpdate),
        (r"^/channels/\d+/messages/\d+$", MessageUpdate),
        (r"^/guilds/\d+/emojis/\d+$", GuildEmojisUpdate),
        (r"^/guilds/\d+$", GuildUpdate),
        (r"^/guilds/\d+/channels$", ChannelUpdate),
        (r"^/guilds/\d+/members/\d+$", GuildMemberUpdate),
        (r"^/guilds/\d+/members/@me/nick$", GuildMemberUpdate),
        (r"^/guilds/\d+/members/@me$", GuildMemberUpdate),
        (r"^/guilds/\d+/stickers/\d+$", GuildStickersUpdate),
        (r"^/guilds/\d+/roles$", GuildRoleUpdate),
        (r"^/guilds/\d+/roles/\d+$", GuildRoleUpdate),
        (r"^/guilds/\d+/integrations$", GuildIntegrationsUpdate),
        (r"^/users/@me$", UserUpdate),
        (r"^/webhooks/\d+$", WebhooksUpdate),
        (r"^/webhooks/\d+/.+$", WebhooksUpdate),
    ],
)

"""
A wrapper around a response from the REST API. Every function which wraps a Discord REST
API endpoint returns a [`ResponseFuture`](@ref) which will contain a value of this type. To
retrieve the `Response`, use `fetch`. See also: [`fetchval`](@ref).

## Fields
- `val::Nullable{T}`: The object contained in the HTTP response. For example, for a
  call to [`get_channel_message`](@ref), this value will be a [`Message`](@ref).
- `ok::Bool`: The state of the request. If `true`, then it is safe to access `val`.
- `http_response::Nullable{HTTP.Response}`: The underlying HTTP response, if
  a request was made.
- `exception::Nullable{Exception}`: The caught exception, if one is thrown. For error
  responses from Discord, this is a [`DiscordError`](@ref).

## Examples
Multiple API calls which immediately return [`ResponseFuture`](@ref)s and can be awaited:
```julia
futures = map(i -> create_message(c, channel_id; content=string(i)), 1:10);
other_work_here()
resps = fetch.(futures)
```
Skipping error checks and returning the value directly:
```julia
guild = fetchval(get_guild(c, guild_id))
```
"""
struct Response{T}
    val::Nullable{T}
    ok::Bool
    http_response::Nullable{HTTP.Response}
    exception::Nullable{Exception}
end

# HTTP response with body (maybe). Wrapped values, e.g. `{"users": [...]}`, are unwrapped.
function Response{T}(c::Client, r::HTTP.Response; unwrap::Nullable{Symbol}=nothing) where T
    r.status >= 300 && return Response{T}(nothing, false, r, DiscordError(r))
    (r.status == 204 || T === Nothing) && return Response{T}(nothing, true, r, nothing)

    data = if startswith(HTTP.header(r, "Content-Type"), "application/json")
        JSON.parse(bodytext(r); dicttype=Dict{Symbol, Any})
    elseif T <: AbstractString || startswith(HTTP.header(r, "Content-Type"), "text/")
        bodytext(r)
    else
        copy(r.body)
    end
    unwrap === nothing || (data = data[unwrap])

    val, e = tryparseval(c, T, data)
    return Response{T}(val, e === nothing, r, e)
end

# HTTP request with no expected response body.
function Response(c::Client, method::Symbol, endpoint::AbstractString; kwargs...)
    return Response{Nothing}(c, method, endpoint; kwargs...)
end

# HTTP request.
function Response{T}(
    c::Client,
    method::Symbol,
    endpoint::AbstractString,
    cachetest::Function=alwaystrue;
    headers=Dict(),
    body=HTTP.nobody,
    unwrap::Nullable{Symbol}=nothing,
    kwargs...
) where T
    f = ResponseFuture{T}()
    # Prepared now, so that errors such as a missing file are thrown to the caller.
    args = request_args(c, method, endpoint; headers=headers, body=body, kwargs...)
    # Read now: the cache can be disabled for a block of calls (see disable_cache!).
    use_cache = c.use_cache

    @async begin
        kws = (
            channel=cap("channels", endpoint),
            guild=cap("guilds", endpoint),
            message=cap("messages", endpoint),
            user=something(cap("users", endpoint), cap("members", endpoint), Some(nothing)),
        )

        # Retrieve the value from the cache, maybe: only if it satisfies the cache test.
        # If anything goes wrong, make the request instead.
        if use_cache && method === :GET
            cached = try
                val = get(c.state, T; kws...)
                val !== nothing && cachetest(val) === true ? Some(val) : nothing
            catch e
                @warn "Reading the cache failed" logkws(c; exception=(e, catch_backtrace()))...
                nothing
            end
            if cached !== nothing
                put!(f, Response{T}(something(cached), true, nothing, nothing))
                return
            end
        end

        # Queue a job to be run within the rate-limiting constraints.
        enqueue!(c.limiter, method, endpoint) do
            http_r = nothing

            try
                # Make an HTTP request, and generate a Response.
                # If we hit an upstream rate limit, return the response immediately.
                # Retries are disabled: rate limits (429) are handled by our own limiter.
                http_r = HTTP.request(args...; status_exception=false, retries=0)
                http_r.status == 429 && return http_r
                r = Response{T}(c, http_r; unwrap=unwrap)

                if use_cache && r.ok && r.val !== nothing && should_put(c, method, endpoint)
                    # Cache the value, and also replace any missing data
                    # in the response with data from the cache.
                    val = put!(c.state, r.val; kws...)
                    r = Response{T}(val, r.ok, r.http_response, r.exception)
                end

                # Store the successful Response.
                put!(f, r)
            catch e
                kws = logkws(c; conn=undef, exception=(e, catch_backtrace()))
                @error "Creating response failed" kws...
                put!(f, Response{T}(nothing, false, http_r, e))
            end

            return http_r  # Return the HTTP response to update the rate limits.
        end
    end

    return f
end

# The arguments of an HTTP request: method, URL, headers, and the body if there is one.
# Keywords are query parameters, except `reason`, the audit log reason, which is a header.
# Files in a JSON body (`files`) make a multipart body.
function request_args(
    c::Client,
    method::Symbol,
    endpoint::AbstractString;
    headers=Dict(),
    body=HTTP.nobody,
    kwargs...
)
    headers = merge(Dict(
        "User-Agent" => USER_AGENT,
        "Content-Type" => "application/json",
        "Authorization" => c.token,
    ), Dict(headers))
    kwargs = Dict{Symbol, Any}(kwargs)
    reason = pop!(kwargs, :reason, nothing)
    # Requests that take no parameters send an empty JSON object.
    method in BODY_METHODS && body === HTTP.nobody && (body = Dict{Symbol, Any}())
    if body isa AbstractDict || body isa NamedTuple
        body = lowerdates(Dict{Symbol, Any}(pairs(body)))
        reason = something(reason, pop!(body, :reason, nothing), Some(nothing))
        files = pop!(body, :files, pop!(body, :file, nothing))
        if files !== nothing
            headers["Content-Type"], body = multipart(body, files)
        end
    end
    reason === nothing || (headers["X-Audit-Log-Reason"] = HTTP.escapeuri(reason))

    url = "$DISCORD_API/v$(c.version)$endpoint"
    query = Dict(k => queryvalue(v) for (k, v) in kwargs if v !== nothing)
    isempty(query) || (url *= "?" * HTTP.escapeuri(query))
    args = Any[method, url, headers]
    if method in BODY_METHODS
        push!(args, headers["Content-Type"] == "application/json" ? json(body) : body)
    end
    return args
end

Base.eltype(::Response{T}) where T = T
Base.eltype(::Type{Response{T}}) where T = T

"""
    ResponseFuture{T}

The result of a REST API call, which arrives later: every endpoint function returns one right
away. `fetch` waits for the [`Response{T}`](@ref Response) and returns it, and
[`fetchval`](@ref) returns its value. `wait` waits without returning anything, and `isready`
tells whether the response has arrived. A `ResponseFuture` can be fetched any number of
times.
"""
struct ResponseFuture{T}
    ch::Channel{Response{T}}
end
ResponseFuture{T}() where T = ResponseFuture{T}(Channel{Response{T}}(1))

Base.put!(f::ResponseFuture{T}, r::Response{T}) where T = (put!(f.ch, r); f)
Base.fetch(f::ResponseFuture) = fetch(f.ch)
Base.wait(f::ResponseFuture) = (wait(f.ch); nothing)
Base.isready(f::ResponseFuture) = isready(f.ch)
Base.eltype(::Type{ResponseFuture{T}}) where T = Response{T}
function Base.show(io::IO, f::ResponseFuture{T}) where T
    print(io, "ResponseFuture{", T, "}(", isready(f) ? "ready" : "pending", ")")
end

"""
    fetchval(f::ResponseFuture{T}) -> Nullable{T}

Shortcut for `fetch(f).val`: Fetch a [`Response`](@ref) and return its value. Note that
there are no guarantees about the response's success and the value being returned, and it
discards context that can be useful for debugging, such as HTTP responses and caught
exceptions.
"""
fetchval(f::ResponseFuture) = fetch(f).val

# Send dates as ISO 8601 timestamps in UTC, in nested values too.
lowerdates(x) = x
lowerdates(x::DateTime) = lowered(x)
lowerdates(x::AbstractVector) = map(lowerdates, x)
lowerdates(d::AbstractDict) = Dict{Symbol, Any}(Symbol(k) => lowerdates(v) for (k, v) in d)

# Query strings: dates as timestamps, and lists of IDs separated with commas.
function queryvalue(x)
    x isa DateTime && return lowered(x)
    x isa AbstractVector && return join(x, ",")
    return x
end

# A file to upload: a path, `filename => content` (an `IO`, bytes or a string), or an
# `IOStream` (for compatibility). Returns the file name and its contents.
function fileparts(f::AbstractString)
    isfile(f) || throw(ArgumentError("File not found: $f"))
    return basename(f), read(f)
end
function fileparts(f::Pair)
    content = last(f)
    bytes = if content isa IO
        read(content)
    elseif content isa AbstractString
        Vector{UInt8}(codeunits(content))
    else
        Vector{UInt8}(content)
    end
    return string(first(f)), bytes
end
function fileparts(f::IOStream)
    m = match(r"^<file (.*)>$", f.name)
    return basename(m === nothing ? "file" : m.captures[1]), read(f)
end

const MIME_TYPES = Dict(
    "png" => "image/png", "jpg" => "image/jpeg", "jpeg" => "image/jpeg",
    "gif" => "image/gif", "webp" => "image/webp", "avif" => "image/avif",
    "svg" => "image/svg+xml", "mp4" => "video/mp4", "webm" => "video/webm",
    "mov" => "video/quicktime", "mp3" => "audio/mpeg", "ogg" => "audio/ogg",
    "wav" => "audio/wav", "txt" => "text/plain", "md" => "text/markdown",
    "csv" => "text/csv", "json" => "application/json", "pdf" => "application/pdf",
    "zip" => "application/zip", "jl" => "text/plain",
)
mimetype(name::AbstractString) = get(MIME_TYPES, lowercase(lstrip(last(splitext(name)), '.')), "application/octet-stream")

# Build a multipart body: the JSON body in `payload_json`, and each file in `files[n]`.
# Each file gets an entry in `attachments`, merged with an entry of the same ID if there is
# one (e.g. for a description). Attachments are listed in `data` for interaction responses,
# and in `message` for forum posts. Returns the content type and the body, as bytes so that
# a request can be retried.
function multipart(body::Dict{Symbol, Any}, files)
    files = files isa AbstractVector ? files : [files]
    target = if get(body, :data, nothing) isa AbstractDict
        body[:data] = Dict{Symbol, Any}(pairs(body[:data]))
    elseif get(body, :message, nothing) isa AbstractDict
        body[:message] = Dict{Symbol, Any}(pairs(body[:message]))
    else
        body
    end
    attachments = Any[Dict{Symbol, Any}(pairs(a)) for a in get(target, :attachments, [])]
    parts = Pair{String, Any}[]
    for (i, f) in enumerate(files)
        id = i - 1
        name, bytes = fileparts(f)
        idx = findfirst(a -> get(a, :id, nothing) == id, attachments)
        if idx === nothing
            push!(attachments, Dict{Symbol, Any}(:id => id, :filename => name))
        else
            attachments[idx][:filename] = get(attachments[idx], :filename, name)
        end
        push!(parts, "files[$id]" => HTTP.Multipart(name, IOBuffer(bytes), mimetype(name)))
    end
    target[:attachments] = attachments
    json_part = HTTP.Multipart(nothing, IOBuffer(json(body)), "application/json")
    form = HTTP.Form(Pair{String, Any}["payload_json" => json_part, parts...])
    return HTTP.content_type(form), read(form)
end

# Capture an ID from a string.
function cap(path::AbstractString, s::AbstractString)
    m = match(Regex("/$path/(\\d+)"), s)
    return m === nothing ? nothing : parse(Snowflake, first(m.captures))
end

# Determine whether we should cache something for the request.
function should_put(c::Client, method::Symbol, endpoint::AbstractString)
    c.use_cache || return false
    isopen(c) || return true
    method === :GET && return true

    Ts = map(
        last,
        Iterators.filter(t -> match(t[1], endpoint) !== nothing, EVENTS_FIRED[method]),
    )
    return !all(T -> hasdefault(c, T), Ts)
end

# Define a function for a REST endpoint, with its docstring:
#
#     @endpoint T METHOD name(args...) "/path/with/$args" [unwrap=:key]
#
# The function is `name(c::Client, args...; kwargs...)` and returns a `ResponseFuture{T}`. Arguments without a type are `Integer`s (IDs). Keywords are the JSON body for
# POST, PUT and PATCH, and query parameters for GET and DELETE; `reason` is always the audit
# log reason.
macro endpoint(T, method, call, path, opts...)
    name = call.args[1]
    args = map(a -> a isa Symbol ? :($a::Integer) : a, call.args[2:end])
    params = Any[Expr(:kw, o.args[1], o.args[2]) for o in opts]
    if method in (:GET, :DELETE)
        push!(params, Expr(:..., :kwargs))
    else
        push!(params, Expr(:kw, :body, :kwargs))
    end
    ex = quote
        function $name(c::Client, $(args...); kwargs...)
            return Response{$T}(c, $(QuoteNode(method)), $path; $(params...))
        end
    end
    return esc(:(Core.@__doc__ $(ex.args[end])))
end

include(joinpath("endpoints", "endpoints.jl"))
include(joinpath("crud", "crud.jl"))
