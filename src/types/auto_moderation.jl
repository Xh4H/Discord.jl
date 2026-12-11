export AutoModerationRule,
    AutoModerationTriggerMetadata,
    AutoModerationAction,
    AutoModerationActionMetadata,
    AutoModerationTriggerType,
    AutoModerationKeywordPresetType,
    AutoModerationEventType,
    AutoModerationActionType

"""
What makes an [`AutoModerationRule`](@ref) trigger.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-rule-object-trigger-types).
"""
@enum AutoModerationTriggerType begin
    AMTT_KEYWORD=1
    AMTT_SPAM=3
    AMTT_KEYWORD_PRESET=4
    AMTT_MENTION_SPAM=5
    AMTT_MEMBER_PROFILE=6
end
@boilerplate AutoModerationTriggerType :export :lower

"""
A word list defined by Discord, for [`AMTT_KEYWORD_PRESET`](@ref AutoModerationTriggerType) rules.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-rule-object-keyword-preset-types).
"""
@enum AutoModerationKeywordPresetType AMKP_PROFANITY=1 AMKP_SEXUAL_CONTENT=2 AMKP_SLURS=3
@boilerplate AutoModerationKeywordPresetType :export :lower

"""
When an [`AutoModerationRule`](@ref) is checked.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-rule-object-event-types).
"""
@enum AutoModerationEventType AMET_MESSAGE_SEND=1 AMET_MEMBER_UPDATE=2
@boilerplate AutoModerationEventType :export :lower

"""
What an [`AutoModerationAction`](@ref) does.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-action-object-action-types).
"""
@enum AutoModerationActionType begin
    AMAT_BLOCK_MESSAGE=1
    AMAT_SEND_ALERT_MESSAGE=2
    AMAT_TIMEOUT=3
    AMAT_BLOCK_MEMBER_INTERACTION=4
end
@boilerplate AutoModerationActionType :export :lower

"""
Settings of an [`AutoModerationRule`](@ref)'s trigger. Which fields apply depends on the
trigger type.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-rule-object-trigger-metadata).
"""
struct AutoModerationTriggerMetadata
    keyword_filter::Optional{Vector{String}}
    regex_patterns::Optional{Vector{String}}
    presets::Optional{Vector{AutoModerationKeywordPresetType}}
    allow_list::Optional{Vector{String}}
    mention_total_limit::Optional{Int}
    mention_raid_protection_enabled::Optional{Bool}
end
@boilerplate AutoModerationTriggerMetadata :constructors :docs :lower :merge :mock

"""
Settings of an [`AutoModerationAction`](@ref). Which fields apply depends on the action type.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-action-object-action-metadata).
"""
struct AutoModerationActionMetadata
    channel_id::Optional{Snowflake}
    duration_seconds::Optional{Int}
    custom_message::OptionalNullable{String}
end
@boilerplate AutoModerationActionMetadata :constructors :docs :lower :merge :mock

"""
What happens when an [`AutoModerationRule`](@ref) triggers.
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-action-object).
"""
struct AutoModerationAction
    type::AutoModerationActionType
    metadata::Optional{AutoModerationActionMetadata}
end
@boilerplate AutoModerationAction :constructors :docs :lower :merge :mock

"""
An auto moderation rule of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/auto-moderation#auto-moderation-rule-object).
"""
struct AutoModerationRule
    id::Snowflake
    guild_id::Snowflake
    name::String
    creator_id::Snowflake
    event_type::AutoModerationEventType
    trigger_type::AutoModerationTriggerType
    trigger_metadata::AutoModerationTriggerMetadata
    actions::Vector{AutoModerationAction}
    enabled::Bool
    exempt_roles::Vector{Snowflake}
    exempt_channels::Vector{Snowflake}
end
@boilerplate AutoModerationRule :constructors :docs :lower :merge :mock
