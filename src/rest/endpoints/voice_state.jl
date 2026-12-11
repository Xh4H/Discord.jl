export get_current_user_voice_state,
    get_user_voice_state,
    modify_current_user_voice_state,
    modify_user_voice_state

"""
    get_current_user_voice_state(c::Client, guild::Integer) -> VoiceState

Get the [`VoiceState`](@ref) of the [`Client`](@ref) in a [`Guild`](@ref).
"""
function get_current_user_voice_state(c::Client, guild::Integer)
    return Response{VoiceState}(c, :GET, "/guilds/$guild/voice-states/@me")
end

"""
    get_user_voice_state(c::Client, guild::Integer, user::Integer) -> VoiceState

Get the [`VoiceState`](@ref) of a [`User`](@ref) in a [`Guild`](@ref).
"""
function get_user_voice_state(c::Client, guild::Integer, user::Integer)
    return Response{VoiceState}(c, :GET, "/guilds/$guild/voice-states/$user")
end

"""
    modify_current_user_voice_state(c::Client, guild::Integer; kwargs...)

Modify the [`VoiceState`](@ref) of the [`Client`](@ref) in a Stage: `channel_id`, `suppress`, or
`request_to_speak_timestamp` (a `DateTime`).
"""
function modify_current_user_voice_state(c::Client, guild::Integer; kwargs...)
    return Response(c, :PATCH, "/guilds/$guild/voice-states/@me"; body=kwargs)
end

"""
    modify_user_voice_state(c::Client, guild::Integer, user::Integer; kwargs...)

Modify the [`VoiceState`](@ref) of a [`User`](@ref) in a Stage: `channel_id` and `suppress`.
"""
function modify_user_voice_state(c::Client, guild::Integer, user::Integer; kwargs...)
    return Response(c, :PATCH, "/guilds/$guild/voice-states/$user"; body=kwargs)
end
