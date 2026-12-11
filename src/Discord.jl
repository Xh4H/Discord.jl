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

const DISCORD_JL_VERSION = v"0.2.0-DEV"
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

# Run a function with an acquired semaphore.
function withsem(f::Function, s::Base.Semaphore)
    Base.acquire(s)
    try f() finally Base.release(s) end
end

# Precompile all methods of a function, running it if force is set.
function compile(f::Function, force::Bool; kwargs...)
    for m in methods(f)
        types = Tuple(m.sig.types[2:end])
        precompile(f, types)
        force && try f(mock.(types; kwargs...)...) catch end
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
