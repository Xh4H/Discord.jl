export PresenceUpdate,
    TypingStart,
    UserUpdate

"""
Sent when a [`User`](@ref)'s [`Presence`](@ref) is updated.
"""
struct PresenceUpdate <: AbstractEvent
    presence::Presence
end
@boilerplate PresenceUpdate :docs :mock
PresenceUpdate(; kwargs...) = PresenceUpdate(Presence(; kwargs...))
PresenceUpdate(d::Dict{Symbol, Any}) = PresenceUpdate(; d...)

"""
Sent when a [`User`](@ref) begins typing.
"""
struct TypingStart <: AbstractEvent
    channel_id::Snowflake
    guild_id::Optional{Snowflake}
    user_id::Snowflake
    timestamp::DateTime
    member::Optional{Member}
end
@boilerplate TypingStart :docs :mock
TypingStart(d::Dict{Symbol, Any}) = TypingStart(; d...)
function TypingStart(;
    channel_id, user_id, timestamp, guild_id=missing, member=missing, kwargs...,
)
    # Unlike other Unix timestamps, this one is in seconds.
    ts = timestamp isa Integer ? unix2datetime(timestamp) : datetime(timestamp)
    return TypingStart(
        snowflake(channel_id),
        ismissing(guild_id) ? missing : snowflake(guild_id),
        snowflake(user_id),
        ts,
        member isa AbstractDict ? Member(member) : member,
    )
end

"""
Sent when a [`User`](@ref)'s details are updated.
"""
struct UserUpdate <: AbstractEvent
    user::User
end
@boilerplate UserUpdate :docs :mock
UserUpdate(; kwargs...) = UserUpdate(User(; kwargs...))
UserUpdate(d::Dict{Symbol, Any}) = UserUpdate(; d...)
