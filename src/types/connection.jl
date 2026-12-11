export Connection

"""
A [`User`](@ref) connection to an external service (Twitch, YouTube, etc.).
More details [here](https://discord.com/developers/docs/resources/user#connection-object).
"""
struct Connection
    id::String
    name::String
    type::String
    revoked::Optional{Bool}
    integrations::Optional{Vector{Dict{Symbol, Any}}}  # Partial integrations.
    verified::Bool
    friend_sync::Bool
    show_activity::Bool
    two_way_link::Bool
    visibility::Int  # 0: only the user, 1: everyone.
end
@boilerplate Connection :constructors :docs :lower :merge :mock
