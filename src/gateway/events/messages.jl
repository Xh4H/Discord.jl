export MessageCreate,
    MessageUpdate,
    MessageDelete,
    MessageDeleteBulk,
    MessageReactionAdd,
    MessageReactionRemove,
    MessageReactionRemoveAll,
    MessageReactionRemoveEmoji,
    MessagePollVoteAdd,
    MessagePollVoteRemove

"""
Sent when a [`Message`](@ref) is sent.
"""
struct MessageCreate <: AbstractEvent
    message::Message
end
@boilerplate MessageCreate :docs :mock
MessageCreate(; kwargs...) = MessageCreate(Message(; kwargs...))
MessageCreate(d::Dict{Symbol, Any}) = MessageCreate(; d...)

"""
Sent when a [`Message`](@ref) is updated.
"""
struct MessageUpdate <: AbstractEvent
    message::Message
end
@boilerplate MessageUpdate :docs :mock
MessageUpdate(; kwargs...) = MessageUpdate(Message(; kwargs...))
MessageUpdate(d::Dict{Symbol, Any}) = MessageUpdate(; d...)

"""
Sent when a [`Message`](@ref) is deleted.
"""
struct MessageDelete <: AbstractEvent
    id::Snowflake
    channel_id::Snowflake
    guild_id::Optional{Snowflake}
end
@boilerplate MessageDelete :constructors :docs :mock

"""
Sent when multiple [`Message`](@ref)s are deleted in bulk.
"""
struct MessageDeleteBulk <: AbstractEvent
    ids::Vector{Snowflake}
    channel_id::Snowflake
    guild_id::Optional{Snowflake}
end
@boilerplate MessageDeleteBulk :constructors :docs :mock

"""
Sent when a [`Reaction`](@ref) is added to a [`Message`](@ref).
"""
struct MessageReactionAdd <: AbstractEvent
    user_id::Snowflake
    channel_id::Snowflake
    message_id::Snowflake
    guild_id::Optional{Snowflake}
    member::Optional{Member}
    emoji::Emoji
    message_author_id::Optional{Snowflake}
    burst::Optional{Bool}
    burst_colors::Optional{Vector{String}}
    type::Optional{ReactionType}
end
@boilerplate MessageReactionAdd :constructors :docs :mock

"""
Sent when a [`Reaction`](@ref) is removed from a [`Message`](@ref).
"""
struct MessageReactionRemove <: AbstractEvent
    user_id::Snowflake
    channel_id::Snowflake
    message_id::Snowflake
    guild_id::Optional{Snowflake}
    emoji::Emoji
    burst::Optional{Bool}
    type::Optional{ReactionType}
end
@boilerplate MessageReactionRemove :constructors :docs :mock

"""
Sent when all [`Reaction`](@ref)s are removed from a [`Message`](@ref).
"""
struct MessageReactionRemoveAll <: AbstractEvent
    channel_id::Snowflake
    message_id::Snowflake
    guild_id::Optional{Snowflake}
end
@boilerplate MessageReactionRemoveAll :constructors :docs :mock

"""
Sent when all [`Reaction`](@ref)s with one [`Emoji`](@ref) are removed from a
[`Message`](@ref).
"""
struct MessageReactionRemoveEmoji <: AbstractEvent
    channel_id::Snowflake
    guild_id::Optional{Snowflake}
    message_id::Snowflake
    emoji::Emoji
end
@boilerplate MessageReactionRemoveEmoji :constructors :docs :mock

"""
Sent when a [`User`](@ref) votes for an answer of a [`Poll`](@ref). When several answers
can be chosen, one event is sent per answer. Needs `INTENT_GUILD_MESSAGE_POLLS` or
`INTENT_DIRECT_MESSAGE_POLLS`.
"""
struct MessagePollVoteAdd <: AbstractEvent
    user_id::Snowflake
    channel_id::Snowflake
    message_id::Snowflake
    guild_id::Optional{Snowflake}
    answer_id::Int
end
@boilerplate MessagePollVoteAdd :constructors :docs :mock

"""
Sent when a [`User`](@ref) removes their vote for an answer of a [`Poll`](@ref).
"""
struct MessagePollVoteRemove <: AbstractEvent
    user_id::Snowflake
    channel_id::Snowflake
    message_id::Snowflake
    guild_id::Optional{Snowflake}
    answer_id::Int
end
@boilerplate MessagePollVoteRemove :constructors :docs :mock
