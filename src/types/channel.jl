export DiscordChannel,
    ForumTag,
    DefaultReaction

"""
A [`DiscordChannel`](@ref)'s type.
More details [here](https://discord.com/developers/docs/resources/channel#channel-object-channel-types).
"""
@enum ChannelType begin
    CT_GUILD_TEXT=0
    CT_DM=1
    CT_GUILD_VOICE=2
    CT_GROUP_DM=3
    CT_GUILD_CATEGORY=4
    CT_GUILD_ANNOUNCEMENT=5
    CT_ANNOUNCEMENT_THREAD=10
    CT_PUBLIC_THREAD=11
    CT_PRIVATE_THREAD=12
    CT_GUILD_STAGE_VOICE=13
    CT_GUILD_DIRECTORY=14
    CT_GUILD_FORUM=15
    CT_GUILD_MEDIA=16
end
@boilerplate ChannelType :export :lower

"""
A tag that can be applied to threads in a forum or media channel.
More details [here](https://discord.com/developers/docs/resources/channel#forum-tag-object).
"""
struct ForumTag
    id::Optional{Snowflake}  # Missing when creating a tag.
    name::String
    moderated::Optional{Bool}
    emoji_id::OptionalNullable{Snowflake}
    emoji_name::OptionalNullable{String}
end
@boilerplate ForumTag :constructors :docs :lower :merge :mock

"""
The emoji shown on the add reaction button of threads in a forum or media channel.
More details [here](https://discord.com/developers/docs/resources/channel#default-reaction-object).
"""
struct DefaultReaction
    emoji_id::Nullable{Snowflake}
    emoji_name::Nullable{String}
end
@boilerplate DefaultReaction :constructors :docs :lower :merge :mock

"""
A Discord channel: a guild channel, a DM, a thread...
More details [here](https://discord.com/developers/docs/resources/channel#channel-object).

Note: The name `Channel` is already used, hence the prefix.
"""
struct DiscordChannel
    id::Snowflake
    type::ChannelType
    guild_id::Optional{Snowflake}
    position::Optional{Int}
    permission_overwrites::Optional{Vector{Overwrite}}
    name::OptionalNullable{String}
    topic::OptionalNullable{String}
    nsfw::Optional{Bool}
    last_message_id::OptionalNullable{Snowflake}
    bitrate::Optional{Int}
    user_limit::Optional{Int}
    rate_limit_per_user::Optional{Int}
    recipients::Optional{Vector{User}}
    icon::OptionalNullable{String}
    owner_id::Optional{Snowflake}
    application_id::OptionalNullable{Snowflake}
    managed::Optional{Bool}
    parent_id::OptionalNullable{Snowflake}
    last_pin_timestamp::OptionalNullable{DateTime}
    rtc_region::OptionalNullable{String}
    video_quality_mode::Optional{Int}
    message_count::Optional{Int}
    member_count::Optional{Int}
    thread_metadata::Optional{ThreadMetadata}
    member::Optional{ThreadMember}
    default_auto_archive_duration::Optional{Int}
    permissions::Optional{Permissions}
    app_permissions::Optional{Permissions}
    flags::Optional{Int}
    total_message_sent::Optional{Int}
    available_tags::Optional{Vector{ForumTag}}
    applied_tags::Optional{Vector{Snowflake}}
    default_reaction_emoji::OptionalNullable{DefaultReaction}
    default_thread_rate_limit_per_user::Optional{Int}
    default_sort_order::OptionalNullable{Int}
    default_forum_layout::Optional{Int}
end
@boilerplate DiscordChannel :constructors :docs :lower :merge :mock

# Whether a channel is a thread.
function isthread(ch::DiscordChannel)
    return ch.type in (CT_ANNOUNCEMENT_THREAD, CT_PUBLIC_THREAD, CT_PRIVATE_THREAD)
end
