export GuildWidgetSettings

"""
The settings of a [`Guild`](@ref)'s widget.
More details [here](https://discord.com/developers/docs/resources/guild#guild-widget-settings-object).
"""
struct GuildWidgetSettings
    enabled::Bool
    channel_id::Nullable{Snowflake}
end
@boilerplate GuildWidgetSettings :constructors :docs :lower :merge :mock
