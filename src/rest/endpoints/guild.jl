export get_guild,
    modify_guild,
    get_guild_channels,
    create_guild_channel,
    modify_guild_channel_positions,
    get_guild_member,
    list_guild_members,
    add_guild_member,
    modify_guild_member,
    modify_current_user_nick,
    add_guild_member_role,
    remove_guild_member_role,
    remove_guild_member,
    get_guild_bans,
    get_guild_ban,
    create_guild_ban,
    remove_guild_ban,
    get_guild_roles,
    create_guild_role,
    modify_guild_role_positions,
    modify_guild_role,
    delete_guild_role,
    get_guild_prune_count,
    begin_guild_prune,
    get_guild_voice_regions,
    get_guild_invites,
    get_guild_integrations,
    delete_guild_integration,
    get_guild_widget_settings,
    modify_guild_widget,
    get_vanity_url,
    get_guild_widget_image,
    get_guild_widget,
    get_guild_preview,
    list_active_guild_threads,
    search_guild_members,
    modify_current_member,
    bulk_guild_ban,
    get_guild_role,
    get_guild_role_member_counts,
    get_guild_member_permissions,
    get_guild_role_permissions,
    get_guild_welcome_screen,
    modify_guild_welcome_screen,
    get_guild_onboarding,
    modify_guild_onboarding,
    modify_guild_incident_actions,
    search_guild_messages

"""
    get_guild(c::Client, guild::Integer) -> Guild

Get a [`Guild`](@ref).
"""
get_guild(c::Client, guild::Integer; kwargs...) = Response{Guild}(c, :GET, "/guilds/$guild"; kwargs...)

"""
    modify_guild(c::Client, guild::Integer; kwargs...) -> Guild

Edit a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild).
"""
modify_guild(c::Client, guild::Integer; kwargs...) = Response{Guild}(c, :PATCH, "/guilds/$guild"; body = kwargs)

"""
    get_guild_channels(c::Client, guild::Integer) -> Vector{DiscordChannel}

Get the [`DiscordChannel`](@ref)s in a [`Guild`](@ref).
"""
get_guild_channels(c::Client, guild::Integer) = Response{Vector{DiscordChannel}}(c, :GET, "/guilds/$guild/channels")

"""
    create_guild_channel(c::Client, guild::Integer; kwargs...) -> DiscordChannel

Create a [`DiscordChannel`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-channel).
"""
create_guild_channel(c::Client, guild::Integer; kwargs...) = Response{DiscordChannel}(c, :POST, "/guilds/$guild/channels"; body = kwargs)

"""
    modify_guild_channel_positions(c::Client, guild::Integer, positions...)

Modify the positions of [`DiscordChannel`](@ref)s in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-channel-positions).
"""
modify_guild_channel_positions(c::Client, guild::Integer, positions...) = Response(c, :PATCH, "/guilds/$guild/channels"; body = positions)

"""
    get_guild_member(c::Client, guild::Integer, user::Integer) -> Member

Get a [`Member`](@ref) in a [`Guild`](@ref).
"""
get_guild_member(c::Client, guild::Integer, user::Integer) = Response{Member}(c, :GET, "/guilds/$guild/members/$user")

"""
    list_guild_members(c::Client, guild::Integer; kwargs...) -> Vector{Member}

Get a list of [`Member`](@ref)s in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#list-guild-members).
"""
list_guild_members(c::Client, guild::Integer; kwargs...) = Response{Vector{Member}}(c, :GET, "/guilds/$guild/members"; kwargs...)

"""
    add_guild_member(c::Client; kwargs...) -> Member

Add a [`User`](@ref) to a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#add-guild-member).
"""
add_guild_member(c::Client, guild::Integer, user::Integer; kwargs...) = Response{Member}(c, :PUT, "/guilds/$guild/members/$user"; body = kwargs)

"""
    modify_guild__member(c::Client, guild::Integer, user::Integer; kwargs...)

Modify a [`Member`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-member).
"""
modify_guild_member(c::Client, guild::Integer, user::Integer; kwargs...) = Response{Member}(c, :PATCH, "/guilds/$guild/members/$user"; body = kwargs)

"""
    modify_current_user_nick(c::Client, guild::Intger; kwargs...) -> String

Modify the [`Client`](@ref) user's nickname in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-current-user-nick).
"""
modify_current_user_nick(c::Client, guild::Integer; kwargs...) = Response{String}(c, :PATCH, "/guilds/$guild/members/@me/nick"; body = kwargs)

"""
    add_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer)

Add a [`Role`](@ref) to a [`Member`](@ref).
"""
add_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer; kwargs...) = Response(c, :PUT, "/guilds/$guild/members/$user/roles/$role"; kwargs...)

"""
    remove_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer)

Remove a [`Role`](@ref) from a [`Member`](@ref).
"""
remove_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer; kwargs...) = Response(c, :DELETE, "/guilds/$guild/members/$user/roles/$role"; kwargs...)

"""
    remove_guild_member(c::Client, guild::Integer, user::Integer)

Kick a [`Member`](@ref) from a [`Guild`](@ref).
"""
remove_guild_member(c::Client, guild::Integer, user::Integer; kwargs...) = Response(c, :DELETE, "/guilds/$guild/members/$user"; kwargs...)

"""
    get_guild_bans(c::Client, guild::Integer) -> Vector{Ban}

Get a list of [`Ban`](@ref)s in a [`Guild`](@ref).
"""
get_guild_bans(c::Client, guild::Integer; kwargs...) = Response{Vector{Ban}}(c, :GET, "/guilds/$guild/bans"; kwargs...)

"""
    get_ban(c::Client, guild::Integer,  user::Integer) -> Ban

Get a [`Ban`](@ref) in a [`Guild`](@ref).
"""
get_guild_ban(c::Client, guild::Integer, user::Integer) = Response{Ban}(c, :GET, "/guilds/$guild/bans/$user")

"""
    create_guild_ban(c::Client, guild::Integer, user::Integer; kwargs...)

Ban a [`Member`](@ref) from a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-ban).
"""
create_guild_ban(c::Client, guild::Integer, user::Integer; kwargs...) = Response(c, :PUT, "/guilds/$guild/bans/$user"; body = kwargs)

"""
    remove_guild_ban(c::Client, guild::Integer, user::Integer)

Unban a [`User`](@ref) from a [`Guild`](@ref).
"""
remove_guild_ban(c::Client, guild::Integer, user::Integer; kwargs...) = Response(c, :DELETE, "/guilds/$guild/bans/$user"; kwargs...)

"""
    get_guild_roles(c::Client, guild::Integer) -> Vector{Role}

Get a [`Guild`](@ref)'s [`Role`](@ref)s.
"""
get_guild_roles(c::Client, guild::Integer) = Response{Vector{Role}}(c, :GET, "/guilds/$guild/roles")

"""
    create_guild_role(c::Client, guild::Integer; kwargs) -> Role

Create a [`Role`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-role).
"""
create_guild_role(c::Client, guild::Integer; kwargs...) = Response{Role}(c, :POST, "/guilds/$guild/roles"; body = kwargs)

"""
    modify_guild_role_positions(c::Client, guild::Integer, positions...) -> Vector{Role}

Modify the positions of [`Role`](@ref)s in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-role-positions).
"""
modify_guild_role_positions(c::Client, guild::Integer, positions...) = Response{Vector{Role}}(c, :PATCH, "/guilds/$guild/roles"; body = positions)

"""
    modify_guild_role(c::Client, guild::Integer, role::Integer; kwargs) -> Role

Modify a [`Role`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-role).
"""
modify_guild_role(c::Client, guild::Integer, role::Integer; kwargs...) = Response{Role}(c, :PATCH, "/guilds/$guild/roles/$role"; body = kwargs)

"""
    delete_guild_role(c::Client, guild::Integer, role::Integer)

Delete a [`Role`](@ref) from a [`Guild`](@ref).
"""
delete_guild_role(c::Client, guild::Integer, role::Integer; kwargs...) = Response(c, :DELETE, "/guilds/$guild/roles/$role"; kwargs...)

"""
    get_guild_prune_count(c::Client, guild::Integer; kwargs...) -> Dict

Get the number of [`Member`](@ref)s that would be removed from a [`Guild`](@ref) in a prune.
More details [here](https://discord.com/developers/docs/resources/guild#get-guild-prune-count).
"""
get_guild_prune_count(c::Client, guild::Integer; kwargs...) = Response{Dict{Symbol, Any}}(c, :GET, "/guilds/$guild/prune"; kwargs...)

"""
    begin_guild_prune(c::Client, guild::Integer; kwargs...) -> Dict

Begin pruning [`Member`](@ref)s from a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#begin-guild-prune).
"""
begin_guild_prune(c::Client, guild::Integer; kwargs...) = Response{Dict{Symbol, Any}}(c, :POST, "/guilds/$guild/prune"; body = kwargs)

"""
    get_guild_voice_regions(c::Client, guild::Integer) -> Vector{VoiceRegion}

Get a list of [`VoiceRegion`](@ref)s for the [`Guild`](@ref).
"""
get_guild_voice_regions(c::Client, guild::Integer) = Response{Vector{VoiceRegion}}(c, :GET, "/guilds/$guild/regions")

"""
    get_guild_invites(c::Client, guild::Integer) -> Vector{Invite}

Get a list of [`Invite`](@ref)s to a [`Guild`](@ref).
"""
get_guild_invites(c::Client, guild::Integer) = Response{Vector{Invite}}(c, :GET, "/guilds/$guild/invites")

"""
    get_guild_integrations(c::Client, guild::Integer) -> Vector{Integration}

Get a list of [`Integration`](@ref)s for a [`Guild`](@ref).
"""
get_guild_integrations(c::Client, guild::Integer) = Response{Vector{Integration}}(c, :GET, "/guilds/$guild/integrations")

"""
    delete_guild_integration(c::Client, guild::Integer, integration::Integer)

Delete an [`Integration`](@ref) from a [`Guild`](@ref).
"""
delete_guild_integration(c::Client, guild::Integer, integration::Integer; kwargs...) = Response(c, :DELETE, "/guilds/$guild/integrations/$integration"; kwargs...)


"""
    get_guild_widget_settings(c::Client, guild::Integer) -> GuildWidgetSettings

Get a [`Guild`](@ref)'s [`GuildWidgetSettings`](@ref).
"""
get_guild_widget_settings(c::Client, guild::Integer) = Response{GuildWidgetSettings}(c, :GET, "/guilds/$guild/widget")

"""
    modify_guild_widget(c::Client, guild::Integer; kwargs...) -> GuildWidgetSettings

Modify a [`Guild`](@ref)'s [`GuildWidgetSettings`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-widget).
"""
modify_guild_widget(c::Client, guild::Integer; kwargs...) = Response{GuildWidgetSettings}(c, :PATCH, "/guilds/$guild/widget"; body = kwargs)

"""
    get_vanity_url(c::Client, guild::Integer) -> Invite

Get a [`Guild`](@ref)'s vanity URL, if it supports that feature.
"""
get_vanity_url(c::Client, guild::Integer) = Response{Invite}(c, :GET, "/guilds/$guild/vanity-url")

"""
    get_guild_widget_image(c::Client, guild::Integer; kwargs...) -> Vector{UInt8}

Get a [`Guild`](@ref)'s widget image in PNG format.
More details [here](https://discord.com/developers/docs/resources/guild#get-guild-widget-image).
"""
get_guild_widget_image(c::Client, guild::Integer; kwargs...) = Response{Vector{UInt8}}(c, :GET, "/guilds/$guild/widget.png"; kwargs...)

"""
    get_guild_widget(c::Client, guild::Integer) -> Dict{Symbol, Any}

Get the public widget of a [`Guild`](@ref), if it is enabled.
More details [here](https://discord.com/developers/docs/resources/guild#guild-widget-object).
"""
function get_guild_widget(c::Client, guild::Integer)
    return Response{Dict{Symbol, Any}}(c, :GET, "/guilds/$guild/widget.json")
end

"""
    get_guild_preview(c::Client, guild::Integer) -> GuildPreview

Get the [`GuildPreview`](@ref) of a discoverable [`Guild`](@ref), or of a guild of the
[`Client`](@ref).
"""
function get_guild_preview(c::Client, guild::Integer)
    return Response{GuildPreview}(c, :GET, "/guilds/$guild/preview")
end

"""
    list_active_guild_threads(c::Client, guild::Integer) -> ThreadList

List the active threads of a [`Guild`](@ref) that the [`Client`](@ref) can see.
"""
function list_active_guild_threads(c::Client, guild::Integer)
    return Response{ThreadList}(c, :GET, "/guilds/$guild/threads/active")
end

"""
    search_guild_members(c::Client, guild::Integer; query::AbstractString, limit=1) -> Vector{Member}

Search the [`Member`](@ref)s of a [`Guild`](@ref) whose username or nickname starts with
`query`.
"""
function search_guild_members(c::Client, guild::Integer; kwargs...)
    return Response{Vector{Member}}(c, :GET, "/guilds/$guild/members/search"; kwargs...)
end

"""
    modify_current_member(c::Client, guild::Integer; kwargs...) -> Member

Modify the [`Member`](@ref) of the [`Client`](@ref) in a [`Guild`](@ref): `nick`, `banner`,
`avatar` or `bio`.
More details [here](https://discord.com/developers/docs/resources/guild#modify-current-member).
"""
function modify_current_member(c::Client, guild::Integer; kwargs...)
    return Response{Member}(c, :PATCH, "/guilds/$guild/members/@me"; body=kwargs)
end

"""
    bulk_guild_ban(
        c::Client,
        guild::Integer;
        user_ids::Vector{<:Integer},
        delete_message_seconds::Int=0,
        reason=nothing,
    ) -> Dict{Symbol, Any}

Ban up to 200 [`User`](@ref)s from a [`Guild`](@ref). The result has the IDs of the
`banned_users` and of the `failed_users`.
"""
function bulk_guild_ban(c::Client, guild::Integer; kwargs...)
    return Response{Dict{Symbol, Any}}(c, :POST, "/guilds/$guild/bulk-ban"; body=kwargs)
end

"""
    get_guild_role(c::Client, guild::Integer, role::Integer) -> Role

Get a [`Role`](@ref) of a [`Guild`](@ref).
"""
get_guild_role(c::Client, guild::Integer, role::Integer) = Response{Role}(c, :GET, "/guilds/$guild/roles/$role")

"""
    get_guild_role_member_counts(c::Client, guild::Integer) -> Dict{Snowflake, Int}

Get the number of [`Member`](@ref)s of each [`Role`](@ref) of a [`Guild`](@ref), except
`@everyone`.
"""
function get_guild_role_member_counts(c::Client, guild::Integer)
    return Response{Dict{Snowflake, Int}}(c, :GET, "/guilds/$guild/roles/member-counts")
end

"""
    get_guild_member_permissions(c::Client, guild::Integer, user::Integer) -> Permissions

Get the guild-level permissions of a [`Member`](@ref), computed by Discord from their roles.
"""
function get_guild_member_permissions(c::Client, guild::Integer, user::Integer)
    endpoint = "/guilds/$guild/permissions/member/$user"
    return Response{Permissions}(c, :GET, endpoint; unwrap=:permissions)
end

"""
    get_guild_role_permissions(c::Client, guild::Integer, role::Integer) -> Permissions

Get the guild-level permissions of a [`Role`](@ref).
"""
function get_guild_role_permissions(c::Client, guild::Integer, role::Integer)
    endpoint = "/guilds/$guild/permissions/role/$role"
    return Response{Permissions}(c, :GET, endpoint; unwrap=:permissions)
end

"""
    get_guild_welcome_screen(c::Client, guild::Integer) -> WelcomeScreen

Get the [`WelcomeScreen`](@ref) of a [`Guild`](@ref).
"""
function get_guild_welcome_screen(c::Client, guild::Integer)
    return Response{WelcomeScreen}(c, :GET, "/guilds/$guild/welcome-screen")
end

"""
    modify_guild_welcome_screen(c::Client, guild::Integer; kwargs...) -> WelcomeScreen

Modify the [`WelcomeScreen`](@ref) of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-welcome-screen).
"""
function modify_guild_welcome_screen(c::Client, guild::Integer; kwargs...)
    return Response{WelcomeScreen}(c, :PATCH, "/guilds/$guild/welcome-screen"; body=kwargs)
end

"""
    get_guild_onboarding(c::Client, guild::Integer) -> GuildOnboarding

Get the onboarding flow of a [`Guild`](@ref).
"""
function get_guild_onboarding(c::Client, guild::Integer)
    return Response{GuildOnboarding}(c, :GET, "/guilds/$guild/onboarding")
end

"""
    modify_guild_onboarding(c::Client, guild::Integer; kwargs...) -> GuildOnboarding

Modify the onboarding flow of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-onboarding).
"""
function modify_guild_onboarding(c::Client, guild::Integer; kwargs...)
    return Response{GuildOnboarding}(c, :PUT, "/guilds/$guild/onboarding"; body=kwargs)
end

"""
    modify_guild_incident_actions(
        c::Client,
        guild::Integer;
        invites_disabled_until=nothing,
        dms_disabled_until=nothing,
    ) -> Dict{Symbol, Any}

Pause invites or DMs in a [`Guild`](@ref), for up to 24 hours: give the end as a
`DateTime`, or `nothing` to resume. Returns the guild's incidents data.
"""
function modify_guild_incident_actions(c::Client, guild::Integer; kwargs...)
    body = Dict{Symbol, Any}(k => v isa DateTime ? lowered(v) : v for (k, v) in kwargs)
    return Response{Dict{Symbol, Any}}(c, :PUT, "/guilds/$guild/incident-actions"; body=body)
end

"""
    search_guild_messages(c::Client, guild::Integer; kwargs...) -> Dict{Symbol, Any}

Search the [`Message`](@ref)s of a [`Guild`](@ref), e.g. with `content`, `author_id` or
`channel_id`. Needs the `MESSAGE_CONTENT` intent to be enabled for the application. When the
guild isn't indexed yet, Discord answers with a 202 status and no results: try again later.
More details [here](https://discord.com/developers/docs/resources/message#search-guild-messages).
"""
function search_guild_messages(c::Client, guild::Integer; kwargs...)
    return Response{Dict{Symbol, Any}}(c, :GET, "/guilds/$guild/messages/search"; kwargs...)
end
