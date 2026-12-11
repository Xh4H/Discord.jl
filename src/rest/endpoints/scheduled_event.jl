export list_scheduled_events_for_guild,
    create_guild_scheduled_event,
    get_guild_scheduled_event,
    modify_guild_scheduled_event,
    delete_guild_scheduled_event,
    get_guild_scheduled_event_users

"""
    list_scheduled_events_for_guild(c::Client, guild::Integer; kwargs...) -> Vector{GuildScheduledEvent}

List the [`GuildScheduledEvent`](@ref)s of a [`Guild`](@ref). With `with_user_count=true`, they have their
`user_count`.
"""
@endpoint(Vector{GuildScheduledEvent}, GET, list_scheduled_events_for_guild(guild),
    "/guilds/$guild/scheduled-events")

"""
    create_guild_scheduled_event(c::Client, guild::Integer; kwargs...) -> GuildScheduledEvent

Create a [`GuildScheduledEvent`](@ref), with `name`, `privacy_level`, `scheduled_start_time` (a `DateTime`),
`entity_type`, and `channel_id` or `entity_metadata` depending on the type.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#create-guild-scheduled-event).
"""
@endpoint(GuildScheduledEvent, POST, create_guild_scheduled_event(guild),
    "/guilds/$guild/scheduled-events")

"""
    get_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...) -> GuildScheduledEvent

Get a [`GuildScheduledEvent`](@ref).
"""
@endpoint(GuildScheduledEvent, GET, get_guild_scheduled_event(guild, event),
    "/guilds/$guild/scheduled-events/$event")

"""
    modify_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...) -> GuildScheduledEvent

Modify a [`GuildScheduledEvent`](@ref), e.g. to start it with `status=GSES_ACTIVE`.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#modify-guild-scheduled-event).
"""
@endpoint(GuildScheduledEvent, PATCH, modify_guild_scheduled_event(guild, event),
    "/guilds/$guild/scheduled-events/$event")

"""
    delete_guild_scheduled_event(c::Client, guild::Integer, event::Integer; reason=nothing)

Delete a [`GuildScheduledEvent`](@ref).
"""
@endpoint(Nothing, DELETE, delete_guild_scheduled_event(guild, event),
    "/guilds/$guild/scheduled-events/$event")

"""
    get_guild_scheduled_event_users(c::Client, guild::Integer, event::Integer; kwargs...) -> Vector{GuildScheduledEventUser}

Get the users subscribed to a [`GuildScheduledEvent`](@ref), paginated with `limit`, `before` and `after`.
With `with_member=true`, they have their guild [`Member`](@ref).
"""
@endpoint(
    Vector{GuildScheduledEventUser}, GET, get_guild_scheduled_event_users(guild, event),
    "/guilds/$guild/scheduled-events/$event/users",
)
