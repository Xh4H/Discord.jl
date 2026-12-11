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
@endpoint Guild GET get_guild(guild) "/guilds/$guild"

"""
    modify_guild(c::Client, guild::Integer; kwargs...) -> Guild

Edit a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild).
"""
@endpoint Guild PATCH modify_guild(guild) "/guilds/$guild"

"""
    get_guild_channels(c::Client, guild::Integer) -> Vector{DiscordChannel}

Get the [`DiscordChannel`](@ref)s in a [`Guild`](@ref).
"""
@endpoint Vector{DiscordChannel} GET get_guild_channels(guild) "/guilds/$guild/channels"

"""
    create_guild_channel(c::Client, guild::Integer; kwargs...) -> DiscordChannel

Create a [`DiscordChannel`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-channel).
"""
@endpoint DiscordChannel POST create_guild_channel(guild) "/guilds/$guild/channels"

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
@endpoint Member GET get_guild_member(guild, user) "/guilds/$guild/members/$user"

"""
    list_guild_members(c::Client, guild::Integer; kwargs...) -> Vector{Member}

Get a list of [`Member`](@ref)s in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#list-guild-members).
"""
@endpoint Vector{Member} GET list_guild_members(guild) "/guilds/$guild/members"

"""
    add_guild_member(c::Client; kwargs...) -> Member

Add a [`User`](@ref) to a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#add-guild-member).
"""
@endpoint Member PUT add_guild_member(guild, user) "/guilds/$guild/members/$user"

"""
    modify_guild__member(c::Client, guild::Integer, user::Integer; kwargs...)

Modify a [`Member`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-member).
"""
@endpoint Member PATCH modify_guild_member(guild, user) "/guilds/$guild/members/$user"

"""
    modify_current_user_nick(c::Client, guild::Integer; nick, reason=nothing) -> Member

Modify the [`Client`](@ref) user's nickname in a [`Guild`](@ref). Discord deprecated its own
endpoint for this, so this is [`modify_current_member`](@ref) with only a nickname.
"""
function modify_current_user_nick(c::Client, guild::Integer; nick, kwargs...)
    return modify_current_member(c, guild; nick=nick, kwargs...)
end

"""
    add_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer)

Add a [`Role`](@ref) to a [`Member`](@ref).
"""
@endpoint(Nothing, PUT, add_guild_member_role(guild, user, role),
    "/guilds/$guild/members/$user/roles/$role")

"""
    remove_guild_member_role(c::Client, guild::Integer, user::Integer, role::Integer)

Remove a [`Role`](@ref) from a [`Member`](@ref).
"""
@endpoint(Nothing, DELETE, remove_guild_member_role(guild, user, role),
    "/guilds/$guild/members/$user/roles/$role")

"""
    remove_guild_member(c::Client, guild::Integer, user::Integer)

Kick a [`Member`](@ref) from a [`Guild`](@ref).
"""
@endpoint Nothing DELETE remove_guild_member(guild, user) "/guilds/$guild/members/$user"

"""
    get_guild_bans(c::Client, guild::Integer) -> Vector{Ban}

Get a list of [`Ban`](@ref)s in a [`Guild`](@ref).
"""
@endpoint Vector{Ban} GET get_guild_bans(guild) "/guilds/$guild/bans"

"""
    get_ban(c::Client, guild::Integer,  user::Integer) -> Ban

Get a [`Ban`](@ref) in a [`Guild`](@ref).
"""
@endpoint Ban GET get_guild_ban(guild, user) "/guilds/$guild/bans/$user"

"""
    create_guild_ban(c::Client, guild::Integer, user::Integer; kwargs...)

Ban a [`Member`](@ref) from a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-ban).
"""
@endpoint Nothing PUT create_guild_ban(guild, user) "/guilds/$guild/bans/$user"

"""
    remove_guild_ban(c::Client, guild::Integer, user::Integer)

Unban a [`User`](@ref) from a [`Guild`](@ref).
"""
@endpoint Nothing DELETE remove_guild_ban(guild, user) "/guilds/$guild/bans/$user"

"""
    get_guild_roles(c::Client, guild::Integer) -> Vector{Role}

Get a [`Guild`](@ref)'s [`Role`](@ref)s.
"""
@endpoint Vector{Role} GET get_guild_roles(guild) "/guilds/$guild/roles"

"""
    create_guild_role(c::Client, guild::Integer; kwargs) -> Role

Create a [`Role`](@ref) in a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#create-guild-role).
"""
@endpoint Role POST create_guild_role(guild) "/guilds/$guild/roles"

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
@endpoint Role PATCH modify_guild_role(guild, role) "/guilds/$guild/roles/$role"

"""
    delete_guild_role(c::Client, guild::Integer, role::Integer)

Delete a [`Role`](@ref) from a [`Guild`](@ref).
"""
@endpoint Nothing DELETE delete_guild_role(guild, role) "/guilds/$guild/roles/$role"

"""
    get_guild_prune_count(c::Client, guild::Integer; kwargs...) -> Dict

Get the number of [`Member`](@ref)s that would be removed from a [`Guild`](@ref) in a prune.
More details [here](https://discord.com/developers/docs/resources/guild#get-guild-prune-count).
"""
@endpoint(Dict{Symbol, Any}, GET, get_guild_prune_count(guild),
    "/guilds/$guild/prune")

"""
    begin_guild_prune(c::Client, guild::Integer; kwargs...) -> Dict

Begin pruning [`Member`](@ref)s from a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#begin-guild-prune).
"""
@endpoint(Dict{Symbol, Any}, POST, begin_guild_prune(guild),
    "/guilds/$guild/prune")

"""
    get_guild_voice_regions(c::Client, guild::Integer) -> Vector{VoiceRegion}

Get a list of [`VoiceRegion`](@ref)s for the [`Guild`](@ref).
"""
@endpoint Vector{VoiceRegion} GET get_guild_voice_regions(guild) "/guilds/$guild/regions"

"""
    get_guild_invites(c::Client, guild::Integer) -> Vector{Invite}

Get a list of [`Invite`](@ref)s to a [`Guild`](@ref).
"""
@endpoint Vector{Invite} GET get_guild_invites(guild) "/guilds/$guild/invites"

"""
    get_guild_integrations(c::Client, guild::Integer) -> Vector{Integration}

Get a list of [`Integration`](@ref)s for a [`Guild`](@ref).
"""
@endpoint(Vector{Integration}, GET, get_guild_integrations(guild),
    "/guilds/$guild/integrations")

"""
    delete_guild_integration(c::Client, guild::Integer, integration::Integer)

Delete an [`Integration`](@ref) from a [`Guild`](@ref).
"""
@endpoint(Nothing, DELETE, delete_guild_integration(guild, integration),
    "/guilds/$guild/integrations/$integration")


"""
    get_guild_widget_settings(c::Client, guild::Integer) -> GuildWidgetSettings

Get a [`Guild`](@ref)'s [`GuildWidgetSettings`](@ref).
"""
@endpoint GuildWidgetSettings GET get_guild_widget_settings(guild) "/guilds/$guild/widget"

"""
    modify_guild_widget(c::Client, guild::Integer; kwargs...) -> GuildWidgetSettings

Modify a [`Guild`](@ref)'s [`GuildWidgetSettings`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-widget).
"""
@endpoint GuildWidgetSettings PATCH modify_guild_widget(guild) "/guilds/$guild/widget"

"""
    get_vanity_url(c::Client, guild::Integer) -> Invite

Get a [`Guild`](@ref)'s vanity URL, if it supports that feature.
"""
@endpoint Invite GET get_vanity_url(guild) "/guilds/$guild/vanity-url"

"""
    get_guild_widget_image(c::Client, guild::Integer; kwargs...) -> Vector{UInt8}

Get a [`Guild`](@ref)'s widget image in PNG format.
More details [here](https://discord.com/developers/docs/resources/guild#get-guild-widget-image).
"""
@endpoint Vector{UInt8} GET get_guild_widget_image(guild) "/guilds/$guild/widget.png"

"""
    get_guild_widget(c::Client, guild::Integer) -> Dict{Symbol, Any}

Get the public widget of a [`Guild`](@ref), if it is enabled.
More details [here](https://discord.com/developers/docs/resources/guild#guild-widget-object).
"""
@endpoint(Dict{Symbol, Any}, GET, get_guild_widget(guild),
    "/guilds/$guild/widget.json")

"""
    get_guild_preview(c::Client, guild::Integer) -> GuildPreview

Get the [`GuildPreview`](@ref) of a discoverable [`Guild`](@ref), or of a guild of the
[`Client`](@ref).
"""
@endpoint GuildPreview GET get_guild_preview(guild) "/guilds/$guild/preview"

"""
    list_active_guild_threads(c::Client, guild::Integer) -> ThreadList

List the active threads of a [`Guild`](@ref) that the [`Client`](@ref) can see.
"""
@endpoint ThreadList GET list_active_guild_threads(guild) "/guilds/$guild/threads/active"

"""
    search_guild_members(c::Client, guild::Integer; query::AbstractString, limit=1) -> Vector{Member}

Search the [`Member`](@ref)s of a [`Guild`](@ref) whose username or nickname starts with
`query`.
"""
@endpoint Vector{Member} GET search_guild_members(guild) "/guilds/$guild/members/search"

"""
    modify_current_member(c::Client, guild::Integer; kwargs...) -> Member

Modify the [`Member`](@ref) of the [`Client`](@ref) in a [`Guild`](@ref): `nick`, `banner`,
`avatar` or `bio`.
More details [here](https://discord.com/developers/docs/resources/guild#modify-current-member).
"""
@endpoint Member PATCH modify_current_member(guild) "/guilds/$guild/members/@me"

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
@endpoint(Dict{Symbol, Any}, POST, bulk_guild_ban(guild),
    "/guilds/$guild/bulk-ban")

"""
    get_guild_role(c::Client, guild::Integer, role::Integer) -> Role

Get a [`Role`](@ref) of a [`Guild`](@ref).
"""
@endpoint Role GET get_guild_role(guild, role) "/guilds/$guild/roles/$role"

"""
    get_guild_role_member_counts(c::Client, guild::Integer) -> Dict{Snowflake, Int}

Get the number of [`Member`](@ref)s of each [`Role`](@ref) of a [`Guild`](@ref), except
`@everyone`.
"""
@endpoint(Dict{Snowflake, Int}, GET, get_guild_role_member_counts(guild),
    "/guilds/$guild/roles/member-counts")

"""
    get_guild_member_permissions(c::Client, guild::Integer, user::Integer) -> Permissions

Get the guild-level permissions of a [`Member`](@ref), computed by Discord from their roles.
"""
@endpoint(Permissions, GET, get_guild_member_permissions(guild, user),
    "/guilds/$guild/permissions/member/$user", unwrap=:permissions)

"""
    get_guild_role_permissions(c::Client, guild::Integer, role::Integer) -> Permissions

Get the guild-level permissions of a [`Role`](@ref).
"""
@endpoint(Permissions, GET, get_guild_role_permissions(guild, role),
    "/guilds/$guild/permissions/role/$role", unwrap=:permissions)

"""
    get_guild_welcome_screen(c::Client, guild::Integer) -> WelcomeScreen

Get the [`WelcomeScreen`](@ref) of a [`Guild`](@ref).
"""
@endpoint WelcomeScreen GET get_guild_welcome_screen(guild) "/guilds/$guild/welcome-screen"

"""
    modify_guild_welcome_screen(c::Client, guild::Integer; kwargs...) -> WelcomeScreen

Modify the [`WelcomeScreen`](@ref) of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-welcome-screen).
"""
@endpoint(WelcomeScreen, PATCH, modify_guild_welcome_screen(guild),
    "/guilds/$guild/welcome-screen")

"""
    get_guild_onboarding(c::Client, guild::Integer) -> GuildOnboarding

Get the onboarding flow of a [`Guild`](@ref).
"""
@endpoint GuildOnboarding GET get_guild_onboarding(guild) "/guilds/$guild/onboarding"

"""
    modify_guild_onboarding(c::Client, guild::Integer; kwargs...) -> GuildOnboarding

Modify the onboarding flow of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#modify-guild-onboarding).
"""
@endpoint GuildOnboarding PUT modify_guild_onboarding(guild) "/guilds/$guild/onboarding"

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
@endpoint(Dict{Symbol, Any}, PUT, modify_guild_incident_actions(guild),
    "/guilds/$guild/incident-actions")

"""
    search_guild_messages(c::Client, guild::Integer; kwargs...) -> Dict{Symbol, Any}

Search the [`Message`](@ref)s of a [`Guild`](@ref), e.g. with `content`, `author_id` or
`channel_id`. Needs the `MESSAGE_CONTENT` intent to be enabled for the application. When the
guild isn't indexed yet, Discord answers with a 202 status and no results: try again later.
More details [here](https://discord.com/developers/docs/resources/message#search-guild-messages).
"""
@endpoint(Dict{Symbol, Any}, GET, search_guild_messages(guild),
    "/guilds/$guild/messages/search")
