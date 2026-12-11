retrieve(c::Client, ::Type{GuildWidgetSettings}, g::AbstractGuild) = get_guild_widget_settings(c, g.id)

update(c::Client, ::GuildWidgetSettings, g::AbstractGuild; kwargs...) = modify_guild_widget(c, g.id; kwargs...)
