export Resumed

"""
Sent when a [`Client`](@ref) resumes its connection, after all missed events have been
replayed.
"""
struct Resumed <: AbstractEvent end
@boilerplate Resumed :mock
Resumed(::Union{Nothing, AbstractDict}) = Resumed()
