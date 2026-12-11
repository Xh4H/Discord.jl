export Ready

"""
Sent when the [`Client`](@ref) has authenticated, and contains the initial state.
More details [here](https://discord.com/developers/docs/events/gateway-events#ready).
"""
struct Ready <: AbstractEvent
    v::Int
    user::User
    guilds::Vector{UnavailableGuild}
    session_id::String
    resume_gateway_url::String
    shard::Optional{Vector{Int}}
    application::Dict{Symbol, Any}  # Partial application: id and flags.
    private_channels::Optional{Vector{DiscordChannel}}  # Undocumented, usually empty.
end
@boilerplate Ready :constructors :docs :mock
