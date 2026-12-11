export SoundboardSound

"""
A sound that can be played in voice channels, either a default one or one of a
[`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/soundboard#soundboard-sound-object).
"""
struct SoundboardSound
    name::String
    sound_id::Snowflake
    volume::Float64
    emoji_id::Nullable{Snowflake}
    emoji_name::Nullable{String}
    guild_id::Optional{Snowflake}
    available::Bool
    user::Optional{User}
end
@boilerplate SoundboardSound :constructors :docs :lower :merge :mock
