export Invite,
    InviteType

"""
An [`Invite`](@ref)'s type.
More details [here](https://discord.com/developers/docs/resources/invite#invite-object-invite-types).
"""
@enum InviteType INVT_GUILD=0 INVT_GROUP_DM=1 INVT_FRIEND=2
@boilerplate InviteType :export :lower

"""
An invite to a [`Guild`](@ref) or a group DM. The metadata (`uses`, `max_uses`, `max_age`,
`temporary`, `created_at`) is only included when listing or creating invites.
More details [here](https://discord.com/developers/docs/resources/invite#invite-object).
"""
struct Invite
    type::Optional{InviteType}
    code::String
    guild::Optional{Guild}
    channel::OptionalNullable{DiscordChannel}  # Missing for vanity invites.
    inviter::Optional{User}
    target_type::Optional{Int}
    target_user::Optional{User}
    target_application::Optional{Dict{Symbol, Any}}
    approximate_presence_count::Optional{Int}
    approximate_member_count::Optional{Int}
    expires_at::OptionalNullable{DateTime}
    guild_scheduled_event::Optional{GuildScheduledEvent}
    flags::Optional{Int}
    roles::Optional{Vector{Role}}
    # Metadata.
    uses::Optional{Int}
    max_uses::Optional{Int}
    max_age::Optional{Int}
    temporary::Optional{Bool}
    created_at::Optional{DateTime}
end
@boilerplate Invite :constructors :docs :lower :merge :mock
