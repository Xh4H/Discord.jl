export Interaction,
    InteractionType,
    InteractionData,
    InteractionDataOption,
    InteractionCallbackType,
    ResolvedData

"""
An [`Interaction`](@ref)'s type.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-interaction-type).
"""
@enum InteractionType begin
    IT_PING=1
    IT_APPLICATION_COMMAND=2
    IT_MESSAGE_COMPONENT=3
    IT_APPLICATION_COMMAND_AUTOCOMPLETE=4
    IT_MODAL_SUBMIT=5
end
@boilerplate InteractionType :export :lower

"""
How to respond to an [`Interaction`](@ref).
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-response-object-interaction-callback-type).
"""
@enum InteractionCallbackType begin
    IRT_PONG=1
    IRT_CHANNEL_MESSAGE_WITH_SOURCE=4
    IRT_DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE=5
    IRT_DEFERRED_UPDATE_MESSAGE=6
    IRT_UPDATE_MESSAGE=7
    IRT_APPLICATION_COMMAND_AUTOCOMPLETE_RESULT=8
    IRT_MODAL=9
    IRT_PREMIUM_REQUIRED=10
    IRT_LAUNCH_ACTIVITY=12
end
@boilerplate InteractionCallbackType :export :lower

"""
Users, members, roles, channels, messages and attachments referenced by an
[`Interaction`](@ref)'s options or selected values, by ID.
Members are partial: they have no `user`, `deaf` or `mute`.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-resolved-data-structure).
"""
struct ResolvedData
    users::Optional{Dict{Snowflake, User}}
    members::Optional{Dict{Snowflake, Member}}
    roles::Optional{Dict{Snowflake, Role}}
    channels::Optional{Dict{Snowflake, DiscordChannel}}
    messages::Optional{Dict{Snowflake, Message}}
    attachments::Optional{Dict{Snowflake, Attachment}}
end
@boilerplate ResolvedData :constructors :docs :lower :merge :mock

"""
An option given to an application command by the user. Subcommands and subcommand groups
have `options` instead of a `value`. Users, channels, roles and attachments are given by ID
(see [`ResolvedData`](@ref)).
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-application-command-interaction-data-option-structure).
"""
struct InteractionDataOption
    name::String
    type::ApplicationCommandOptionType
    value::Optional{OptionValue}
    options::Optional{Vector{InteractionDataOption}}
    focused::Optional{Bool}
end
@boilerplate InteractionDataOption :constructors :docs :lower :merge
# An option can contain options, so it can't be mocked field by field.
function mock(::Type{InteractionDataOption}; kwargs...)
    return InteractionDataOption(; name=randstring(), type=OPT_STRING, value=randstring())
end

"""
The data of an [`Interaction`](@ref): the invoked command and its options (application
commands and autocomplete), the clicked or changed component (message components), or the
submitted modal (modal submits). Fields that don't apply are `missing`.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-interaction-data).
"""
struct InteractionData
    # Application commands.
    id::Optional{Snowflake}
    name::Optional{String}
    type::Optional{ApplicationCommandType}
    options::Optional{Vector{InteractionDataOption}}
    guild_id::Optional{Snowflake}
    target_id::Optional{Snowflake}
    # Message components and modals.
    custom_id::Optional{String}
    component_type::Optional{ComponentType}
    values::Optional{Vector{String}}
    components::Optional{Vector{Component}}
    resolved::Optional{ResolvedData}
end
@boilerplate InteractionData :constructors :docs :lower :merge :mock

"""
An interaction: a user ran an application command, used a message component, submitted a
modal, or is typing an option with autocomplete. Received in an
[`InteractionCreate`](@ref) event; respond within 3 seconds with [`respond`](@ref),
[`defer`](@ref), [`show_modal`](@ref)... After that, the `token` is valid for 15 minutes of
followups.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object).
"""
struct Interaction
    id::Snowflake
    application_id::Snowflake
    type::InteractionType
    data::Optional{InteractionData}
    guild_id::Optional{Snowflake}
    channel::Optional{DiscordChannel}
    channel_id::Optional{Snowflake}
    member::Optional{Member}
    user::Optional{User}
    token::String
    version::Optional{Int}  # Always 1.
    message::Optional{Message}
    app_permissions::Optional{Permissions}
    locale::Optional{String}
    guild_locale::Optional{String}
    entitlements::Optional{Vector{Dict{Symbol, Any}}}
    authorizing_integration_owners::Optional{Dict{Symbol, Any}}
    context::Optional{InteractionContextType}
    attachment_size_limit::Optional{Int}
end
@boilerplate Interaction :constructors :docs :lower :merge :mock
