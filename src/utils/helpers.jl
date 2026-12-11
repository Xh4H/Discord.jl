export Permissions,
    PERM_NONE,
    PERM_ALL,
    has_permission,
    permissions_in,
    reply,
    split_message,
    plaintext,
    heartbeat_ping,
    upload_file,
    data_uri,
    set_game,
    @fetch,
    @fetchval,
    @deferred_fetch,
    @deferred_fetchval

const CRUD_FNS = :create, :retrieve, :update, :delete

"""
Regex expressions for [`split_message`](@ref) to not break Discord formatting.
"""
const STYLES = [
    r"```.+?```"s, r"`.+?`", r"~~.+?~~", r"(_|__).+?\1", r"(\*+).+?\1",
]

"""
Bitwise permission flags.
More details [here](https://discord.com/developers/docs/topics/permissions#permissions-bitwise-permission-flags).

Permission sets are [`Permissions`](@ref) (`UInt128`) values. Discord sends them as strings
of arbitrary size; they are parsed into a fixed-size integer with room to grow.
"""
@enum Permission::UInt128 begin
    PERM_CREATE_INSTANT_INVITE=UInt128(1) << 0
    PERM_KICK_MEMBERS=UInt128(1) << 1
    PERM_BAN_MEMBERS=UInt128(1) << 2
    PERM_ADMINISTRATOR=UInt128(1) << 3
    PERM_MANAGE_CHANNELS=UInt128(1) << 4
    PERM_MANAGE_GUILD=UInt128(1) << 5
    PERM_ADD_REACTIONS=UInt128(1) << 6
    PERM_VIEW_AUDIT_LOG=UInt128(1) << 7
    PERM_PRIORITY_SPEAKER=UInt128(1) << 8
    PERM_STREAM=UInt128(1) << 9
    PERM_VIEW_CHANNEL=UInt128(1) << 10
    PERM_SEND_MESSAGES=UInt128(1) << 11
    PERM_SEND_TTS_MESSAGES=UInt128(1) << 12
    PERM_MANAGE_MESSAGES=UInt128(1) << 13
    PERM_EMBED_LINKS=UInt128(1) << 14
    PERM_ATTACH_FILES=UInt128(1) << 15
    PERM_READ_MESSAGE_HISTORY=UInt128(1) << 16
    PERM_MENTION_EVERYONE=UInt128(1) << 17
    PERM_USE_EXTERNAL_EMOJIS=UInt128(1) << 18
    PERM_VIEW_GUILD_INSIGHTS=UInt128(1) << 19
    PERM_CONNECT=UInt128(1) << 20
    PERM_SPEAK=UInt128(1) << 21
    PERM_MUTE_MEMBERS=UInt128(1) << 22
    PERM_DEAFEN_MEMBERS=UInt128(1) << 23
    PERM_MOVE_MEMBERS=UInt128(1) << 24
    PERM_USE_VAD=UInt128(1) << 25
    PERM_CHANGE_NICKNAME=UInt128(1) << 26
    PERM_MANAGE_NICKNAMES=UInt128(1) << 27
    PERM_MANAGE_ROLES=UInt128(1) << 28
    PERM_MANAGE_WEBHOOKS=UInt128(1) << 29
    PERM_MANAGE_GUILD_EXPRESSIONS=UInt128(1) << 30
    PERM_USE_APPLICATION_COMMANDS=UInt128(1) << 31
    PERM_REQUEST_TO_SPEAK=UInt128(1) << 32
    PERM_MANAGE_EVENTS=UInt128(1) << 33
    PERM_MANAGE_THREADS=UInt128(1) << 34
    PERM_CREATE_PUBLIC_THREADS=UInt128(1) << 35
    PERM_CREATE_PRIVATE_THREADS=UInt128(1) << 36
    PERM_USE_EXTERNAL_STICKERS=UInt128(1) << 37
    PERM_SEND_MESSAGES_IN_THREADS=UInt128(1) << 38
    PERM_USE_EMBEDDED_ACTIVITIES=UInt128(1) << 39
    PERM_MODERATE_MEMBERS=UInt128(1) << 40
    PERM_VIEW_CREATOR_MONETIZATION_ANALYTICS=UInt128(1) << 41
    PERM_USE_SOUNDBOARD=UInt128(1) << 42
    PERM_CREATE_GUILD_EXPRESSIONS=UInt128(1) << 43
    PERM_CREATE_EVENTS=UInt128(1) << 44
    PERM_USE_EXTERNAL_SOUNDS=UInt128(1) << 45
    PERM_SEND_VOICE_MESSAGES=UInt128(1) << 46
    PERM_SET_VOICE_CHANNEL_STATUS=UInt128(1) << 48
    PERM_SEND_POLLS=UInt128(1) << 49
    PERM_USE_EXTERNAL_APPS=UInt128(1) << 50
    PERM_PIN_MESSAGES=UInt128(1) << 51
    PERM_BYPASS_SLOWMODE=UInt128(1) << 52
end
@boilerplate Permission :export

# Permissions are sent as strings.
JSON.lower(x::Permission) = string(Permissions(x))
@jsonenum Permission

const PERM_NONE = Permissions(0)
const PERM_ALL = |(Permissions.(instances(Permission))...)

permissions(x::Permission) = Permissions(x)

"""
    has_permission(perms::Integer, perm::Permission) -> Bool

Determine whether a bitwise OR of permissions contains one [`Permission`](@ref).
`PERM_ADMINISTRATOR` implies every permission.

## Examples
```jldoctest; setup=:(using Discord)
julia> has_permission(0x0420, PERM_VIEW_CHANNEL)
true

julia> has_permission(0x0420, PERM_ADMINISTRATOR)
false

julia> has_permission(0x0008, PERM_MANAGE_ROLES)
true
```
"""
function has_permission(perms::Integer, perm::Permission)
    perms = Permissions(perms)
    admin = Permissions(PERM_ADMINISTRATOR)
    p = Permissions(perm)
    return perms & admin == admin || perms & p == p
end

"""
    permissions_in(m::Member, g::Guild, ch::DiscordChannel) -> Permissions

Compute a [`Member`](@ref)'s [`Permission`](@ref)s in a [`DiscordChannel`](@ref), with
Discord's implicit rules: a member who can't view the channel has no permissions in it, one
who can't send messages can't mention everyone, send TTS, attach files or embed links, and
a timed out member can only view the channel and read its history. For a thread, pass its
parent channel: threads have no overwrites of their own.
More details [here](https://discord.com/developers/docs/topics/permissions#permission-overwrites).
"""
function permissions_in(m::Member, g::Guild, ch::DiscordChannel)
    !ismissing(m.user) && m.user.id == g.owner_id && return PERM_ALL
    roles = coalesce(g.roles, Role[])

    # Base permissions: @everyone (whose ID is the guild ID), then the member's roles.
    perms = PERM_NONE
    for r in roles
        if r.id == g.id || r.id in m.roles
            perms |= coalesce(r.permissions, PERM_NONE)
        end
    end
    has_permission(perms, PERM_ADMINISTRATOR) && return PERM_ALL

    overwrites = coalesce(ch.permission_overwrites, Overwrite[])
    apply(o) = (perms = (perms & ~o.deny) | o.allow)

    # Overwrites apply in order: @everyone, then all of the member's roles together,
    # then the member.
    idx = findfirst(o -> o.type === OT_ROLE && o.id == g.id, overwrites)
    idx === nothing || apply(overwrites[idx])

    allow, deny = PERM_NONE, PERM_NONE
    for o in overwrites
        if o.type === OT_ROLE && o.id in m.roles
            allow |= o.allow
            deny |= o.deny
        end
    end
    perms = (perms & ~deny) | allow

    if !ismissing(m.user)
        idx = findfirst(o -> o.type === OT_MEMBER && o.id == m.user.id, overwrites)
        idx === nothing || apply(overwrites[idx])
    end

    return implicit_permissions(perms, m)
end

const PERMS_READ = Permissions(PERM_VIEW_CHANNEL) | Permissions(PERM_READ_MESSAGE_HISTORY)
const PERMS_NEED_SEND = |(Permissions.((
    PERM_MENTION_EVERYONE, PERM_SEND_TTS_MESSAGES, PERM_ATTACH_FILES, PERM_EMBED_LINKS,
))...)

# Permissions that other permissions (or a timeout) take away.
function implicit_permissions(perms::Permissions, m::Member)
    until = coalesce(m.communication_disabled_until, nothing)
    until !== nothing && until > now(UTC) && (perms &= PERMS_READ)
    iszero(perms & Permissions(PERM_VIEW_CHANNEL)) && return PERM_NONE
    iszero(perms & Permissions(PERM_SEND_MESSAGES)) && (perms &= ~PERMS_NEED_SEND)
    return perms
end

Base.print(io::IO, c::DiscordChannel) = print(io, "<#$(c.id)>")
Base.print(io::IO, r::Role) = print(io, "<@&$(r.id)>")
Base.print(io::IO, u::User) = print(io, "<@$(u.id)>")
# Members are mentioned like users (Discord shows their nickname either way).
function Base.print(io::IO, m::Member)
    if ismissing(m.user)
        print(io, something(coalesce(m.nick, "<unknown member>"), "<unknown member>"))
    else
        print(io, m.user)
    end
end
function Base.print(io::IO, e::Emoji)
    name = something(e.name, "")  # Deleted custom emojis have no name.
    s = if isunicode(e)
        coalesce(e.require_colons, false) ? ":$name:" : name
    else
        coalesce(e.animated, false) ? "<a:$name:$(e.id)>" : "<:$name:$(e.id)>"
    end
    print(io, s)
end

"""
    reply(
        c::Client,
        m::Message,
        content::Union{AbstractString, AbstractDict, NamedTuple, Embed};
        at::Bool=false,
        reference::Bool=true,
        kwargs...,
    ) -> ResponseFuture{Message}

Reply to a [`Message`](@ref), with some text or an embed. The reply is linked to the message
(Discord shows it as a reply, and pings its author unless `allowed_mentions` says
otherwise), unless `reference` is `false`. If `at` is set, the reply starts with a mention of
the author. Other keywords are passed to [`create_message`](@ref), e.g. `files` or
`components`.
"""
function reply(
    c::Client,
    m::Message,
    content::AbstractString;
    at::Bool=false,
    reference::Bool=true,
    kwargs...,
)
    at && !ismissing(m.author) && (content = string(m.author, " ", content))
    return create_message(c, m.channel_id; content=content, replyto(m, reference)..., kwargs...)
end
function reply(
    c::Client,
    m::Message,
    embed::Union{AbstractDict, NamedTuple, Embed};
    at::Bool=false,
    reference::Bool=true,
    kwargs...,
)
    mention = at && !ismissing(m.author) ? (; content=string(m.author)) : (;)
    return create_message(c, m.channel_id; mention..., embeds=[embed], replyto(m, reference)..., kwargs...)
end

# The reference of a reply: if the message is gone, the reply is sent anyway.
function replyto(m::Message, reference::Bool)
    reference || return (;)
    return (; message_reference=Dict(:message_id => string(m.id), :fail_if_not_exists => false))
end

"""
    filter_ranges(u::Vector{UnitRange{Int}})

Filter a list of ranges, discarding ranges included in other ranges from the list.

# Example
```jldoctest; setup=:(using Discord)
julia> Discord.filter_ranges([1:5, 3:8, 1:20, 2:16, 10:70, 25:60, 5:35, 50:90, 10:70])
4-element Vector{UnitRange{Int64}}:
 1:20
 5:35
 50:90
 10:70
```
"""
function filter_ranges(u::Vector{UnitRange{Int}})
    v = fill(true, length(u))
    for i in 1:length(u)
        if !all(m -> (m[1] == i) || (u[i] ⊈ m[2]),
                m for m in enumerate(u) if v[m[1]] == true)
            v[i] = false
        end
    end
    return u[v]
end


"""
    split_message(
        text::AbstractString;
        chunk_limit::Int=2000,
        extrastyles::Vector{Regex}=Regex[],
        forcesplit::Bool=true,
    ) -> Vector{String}

Split a message into chunks of at most `chunk_limit` characters, preserving formatting.

The `chunk_limit` defaults to the 2000 character limit of Discord's messages, but can be
changed to any positive integer.

Formatting is specified by [`STYLES`](@ref), and more styles can be given with the
`extrastyles` argument.

Chunks are split before formatted text when they can, and at a space when they can. When
formatted text is longer than a chunk, it's split anyway, unless `forcesplit` is `false`: the
rest of the text is then left in the last chunk, which can be longer than the limit.

## Examples
```jldoctest; setup=:(using Discord)
julia> split_message("foo")
1-element Vector{String}:
 "foo"

julia> split_message(repeat('.', 1995) * "**hello, world**")[2]
"**hello, world**"

julia> split_message("**hello**, *world*", chunk_limit=10)
2-element Vector{String}:
 "**hello**,"
 "*world*"

julia> split_message("**hello**, _*beautiful* world_", chunk_limit=15)
3-element Vector{String}:
 "**hello**,"
 "_*beautiful*"
 "world_"

julia> split_message("**hello**, _*beautiful* world_", chunk_limit=15, forcesplit=false)
2-element Vector{String}:
 "**hello**,"
 "_*beautiful* world_"

julia> split_message("**hello**\\n≡≡≡≡≡\\n", chunk_limit=12, extrastyles=[r"\\n≡+\\n"])
2-element Vector{String}:
 "**hello**"
 "≡≡≡≡≡"
```
"""
function split_message(
    text::AbstractString;
    chunk_limit::Int=2000,
    extrastyles::Vector{Regex}=Regex[],
    forcesplit::Bool=true,
)
    chunk_limit > 0 || throw(ArgumentError("chunk_limit must be positive"))
    chunks = String[]
    text = strip(text)
    styles = union(STYLES, extrastyles)

    while !isempty(text)
        # The index of the last character that fits.
        limit = nextind(text, 0, chunk_limit)
        if limit >= lastindex(text)
            push!(chunks, text)
            return chunks
        end

        # The formatted parts (byte ranges) that start in this chunk, without the ones
        # inside others.
        ranges = UnitRange{Int}[]
        for st in styles, m in eachmatch(st, text)
            m.offset > limit && break
            push!(ranges, m.offset:m.offset+ncodeunits(m.match)-1)
        end
        ranges = filter_ranges(ranges)
        # The ones cut by the limit (there should be only one, unless the text is
        # ill-formatted): the chunk ends before them.
        cut = filter(r -> last(r) >= nextind(text, limit), ranges)

        stop = if isempty(cut)
            limit
        else
            before = prevind(text, minimum(first, cut))
            if before > 0
                before
            elseif forcesplit
                limit  # The formatting can't be kept.
            else
                push!(chunks, text)  # Give up: keep the rest whole.
                return chunks
            end
        end

        # Split at a space, if there is one.
        lastspace = findlast(isspace, SubString(text, 1, stop))
        lastspace === nothing || (stop = lastspace)

        push!(chunks, strip(SubString(text, 1, stop)))
        text = strip(SubString(text, nextind(text, stop)))
    end

    return chunks
end

"""
    plaintext(m::Message) -> String
    plaintext(c::Client, m::Message) -> String

Get the [`Message`](@ref) contents with any [`User`](@ref) mentions replaced with their
display name. If a [`Client`](@ref) is provided, members are shown with their nickname, and
[`DiscordChannel`](@ref) and [`Role`](@ref) mentions are also replaced. However, only
members, channels and roles stored in state are used; no API requests are made.
"""
plaintext(m::Message) = replace_user_mentions(displayname, m)

function plaintext(c::Client, m::Message)
    content = replace_user_mentions(m) do u
        member = get(c.state, Member; guild=m.guild_id, user=u.id)
        member !== nothing && member.nick isa String ? member.nick : displayname(u)
    end

    for r in coalesce(m.mention_roles, Snowflake[])
        role = get(c.state, Role; guild=m.guild_id, role=r)
        role === nothing || (content = replace(content, "<@&$r>" => "@$(role.name)"))
    end

    for cap in unique(eachmatch(r"<#(\d+?)>", content))
        ch = get(c.state, DiscordChannel; channel=parse(Snowflake, first(cap.captures)))
        if ch !== nothing && ch.name isa String
            content = replace(content, cap.match => "#$(ch.name)")
        end
    end

    return content
end

# The name of a user that Discord shows.
displayname(u::User) = something(coalesce(u.global_name, nothing), u.username)

# Replace the user mentions of a message with "@" and a name.
function replace_user_mentions(name::Function, m::Message)
    content = m.content
    for u in coalesce(m.mentions, User[])
        n = "@" * name(u)
        content = replace(content, "<@$(u.id)>" => n, "<@!$(u.id)>" => n)
    end
    return content
end

"""
    heartbeat_ping(c::Client) -> Nullable{Period}

Get the [`Client`](@ref)'s ping time to the gateway: the time between the last heartbeat
and its acknowledgement. If the client is not connected, or the last heartbeat isn't
acknowledged yet, `nothing` is returned.
"""
function heartbeat_ping(c::Client)
    isopen(c) || return nothing
    c.last_hb == DateTime(0) && return nothing
    # Waiting for the ACK of the last heartbeat: the difference would be negative.
    c.last_ack < c.last_hb && return nothing
    return c.last_ack - c.last_hb
end

"""
    data_uri(path::AbstractString) -> String
    data_uri(content, mime::AbstractString) -> String

Encode a file as a data URI, for images and sounds sent in JSON bodies, e.g. the `image` of
[`create_guild_emoji`](@ref), the `avatar` of [`modify_current_user`](@ref) or the `sound` of
[`create_guild_soundboard_sound`](@ref). The MIME type of a path is guessed from its
extension. `content` is bytes or an `IO`.
"""
data_uri(path::AbstractString) = data_uri(read(path), mimetype(path))
data_uri(io::IO, mime::AbstractString) = data_uri(read(io), mime)
function data_uri(bytes::AbstractVector{UInt8}, mime::AbstractString)
    return "data:$mime;base64,$(base64encode(bytes))"
end

"""
    upload_file(c::Client, ch::DiscordChannel, path::AbstractString; kwargs...) -> Message

Send a [`Message`](@ref) with a file [`Attachment`](@ref). Any keywords are passed on to
[`create_message`](@ref).
"""
function upload_file(c::Client, ch::DiscordChannel, path::AbstractString; kwargs...)
    return create_message(c, ch.id; kwargs..., files=path)
end

"""
    set_game(
        c::Client,
        game::AbstractString;
        type::Union{ActivityType, Int}=AT_GAME,
        status::Union{PresenceStatus, AbstractString}=c.presence["status"],
        kwargs...,
    ) -> Bool

Shortcut for [`update_presence`](@ref) to set the [`Client`](@ref)'s only
[`Activity`](@ref). Any additional keywords are passed into the activity, e.g.
`set_game(c, "Julia"; type=AT_STREAMING, url="https://...")`. For a custom status, use
`set_game(c, "Custom Status"; type=AT_CUSTOM, state="...")`.
"""
function set_game(
    c::Client,
    game::AbstractString;
    type::Union{ActivityType, Int}=AT_GAME,
    status::Union{PresenceStatus, AbstractString}=c.presence["status"],
    kwargs...,
)
    activity = merge(Dict{Symbol, Any}(:name => game, :type => type), Dict(kwargs))
    return update_presence(c; activities=[activity], status=status)
end

"""
    @fetch [functions...] block

Wrap all calls to the specified CRUD functions ([`create`](@ref), [`retrieve`](@ref),
[`update`](@ref), and [`delete`](@ref)) with `fetch` inside a block. If no functions are
specified, all CRUD functions are wrapped.

## Examples
Wrapping all CRUD functions:
```julia
@fetch begin
    guild_resp = retrieve(c, Guild, guild_id)
    guild_resp.ok || error("Request for the guild failed")
    channels_resp = retrieve(c, DiscordChannel, guild_resp.val)
end
```
Wrapping only calls to `retrieve`:
```julia
@fetch retrieve begin
    resp = retrieve(c, DiscordChannel, 123)
    future = create(c, Message, resp.val; content="foo")  # Behaves normally.
end
```
"""
macro fetch(exs...)
    return fetchmacro(exs, :fetch; deferred=false)
end

"""
    @fetchval [functions...] block

Identical to [`@fetch`](@ref), but calls are wrapped with [`fetchval`](@ref) instead.
"""
macro fetchval(exs...)
    return fetchmacro(exs, :fetchval; deferred=false)
end

"""
    @deferred_fetch [functions...] block

Identical to [`@fetch`](@ref), but [`ResponseFuture`](@ref)s are not `fetch`ed until the **end** of the
block. This is more efficient, but only works when there are no data dependencies in the
block.

## Examples
This will work:
```julia
@deferred_fetch begin
    guild_resp = retrieve(c, Guild, guild_id)
    channel_resp = retrieve(c, DiscordChannel, channel_id)
end
```
This will not, because the second call is dependent on the first value:
```julia
@deferred_fetch begin
    guild_resp = retrieve(c, Guild, guild_id)
    channels_resp = retrieve(c, DiscordChannel, guild_resp.val)
end
```
"""
macro deferred_fetch(exs...)
    return fetchmacro(exs, :fetch; deferred=true)
end

"""
    @deferred_fetchval [functions...] block

Identical to [`@deferred_fetch`](@ref), but [`ResponseFuture`](@ref)s have [`fetchval`](@ref) called on
them instead of `fetch`.
"""
macro deferred_fetchval(exs...)
    return fetchmacro(exs, :fetchval; deferred=true)
end

# Wrap the calls of a block for the macros above.
function fetchmacro(exs::Tuple, wrapper::Symbol; deferred::Bool)
    validate_fetch(exs...)
    fns = length(exs) == 1 ? CRUD_FNS : exs[1:end-1]
    return deferred ? deferfn!(exs[end], fns, wrapper) : wrapfn!(exs[end], fns, wrapper)
end

# Validate the arguments to CRUD macros.
function validate_fetch(exs...)
    if !(exs[end] isa Expr && exs[end].head === :block)
        throw(ArgumentError("Final argument must be a block"))
    end
    if !all(fn -> fn in CRUD_FNS, exs[1:end-1])
        throw(ArgumentError("Only CRUD functions can be wrapped"))
    end
end

# Wrap calls to certain functions in a call to another function.
wrapfn!(ex, ::Tuple, ::Symbol) = esc(ex)
function wrapfn!(ex::Expr, fns::Tuple, with::Symbol)
    if ex.head === :call && ex.args[1] in fns
        ex = :($(esc(with))($(esc(ex))))
    else
        map!(arg -> wrapfn!(arg, fns, with), ex.args, ex.args)
    end
    return ex
end

# Defer fetching a ResponseFuture until the end of a block.
deferfn!(ex, ::Tuple) = (esc(ex), Pair{Symbol, Symbol}[])
function deferfn!(ex::Expr, fns::Tuple)
    renames = Pair{Symbol, Symbol}[]

    if ex.head === :(=) && ex.args[2] isa Expr && ex.args[2].args[1] in fns
        newsym = gensym(ex.args[1])
        push!(renames, ex.args[1] => newsym)
        ex.args[1] = newsym
        map!(esc, ex.args, ex.args)
    else
        for i in eachindex(ex.args)
            ex.args[i], rs = deferfn!(ex.args[i], fns)
            append!(renames, rs)
        end
    end

    return ex, renames
end
function deferfn!(ex, fns::Tuple, deferred::Symbol)
    ex, renames = deferfn!(ex, fns)
    repls = map(r -> :($(esc(r[1])) = $(esc(deferred))($(esc(r[2])))), renames)
    append!(ex.args, repls)
    return ex
end
