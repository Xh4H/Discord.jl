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
function send_soundboard_sound(c::Client, channel::Integer; kwargs...)
    return Response(c, :POST, "/channels/$channel/send-soundboard-sound"; body=kwargs)
end

"""
    list_default_soundboard_sounds(c::Client) -> Vector{SoundboardSound}

List the default [`SoundboardSound`](@ref)s.
"""
function list_default_soundboard_sounds(c::Client)
    return Response{Vector{SoundboardSound}}(c, :GET, "/soundboard-default-sounds")
end

"""
    list_guild_soundboard_sounds(c::Client, guild::Integer) -> Vector{SoundboardSound}

List the [`SoundboardSound`](@ref)s of a [`Guild`](@ref).
"""
function list_guild_soundboard_sounds(c::Client, guild::Integer)
    endpoint = "/guilds/$guild/soundboard-sounds"
    return Response{Vector{SoundboardSound}}(c, :GET, endpoint; unwrap=:items)
end

"""
    get_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer) -> SoundboardSound

Get a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
function get_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer)
    return Response{SoundboardSound}(c, :GET, "/guilds/$guild/soundboard-sounds/$sound")
end

"""
    create_guild_soundboard_sound(c::Client, guild::Integer; kwargs...) -> SoundboardSound

Create a [`SoundboardSound`](@ref) with `name` and `sound`, an MP3 or OGG file as a data URI (see
[`data_uri`](@ref)), and optionally `volume`, `emoji_id` and `emoji_name`.
More details [here](https://discord.com/developers/docs/resources/soundboard#create-guild-soundboard-sound).
"""
function create_guild_soundboard_sound(c::Client, guild::Integer; kwargs...)
    endpoint = "/guilds/$guild/soundboard-sounds"
    return Response{SoundboardSound}(c, :POST, endpoint; body=kwargs)
end

"""
    modify_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; kwargs...) -> SoundboardSound

Modify a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
function modify_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; kwargs...)
    endpoint = "/guilds/$guild/soundboard-sounds/$sound"
    return Response{SoundboardSound}(c, :PATCH, endpoint; body=kwargs)
end

"""
    delete_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; reason=nothing)

Delete a [`SoundboardSound`](@ref) of a [`Guild`](@ref).
"""
function delete_guild_soundboard_sound(c::Client, guild::Integer, sound::Integer; kwargs...)
    return Response(c, :DELETE, "/guilds/$guild/soundboard-sounds/$sound"; kwargs...)
end
