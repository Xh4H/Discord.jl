# First millisecond of 2015.
const DISCORD_EPOCH = 1420070400000

export Snowflake

"""
Discord's form of ID: an unsigned 64-bit integer. Parse one with `parse(Snowflake, s)`.
"""
const Snowflake = UInt64

snowflake(s::Integer) = Snowflake(s)
snowflake(s::AbstractString) = parse(Snowflake, s)

"""
A set of [`Permission`](@ref)s, combined with bitwise OR.
Discord serializes permissions as strings of arbitrary size.
"""
const Permissions = UInt128

permissions(x::AbstractString) = parse(Permissions, x)
permissions(x::Integer) = Permissions(x)

# TODO: Put these in helpers?
snowflake2datetime(s::Snowflake) = unix2datetime(((s >> 22) + DISCORD_EPOCH) / 1000)
worker_id(s::Snowflake) = (s & 0x3e0000) >> 17
process_id(s::Snowflake) = (s & 0x1f000) >> 12
increment(s::Snowflake) = s & 0xfff

# Discord sends both Unix (milliseconds) and ISO 8601 timestamps. DateTimes are in UTC.
const ISO_TIMESTAMP = r"^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(?:\.(\d+))?(Z|[+-]\d\d:?\d\d)?$"
datetime(s::Integer) = unix2datetime(s / 1000)
function datetime(s::AbstractString)
    m = match(ISO_TIMESTAMP, s)
    m === nothing && throw(ArgumentError("Invalid timestamp: $s"))
    base, frac, offset = m.captures
    dt = DateTime(base, dateformat"yyyy-mm-ddTHH:MM:SS")
    frac === nothing || (dt += Millisecond(parse(Int, rpad(first(frac, 3), 3, '0'))))
    if offset !== nothing && offset != "Z"
        sign = offset[1] == '-' ? -1 : 1
        digits = replace(offset[2:end], ":" => "")
        dt -= Minute(sign * (60 * parse(Int, digits[1:2]) + parse(Int, digits[3:4])))
    end
    return dt
end
datetime(d::DateTime) = d

# Lower to something JSON-compatible.
lowered(x::DateTime) = Dates.format(x, dateformat"yyyy-mm-ddTHH:MM:SS.sss") * "Z"
lowered(x::Permissions) = string(x)
lowered(x::Union{Integer, Bool}) = x
lowered(x::Vector) = lowered.(x)
lowered(x::AbstractDict) = Dict(string(k) => lowered(v) for (k, v) in x)
lowered(x::AbstractString) = x
lowered(x::AbstractFloat) = x
lowered(x::Nothing) = nothing
lowered(x) = JSON.lower(x)

# JSON.jl 1.x writes values through StructUtils.lower(style, x), whose built-in method for
# Enums writes their names. Route our enums through JSON.lower instead.
macro jsonenum(T)
    quote
        JSON.StructUtils.lower(::JSON.JSONStyle, x::$T) = JSON.lower(x)
    end
end

# Define JSON.lower for a type.
macro lower(T)
    if supertype(eval(T)) <: Enum{<:Integer}
        quote
            JSON.lower(x::$T) = Int(x)
            @jsonenum $T
        end
    else
        quote
            function JSON.lower(x::$T)
                d = Dict{Symbol, Any}()

                for f in fieldnames($T)
                    v = getfield(x, f)
                    if !ismissing(v)
                        d[jsonkey($T, f)] = lowered(v)
                    end
                end

                return d
            end
        end
    end
end

"""
The value of an application command option or choice: a string, integer, double or boolean.
"""
const OptionValue = Union{String, Int64, Float64, Bool}

optionvalue(x::Bool) = x
optionvalue(x::Integer) = Int64(x)
optionvalue(x::AbstractFloat) = Float64(x)
optionvalue(x::AbstractString) = String(x)

# The JSON key of a field, when it differs from the field name (e.g. `end` is a keyword).
jsonkey(::Type, f::Symbol) = f

# Define Base.merge for a type.
macro merge(T)
    quote
        function Base.merge(a::$T, b::$T)
            vals = map(fieldnames($T)) do f
                va = getfield(a, f)
                vb = getfield(b, f)
                ismissing(vb) ? va : vb
            end

            return $T(vals...)
        end
        Base.merge(::Missing, x::$T) = x
        Base.merge(x::$T, ::Missing) = x
    end
end

# Compute the expression needed to extract field k from keywords.
field(k::QuoteNode, ::Type{Any}) = :(kwargs[$k])
field(k::QuoteNode, ::Type{Snowflake}) = :(snowflake(kwargs[$k]))
field(k::QuoteNode, ::Type{Permissions}) = :(permissions(kwargs[$k]))
field(k::QuoteNode, ::Type{DateTime}) = :(datetime(kwargs[$k]))
field(k::QuoteNode, ::Type{T}) where T = :($T(kwargs[$k]))
field(k::QuoteNode, ::Type{Vector{Snowflake}}) = :(snowflake.(kwargs[$k]))
field(k::QuoteNode, ::Type{Vector{DateTime}}) = :(datetime.(kwargs[$k]))
field(k::QuoteNode, ::Type{Vector{T}}) where T = :($T.(kwargs[$k]))
field(k::QuoteNode, ::Type{Vector{Any}}) = :(collect(Any, kwargs[$k]))
field(k::QuoteNode, ::Type{OptionValue}) = :(optionvalue(kwargs[$k]))
# Maps keyed by snowflake, e.g. resolved interaction data. JSON object keys arrive as Symbols.
function field(k::QuoteNode, ::Type{Dict{Snowflake, T}}) where T
    return :(Dict{Snowflake, $T}(snowflake(string(id)) => $T(v) for (id, v) in kwargs[$k]))
end
# Localization maps (locale => text), from parsed JSON or from the user.
function field(k::QuoteNode, ::Type{Dict{String, String}})
    return :(Dict{String, String}(string(l) => string(v) for (l, v) in kwargs[$k]))
end
# Enums come as integers from Discord, or as themselves from the user. Discord adds values
# over time: an unknown value is kept as an unnamed instance (shown as `<invalid #N>`, and
# `Int` gives it back) rather than making the whole object fail to parse.
enumvalue(::Type{T}, x::T) where T <: Enum = x
function enumvalue(::Type{T}, x::Integer) where T <: Enum
    B = Base.Enums.basetype(T)
    return haskey(Base.Enums.namemap(T), B(x)) ? T(x) : Core.bitcast(T, B(x))
end
enumvalue(::Type{T}, x) where T <: Enum = T(x)
field(k::QuoteNode, ::Type{T}) where T <: Enum = :(enumvalue($T, kwargs[$k]))
field(k::QuoteNode, ::Type{Vector{T}}) where T <: Enum = :(map(x -> enumvalue($T, x), kwargs[$k]))
function field(k::QuoteNode, ::Type{Optional{T}}) where T
    return :(haskey(kwargs, $k) ? $(field(k, T)) : missing)
end
function field(k::QuoteNode, ::Type{Nullable{T}}) where T
    return :(kwargs[$k] === nothing ? nothing : $(field(k, T)))
end
function field(k::QuoteNode, ::Type{OptionalNullable{T}}) where T
    return :(haskey(kwargs, $k) ? $(field(k, Nullable{T})) : missing)
end

# Define constructors from keyword arguments and a Dict for a type.
macro constructors(T)
    TT = eval(T)
    args = map(f -> field(QuoteNode(jsonkey(TT, f)), fieldtype(TT, f)), fieldnames(TT))

    quote
        $(esc(T))(; kwargs...) = $(esc(T))($(args...))
        $(esc(T))(d::Dict{Symbol, Any}) = $(esc(T))(; d...)
        $(esc(T))(x::$(esc(T))) = x
    end
end

# Export all instances of an enum.
macro exportenum(T)
    TT = eval(T)
    quote
        $(map(x -> :(export $(Symbol(x))), instances(TT))...)
    end
end

# Format a type for a docstring.
function doctype(s::String)
    s = replace(s, "UInt64" => "Snowflake")
    s = replace(s, string(Int) => "Int")
    s = replace(s, "Discord." => "")
    s = replace(s, "Dates." => "")
    m = match(r"Array{([^{}]+),1}", s)
    m === nothing || (s = replace(s, m.match => "Vector{$(m.captures[1])}"))
    m = match(r"Union{Missing, Nothing, (.+)}", s)
    m === nothing || return replace(s, m.match => "OptionalNullable{$(m.captures[1])}")
    m = match(r"Union{Missing, (.+)}", s)
    m === nothing || return replace(s, m.match => "Optional{$(m.captures[1])}")
    m = match(r"Union{Nothing, (.+)}", s)
    m === nothing || return replace(s, m.match => "Nullable{$(m.captures[1])}")
    return s
end

# Update a type's docstring with field names and types.
macro fielddoc(T)
    TT = eval(T)
    fields = filter(n -> !startswith(string(n), "djl_"), collect(fieldnames(TT)))
    ns = collect(string.(fields))
    width = maximum(length, ns)
    map!(n -> rpad(n, width), ns, ns)
    ts = collect(map(f -> string(fieldtype(TT, f)), fields))
    map!(doctype, ts, ts)
    docs = join(map(t -> "$(t[1]) :: $(t[2])", zip(ns, ts)), "\n")

    quote
        doc = string(@doc $T)
        docstring = doc * "\n## Fields\n\n```\n" * $docs * "\n```\n"

        Base.CoreLogging.with_logger(Base.CoreLogging.NullLogger()) do
            @doc docstring $T
        end
    end
end

# Produce a random string.
randstring() = String(filter(!ispunct, map(i -> Char(rand(48:122)), 1:rand(1:20))))

# Produce a randomized value of a type.
mock(::Type{Bool}; kwargs...) = rand(Bool)
mock(::Type{DateTime}; kwargs...) = now()
mock(::Type{AbstractString}; kwargs...) = randstring()
mock(::Type{Dict{Symbol, Any}}; kwargs...) = Dict(:a => mock(String), :b => mock(Int))
mock(::Type{Dict{String, String}}; kwargs...) = Dict("en-US" => randstring())
mock(::Type{Dict{Snowflake, T}}; kwargs...) where T = Dict(mock(Snowflake) => mock(T; kwargs...))
mock(::Type{OptionValue}; kwargs...) = randstring()
mock(::Type{T}; kwargs...) where T <: AbstractString = T(randstring())
mock(::Type{T}; kwargs...) where T <: Integer = abs(rand(T))
mock(::Type{T}; kwargs...) where T <: AbstractFloat = rand(T)
mock(::Type{T}; kwargs...) where T <: Enum = instances(T)[rand(1:length(instances(T)))]
mock(::Type{Vector{T}}; kwargs...) where T = map(i -> mock(T; kwargs...), 1:rand(1:10))
mock(::Type{Set{T}}; kwargs...) where T = Set(map(i -> mock(T; kwargs...), 1:rand(1:10)))
mock(::Type{Optional{T}}; kwargs...) where T = mock(T; kwargs...)
mock(::Type{Nullable{T}}; kwargs...) where T = mock(T; kwargs...)
mock(::Type{OptionalNullable{T}}; kwargs...) where T = mock(T; kwargs...)
# Union{T, Missing} with T = Any is Any itself, so Any needs its own method.
mock(::Type{Any}; kwargs...) = randstring()

# Define a mock method for a type.
macro mock(T)
    quote
        function $(esc(:mock))(::Type{$T}; kwargs...)
            names = fieldnames($(esc(T)))
            types = map(TT -> fieldtype($(esc(T)), TT), names)
            args = Vector{Any}(undef, length(names))
            for (i, (n, t)) in enumerate(zip(names, types))
                args[i] = haskey(kwargs, n) ? kwargs[n] : mock(t; kwargs...)
            end
            return $(esc(T))(args...)
        end
    end
end

# Apply the above macros to a type.
macro boilerplate(T, exs...)
    macros = map(e -> e.value, exs)

    quote
        @static if :constructors in $macros
            @constructors $T
        end
        @static if :docs in $macros
            @fielddoc $T
        end
        @static if :export in $macros
            @exportenum $T
        end
        @static if :lower in $macros
            @lower $T
        end
        @static if :merge in $macros
            @merge $T
        end
        @static if :mock in $macros
            @mock $T
        end
    end
end

include("overwrite.jl")
include("role.jl")
include("guild_widget.jl")
include("voice_region.jl")
include("activity.jl")
include("embed.jl")
include("user.jl")
include("attachment.jl")
include("ban.jl")
include("integration.jl")
include("connection.jl")
include("emoji.jl")
include("sticker.jl")
include("reaction.jl")
include("presence.jl")
include("member.jl")
include("thread_metadata.jl")
include("thread_member.jl")
include("channel.jl")
include("component.jl")
include("application_command.jl")
include("voice_state.jl")
include("message.jl")
include("auto_moderation.jl")
include("guild_scheduled_event.jl")
include("stage_instance.jl")
include("soundboard.jl")
include("entitlement.jl")
include("resources.jl")
include("interaction.jl")
include("guild.jl")
include("webhook.jl")
include("invite.jl")
include("audit_log.jl")
