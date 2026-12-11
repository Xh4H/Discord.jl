export InteractionCreate,
    ApplicationCommandPermissionsUpdate

"""
Sent when a user uses an application command or a message component, submits a modal, or
types an option with autocomplete. Respond to the [`Interaction`](@ref) within 3 seconds.
"""
struct InteractionCreate <: AbstractEvent
    interaction::Interaction
end
@boilerplate InteractionCreate :docs :mock
InteractionCreate(; kwargs...) = InteractionCreate(Interaction(; kwargs...))
InteractionCreate(d::Dict{Symbol, Any}) = InteractionCreate(; d...)

"""
Sent when the permissions of an [`ApplicationCommand`](@ref) are updated.
"""
struct ApplicationCommandPermissionsUpdate <: AbstractEvent
    permissions::GuildApplicationCommandPermissions
end
@boilerplate ApplicationCommandPermissionsUpdate :docs :mock
function ApplicationCommandPermissionsUpdate(; kwargs...)
    return ApplicationCommandPermissionsUpdate(GuildApplicationCommandPermissions(; kwargs...))
end
ApplicationCommandPermissionsUpdate(d::Dict{Symbol, Any}) = ApplicationCommandPermissionsUpdate(; d...)
