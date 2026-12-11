export send_soundboard_sound,
    list_default_soundboard_sounds,
    list_guild_soundboard_sounds,
    get_guild_soundboard_sound,
    create_guild_soundboard_sound,
    modify_guild_soundboard_sound,
    delete_guild_soundboard_sound

"""
    send_soundboard_sound(c::Client, channel::Integer; kwargs...)

Play a [`SoundboardSound`](@ref) (`sound_id`, and `source_guild_id` for a sound of another guild) in the
voice channel that the [`Client`](@ref) is connected to.
"""
@endpoint(Nothing, POST, send_soundboard_sound(channel),
    "/channels/$channel/send-soundboard-sound")

"""
    list_default_soundboard_sounds(c::Client) -> Vector{SoundboardSound}

List the default [`SoundboardSound`](@ref)s.
"""
@endpoint(Vector{SoundboardSound}, GET, list_default_soundboard_sounds(),
    "/soundboard-default-sounds")

"""
    list_guild_soundboard_sounds(c::Client, guild::Integer) -> Vector{SoundboardSound}

List the [`SoundboardSound`](@ref)s of a [`Guild`](@ref).
"""
@endpoint(Vector{SoundboardSound}, GET, list_guild_soundboard_sounds(guild),
    "/guilds/$guild/soundboard-sounds", unwrap=:items)

"""
    get_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer) -> SoundboardSound

Get a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
@endpoint(SoundboardSound, GET, get_guild_soundboard_sound(guild, sound),
    "/guilds/$guild/soundboard-sounds/$sound")

"""
    create_guild_soundboard_sound(c::Client, guild::Integer; kwargs...) -> SoundboardSound

Create a [`SoundboardSound`](@ref) with `name` and `sound`, an MP3 or OGG file as a data URI (see
[`data_uri`](@ref)), and optionally `volume`, `emoji_id` and `emoji_name`.
More details [here](https://discord.com/developers/docs/resources/soundboard#create-guild-soundboard-sound).
"""
@endpoint(SoundboardSound, POST, create_guild_soundboard_sound(guild),
    "/guilds/$guild/soundboard-sounds")

"""
    modify_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; kwargs...) -> SoundboardSound

Modify a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
@endpoint(SoundboardSound, PATCH, modify_guild_soundboard_sound(guild, sound),
    "/guilds/$guild/soundboard-sounds/$sound")

"""
    delete_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; reason=nothing)

Delete a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
@endpoint(Nothing, DELETE, delete_guild_soundboard_sound(guild, sound),
    "/guilds/$guild/soundboard-sounds/$sound")
