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
@endpoint(GuildTemplate, GET, get_guild_template(code::AbstractString),
    "/guilds/templates/$code")

"""
    get_guild_templates(c::Client, guild::Integer) -> Vector{GuildTemplate}

Get the [`GuildTemplate`](@ref)s of a [`Guild`](@ref).
"""
@endpoint Vector{GuildTemplate} GET get_guild_templates(guild) "/guilds/$guild/templates"

"""
    create_guild_template(c::Client, guild::Integer; kwargs...) -> GuildTemplate

Create a [`GuildTemplate`](@ref) of a [`Guild`](@ref), with `name` and optionally `description`.
"""
@endpoint GuildTemplate POST create_guild_template(guild) "/guilds/$guild/templates"

"""
    sync_guild_template(c::Client, guild::Integer, code::AbstractString) -> GuildTemplate

Update a [`GuildTemplate`](@ref) to the current state of its [`Guild`](@ref).
"""
@endpoint(GuildTemplate, PUT, sync_guild_template(guild, code::AbstractString),
    "/guilds/$guild/templates/$code")

"""
    modify_guild_template(c::Client, guild::Integer, code::AbstractString; kwargs...) -> GuildTemplate

Modify the `name` or `description` of a [`GuildTemplate`](@ref).
"""
@endpoint(GuildTemplate, PATCH, modify_guild_template(guild, code::AbstractString),
    "/guilds/$guild/templates/$code")

"""
    delete_guild_template(c::Client, guild::Integer, code::AbstractString) -> GuildTemplate

Delete a [`GuildTemplate`](@ref).
"""
@endpoint(GuildTemplate, DELETE, delete_guild_template(guild, code::AbstractString),
    "/guilds/$guild/templates/$code")
