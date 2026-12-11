export StageInstanceCreate,
    StageInstanceUpdate,
    StageInstanceDelete

"""
Sent when a [`StageInstance`](@ref) is created, i.e. a Stage goes live.
"""
struct StageInstanceCreate <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceCreate :docs :mock
StageInstanceCreate(; kwargs...) = StageInstanceCreate(StageInstance(; kwargs...))
StageInstanceCreate(d::Dict{Symbol, Any}) = StageInstanceCreate(; d...)

"""
Sent when a [`StageInstance`](@ref) is updated.
"""
struct StageInstanceUpdate <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceUpdate :docs :mock
StageInstanceUpdate(; kwargs...) = StageInstanceUpdate(StageInstance(; kwargs...))
StageInstanceUpdate(d::Dict{Symbol, Any}) = StageInstanceUpdate(; d...)

"""
Sent when a [`StageInstance`](@ref) is deleted, i.e. a Stage is closed.
"""
struct StageInstanceDelete <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceDelete :docs :mock
StageInstanceDelete(; kwargs...) = StageInstanceDelete(StageInstance(; kwargs...))
StageInstanceDelete(d::Dict{Symbol, Any}) = StageInstanceDelete(; d...)
