export get_sticker,
    create_guild_sticker,
    list_sticker_packs,
    get_sticker_pack,
    list_guild_stickers,
    get_guild_sticker,
    modify_guild_sticker,
    delete_guild_sticker

"""
    get_sticker(c::Client, sticker::Integer) -> Sticker

Get a [`Sticker`](@ref).
"""
@endpoint Sticker GET get_sticker(sticker) "/stickers/$sticker"

"""
    list_sticker_packs(c::Client) -> Vector{StickerPack}

List the [`StickerPack`](@ref)s of standard stickers.
"""
@endpoint(Vector{StickerPack}, GET, list_sticker_packs(),
    "/sticker-packs", unwrap=:sticker_packs)

"""
    get_sticker_pack(c::Client, pack::Integer) -> StickerPack

Get a [`StickerPack`](@ref).
"""
@endpoint StickerPack GET get_sticker_pack(pack) "/sticker-packs/$pack"

"""
    list_guild_stickers(c::Client, guild::Integer) -> Vector{Sticker}

List the [`Sticker`](@ref)s of a [`Guild`](@ref).
"""
@endpoint Vector{Sticker} GET list_guild_stickers(guild) "/guilds/$guild/stickers"

"""
    get_guild_sticker(c::Client, guild::Integer, sticker::Integer) -> Sticker

Get a [`Sticker`](@ref) of a [`Guild`](@ref).
"""
@endpoint Sticker GET get_guild_sticker(guild, sticker) "/guilds/$guild/stickers/$sticker"

"""
    modify_guild_sticker(c::Client, guild::Integer, sticker::Integer; kwargs...) -> Sticker

Modify the `name`, `description` or `tags` of a [`Sticker`](@ref).
"""
@endpoint(Sticker, PATCH, modify_guild_sticker(guild, sticker),
    "/guilds/$guild/stickers/$sticker")

"""
    delete_guild_sticker(c::Client, guild::Integer, sticker::Integer; reason=nothing)

Delete a [`Sticker`](@ref) of a [`Guild`](@ref).
"""
@endpoint(Nothing, DELETE, delete_guild_sticker(guild, sticker),
    "/guilds/$guild/stickers/$sticker")

"""
    create_guild_sticker(
        c::Client,
        guild::Integer;
        name::AbstractString,
        description::AbstractString,
        tags::AbstractString,
        file,
        reason=nothing,
    ) -> Sticker

Create a [`Sticker`](@ref) in a [`Guild`](@ref). `file` is a PNG, APNG, GIF or Lottie JSON
file of up to 512 KiB: a path, or `filename => content`. `tags` is the name of an emoji.
More details [here](https://discord.com/developers/docs/resources/sticker#create-guild-sticker).
"""
function create_guild_sticker(c::Client, guild::Integer; file, reason=nothing, kwargs...)
    name, bytes = fileparts(file)
    parts = Pair{String, Any}[string(k) => string(v) for (k, v) in kwargs]
    push!(parts, "file" => HTTP.Multipart(name, IOBuffer(bytes), mimetype(name)))
    form = HTTP.Form(parts)
    headers = Dict("Content-Type" => HTTP.content_type(form))
    endpoint = "/guilds/$guild/stickers"
    return Response{Sticker}(c, :POST, endpoint; headers=headers, body=read(form), reason=reason)
end
