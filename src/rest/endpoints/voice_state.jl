export get_current_user_voice_state,
    get_user_voice_state,
    modify_current_user_voice_state,
    modify_user_voice_state

"""
    get_current_user_voice_state(c::Client, guild::Integer) -> VoiceState

Get the [`VoiceState`](@ref) of the [`Client`](@ref) in a [`Guild`](@ref).
"""
@endpoint(VoiceState, GET, get_current_user_voice_state(guild),
    "/guilds/$guild/voice-states/@me")

"""
    get_user_voice_state(c::Client, guild::Integer, user::Integer) -> VoiceState

Get the [`VoiceState`](@ref) of a [`User`](@ref) in a [`Guild`](@ref).
"""
@endpoint(VoiceState, GET, get_user_voice_state(guild, user),
    "/guilds/$guild/voice-states/$user")

"""
    modify_current_user_voice_state(c::Client, guild::Integer; kwargs...)

Modify the [`VoiceState`](@ref) of the [`Client`](@ref) in a Stage: `channel_id`, `suppress`, or
`request_to_speak_timestamp` (a `DateTime`).
"""
@endpoint(Nothing, PATCH, modify_current_user_voice_state(guild),
    "/guilds/$guild/voice-states/@me")

"""
    modify_user_voice_state(c::Client, guild::Integer, user::Integer; kwargs...)

Modify the [`VoiceState`](@ref) of a [`User`](@ref) in a Stage: `channel_id` and `suppress`.
"""
@endpoint(Nothing, PATCH, modify_user_voice_state(guild, user),
    "/guilds/$guild/voice-states/$user")
