export list_auto_moderation_rules,
    get_auto_moderation_rule,
    create_auto_moderation_rule,
    modify_auto_moderation_rule,
    delete_auto_moderation_rule

"""
    list_auto_moderation_rules(c::Client, guild::Integer) -> Vector{AutoModerationRule}

List the [`AutoModerationRule`](@ref)s of a [`Guild`](@ref).
"""
@endpoint(Vector{AutoModerationRule}, GET, list_auto_moderation_rules(guild),
    "/guilds/$guild/auto-moderation/rules")

"""
    get_auto_moderation_rule(c::Client, guild::Integer, rule::Integer) -> AutoModerationRule

Get an [`AutoModerationRule`](@ref).
"""
@endpoint(AutoModerationRule, GET, get_auto_moderation_rule(guild, rule),
    "/guilds/$guild/auto-moderation/rules/$rule")

"""
    create_auto_moderation_rule(c::Client, guild::Integer; kwargs...) -> AutoModerationRule

Create an [`AutoModerationRule`](@ref), with `name`, `event_type`, `trigger_type`, `actions`, and optionally
`trigger_metadata`, `enabled`, `exempt_roles` and `exempt_channels`.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#create-auto-moderation-rule).
"""
@endpoint(AutoModerationRule, POST, create_auto_moderation_rule(guild),
    "/guilds/$guild/auto-moderation/rules")

"""
    modify_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; kwargs...) -> AutoModerationRule

Modify an [`AutoModerationRule`](@ref).
More details [here](https://discord.com/developers/docs/resources/auto-moderation#modify-auto-moderation-rule).
"""
@endpoint(AutoModerationRule, PATCH, modify_auto_moderation_rule(guild, rule),
    "/guilds/$guild/auto-moderation/rules/$rule")

"""
    delete_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; reason=nothing)

Delete an [`AutoModerationRule`](@ref).
"""
@endpoint(Nothing, DELETE, delete_auto_moderation_rule(guild, rule),
    "/guilds/$guild/auto-moderation/rules/$rule")
