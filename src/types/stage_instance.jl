export StageInstance

"""
A live Stage, in a [`CT_GUILD_STAGE_VOICE`](@ref ChannelType) channel.
More details [here](https://discord.com/developers/docs/resources/stage-instance#stage-instance-object).
"""
struct StageInstance
    id::Snowflake
    guild_id::Snowflake
    channel_id::Snowflake
    topic::String
    privacy_level::PrivacyLevel
    discoverable_disabled::Optional{Bool}  # Deprecated.
    guild_scheduled_event_id::Nullable{Snowflake}
end
@boilerplate StageInstance :constructors :docs :lower :merge :mock
