export get_guild_template,
    get_guild_templates,
    create_guild_template,
    sync_guild_template,
    modify_guild_template,
    delete_guild_template

"""
    get_guild_template(c::Client, code::AbstractString) -> GuildTemplate

Get a [`GuildTemplate`](@ref) from its code.
"""
function get_guild_template(c::Client, code::AbstractString)
    return Response{GuildTemplate}(c, :GET, "/guilds/templates/$code")
end

"""
    get_guild_templates(c::Client, guild::Integer) -> Vector{GuildTemplate}

Get the [`GuildTemplate`](@ref)s of a [`Guild`](@ref).
"""
function get_guild_templates(c::Client, guild::Integer)
    return Response{Vector{GuildTemplate}}(c, :GET, "/guilds/$guild/templates")
end

"""
    create_guild_template(c::Client, guild::Integer; kwargs...) -> GuildTemplate

Create a [`GuildTemplate`](@ref) of a [`Guild`](@ref), with `name` and optionally `description`.
"""
function create_guild_template(c::Client, guild::Integer; kwargs...)
    return Response{GuildTemplate}(c, :POST, "/guilds/$guild/templates"; body=kwargs)
end

"""
    sync_guild_template(c::Client, guild::Integer, code::AbstractString) -> GuildTemplate

Update a [`GuildTemplate`](@ref) to the current state of its [`Guild`](@ref).
"""
function sync_guild_template(c::Client, guild::Integer, code::AbstractString)
    return Response{GuildTemplate}(c, :PUT, "/guilds/$guild/templates/$code")
end

"""
    modify_guild_template(c::Client, guild::Integer, code::AbstractString; kwargs...) -> GuildTemplate

Modify the `name` or `description` of a [`GuildTemplate`](@ref).
"""
function modify_guild_template(c::Client, guild::Integer, code::AbstractString; kwargs...)
    return Response{GuildTemplate}(c, :PATCH, "/guilds/$guild/templates/$code"; body=kwargs)
end

"""
    delete_guild_template(c::Client, guild::Integer, code::AbstractString) -> GuildTemplate

Delete a [`GuildTemplate`](@ref).
"""
function delete_guild_template(c::Client, guild::Integer, code::AbstractString)
    return Response{GuildTemplate}(c, :DELETE, "/guilds/$guild/templates/$code")
end
