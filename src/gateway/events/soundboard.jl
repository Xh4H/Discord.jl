export GuildSoundboardSoundCreate,
    GuildSoundboardSoundUpdate,
    GuildSoundboardSoundDelete,
    GuildSoundboardSoundsUpdate,
    SoundboardSounds

"""
Sent when a [`SoundboardSound`](@ref) is created in a [`Guild`](@ref).
"""
struct GuildSoundboardSoundCreate <: AbstractEvent
    sound::SoundboardSound
end
@boilerplate GuildSoundboardSoundCreate :docs :mock
GuildSoundboardSoundCreate(; kwargs...) = GuildSoundboardSoundCreate(SoundboardSound(; kwargs...))
GuildSoundboardSoundCreate(d::Dict{Symbol, Any}) = GuildSoundboardSoundCreate(; d...)

"""
Sent when a [`SoundboardSound`](@ref) of a [`Guild`](@ref) is updated.
"""
struct GuildSoundboardSoundUpdate <: AbstractEvent
    sound::SoundboardSound
end
@boilerplate GuildSoundboardSoundUpdate :docs :mock
GuildSoundboardSoundUpdate(; kwargs...) = GuildSoundboardSoundUpdate(SoundboardSound(; kwargs...))
GuildSoundboardSoundUpdate(d::Dict{Symbol, Any}) = GuildSoundboardSoundUpdate(; d...)

"""
Sent when a [`SoundboardSound`](@ref) of a [`Guild`](@ref) is deleted.
"""
struct GuildSoundboardSoundDelete <: AbstractEvent
    sound_id::Snowflake
    guild_id::Snowflake
end
@boilerplate GuildSoundboardSoundDelete :constructors :docs :mock

"""
Sent when several [`SoundboardSound`](@ref)s of a [`Guild`](@ref) are updated.
"""
struct GuildSoundboardSoundsUpdate <: AbstractEvent
    soundboard_sounds::Vector{SoundboardSound}
    guild_id::Snowflake
end
@boilerplate GuildSoundboardSoundsUpdate :constructors :docs :mock

"""
Sent in response to [`request_soundboard_sounds`](@ref), once per [`Guild`](@ref).
"""
struct SoundboardSounds <: AbstractEvent
    soundboard_sounds::Vector{SoundboardSound}
    guild_id::Snowflake
end
@boilerplate SoundboardSounds :constructors :docs :mock
