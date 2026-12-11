export list_guild_emojis,
    get_guild_emoji,
    create_guild_emoji,
    modify_guild_emoji,
    delete_guild_emoji

"""
    list_guild_emojis(c::Client, guild::Integer) -> Vector{Emoji}

Get the [`Emoji`](@ref)s in a [`Guild`](@ref).
"""
@endpoint Vector{Emoji} GET list_guild_emojis(guild) "/guilds/$guild/emojis"

"""
    get_guild_emoji(c::Client, guild::Integer, emoji::Integer) -> Emoji

Get an [`Emoji`](@ref) in a [`Guild`](@ref).
"""
@endpoint Emoji GET get_guild_emoji(guild, emoji) "/guilds/$guild/emojis/$emoji"

"""
    create_guild_emoji(c::Client, guild::Integer; kwargs...) -> Emoji

Create an [`Emoji`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/emoji#create-guild-emoji).
"""
@endpoint Emoji POST create_guild_emoji(guild) "/guilds/$guild/emojis"

"""
    modify_guild_emoji(c::Client, guild::Integer, emoji::Integer; kwargs...) -> Emoji

Edit an [`Emoji`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/emoji#modify-guild-emoji).
"""
@endpoint Emoji PATCH modify_guild_emoji(guild, emoji) "/guilds/$guild/emojis/$emoji"

"""
    delete_guild_emoji(c::Client, guild::Integer, emoji::Integer)

Delete an [`Emoji`](@ref) from a [`Guild`](@ref).
"""
@endpoint Nothing DELETE delete_guild_emoji(guild, emoji) "/guilds/$guild/emojis/$emoji"
