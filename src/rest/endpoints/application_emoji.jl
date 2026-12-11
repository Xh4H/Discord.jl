export list_application_emojis,
    get_application_emoji,
    create_application_emoji,
    modify_application_emoji,
    delete_application_emoji

"""
    list_application_emojis(c::Client) -> Vector{Emoji}

List the [`Emoji`](@ref)s of the application, which the bot can use anywhere.
"""
@endpoint(Vector{Emoji}, GET, list_application_emojis(),
    "/applications/$(application_id(c))/emojis", unwrap=:items)

"""
    get_application_emoji(c::Client, emoji::Integer) -> Emoji

Get an [`Emoji`](@ref) of the application.
"""
@endpoint(Emoji, GET, get_application_emoji(emoji),
    "/applications/$(application_id(c))/emojis/$emoji")

"""
    create_application_emoji(c::Client; kwargs...) -> Emoji

Create an [`Emoji`](@ref) of the application, with `name` and `image`, an image of up to 256 KiB as
a data URI (see [`data_uri`](@ref)).
"""
@endpoint Emoji POST create_application_emoji() "/applications/$(application_id(c))/emojis"

"""
    modify_application_emoji(c::Client, emoji::Integer; kwargs...) -> Emoji

Rename an [`Emoji`](@ref) of the application.
"""
@endpoint(Emoji, PATCH, modify_application_emoji(emoji),
    "/applications/$(application_id(c))/emojis/$emoji")

"""
    delete_application_emoji(c::Client, emoji::Integer)

Delete an [`Emoji`](@ref) of the application.
"""
@endpoint(Nothing, DELETE, delete_application_emoji(emoji),
    "/applications/$(application_id(c))/emojis/$emoji")
