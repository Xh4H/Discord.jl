export IntegrationCreate,
    IntegrationUpdate,
    IntegrationDelete

"""
Sent when an [`Integration`](@ref) is created.
"""
struct IntegrationCreate <: AbstractEvent
    guild_id::Snowflake
    integration::Integration
end
@boilerplate IntegrationCreate :docs :mock
IntegrationCreate(d::Dict{Symbol, Any}) = IntegrationCreate(; d...)
IntegrationCreate(; guild_id, kwargs...) = IntegrationCreate(snowflake(guild_id), Integration(; kwargs...))

"""
Sent when an [`Integration`](@ref) is updated.
"""
struct IntegrationUpdate <: AbstractEvent
    guild_id::Snowflake
    integration::Integration
end
@boilerplate IntegrationUpdate :docs :mock
IntegrationUpdate(d::Dict{Symbol, Any}) = IntegrationUpdate(; d...)
IntegrationUpdate(; guild_id, kwargs...) = IntegrationUpdate(snowflake(guild_id), Integration(; kwargs...))

"""
Sent when an [`Integration`](@ref) is deleted.
"""
struct IntegrationDelete <: AbstractEvent
    id::Snowflake
    guild_id::Snowflake
    application_id::Optional{Snowflake}
end
@boilerplate IntegrationDelete :constructors :docs :mock
