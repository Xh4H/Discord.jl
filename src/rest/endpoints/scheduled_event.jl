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
function list_scheduled_events_for_guild(c::Client, guild::Integer; kwargs...)
    endpoint = "/guilds/$guild/scheduled-events"
    return Response{Vector{GuildScheduledEvent}}(c, :GET, endpoint; kwargs...)
end

"""
    create_guild_scheduled_event(c::Client, guild::Integer; kwargs...) -> GuildScheduledEvent

Create a [`GuildScheduledEvent`](@ref), with `name`, `privacy_level`, `scheduled_start_time` (a `DateTime`),
`entity_type`, and `channel_id` or `entity_metadata` depending on the type.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#create-guild-scheduled-event).
"""
function create_guild_scheduled_event(c::Client, guild::Integer; kwargs...)
    endpoint = "/guilds/$guild/scheduled-events"
    return Response{GuildScheduledEvent}(c, :POST, endpoint; body=kwargs)
end

"""
    get_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...) -> GuildScheduledEvent

Get a [`GuildScheduledEvent`](@ref).
"""
function get_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...)
    endpoint = "/guilds/$guild/scheduled-events/$event"
    return Response{GuildScheduledEvent}(c, :GET, endpoint; kwargs...)
end

"""
    modify_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...) -> GuildScheduledEvent

Modify a [`GuildScheduledEvent`](@ref), e.g. to start it with `status=GSES_ACTIVE`.
More details [here](https://discord.com/developers/docs/resources/guild-scheduled-event#modify-guild-scheduled-event).
"""
function modify_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...)
    endpoint = "/guilds/$guild/scheduled-events/$event"
    return Response{GuildScheduledEvent}(c, :PATCH, endpoint; body=kwargs)
end

"""
    delete_guild_scheduled_event(c::Client, guild::Integer, event::Integer; reason=nothing)

Delete a [`GuildScheduledEvent`](@ref).
"""
function delete_guild_scheduled_event(c::Client, guild::Integer, event::Integer; kwargs...)
    return Response(c, :DELETE, "/guilds/$guild/scheduled-events/$event"; kwargs...)
end

"""
    get_guild_scheduled_event_users(c::Client, guild::Integer, event::Integer; kwargs...) -> Vector{GuildScheduledEventUser}

Get the users subscribed to a [`GuildScheduledEvent`](@ref), paginated with `limit`, `before` and `after`.
With `with_member=true`, they have their guild [`Member`](@ref).
"""
function get_guild_scheduled_event_users(c::Client, guild::Integer, event::Integer; kwargs...)
    endpoint = "/guilds/$guild/scheduled-events/$event/users"
    return Response{Vector{GuildScheduledEventUser}}(c, :GET, endpoint; kwargs...)
end
