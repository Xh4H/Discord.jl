export Message,
    MessageFlag,
    MessageReference,
    MessageReferenceType,
    MessageSnapshot,
    ChannelMention,
    MessageInteractionMetadata,
    MessageInteraction,
    RoleSubscriptionData,
    MessageCall,
    Poll,
    PollMedia,
    PollAnswer,
    PollAnswerCount,
    PollResults

"""
Flags of a [`Message`](@ref), combined with bitwise OR into its `flags`.
Send `flags=Int(MF_EPHEMERAL)` (or `ephemeral=true` with [`respond`](@ref)) to reply to an
interaction privately, and `MF_IS_COMPONENTS_V2` to use layout components.
More details [here](https://discord.com/developers/docs/resources/message#message-object-message-flags).
"""
@enum MessageFlag begin
    MF_CROSSPOSTED=1<<0
    MF_IS_CROSSPOST=1<<1
    MF_SUPPRESS_EMBEDS=1<<2
    MF_SOURCE_MESSAGE_DELETED=1<<3
    MF_URGENT=1<<4
    MF_HAS_THREAD=1<<5
    MF_EPHEMERAL=1<<6
    MF_LOADING=1<<7
    MF_FAILED_TO_MENTION_SOME_ROLES_IN_THREAD=1<<8
    MF_SUPPRESS_NOTIFICATIONS=1<<12
    MF_IS_VOICE_MESSAGE=1<<13
    MF_HAS_SNAPSHOT=1<<14
    MF_IS_COMPONENTS_V2=1<<15
end
@boilerplate MessageFlag :export :lower
Base.:|(a::MessageFlag, b::MessageFlag) = Int(a) | Int(b)
Base.:|(a::Integer, b::MessageFlag) = a | Int(b)
Base.:|(a::MessageFlag, b::Integer) = Int(a) | b

"""
A [`Message`](@ref)'s type.
More details [here](https://discord.com/developers/docs/resources/message#message-object-message-types).
"""
@enum MessageType begin
    MT_DEFAULT=0
    MT_RECIPIENT_ADD=1
    MT_RECIPIENT_REMOVE=2
    MT_CALL=3
    MT_CHANNEL_NAME_CHANGE=4
    MT_CHANNEL_ICON_CHANGE=5
    MT_CHANNEL_PINNED_MESSAGE=6
    MT_USER_JOIN=7
    MT_GUILD_BOOST=8
    MT_GUILD_BOOST_TIER_1=9
    MT_GUILD_BOOST_TIER_2=10
    MT_GUILD_BOOST_TIER_3=11
    MT_CHANNEL_FOLLOW_ADD=12
    MT_GUILD_DISCOVERY_DISQUALIFIED=14
    MT_GUILD_DISCOVERY_REQUALIFIED=15
    MT_GUILD_DISCOVERY_GRACE_PERIOD_INITIAL_WARNING=16
    MT_GUILD_DISCOVERY_GRACE_PERIOD_FINAL_WARNING=17
    MT_THREAD_CREATED=18
    MT_REPLY=19
    MT_CHAT_INPUT_COMMAND=20
    MT_THREAD_STARTER_MESSAGE=21
    MT_GUILD_INVITE_REMINDER=22
    MT_CONTEXT_MENU_COMMAND=23
    MT_AUTO_MODERATION_ACTION=24
    MT_ROLE_SUBSCRIPTION_PURCHASE=25
    MT_INTERACTION_PREMIUM_UPSELL=26
    MT_STAGE_START=27
    MT_STAGE_END=28
    MT_STAGE_SPEAKER=29
    MT_STAGE_TOPIC=31
    MT_GUILD_APPLICATION_PREMIUM_SUBSCRIPTION=32
    MT_GUILD_INCIDENT_ALERT_MODE_ENABLED=36
    MT_GUILD_INCIDENT_ALERT_MODE_DISABLED=37
    MT_GUILD_INCIDENT_REPORT_RAID=38
    MT_GUILD_INCIDENT_REPORT_FALSE_ALARM=39
    MT_PURCHASE_NOTIFICATION=44
    MT_POLL_RESULT=46
end
@boilerplate MessageType :export :lower

"""
A [`Message`](@ref)'s activity type.
More details [here](https://discord.com/developers/docs/resources/message#message-object-message-activity-types).
"""
@enum MessageActivityType MAT_JOIN MAT_SPECTATE MAT_LISTEN MAT_JOIN_REQUEST
@boilerplate MessageActivityType :export :lower

"""
A [`Message`](@ref) activity.
More details [here](https://discord.com/developers/docs/resources/message#message-object-message-activity-structure).
"""
struct MessageActivity
    type::MessageActivityType
    party_id::Optional{String}
end
@boilerplate MessageActivity :constructors :docs :lower :merge :mock

"""
A [`MessageReference`](@ref)'s type: a reply or a forward.
More details [here](https://discord.com/developers/docs/resources/message#message-reference-types).
"""
@enum MessageReferenceType MRT_DEFAULT=0 MRT_FORWARD=1
@boilerplate MessageReferenceType :export :lower

"""
The message that a [`Message`](@ref) replies to, forwards, or was crossposted from. To
reply to a message, send `message_reference=MessageReference(; message_id=id)`.
More details [here](https://discord.com/developers/docs/resources/message#message-reference-structure).
"""
struct MessageReference
    type::Optional{MessageReferenceType}
    message_id::Optional{Snowflake}
    channel_id::Optional{Snowflake}
    guild_id::Optional{Snowflake}
    fail_if_not_exists::Optional{Bool}
end
@boilerplate MessageReference :constructors :docs :lower :merge :mock

"""
A forwarded message, in a [`Message`](@ref)'s `message_snapshots`. The `message` is a
partial message, with no ID or author.
More details [here](https://discord.com/developers/docs/resources/message#message-snapshot-object).
"""
struct MessageSnapshot
    message::Dict{Symbol, Any}
    # No positional constructor: it would clash with parsing from a Dict.
    MessageSnapshot(; message) = new(message)
end
MessageSnapshot(d::Dict{Symbol, Any}) = MessageSnapshot(; d...)
MessageSnapshot(x::MessageSnapshot) = x
@boilerplate MessageSnapshot :docs :lower
mock(::Type{MessageSnapshot}; kwargs...) = MessageSnapshot(; message=Dict{Symbol, Any}(:content => randstring()))

"""
A channel mentioned in a crossposted [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#channel-mention-object).
"""
struct ChannelMention
    id::Snowflake
    guild_id::Snowflake
    type::ChannelType
    name::String
end
@boilerplate ChannelMention :constructors :docs :lower :merge :mock

"""
The interaction that a [`Message`](@ref) responds to. Which fields are set depends on the
interaction's type: `target_user` and `target_message_id` for application commands,
`interacted_message_id` for components, `triggering_interaction_metadata` for modals.
More details [here](https://discord.com/developers/docs/resources/message#message-interaction-metadata-object).
"""
struct MessageInteractionMetadata
    id::Snowflake
    type::InteractionType
    user::User
    authorizing_integration_owners::Dict{Symbol, Any}
    original_response_message_id::Optional{Snowflake}
    target_user::Optional{User}
    target_message_id::Optional{Snowflake}
    interacted_message_id::Optional{Snowflake}
    triggering_interaction_metadata::Optional{MessageInteractionMetadata}
end
@boilerplate MessageInteractionMetadata :constructors :docs :lower :merge
# Metadata can contain metadata, so it can't be mocked field by field.
function mock(::Type{MessageInteractionMetadata}; kwargs...)
    return MessageInteractionMetadata(;
        id=mock(Snowflake), type=IT_APPLICATION_COMMAND, user=mock(User),
        authorizing_integration_owners=Dict{Symbol, Any}(),
    )
end

"""
The interaction that a [`Message`](@ref) responds to. Deprecated in favour of
[`MessageInteractionMetadata`](@ref).
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#message-interaction-object).
"""
struct MessageInteraction
    id::Snowflake
    type::InteractionType
    name::String
    user::User
    member::Optional{Member}
end
@boilerplate MessageInteraction :constructors :docs :lower :merge :mock

"""
A role subscription purchase or renewal announced by a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#role-subscription-data-object).
"""
struct RoleSubscriptionData
    role_subscription_listing_id::Snowflake
    tier_name::String
    total_months_subscribed::Int
    is_renewal::Bool
end
@boilerplate RoleSubscriptionData :constructors :docs :lower :merge :mock

"""
A call in a private channel, announced by a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#message-call-object).
"""
struct MessageCall
    participants::Vector{Snowflake}
    ended_timestamp::OptionalNullable{DateTime}
end
@boilerplate MessageCall :constructors :docs :lower :merge :mock

"""
The text and emoji of a [`Poll`](@ref)'s question or answer.
More details [here](https://discord.com/developers/docs/resources/poll#poll-media-object).
"""
struct PollMedia
    text::Optional{String}
    emoji::Optional{Emoji}
end
@boilerplate PollMedia :constructors :docs :lower :merge :mock

"""
An answer of a [`Poll`](@ref).
More details [here](https://discord.com/developers/docs/resources/poll#poll-answer-object).
"""
struct PollAnswer
    answer_id::Optional{Int}  # Missing when creating a poll.
    poll_media::PollMedia
end
@boilerplate PollAnswer :constructors :docs :lower :merge :mock

"""
The number of votes for an answer of a [`Poll`](@ref).
More details [here](https://discord.com/developers/docs/resources/poll#poll-results-object-poll-answer-count-object-structure).
"""
struct PollAnswerCount
    id::Int
    count::Int
    me_voted::Bool
end
@boilerplate PollAnswerCount :constructors :docs :lower :merge :mock

"""
The results of a [`Poll`](@ref). They're only precise once `is_finalized`.
More details [here](https://discord.com/developers/docs/resources/poll#poll-results-object).
"""
struct PollResults
    is_finalized::Bool
    answer_counts::Vector{PollAnswerCount}
end
@boilerplate PollResults :constructors :docs :lower :merge :mock

"""
A poll in a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/poll#poll-object).
"""
struct Poll
    question::PollMedia
    answers::Vector{PollAnswer}
    expiry::Nullable{DateTime}
    allow_multiselect::Bool
    layout_type::Int
    results::Optional{PollResults}
end
@boilerplate Poll :constructors :docs :lower :merge :mock

"""
A message sent to a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#message-object).
"""
struct Message
    id::Snowflake
    channel_id::Snowflake
    # MessageUpdate only requires the ID and channel ID.
    guild_id::Optional{Snowflake}  # Gateway events only.
    author::Optional{User}
    member::Optional{Member}       # Gateway events only.
    content::Optional{String}      # Empty without the MESSAGE_CONTENT intent.
    timestamp::Optional{DateTime}
    edited_timestamp::OptionalNullable{DateTime}
    tts::Optional{Bool}
    mention_everyone::Optional{Bool}
    mentions::Optional{Vector{User}}
    mention_roles::Optional{Vector{Snowflake}}
    mention_channels::Optional{Vector{ChannelMention}}
    attachments::Optional{Vector{Attachment}}
    embeds::Optional{Vector{Embed}}
    reactions::Optional{Vector{Reaction}}
    nonce::OptionalNullable{Union{Int, String}}
    pinned::Optional{Bool}
    webhook_id::Optional{Snowflake}
    type::Optional{MessageType}
    activity::Optional{MessageActivity}
    application::Optional{Dict{Symbol, Any}}
    application_id::Optional{Snowflake}
    flags::Optional{Int}
    message_reference::Optional{MessageReference}
    message_snapshots::Optional{Vector{MessageSnapshot}}
    referenced_message::OptionalNullable{Message}
    interaction_metadata::Optional{MessageInteractionMetadata}
    interaction::Optional{MessageInteraction}
    thread::Optional{DiscordChannel}
    components::Optional{Vector{Component}}
    sticker_items::Optional{Vector{StickerItem}}
    stickers::Optional{Vector{Sticker}}
    position::Optional{Int}
    role_subscription_data::Optional{RoleSubscriptionData}
    resolved::Optional{Dict{Symbol, Any}}
    poll::Optional{Poll}
    call::Optional{MessageCall}
end
field(k::QuoteNode, ::Type{Union{Int, String}}) = :(kwargs[$k] isa Integer ? Int(kwargs[$k]) : string(kwargs[$k]))
mock(::Type{Union{Int, String}}; kwargs...) = randstring()
@boilerplate Message :constructors :docs :lower :merge
# A message can reference a message, so it can't be mocked field by field.
function mock(::Type{Message}; kwargs...)
    return Message(;
        id=mock(Snowflake), channel_id=mock(Snowflake), guild_id=mock(Snowflake),
        author=mock(User), content=randstring(), timestamp=now(), type=MT_DEFAULT,
        mentions=User[], embeds=Embed[], attachments=Attachment[], kwargs...,
    )
end
