export Splat,
    add_command!,
    delete_command!,
    add_help!,
    set_prefix!,
    @command

# A bot command handler.
struct Command <: AbstractHandler{MessageCreate}
    h::Handler{MessageCreate}
    name::Symbol
    help::String
    cooldowns::Nullable{TTL{Snowflake, Nothing}}
    fb_parsers::Function
    fb_allowed::Function
    fb_permissions::Function
    fb_cooldown::Function

    function Command(
        h::Handler{MessageCreate},
        name::Symbol,
        help::AbstractString,
        cooldowns::Nullable{TTL{Snowflake, Nothing}},
        fb_parsers::Function,
        fb_allowed::Function,
        fb_permissions::Function,
        fb_cooldown::Function,
    )
        return new(h, name, help, cooldowns, fb_parsers, fb_allowed, fb_permissions, fb_cooldown)
    end
end

function Command(;
    name::Symbol,
    handler::Function,
    help::AbstractString="",
    parsers::Vector=[],
    separator::StringOrChar=' ',
    pattern::Regex=defaultpattern(name, length(parsers), separator),
    allowed::Vector{<:Integer}=Snowflake[],
    permissions::Union{Integer, Permission}=PERM_NONE,
    cooldown::Nullable{Period}=nothing,
    fallback_parsers::Function=donothing,
    fallback_allowed::Function=donothing,
    fallback_permissions::Function=donothing,
    fallback_cooldown::Function=donothing,
    priority::Int=DEFAULT_PRIORITY,
    remaining::Nullable{Int}=nothing,
    timeout::Nullable{Period}=nothing,
)
    permissions = Permissions(permissions)
    fbs = [fallback_parsers, fallback_allowed, fallback_permissions, fallback_cooldown]
    if any(f -> !hasmethod(f, (Client, Message)), fbs)
        throw(ArgumentError("Fallback handlers must accept (::Client, Message)"))
    elseif !any(methods(handler)) do m
        length(m.sig.types) < 3 && return false
        return Client <: m.sig.types[2] && Message <: m.sig.types[3]
    end
        throw(ArgumentError("Handler function must accept (::Client, ::Message, ...)"))
    elseif !all(p -> p isa Base.Callable, parsers)
        throw(ArgumentError("All parsers must be callable"))
    elseif count(p -> p isa Splat, parsers) > 1
        throw(ArgumentError("Only one Splat parser can be used at a time"))
    end

    cooldowns = cooldown === nothing ? nothing : TTL{Snowflake, Nothing}(cooldown)

    function predicate(c::Client, e::MessageCreate)
        # Exclude webhooks and empty messages.
        ismissing(e.message.webhook_id) || return false
        isempty(e.message.content) && return false

        # Exclude self messages.
        id = me(c) === nothing ? nothing : me(c).id
        author = e.message.author
        !ismissing(author) && author.id == id && return false

        # Check the prefix.
        pfx = prefix(c, e.message.guild_id)
        startswith(e.message.content, pfx) || return false

        # Check the pattern.
        m = match(pattern, noprefix(e.message.content, pfx))
        m === nothing && return false

        # Check the arguments.
        try
            parsecaps(parsers, Any[m.captures...])
        catch
            return FB_PARSERS
        end

        # The author as a guild member, if a check needs it: from the message (guild
        # messages carry a partial member), or else from the cache or the API.
        member = if isempty(allowed) && permissions == PERM_NONE
            nothing
        else
            author_member(c, e.message)
        end

        # Check authorization.
        if !isempty(allowed)
            ids = ismissing(author) ? Snowflake[] : [author.id]
            member === nothing || append!(ids, member.roles)
            # We do run the fallback for lack of permissions.
            any(in(allowed), ids) || return FB_ALLOWED
        end

        # Check permissions. If they can't be computed, the command runs anyway.
        if member !== nothing && permissions != PERM_NONE
            guild = message_guild(c, e.message)
            channel = fetch(get_channel(c, e.message.channel_id))
            # Threads have no overwrites: their parent channel's apply.
            if channel.ok && isthread(channel.val) && coalesce(channel.val.parent_id, nothing) !== nothing
                channel = fetch(get_channel(c, channel.val.parent_id))
            end
            if guild !== nothing && channel.ok
                user_perms = permissions_in(member, guild, channel.val)
                user_perms & permissions == permissions || return FB_PERMISSIONS
            end
        end

        # Check cooldowns.
        if !ismissing(author) && cooldowns !== nothing
            haskey(cooldowns, author.id) && return FB_COOLDOWN
            cooldowns[author.id] = nothing  # Start the user's cooldown.
        end

        return true
    end

    function wrapped_handler(c::Client, e::MessageCreate)
        m = match(pattern, noprefix(e.message.content, prefix(c, e.message.guild_id)))
        handler(c, e.message, parsecaps(parsers, Any[m.captures...])...)
    end

    # Run the fallbacks on the message itself.
    wrapped_fb_parsers(c::Client, e::MessageCreate) = fallback_parsers(c, e.message)
    wrapped_fb_allowed(c::Client, e::MessageCreate) = fallback_allowed(c, e.message)
    wrapped_fb_permissions(c::Client, e::MessageCreate) = fallback_permissions(c, e.message)
    wrapped_fb_cooldown(c::Client, e::MessageCreate) = fallback_cooldown(c, e.message)

    return Command(
        Handler{MessageCreate}(
            predicate, wrapped_handler, donothing,
            priority, remaining, timeout, nothing, false,
        ),
        name, help, cooldowns, wrapped_fb_parsers, wrapped_fb_allowed,
        wrapped_fb_permissions, wrapped_fb_cooldown,
    )
end

"""
    @command name=name handler=handler kwargs...

Mark a function as a bot command to be collected by [`add_command!`](@ref) (from a module).
Supported keywords are identical to `add_command!`.

## Example
```julia
module Commands
using Discord
echo(c::Client, m::Message, noprefix::AbstractString) = reply(c, m, noprefix)
@command name=:echo handler=echo help="Echo a message" pattern=r"^echo (.+)"
end
c = Client("token")
add_command!(c, Commands)
```
"""
macro command(exs...)
    kws = map(ex -> Expr(:kw, ex.args[1], esc(ex.args[2])), exs)
    quote
        $(gensym(:djl_cmd)) = Discord.Command(; $(kws...))
    end
end

"""
    Splat(func::Base.Callable=identity, split::StringOrChar=' ') -> Splat

Collect a variable number of arguments from one capture group with a single parser.
"""
struct Splat <: Function
    func::Base.Callable
    split::StringOrChar
end
Splat() = Splat(identity, ' ')
Splat(func::Base.Callable) = Splat(func, ' ')
Splat(split::StringOrChar) = Splat(identity, split)

predicate(c::Command) = predicate(c.h)
handler(c::Command) = handler(c.h)
priority(c::Command) = priority(c.h)
expiry(c::Command) = expiry(c.h)
dec!(c::Command) = dec!(c.h)
isexpired(c::Command) = isexpired(c.h)
function fallback(c::Command, r::FallbackReason)
    return if r === FB_PARSERS
        c.fb_parsers
    elseif r === FB_ALLOWED
        c.fb_allowed
    elseif r === FB_PERMISSIONS
        c.fb_permissions
    elseif r === FB_COOLDOWN
        c.fb_cooldown
    else
        donothing
    end
end

"""
    add_command!(
        c::Client,
        name::Symbol,
        handler::Function;
        help::AbstractString="",
        parsers::Vector=[],
        separator::StringOrChar=' ',
        pattern::Regex=defaultpattern(name, length(parsers), separator),
        allowed::Vector{<:Integer}=Snowflake[],
        permissions::Union{Integer, Permission}=PERM_NONE,
        cooldown::Nullable{Period}=nothing,
        fallback_parsers::Function=donothing,
        fallback_allowed::Function=donothing,
        fallback_permissions::Function=donothing,
        fallback_cooldown::Function=donothing,
        priority::Int=$DEFAULT_PRIORITY,
        count::Nullable{Int}=nothing,
        timeout::Nullable{Period}=nothing,
        compile::Bool=false,
        kwargs...,
    )

Add a text command handler. `do` syntax is also accepted.

### Handler Function
The handler function must accept a [`Client`](@ref) and a [`Message`](@ref). Additionally,
it can accept any number of additional arguments, which are captured from `pattern`
and parsed with `parsers` (see below).

### Command Pattern
The `pattern` keyword specifies how to invoke the command. The given `Regex` must match the
message contents after having removed the command prefix. By default, it's the command name
with as many wildcard capture groups as there are parsers, separated by the `separator`
keyword (a space character by default).

### Command Help
The `help` keyword specifies a help string which can be used by [`add_help!`](@ref).

### Argument Parsing
The `parsers` keyword sets the parsers of the command arguments, and can contain both
types and functions. If `pattern` contains captures, then they are run through the parsers
before being passed into the handler. For repeating arguments, see [`Splat`](@ref).

### Authorization + Required Permissions
The `allowed` keyword specifies [`User`](@ref)s or [`Role`](@ref)s (by ID) that are allowed
to use the command. The `permissions` keyword sets the minimum permissions that command
callers must have in the channel: a [`Permission`](@ref) such as `PERM_MANAGE_MESSAGES`, or
several combined with `|`.

### Rate Limiting
The `cooldown` keyword sets the rate at which a user can invoke the command. The default
of `nothing` indicates no limit.

### Fallback Functions
The `fallback_*` keywords specify functions to be run whenever a command is called but
cannot be run, such as failed argument parsing, missing permissions, or rate limiting.
They should accept a [`Client`](@ref) and a [`Message`](@ref).

Additional keyword arguments are a subset of those to [`add_handler!`](@ref).

## Examples
Basic echo command with a help string:
```julia
add_command!(c, :echo, (c, m) -> reply(c, m, m.content); help="repeat a message")
```
The same, but excluding the command part:
```julia
add_command!(c, :echo, (c, m, msg) -> reply(c, m, msg); pattern=r"^echo (.+)")
```
Parsing a subtraction expression with custom parsers and separator:
```julia
add_command!(
    c, :sub, (c, m, a, b) -> reply(c, m, string(a - b));
    parsers=[Float64, Float64], separator='-',
)
```
Splatting some comma-separated numbers with a parsing fallback function:
```julia
add_command!(
    c, :sum, (c, m, xs...) -> reply(c, m, string(sum(collect(xs))));
    parsers=[Splat(Float64, ',')],
    fallback_parsers=(c, m) -> reply(c, m, "Args must be numbers."),
)
```
"""
function add_command!(
    c::Client,
    name::Symbol,
    handler::Function;
    help::AbstractString="",
    parsers::Vector=[],
    separator::StringOrChar=' ',
    pattern::Regex=defaultpattern(name, length(parsers), separator),
    allowed::Vector{<:Integer}=Snowflake[],
    permissions::Union{Integer, Permission}=PERM_NONE,
    cooldown::Nullable{Period}=nothing,
    fallback_parsers::Function=donothing,
    fallback_allowed::Function=donothing,
    fallback_permissions::Function=donothing,
    fallback_cooldown::Function=donothing,
    priority::Int=DEFAULT_PRIORITY,
    count::Nullable{Int}=nothing,
    timeout::Nullable{Period}=nothing,
    compile::Bool=false,
    kwargs...,
)
    warn_message_content(c)
    cmd = Command(;
        name=name, handler=handler, help=help, parsers=parsers, separator=separator,
        pattern=pattern, allowed=allowed, permissions=permissions,
        cooldown=cooldown, priority=priority, remaining=count, timeout=timeout,
        fallback_parsers=fallback_parsers, fallback_allowed=fallback_allowed,
        fallback_permissions=fallback_permissions, fallback_cooldown=fallback_cooldown,
    )
    puthandler!(c, cmd, name, compile; message=mock(Message; kwargs...))
end
function add_command!(handler::Function, c::Client, name::Symbol; kwargs...)
    add_command!(c, name, handler; kwargs...)
end

# The author of a guild message as a member, with their user, or nothing.
function author_member(c::Client, m::Message)
    (ismissing(m.author) || ismissing(m.guild_id)) && return nothing
    if !ismissing(m.member)
        member = m.member
        return @set member.user = m.author
    end
    r = fetch(get_guild_member(c, m.guild_id, m.author.id))
    return r.ok ? r.val : nothing
end

# The guild of a message, from the cache (only its own fields are needed) or from the API.
function message_guild(c::Client, m::Message)
    g = get(c.state.guilds, m.guild_id, nothing)
    g isa Guild && return g
    r = fetch(get_guild(c, m.guild_id))
    return r.ok ? r.val : nothing
end

# Commands read message content, which needs a privileged intent.
function warn_message_content(c::Client)
    if !has_intent(c, INTENT_MESSAGE_CONTENT)
        @warn string(
            "Commands need INTENT_MESSAGE_CONTENT to see the content of most messages. ",
            "Enable it in the Developer Portal and pass it to the Client, e.g. ",
            "Client(token; intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)",
        ) maxlog=1
    end
end

"""
    add_command!(c::Client, m::Module; compile::Bool=false, kwargs...)

Add all of the bot commands defined in a module. To set up commands to be included, see
[`@command`](@ref).
"""
function add_command!(c::Client, m::Module; compile::Bool=false, kwargs...)
    warn_message_content(c)
    for cmd in filter(cmd -> cmd isa Command, map(n -> getfield(m, n), names(m; all=true)))
        puthandler!(c, cmd, cmd.name, compile; kwargs...)
    end
end

"""
    delete_command!(c::Client, name::Symbol)

Delete a command.
"""
delete_command!(c::Client, name::Symbol) = delete_handler!(c, MessageCreate, name)

"""
    add_help!(
        c::Client;
        pattern::Regex=r"^help(?: (.+))?",
        help::AbstractString="Show this help message",
        nohelp::AbstractString="No help provided",
        nocmd::AbstractString="Command not found",
    )

Add a help command. This can be called at any time, new commands will be included
automatically.

## Keywords
- `separator::StringOrChar`: Separator between commands.
- `pattern::Regex`: The command pattern (see [`add_command!`](@ref)).
- `help::AbstractString`: Help for the help command.
- `nohelp::AbstractString`: Help for commands without their own help string.
- `nocmd::AbstractString`: Help for commands that aren't found.
"""
function add_help!(
    c::Client;
    separator::StringOrChar=' ',
    pattern::Regex=r"^help(?: (.+))?",
    help::AbstractString="Show this help message",
    nohelp::AbstractString="No help provided",
    nocmd::AbstractString="Command not found",
)
    function handler(c::Client, m::Message, names::String...)
        names = sort!(collect(strip.(names)))
        len = maximum(length, names)
        handlers = get(c.handlers, MessageCreate, Dict())
        io = IOBuffer()

        for name in names
            padded = lpad(name, len)
            h = get(handlers, Symbol(name), nothing)
            if h isa Command
                println(io, padded, ": ", isempty(h.help) ? nohelp : h.help)
            else
                println(io, padded, ": ", nocmd)
            end
        end

        reply(c, m, "```\n" * String(take!(io)) * "```")
    end

    function handler(c::Client, m::Message, ::Nothing=nothing)
        cmds = collect(get(c.handlers, MessageCreate, Dict()))
        filter!(p -> p.second isa Command, cmds)
        handler(c, m, map(p -> string(p.second.name), cmds)...)
    end

    add_command!(
        c, :help, handler;
        parsers=[Splat(separator)], pattern=pattern, help=help, priority=typemax(Int),
        compile=true, content=prefix(c) * "help",
    )
end

"""
    set_prefix!(c::Client, prefix::StringOrChar)
    set_prefix!(c::Client, prefix::StringOrChar, guild::Union{Guild, Integer})

Set [`Client`](@ref)'s command prefix. If a [`Guild`](@ref) or its ID is supplied, then the
prefix only applies to that guild.
"""
set_prefix!(c::Client, prefix::AbstractString) = c.p_global = prefix
set_prefix!(c::Client, prefix::AbstractString, guild::Integer) = c.p_guilds[guild] = prefix
set_prefix!(c::Client, prefix::AbstractString, g::Guild) = set_prefix!(c, prefix, g.id)
set_prefix!(c::Client, prefix::AbstractChar) = set_prefix!(c, string(prefix))
function set_prefix!(c::Client, prefix::AbstractChar, guild::Union{Guild, Integer})
    set_prefix!(c, string(prefix), guild)
end

# Get the command prefix.
prefix(c::Client, ::Missing=missing) = c.p_global
prefix(c::Client, guild::Integer) = get(c.p_guilds, guild, c.p_global)

# Get a string without a prefix.
function noprefix(s::AbstractString, p::AbstractString)
    return startswith(s, p) ? s[nextind(s, 1, length(p)):end] : s
end

# Parse command arguments.
function parsecaps(parsers::Vector, caps::Vector)
    map!(c -> c isa AbstractString ? string(c) : c, caps, caps)
    len = min(length(parsers), length(caps))
    parsers = parsers[1:len]
    unparsed = splice!(caps, len+1:lastindex(caps))
    args = Any[vcat(map(t -> parsecap(t...), zip(parsers, caps))...)...]
    return append!(vcat(args...), unparsed)
end

# Parse a single capture.
parsecap(::Base.Callable, ::Nothing) = []  # Optional captures don't return anything.
parsecap(p::Function, s::AbstractString) = Any[p(s)]
parsecap(p::Splat, s::AbstractString) = Any[parsecap.(p.func, string.(split(s, p.split)))...]
function parsecap(p::Type, s::AbstractString)
    return Any[hasmethod(parse, (Type{p}, AbstractString)) ? parse(p, s) : p(s)]
end

# Generate a bot command's default pattern.
# The name must be followed by a space or the end of the message: `!echoes` isn't `!echo`.
function defaultpattern(name::Symbol, n::Int, separator::StringOrChar)
    n == 0 && return Regex("^$(regex_escape(name))(?=\\s|\$)")
    args = join(repeat(["(.*)"], n), regex_escape(separator))
    return Regex("^$(regex_escape(name)) $args")
end

# Escape the special characters of a regular expression.
regex_escape(s) = replace(string(s), r"[\\^$.|?*+()\[\]{}]" => s"\\\0")
