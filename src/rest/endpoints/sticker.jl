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
function get_sticker(c::Client, sticker::Integer)
    return Response{Sticker}(c, :GET, "/stickers/$sticker")
end

"""
    list_sticker_packs(c::Client) -> Vector{StickerPack}

List the [`StickerPack`](@ref)s of standard stickers.
"""
function list_sticker_packs(c::Client)
    return Response{Vector{StickerPack}}(c, :GET, "/sticker-packs"; unwrap=:sticker_packs)
end

"""
    get_sticker_pack(c::Client, pack::Integer) -> StickerPack

Get a [`StickerPack`](@ref).
"""
function get_sticker_pack(c::Client, pack::Integer)
    return Response{StickerPack}(c, :GET, "/sticker-packs/$pack")
end

"""
    list_guild_stickers(c::Client, guild::Integer) -> Vector{Sticker}

List the [`Sticker`](@ref)s of a [`Guild`](@ref).
"""
function list_guild_stickers(c::Client, guild::Integer)
    return Response{Vector{Sticker}}(c, :GET, "/guilds/$guild/stickers")
end

"""
    get_guild_sticker(c::Client, guild::Integer, sticker::Integer) -> Sticker

Get a [`Sticker`](@ref) of a [`Guild`](@ref).
"""
function get_guild_sticker(c::Client, guild::Integer, sticker::Integer)
    return Response{Sticker}(c, :GET, "/guilds/$guild/stickers/$sticker")
end

"""
    modify_guild_sticker(c::Client, guild::Integer, sticker::Integer; kwargs...) -> Sticker

Modify the `name`, `description` or `tags` of a [`Sticker`](@ref).
"""
function modify_guild_sticker(c::Client, guild::Integer, sticker::Integer; kwargs...)
    return Response{Sticker}(c, :PATCH, "/guilds/$guild/stickers/$sticker"; body=kwargs)
end

"""
    delete_guild_sticker(c::Client, guild::Integer, sticker::Integer; reason=nothing)

Delete a [`Sticker`](@ref) of a [`Guild`](@ref).
"""
function delete_guild_sticker(c::Client, guild::Integer, sticker::Integer; kwargs...)
    return Response(c, :DELETE, "/guilds/$guild/stickers/$sticker"; kwargs...)
end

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
