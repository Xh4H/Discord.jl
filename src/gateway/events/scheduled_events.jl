export GuildScheduledEventCreate,
    GuildScheduledEventUpdate,
    GuildScheduledEventDelete,
    GuildScheduledEventUserAdd,
    GuildScheduledEventUserRemove

"""
Sent when a [`GuildScheduledEvent`](@ref) is created.
"""
struct GuildScheduledEventCreate <: AbstractEvent
    event::GuildScheduledEvent
end
@boilerplate GuildScheduledEventCreate :docs :mock
GuildScheduledEventCreate(; kwargs...) = GuildScheduledEventCreate(GuildScheduledEvent(; kwargs...))
GuildScheduledEventCreate(d::Dict{Symbol, Any}) = GuildScheduledEventCreate(; d...)

"""
Sent when a [`GuildScheduledEvent`](@ref) is updated.
"""
struct GuildScheduledEventUpdate <: AbstractEvent
    event::GuildScheduledEvent
end
@boilerplate GuildScheduledEventUpdate :docs :mock
GuildScheduledEventUpdate(; kwargs...) = GuildScheduledEventUpdate(GuildScheduledEvent(; kwargs...))
GuildScheduledEventUpdate(d::Dict{Symbol, Any}) = GuildScheduledEventUpdate(; d...)

"""
Sent when a [`GuildScheduledEvent`](@ref) is deleted.
"""
struct GuildScheduledEventDelete <: AbstractEvent
    event::GuildScheduledEvent
end
@boilerplate GuildScheduledEventDelete :docs :mock
GuildScheduledEventDelete(; kwargs...) = GuildScheduledEventDelete(GuildScheduledEvent(; kwargs...))
GuildScheduledEventDelete(d::Dict{Symbol, Any}) = GuildScheduledEventDelete(; d...)

"""
Sent when a [`User`](@ref) subscribes to a [`GuildScheduledEvent`](@ref).
"""
struct GuildScheduledEventUserAdd <: AbstractEvent
    guild_scheduled_event_id::Snowflake
    user_id::Snowflake
    guild_id::Snowflake
end
@boilerplate GuildScheduledEventUserAdd :constructors :docs :mock

"""
Sent when a [`User`](@ref) unsubscribes from a [`GuildScheduledEvent`](@ref).
"""
struct GuildScheduledEventUserRemove <: AbstractEvent
    guild_scheduled_event_id::Snowflake
    user_id::Snowflake
    guild_id::Snowflake
end
@boilerplate GuildScheduledEventUserRemove :constructors :docs :mock
