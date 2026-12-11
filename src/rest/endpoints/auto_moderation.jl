export list_auto_moderation_rules,
    get_auto_moderation_rule,
    create_auto_moderation_rule,
    modify_auto_moderation_rule,
    delete_auto_moderation_rule

"""
    list_auto_moderation_rules(c::Client, guild::Integer) -> Vector{AutoModerationRule}

List the [`AutoModerationRule`](@ref)s of a [`Guild`](@ref).
"""
function list_auto_moderation_rules(c::Client, guild::Integer)
    endpoint = "/guilds/$guild/auto-moderation/rules"
    return Response{Vector{AutoModerationRule}}(c, :GET, endpoint)
end

"""
    get_auto_moderation_rule(c::Client, guild::Integer, rule::Integer) -> AutoModerationRule

Get an [`AutoModerationRule`](@ref).
"""
function get_auto_moderation_rule(c::Client, guild::Integer, rule::Integer)
    endpoint = "/guilds/$guild/auto-moderation/rules/$rule"
    return Response{AutoModerationRule}(c, :GET, endpoint)
end

"""
    create_auto_moderation_rule(c::Client, guild::Integer; kwargs...) -> AutoModerationRule

Create an [`AutoModerationRule`](@ref), with `name`, `event_type`, `trigger_type`, `actions`, and optionally
`trigger_metadata`, `enabled`, `exempt_roles` and `exempt_channels`.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#create-auto-moderation-rule).
"""
function create_auto_moderation_rule(c::Client, guild::Integer; kwargs...)
    endpoint = "/guilds/$guild/auto-moderation/rules"
    return Response{AutoModerationRule}(c, :POST, endpoint; body=kwargs)
end

"""
    modify_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; kwargs...) -> AutoModerationRule

Modify an [`AutoModerationRule`](@ref).
More details [here](https://discord.com/developers/docs/resources/auto-moderation#modify-auto-moderation-rule).
"""
function modify_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; kwargs...)
    endpoint = "/guilds/$guild/auto-moderation/rules/$rule"
    return Response{AutoModerationRule}(c, :PATCH, endpoint; body=kwargs)
end

"""
    delete_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; reason=nothing)

Delete an [`AutoModerationRule`](@ref).
"""
function delete_auto_moderation_rule(c::Client, guild::Integer, rule::Integer; kwargs...)
    return Response(c, :DELETE, "/guilds/$guild/auto-moderation/rules/$rule"; kwargs...)
end
