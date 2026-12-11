module Discord

using Base64
using Dates
using Distributed
using HTTP
using InteractiveUtils
using JSON
using JSON: json
using LRUCache
using Setfield

# From Project.toml.
const DISCORD_JL_VERSION = pkgversion(@__MODULE__)
const DISCORD_JL_URL = "https://github.com/Xh4H/Discord.jl"
const API_VERSION = 10
const DISCORD_API = "https://discord.com/api"
# Discord requires this format: https://discord.com/developers/docs/reference#user-agent
const USER_AGENT = "DiscordBot ($DISCORD_JL_URL, $DISCORD_JL_VERSION)"

# Shortcuts for common unions.
const Optional{T} = Union{T, Missing}
const Nullable{T} = Union{T, Nothing}
const OptionalNullable{T} = Union{T, Missing, Nothing}
const StringOrChar = Union{AbstractString, AbstractChar}

# Constant functions.
donothing(args...; kwargs...) = nothing
alwaystrue(args...; kwargs...) = true
alwaysfalse(args...; kwargs...) = false

# Precompile all methods of a function.
function compile(f::Function)
    for m in methods(f)
        precompile(f, Tuple(m.sig.types[2:end]))
    end
end

# The `compile` keyword of add_handler! and add_command! ran handlers on mock events, with
# the other keywords passed to the mocks' constructors. That could have side effects (such as
# REST calls), so it's deprecated, and ignored.
function deprecated_compile(compile::Bool, kwargs, f::Symbol)
    if compile || !isempty(kwargs)
        extra = isempty(kwargs) ? "" : " (as are the keywords $(join(keys(kwargs), ", ")))"
        Base.depwarn(string(
            "The `compile` keyword of `$f` is deprecated and ignored$extra: handlers are ",
            "no longer run on mock events. They are still precompiled.",
        ), f)
    end
end

include(joinpath("types", "types.jl"))
include(joinpath("gateway", "events", "events.jl"))
include(joinpath("client", "client.jl"))
include(joinpath("gateway", "gateway.jl"))
include(joinpath("rest", "rest.jl"))
include(joinpath("utils", "helpers.jl"))
include(joinpath("utils", "commands.jl"))
include(joinpath("utils", "interactions.jl"))
include("Defaults.jl")

end
