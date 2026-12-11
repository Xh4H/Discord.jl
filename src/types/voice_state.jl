export VoiceState

"""
A [`User`](@ref)'s voice connection status.
More details [here](https://discord.com/developers/docs/resources/voice#voice-state-object).
"""
struct VoiceState
    guild_id::Optional{Snowflake}
    channel_id::Nullable{Snowflake}
    user_id::Snowflake
    member::Optional{Member}
    session_id::String
    deaf::Bool
    mute::Bool
    self_deaf::Bool
    self_mute::Bool
    self_stream::Optional{Bool}
    self_video::Optional{Bool}
    suppress::Bool
    request_to_speak_timestamp::OptionalNullable{DateTime}
end
@boilerplate VoiceState :constructors :docs :lower :merge :mock
