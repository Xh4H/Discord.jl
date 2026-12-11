export User,
    AvatarDecorationData

"""
The avatar decoration of a [`User`](@ref) or [`Member`](@ref).
More details [here](https://discord.com/developers/docs/resources/user#avatar-decoration-data-object).
"""
struct AvatarDecorationData
    asset::String
    sku_id::Snowflake
end
@boilerplate AvatarDecorationData :constructors :docs :lower :merge :mock

"""
A Discord user. Users who picked a unique username have the discriminator `"0"`; their
display name is `global_name`.
More details [here](https://discord.com/developers/docs/resources/user#user-object).
"""
struct User
    id::Snowflake
    # The User inside of a Presence only needs its ID set.
    username::Optional{String}
    discriminator::Optional{String}
    global_name::OptionalNullable{String}
    avatar::OptionalNullable{String}
    bot::Optional{Bool}
    system::Optional{Bool}
    mfa_enabled::Optional{Bool}
    banner::OptionalNullable{String}
    accent_color::OptionalNullable{Int}
    locale::Optional{String}
    verified::Optional{Bool}
    email::OptionalNullable{String}
    flags::Optional{Int}
    premium_type::Optional{Int}
    public_flags::Optional{Int}
    avatar_decoration_data::OptionalNullable{AvatarDecorationData}
    collectibles::OptionalNullable{Dict{Symbol, Any}}
    primary_guild::OptionalNullable{Dict{Symbol, Any}}
end
@boilerplate User :constructors :docs :lower :merge :mock
