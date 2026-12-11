export GuildScheduledEvent,
    GuildScheduledEventEntityMetadata,
    GuildScheduledEventRecurrenceRule,
    GuildScheduledEventUser,
    GuildScheduledEventEntityType,
    GuildScheduledEventStatus,
    PrivacyLevel

"""
Who can see a [`GuildScheduledEvent`](@ref) or a [`StageInstance`](@ref).
More details [here](https://discord.com/developers/docs/resources/stage-instance#stage-instance-object-privacy-level).
"""
@enum PrivacyLevel PL_PUBLIC=1 PL_GUILD_ONLY=2
@boilerplate PrivacyLevel :export :lower

"""
Where a [`GuildScheduledEvent`](@ref) takes place.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-object-guild-scheduled-event-entity-types).
"""
@enum GuildScheduledEventEntityType GSET_STAGE_INSTANCE=1 GSET_VOICE=2 GSET_EXTERNAL=3
@boilerplate GuildScheduledEventEntityType :export :lower

"""
The status of a [`GuildScheduledEvent`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-object-guild-scheduled-event-status).
"""
@enum GuildScheduledEventStatus GSES_SCHEDULED=1 GSES_ACTIVE=2 GSES_COMPLETED=3 GSES_CANCELED=4
@boilerplate GuildScheduledEventStatus :export :lower

"""
Details of an external [`GuildScheduledEvent`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-object-guild-scheduled-event-entity-metadata).
"""
struct GuildScheduledEventEntityMetadata
    location::Optional{String}
end
@boilerplate GuildScheduledEventEntityMetadata :constructors :docs :lower :merge :mock

"""
How often a [`GuildScheduledEvent`](@ref) repeats. `frequency` is 0 (yearly), 1
(monthly), 2 (weekly) or 3 (daily); week days are 0 (Monday) to 6 (Sunday);
`by_n_weekday` entries have the keys `n` (the week of the month) and `day`. `end` is a
keyword in Julia: the end of the recurrence is in the `stop` field.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-recurrence-rule-object).
"""
struct GuildScheduledEventRecurrenceRule
    start::DateTime
    stop::OptionalNullable{DateTime}
    frequency::Int
    interval::Int
    by_weekday::OptionalNullable{Vector{Int}}
    by_n_weekday::OptionalNullable{Vector{Dict{Symbol, Any}}}
    by_month::OptionalNullable{Vector{Int}}
    by_month_day::OptionalNullable{Vector{Int}}
    by_year_day::OptionalNullable{Vector{Int}}
    count::OptionalNullable{Int}
end
jsonkey(::Type{GuildScheduledEventRecurrenceRule}, f::Symbol) = f === :stop ? :end : f
@boilerplate GuildScheduledEventRecurrenceRule :constructors :docs :lower :merge :mock

"""
A scheduled event of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-object).
"""
struct GuildScheduledEvent
    id::Snowflake
    guild_id::Snowflake
    channel_id::Nullable{Snowflake}
    creator_id::OptionalNullable{Snowflake}
    name::String
    description::OptionalNullable{String}
    scheduled_start_time::DateTime
    scheduled_end_time::Nullable{DateTime}
    privacy_level::PrivacyLevel
    status::GuildScheduledEventStatus
    entity_type::GuildScheduledEventEntityType
    entity_id::Nullable{Snowflake}
    entity_metadata::Nullable{GuildScheduledEventEntityMetadata}
    creator::Optional{User}
    user_count::Optional{Int}
    image::OptionalNullable{String}
    recurrence_rule::OptionalNullable{GuildScheduledEventRecurrenceRule}
end
@boilerplate GuildScheduledEvent :constructors :docs :lower :merge :mock

"""
A [`User`](@ref) subscribed to a [`GuildScheduledEvent`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#guild-scheduled-event-user-object).
"""
struct GuildScheduledEventUser
    guild_scheduled_event_id::Snowflake
    user::User
    member::Optional{Member}
end
@boilerplate GuildScheduledEventUser :constructors :docs :lower :merge :mock
