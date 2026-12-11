export ApplicationCommand,
    ApplicationCommandType,
    ApplicationCommandOption,
    ApplicationCommandOptionType,
    ApplicationCommandOptionChoice,
    ApplicationCommandPermission,
    ApplicationCommandPermissionType,
    GuildApplicationCommandPermissions,
    InteractionContextType

"""
An [`ApplicationCommand`](@ref)'s type.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-object-application-command-types).
"""
@enum ApplicationCommandType begin
    ACT_CHAT_INPUT=1
    ACT_USER=2
    ACT_MESSAGE=3
    ACT_PRIMARY_ENTRY_POINT=4
end
@boilerplate ApplicationCommandType :export :lower

"""
An [`ApplicationCommandOption`](@ref)'s type.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-object-application-command-option-type).
"""
@enum ApplicationCommandOptionType begin
    OPT_SUB_COMMAND=1
    OPT_SUB_COMMAND_GROUP=2
    OPT_STRING=3
    OPT_INTEGER=4
    OPT_BOOLEAN=5
    OPT_USER=6
    OPT_CHANNEL=7
    OPT_ROLE=8
    OPT_MENTIONABLE=9
    OPT_NUMBER=10
    OPT_ATTACHMENT=11
end
@boilerplate ApplicationCommandOptionType :export :lower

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
Where an interaction can be used, or was triggered from.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-interaction-context-types).
"""
@enum InteractionContextType ICT_GUILD=0 ICT_BOT_DM=1 ICT_PRIVATE_CHANNEL=2
@boilerplate InteractionContextType :export :lower

"""
What an [`ApplicationCommandPermission`](@ref) applies to.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-permissions-object-application-command-permission-type).
"""
@enum ApplicationCommandPermissionType ACPT_ROLE=1 ACPT_USER=2 ACPT_CHANNEL=3
@boilerplate ApplicationCommandPermissionType :export :lower

"""
A choice of an [`ApplicationCommandOption`](@ref), also used for autocomplete results.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-object-application-command-option-choice-structure).
"""
struct ApplicationCommandOptionChoice
    name::String
    name_localizations::OptionalNullable{Dict{String, String}}
    value::OptionValue
end
@boilerplate ApplicationCommandOptionChoice :constructors :docs :lower :merge :mock
ApplicationCommandOptionChoice(p::Pair) = ApplicationCommandOptionChoice(; name=string(first(p)), value=last(p))

"""
A parameter of an [`ApplicationCommand`](@ref), or one of its subcommands.
Choices can be given as [`ApplicationCommandOptionChoice`](@ref)s or as `name => value` pairs.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-object-application-command-option-structure).
"""
struct ApplicationCommandOption
    type::ApplicationCommandOptionType
    name::String
    name_localizations::OptionalNullable{Dict{String, String}}
    description::String
    description_localizations::OptionalNullable{Dict{String, String}}
    required::Optional{Bool}
    choices::Optional{Vector{ApplicationCommandOptionChoice}}
    options::Optional{Vector{ApplicationCommandOption}}
    channel_types::Optional{Vector{ChannelType}}
    min_value::Optional{OptionValue}
    max_value::Optional{OptionValue}
    min_length::Optional{Int}
    max_length::Optional{Int}
    autocomplete::Optional{Bool}
end
@boilerplate ApplicationCommandOption :constructors :docs :lower :merge
# An option can contain options, so it can't be mocked field by field.
function mock(::Type{ApplicationCommandOption}; kwargs...)
    return ApplicationCommandOption(; type=OPT_STRING, name=randstring(), description=randstring())
end

"""
An application command: a slash command (`ACT_CHAT_INPUT`), a user or message context menu
command, or an Activity's entry point.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-object).
"""
struct ApplicationCommand
    id::Snowflake
    type::Optional{ApplicationCommandType}
    application_id::Snowflake
    guild_id::Optional{Snowflake}
    name::String
    name_localizations::OptionalNullable{Dict{String, String}}
    description::String
    description_localizations::OptionalNullable{Dict{String, String}}
    options::Optional{Vector{ApplicationCommandOption}}
    default_member_permissions::OptionalNullable{Permissions}
    dm_permission::Optional{Bool}
    nsfw::Optional{Bool}
    integration_types::Optional{Vector{Int}}
    contexts::OptionalNullable{Vector{InteractionContextType}}
    version::Optional{Snowflake}
    handler::Optional{Int}
end
@boilerplate ApplicationCommand :constructors :docs :lower :merge :mock

"""
Whether a role, user or channel can use an [`ApplicationCommand`](@ref).
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-permissions-object-application-command-permissions-structure).
"""
struct ApplicationCommandPermission
    id::Snowflake
    type::ApplicationCommandPermissionType
    permission::Bool
end
@boilerplate ApplicationCommandPermission :constructors :docs :lower :merge :mock

"""
The permissions of an [`ApplicationCommand`](@ref) (or, when `id` is the application's ID,
of all its commands) in a guild.
More details [here](https://discord.com/developers/docs/interactions/application-commands#application-command-permissions-object-guild-application-command-permissions-structure).
"""
struct GuildApplicationCommandPermissions
    id::Snowflake
    application_id::Snowflake
    guild_id::Snowflake
    permissions::Vector{ApplicationCommandPermission}
end
@boilerplate GuildApplicationCommandPermissions :constructors :docs :lower :merge :mock
