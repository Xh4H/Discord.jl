export InviteCreate,
    InviteDelete

"""
Sent when an [`Invite`](@ref) is created. Needs the `MANAGE_CHANNELS` permission.
"""
struct InviteCreate <: AbstractEvent
    channel_id::Snowflake
    code::String
    created_at::DateTime
    guild_id::Optional{Snowflake}
    inviter::Optional{User}
    max_age::Int
    max_uses::Int
    target_type::Optional{Int}
    target_user::Optional{User}
    target_application::Optional{Dict{Symbol, Any}}
    temporary::Bool
    uses::Int
    expires_at::OptionalNullable{DateTime}
    role_ids::Optional{Vector{Snowflake}}
end
@boilerplate InviteCreate :constructors :docs :mock

"""
Sent when an [`Invite`](@ref) is deleted. Needs the `MANAGE_CHANNELS` permission.
"""
struct InviteDelete <: AbstractEvent
    channel_id::Snowflake
    guild_id::Optional{Snowflake}
    code::String
end
@boilerplate InviteDelete :constructors :docs :mock
