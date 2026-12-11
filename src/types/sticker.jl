export Sticker,
    StickerItem,
    StickerType,
    StickerFormatType

"""
A [`Sticker`](@ref)'s type.
More details [here](https://discord.com/developers/docs/resources/sticker#sticker-object-sticker-types).
"""
@enum StickerType ST_STANDARD=1 ST_GUILD=2
@boilerplate StickerType :export :lower

"""
A [`Sticker`](@ref)'s file format.
More details [here](https://discord.com/developers/docs/resources/sticker#sticker-object-sticker-format-types).
"""
@enum StickerFormatType SFT_PNG=1 SFT_APNG=2 SFT_LOTTIE=3 SFT_GIF=4
@boilerplate StickerFormatType :export :lower

"""
A sticker that can be sent in messages.
More details [here](https://discord.com/developers/docs/resources/sticker#sticker-object).
"""
struct Sticker
    id::Snowflake
    pack_id::Optional{Snowflake}
    name::String
    description::OptionalNullable{String}
    tags::Optional{String}
    type::Optional{StickerType}
    format_type::StickerFormatType
    available::Optional{Bool}
    guild_id::Optional{Snowflake}
    user::Optional{User}
    sort_value::Optional{Int}
end
@boilerplate Sticker :constructors :docs :lower :merge :mock

"""
The smallest amount of data needed to render a [`Sticker`](@ref) in a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/sticker#sticker-item-object).
"""
struct StickerItem
    id::Snowflake
    name::String
    format_type::StickerFormatType
end
@boilerplate StickerItem :constructors :docs :lower :merge :mock
