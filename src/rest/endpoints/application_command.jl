export application_id,
    get_global_application_commands,
    create_global_application_command,
    get_global_application_command,
    edit_global_application_command,
    delete_global_application_command,
    bulk_overwrite_global_application_commands,
    get_guild_application_commands,
    create_guild_application_command,
    get_guild_application_command,
    edit_guild_application_command,
    delete_guild_application_command,
    bulk_overwrite_guild_application_commands,
    get_guild_application_command_permissions,
    get_application_command_permissions,
    edit_application_command_permissions

"""
    application_id(c::Client) -> Snowflake

Get the ID of the bot's application. It's known once the client is connected; before that,
it's requested from Discord (once).
"""
function application_id(c::Client)
    c.application_id === nothing || return c.application_id
    r = fetch(Response{Dict{Symbol, Any}}(c, :GET, "/applications/@me"))
    r.ok || throw(something(r.exception, ErrorException("Getting the application failed")))
    return c.application_id = snowflake(r.val[:id])
end

"""
    get_global_application_commands(c::Client; with_localizations::Bool=false) -> Vector{ApplicationCommand}

Get the bot's global [`ApplicationCommand`](@ref)s.
More details [here](https://discord.com/developers/docs/interactions/application-commands#get-global-application-commands).
"""
function get_global_application_commands(c::Client; kwargs...)
    return Response{Vector{ApplicationCommand}}(c, :GET, "/applications/$(application_id(c))/commands"; kwargs...)
end

"""
    create_global_application_command(c::Client; kwargs...) -> ApplicationCommand

Create (or replace, if one has the same name and type) a global [`ApplicationCommand`](@ref).
New global commands are available in every guild and DM within a minute or so.
More details [here](https://discord.com/developers/docs/interactions/application-commands#create-global-application-command).

# Keywords
- `name::AbstractString`: 1-32 characters; lowercase for slash commands.
- `description::AbstractString`: 1-100 characters, for slash commands.
- `options::Vector{ApplicationCommandOption}`: The command's parameters.
- `type::ApplicationCommandType`: `ACT_CHAT_INPUT` (the default), `ACT_USER` or `ACT_MESSAGE`.
- `default_member_permissions`: [`Permission`](@ref)s needed to use the command by default.
- `contexts::Vector{InteractionContextType}`, `nsfw::Bool`, localizations...
"""
function create_global_application_command(c::Client; kwargs...)
    return Response{ApplicationCommand}(c, :POST, "/applications/$(application_id(c))/commands"; body=kwargs)
end

"""
    get_global_application_command(c::Client, command::Integer) -> ApplicationCommand

Get a global [`ApplicationCommand`](@ref).
"""
function get_global_application_command(c::Client, command::Integer)
    return Response{ApplicationCommand}(c, :GET, "/applications/$(application_id(c))/commands/$command")
end

"""
    edit_global_application_command(c::Client, command::Integer; kwargs...) -> ApplicationCommand

Edit a global [`ApplicationCommand`](@ref).
More details [here](https://discord.com/developers/docs/interactions/application-commands#edit-global-application-command).
"""
function edit_global_application_command(c::Client, command::Integer; kwargs...)
    return Response{ApplicationCommand}(c, :PATCH, "/applications/$(application_id(c))/commands/$command"; body=kwargs)
end

"""
    delete_global_application_command(c::Client, command::Integer)

Delete a global [`ApplicationCommand`](@ref).
"""
function delete_global_application_command(c::Client, command::Integer)
    return Response(c, :DELETE, "/applications/$(application_id(c))/commands/$command")
end

"""
    bulk_overwrite_global_application_commands(c::Client, commands::Vector) -> Vector{ApplicationCommand}

Replace all of the bot's global [`ApplicationCommand`](@ref)s. Commands not in `commands`
are deleted; existing ones are updated without counting against the daily creation limit.
Each command is a `Dict` or a `NamedTuple` of the keywords of
[`create_global_application_command`](@ref).
More details [here](https://discord.com/developers/docs/interactions/application-commands#bulk-overwrite-global-application-commands).
"""
function bulk_overwrite_global_application_commands(c::Client, commands::AbstractVector)
    return Response{Vector{ApplicationCommand}}(c, :PUT, "/applications/$(application_id(c))/commands"; body=commands)
end

"""
    get_guild_application_commands(c::Client, guild::Integer; with_localizations::Bool=false) -> Vector{ApplicationCommand}

Get the bot's [`ApplicationCommand`](@ref)s specific to a [`Guild`](@ref).
"""
function get_guild_application_commands(c::Client, guild::Integer; kwargs...)
    return Response{Vector{ApplicationCommand}}(c, :GET, "/applications/$(application_id(c))/guilds/$guild/commands"; kwargs...)
end

"""
    create_guild_application_command(c::Client, guild::Integer; kwargs...) -> ApplicationCommand

Create (or replace) an [`ApplicationCommand`](@ref) in a [`Guild`](@ref). Guild commands
are available immediately, which makes them handy for testing. The keywords are those of
[`create_global_application_command`](@ref).
More details [here](https://discord.com/developers/docs/interactions/application-commands#create-guild-application-command).
"""
function create_guild_application_command(c::Client, guild::Integer; kwargs...)
    return Response{ApplicationCommand}(c, :POST, "/applications/$(application_id(c))/guilds/$guild/commands"; body=kwargs)
end

"""
    get_guild_application_command(c::Client, guild::Integer, command::Integer) -> ApplicationCommand

Get an [`ApplicationCommand`](@ref) of a [`Guild`](@ref).
"""
function get_guild_application_command(c::Client, guild::Integer, command::Integer)
    return Response{ApplicationCommand}(c, :GET, "/applications/$(application_id(c))/guilds/$guild/commands/$command")
end

"""
    edit_guild_application_command(c::Client, guild::Integer, command::Integer; kwargs...) -> ApplicationCommand

Edit an [`ApplicationCommand`](@ref) of a [`Guild`](@ref).
"""
function edit_guild_application_command(c::Client, guild::Integer, command::Integer; kwargs...)
    return Response{ApplicationCommand}(c, :PATCH, "/applications/$(application_id(c))/guilds/$guild/commands/$command"; body=kwargs)
end

"""
    delete_guild_application_command(c::Client, guild::Integer, command::Integer)

Delete an [`ApplicationCommand`](@ref) of a [`Guild`](@ref).
"""
function delete_guild_application_command(c::Client, guild::Integer, command::Integer)
    return Response(c, :DELETE, "/applications/$(application_id(c))/guilds/$guild/commands/$command")
end

"""
    bulk_overwrite_guild_application_commands(c::Client, guild::Integer, commands::Vector) -> Vector{ApplicationCommand}

Replace all of the bot's [`ApplicationCommand`](@ref)s in a [`Guild`](@ref). See
[`bulk_overwrite_global_application_commands`](@ref).
"""
function bulk_overwrite_guild_application_commands(c::Client, guild::Integer, commands::AbstractVector)
    return Response{Vector{ApplicationCommand}}(c, :PUT, "/applications/$(application_id(c))/guilds/$guild/commands"; body=commands)
end

"""
    get_guild_application_command_permissions(c::Client, guild::Integer) -> Vector{GuildApplicationCommandPermissions}

Get the permissions of all the bot's [`ApplicationCommand`](@ref)s in a [`Guild`](@ref).
"""
function get_guild_application_command_permissions(c::Client, guild::Integer)
    return Response{Vector{GuildApplicationCommandPermissions}}(c, :GET, "/applications/$(application_id(c))/guilds/$guild/commands/permissions")
end

"""
    get_application_command_permissions(c::Client, guild::Integer, command::Integer) -> GuildApplicationCommandPermissions

Get the permissions of an [`ApplicationCommand`](@ref) in a [`Guild`](@ref).
"""
function get_application_command_permissions(c::Client, guild::Integer, command::Integer)
    return Response{GuildApplicationCommandPermissions}(c, :GET, "/applications/$(application_id(c))/guilds/$guild/commands/$command/permissions")
end

"""
    edit_application_command_permissions(
        c::Client,
        guild::Integer,
        command::Integer,
        bearer_token::AbstractString;
        permissions::Vector{ApplicationCommandPermission},
    ) -> GuildApplicationCommandPermissions

Edit the permissions of an [`ApplicationCommand`](@ref) in a [`Guild`](@ref). Discord only
allows this with an OAuth2 Bearer token (with the `applications.commands.permissions.update`
scope) of a user who can manage the guild and the command, not with a bot token.
More details [here](https://discord.com/developers/docs/interactions/application-commands#edit-application-command-permissions).
"""
function edit_application_command_permissions(
    c::Client,
    guild::Integer,
    command::Integer,
    bearer_token::AbstractString;
    kwargs...
)
    return Response{GuildApplicationCommandPermissions}(
        c,
        :PUT,
        "/applications/$(application_id(c))/guilds/$guild/commands/$command/permissions";
        headers=Dict("Authorization" => "Bearer $bearer_token"),
        body=kwargs,
    )
end
