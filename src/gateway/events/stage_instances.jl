export StageInstanceCreate,
    StageInstanceUpdate,
    StageInstanceDelete

"""
Sent when a [`StageInstance`](@ref) is created, i.e. a Stage goes live.
"""
struct StageInstanceCreate <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceCreate :docs :mock :wrapper

"""
Sent when a [`StageInstance`](@ref) is updated.
"""
struct StageInstanceUpdate <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceUpdate :docs :mock :wrapper

"""
Sent when a [`StageInstance`](@ref) is deleted, i.e. a Stage is closed.
"""
struct StageInstanceDelete <: AbstractEvent
    stage::StageInstance
end
@boilerplate StageInstanceDelete :docs :mock :wrapper
