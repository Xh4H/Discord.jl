export list_application_emojis,
    get_application_emoji,
    create_application_emoji,
    modify_application_emoji,
    delete_application_emoji

"""
    list_application_emojis(c::Client) -> Vector{Emoji}

List the [`Emoji`](@ref)s of the application, which the bot can use anywhere.
"""
function list_application_emojis(c::Client)
    endpoint = "/applications/$(application_id(c))/emojis"
    return Response{Vector{Emoji}}(c, :GET, endpoint; unwrap=:items)
end

"""
    get_application_emoji(c::Client, emoji::Integer) -> Emoji

Get an [`Emoji`](@ref) of the application.
"""
function get_application_emoji(c::Client, emoji::Integer)
    return Response{Emoji}(c, :GET, "/applications/$(application_id(c))/emojis/$emoji")
end

"""
    create_application_emoji(c::Client; kwargs...) -> Emoji

Create an [`Emoji`](@ref) of the application, with `name` and `image`, an image of up to 256 KiB as
a data URI (see [`data_uri`](@ref)).
"""
function create_application_emoji(c::Client; kwargs...)
    endpoint = "/applications/$(application_id(c))/emojis"
    return Response{Emoji}(c, :POST, endpoint; body=kwargs)
end

"""
    modify_application_emoji(c::Client, emoji::Integer; kwargs...) -> Emoji

Rename an [`Emoji`](@ref) of the application.
"""
function modify_application_emoji(c::Client, emoji::Integer; kwargs...)
    endpoint = "/applications/$(application_id(c))/emojis/$emoji"
    return Response{Emoji}(c, :PATCH, endpoint; body=kwargs)
end

"""
    delete_application_emoji(c::Client, emoji::Integer)

Delete an [`Emoji`](@ref) of the application.
"""
function delete_application_emoji(c::Client, emoji::Integer)
    return Response(c, :DELETE, "/applications/$(application_id(c))/emojis/$emoji")
end
