export ThreadCreate,
    ThreadUpdate,
    ThreadDelete,
    ThreadListSync,
    ThreadMemberUpdate,
    ThreadMembersUpdate

"""
Sent when a thread is created, or when the [`Client`](@ref) is added to a thread. Threads are
[`DiscordChannel`](@ref)s; `newly_created` is `true` for new threads.
"""
struct ThreadCreate <: AbstractEvent
    channel::DiscordChannel
    newly_created::Optional{Bool}
end
@boilerplate ThreadCreate :docs :mock
ThreadCreate(d::Dict{Symbol, Any}) = ThreadCreate(; d...)
function ThreadCreate(; newly_created=missing, kwargs...)
    return ThreadCreate(DiscordChannel(; kwargs...), newly_created)
end

"""
Sent when a thread is updated.
"""
struct ThreadUpdate <: AbstractEvent
    channel::DiscordChannel
end
@boilerplate ThreadUpdate :docs :mock
ThreadUpdate(; kwargs...) = ThreadUpdate(DiscordChannel(; kwargs...))
ThreadUpdate(d::Dict{Symbol, Any}) = ThreadUpdate(; d...)

"""
Sent when a thread is deleted. Only the `id`, `guild_id`, `parent_id` and `type` of the
[`DiscordChannel`](@ref) are set.
"""
struct ThreadDelete <: AbstractEvent
    channel::DiscordChannel
end
@boilerplate ThreadDelete :docs :mock
ThreadDelete(; kwargs...) = ThreadDelete(DiscordChannel(; kwargs...))
ThreadDelete(d::Dict{Symbol, Any}) = ThreadDelete(; d...)

"""
Sent when the [`Client`](@ref) gains access to channels, with their active threads.
Without `channel_ids`, the threads are for the whole [`Guild`](@ref).
"""
struct ThreadListSync <: AbstractEvent
    guild_id::Snowflake
    channel_ids::Optional{Vector{Snowflake}}
    threads::Vector{DiscordChannel}
    members::Vector{ThreadMember}
end
@boilerplate ThreadListSync :constructors :docs :mock

"""
Sent when the [`ThreadMember`](@ref) of the [`Client`](@ref) is updated.
"""
struct ThreadMemberUpdate <: AbstractEvent
    guild_id::Snowflake
    member::ThreadMember
end
@boilerplate ThreadMemberUpdate :docs :mock
ThreadMemberUpdate(d::Dict{Symbol, Any}) = ThreadMemberUpdate(; d...)
ThreadMemberUpdate(; guild_id, kwargs...) = ThreadMemberUpdate(snowflake(guild_id), ThreadMember(; kwargs...))

"""
Sent when users are added to or removed from a thread. Without `INTENT_GUILD_MEMBERS`, only
changes about the [`Client`](@ref) are sent.
"""
struct ThreadMembersUpdate <: AbstractEvent
    id::Snowflake
    guild_id::Snowflake
    member_count::Int
    added_members::Optional{Vector{ThreadMember}}
    removed_member_ids::Optional{Vector{Snowflake}}
end
@boilerplate ThreadMembersUpdate :constructors :docs :mock
