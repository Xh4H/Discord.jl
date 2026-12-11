export AutoModerationRuleCreate,
    AutoModerationRuleUpdate,
    AutoModerationRuleDelete,
    AutoModerationActionExecution,
    GuildAuditLogEntryCreate

"""
Sent when an [`AutoModerationRule`](@ref) is created.
"""
struct AutoModerationRuleCreate <: AbstractEvent
    rule::AutoModerationRule
end
@boilerplate AutoModerationRuleCreate :docs :mock
AutoModerationRuleCreate(; kwargs...) = AutoModerationRuleCreate(AutoModerationRule(; kwargs...))
AutoModerationRuleCreate(d::Dict{Symbol, Any}) = AutoModerationRuleCreate(; d...)

"""
Sent when an [`AutoModerationRule`](@ref) is updated.
"""
struct AutoModerationRuleUpdate <: AbstractEvent
    rule::AutoModerationRule
end
@boilerplate AutoModerationRuleUpdate :docs :mock
AutoModerationRuleUpdate(; kwargs...) = AutoModerationRuleUpdate(AutoModerationRule(; kwargs...))
AutoModerationRuleUpdate(d::Dict{Symbol, Any}) = AutoModerationRuleUpdate(; d...)

"""
Sent when an [`AutoModerationRule`](@ref) is deleted.
"""
struct AutoModerationRuleDelete <: AbstractEvent
    rule::AutoModerationRule
end
@boilerplate AutoModerationRuleDelete :docs :mock
AutoModerationRuleDelete(; kwargs...) = AutoModerationRuleDelete(AutoModerationRule(; kwargs...))
AutoModerationRuleDelete(d::Dict{Symbol, Any}) = AutoModerationRuleDelete(; d...)

"""
Sent when an [`AutoModerationRule`](@ref) triggers and runs an action, e.g. when a message is
blocked. `content` and `matched_content` are empty without `INTENT_MESSAGE_CONTENT`.
"""
struct AutoModerationActionExecution <: AbstractEvent
    guild_id::Snowflake
    action::AutoModerationAction
    rule_id::Snowflake
    rule_trigger_type::AutoModerationTriggerType
    user_id::Snowflake
    channel_id::Optional{Snowflake}
    message_id::Optional{Snowflake}
    alert_system_message_id::Optional{Snowflake}
    content::String
    matched_keyword::Nullable{String}
    matched_content::Nullable{String}
end
@boilerplate AutoModerationActionExecution :constructors :docs :mock

"""
Sent when an [`AuditLogEntry`](@ref) is created. Needs the `VIEW_AUDIT_LOG` permission.
"""
struct GuildAuditLogEntryCreate <: AbstractEvent
    guild_id::Snowflake
    entry::AuditLogEntry
end
@boilerplate GuildAuditLogEntryCreate :docs :mock
GuildAuditLogEntryCreate(d::Dict{Symbol, Any}) = GuildAuditLogEntryCreate(; d...)
GuildAuditLogEntryCreate(; guild_id, kwargs...) = GuildAuditLogEntryCreate(snowflake(guild_id), AuditLogEntry(; kwargs...))
