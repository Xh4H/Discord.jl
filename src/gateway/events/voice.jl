export VoiceStateUpdate,
    VoiceServerUpdate,
    VoiceChannelEffectSend,
    VoiceChannelEffectAnimationType,
    VoiceChannelStatusUpdate,
    VoiceChannelStartTimeUpdate,
    ChannelInfo,
    ChannelInfoChannel

"""
Sent when a [`User`](@ref) updates their [`VoiceState`](@ref).
"""
struct VoiceStateUpdate <: AbstractEvent
    state::VoiceState
end
@boilerplate VoiceStateUpdate :docs :mock
VoiceStateUpdate(; kwargs...) = VoiceStateUpdate(VoiceState(; kwargs...))
VoiceStateUpdate(d::Dict{Symbol, Any}) = VoiceStateUpdate(; d...)

"""
Sent when a [`Guild`](@ref)'s voice server is updated.
"""
struct VoiceServerUpdate <: AbstractEvent
    token::String
    guild_id::Snowflake
    endpoint::Nullable{String}  # Null when the voice server is gone: wait for another one.
end
@boilerplate VoiceServerUpdate :constructors :docs :mock

"""
The animation of a [`VoiceChannelEffectSend`](@ref): `VCEAT_PREMIUM` (fancy, for Nitro
users) or `VCEAT_BASIC`.
"""
@enum VoiceChannelEffectAnimationType VCEAT_PREMIUM=0 VCEAT_BASIC=1
@boilerplate VoiceChannelEffectAnimationType :export :lower

"""
Sent when someone sends an effect, e.g. an emoji reaction or a [`SoundboardSound`](@ref), in
the voice channel the [`Client`](@ref) is connected to.
"""
struct VoiceChannelEffectSend <: AbstractEvent
    channel_id::Snowflake
    guild_id::Snowflake
    user_id::Snowflake
    emoji::OptionalNullable{Emoji}
    animation_type::OptionalNullable{VoiceChannelEffectAnimationType}
    animation_id::Optional{Int}
    sound_id::Optional{Snowflake}
    sound_volume::Optional{Float64}
end
@boilerplate VoiceChannelEffectSend :constructors :docs :mock

"""
Sent when the status of a voice channel changes.
"""
struct VoiceChannelStatusUpdate <: AbstractEvent
    id::Snowflake
    guild_id::Snowflake
    status::Nullable{String}
end
@boilerplate VoiceChannelStatusUpdate :constructors :docs :mock

"""
Sent when the time a voice channel's call started changes (Unix seconds).
"""
struct VoiceChannelStartTimeUpdate <: AbstractEvent
    id::Snowflake
    guild_id::Snowflake
    voice_start_time::OptionalNullable{Int}
end
@boilerplate VoiceChannelStartTimeUpdate :constructors :docs :mock

"""
The ephemeral data of a voice channel, in a [`ChannelInfo`](@ref) event.
`voice_start_time` is in Unix seconds.
"""
struct ChannelInfoChannel
    id::Snowflake
    status::OptionalNullable{String}
    voice_start_time::OptionalNullable{Int}
end
@boilerplate ChannelInfoChannel :constructors :docs :lower :mock

"""
Sent in response to [`request_channel_info`](@ref).
"""
struct ChannelInfo <: AbstractEvent
    guild_id::Snowflake
    channels::Vector{ChannelInfoChannel}
end
@boilerplate ChannelInfo :constructors :docs :mock
