export Integration

"""
An [`Integration`](@ref) account.
More details [here](https://discord.com/developers/docs/resources/guild#integration-account-object).
"""
struct IntegrationAccount
    id::String
    name::String
end
@boilerplate IntegrationAccount :constructors :docs :lower :merge :mock

"""
A [`Guild`](@ref) integration.
More details [here](https://discord.com/developers/docs/resources/guild#integration-object).
"""
struct Integration
    id::Snowflake
    name::String
    type::String
    enabled::Optional{Bool}
    syncing::Optional{Bool}
    role_id::Optional{Snowflake}
    enable_emoticons::Optional{Bool}
    expire_behavior::Optional{Int}  # 0: remove role, 1: kick.
    expire_grace_period::Optional{Int}
    user::Optional{User}
    account::IntegrationAccount
    synced_at::Optional{DateTime}
    subscriber_count::Optional{Int}
    revoked::Optional{Bool}
    application::Optional{Dict{Symbol, Any}}
    scopes::Optional{Vector{String}}
end
@boilerplate Integration :constructors :docs :lower :merge :mock
