export Message,
    MessageFlag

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
More details [here](https://discordapp.com/developers/docs/resources/channel#message-object-message-types).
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
More details [here](https://discordapp.com/developers/docs/resources/channel#message-object-message-activity-types).
"""
@enum MessageActivityType MAT_JOIN MAT_SPECTATE MAT_LISTEN MAT_JOIN_REQUEST
@boilerplate MessageActivityType :export :lower

"""
A [`Message`](@ref) activity.
More details [here](https://discordapp.com/developers/docs/resources/channel#message-object-message-activity-structure).
"""
struct MessageActivity
    type::MessageActivityType
    party_id::Optional{String}
end
@boilerplate MessageActivity :constructors :docs :lower :merge :mock

"""
A Rich Presence [`Message`](@ref)'s application information.
More details [here](https://discordapp.com/developers/docs/resources/channel#message-object-message-application-structure).
"""
struct MessageApplication
    id::Snowflake
    cover_image::Optional{String}
    description::String
    icon::String
    name::String
end
@boilerplate MessageApplication :constructors :docs :lower :merge :mock

"""
A message sent to a [`DiscordChannel`](@ref).
More details [here](https://discordapp.com/developers/docs/resources/channel#message-object).
"""
struct Message
    id::Snowflake
    channel_id::Snowflake
    # MessageUpdate only requires the ID and channel ID.
    guild_id::Optional{Snowflake}
    author::Optional{User}
    member::Optional{Member}
    content::Optional{String}
    timestamp::Optional{DateTime}
    edited_timestamp::OptionalNullable{DateTime}
    tts::Optional{Bool}
    mention_everyone::Optional{Bool}
    mentions::Optional{Vector{User}}
    mention_roles::Optional{Vector{Snowflake}}
    attachments::Optional{Vector{Attachment}}
    embeds::Optional{Vector{Embed}}
    reactions::Optional{Vector{Reaction}}
    nonce::OptionalNullable{Snowflake}
    pinned::Optional{Bool}
    webhook_id::Optional{Snowflake}
    type::Optional{MessageType}
    activity::Optional{MessageActivity}
    application::Optional{MessageApplication}
    application_id::Optional{Snowflake}
    flags::Optional{Int}
    components::Optional{Vector{Component}}
end
@boilerplate Message :constructors :docs :lower :merge :mock
