const DEFAULT_PRIORITY = 100

# Indicators for fallback handlers to run.
@enum FallbackReason FB_PREDICATE FB_PARSERS FB_ALLOWED FB_PERMISSIONS FB_COOLDOWN

# An event handler.
abstract type AbstractHandler{T<:AbstractEvent} end

# The event type that a handler accepts.
Base.eltype(::AbstractHandler{T}) where T = T

# Put and take a handler's results.
Base.put!(::AbstractHandler, ::Vector) = nothing
Base.take!(::AbstractHandler) = []

predicate(::AbstractHandler) = alwaystrue
handler(::AbstractHandler) = donothing
fallback(::AbstractHandler, ::FallbackReason) = donothing
priority(::AbstractHandler) = DEFAULT_PRIORITY
expiry(::AbstractHandler) = nothing
stopcond(::AbstractHandler) = alwaysfalse

# Update the handler's expiry.
dec!(::AbstractHandler) = nothing

# Check expiry and collection status.
isexpired(::AbstractHandler) = false
iscollecting(::AbstractHandler) = false

# Collect the handler's results.
results(::AbstractHandler) = []

# A generic event handler.
mutable struct Handler{T} <: AbstractHandler{T}
    predicate::Function
    handler::Function
    fallback::Function
    priority::Int
    remaining::Nullable{Int}
    expiry::Nullable{DateTime}
    stopcond::Function
    collect::Bool
    results::Vector{Any}
    chan::Channel{Vector{Any}}  # Receives the results once, when the handler expires.
    finished::Bool              # Whether the results were sent.

    function Handler{T}(
        predicate::Function,
        handler::Function,
        fallback::Function,
        priority::Int,
        remaining::Nullable{Int},
        expiry::Union{DateTime, Period, Nothing},
        stopcond::Nullable{Function},
        collect::Bool,
    ) where T <: AbstractEvent
        expiry = expiry isa Period ? now() + expiry : expiry
        return new{T}(
            predicate, handler, fallback, priority, remaining, expiry,
            something(stopcond, alwaysfalse), collect, [], Channel{Vector{Any}}(1), false,
        )
    end
end

predicate(h::Handler) = h.predicate
handler(h::Handler) = h.handler
fallback(h::Handler, ::FallbackReason) = h.fallback
priority(h::Handler) = h.priority
expiry(h::Handler) = h.expiry
stopcond(h::Handler) = h.stopcond
dec!(h::Handler) = h.remaining isa Int && (h.remaining -= 1)
iscollecting(h::Handler) = h.collect
results(h::Handler) = h.results

# Send the results to whoever waits for them. Only the first call does anything.
function Base.put!(h::Handler, v::Vector)
    h.finished && return
    h.finished = true
    put!(h.chan, v)
    return
end

function isexpired(h::Handler)
    return if h.remaining isa Int && h.remaining <= 0
        true
    elseif h.expiry isa DateTime && now() > h.expiry
        true
    else
        try
            h.stopcond(results(h)) === true
        catch e
            @warn "Handler expiry function threw an exception" exception=(e, catch_backtrace())
            false
        end
    end
end

# Wait until the handler expires, and return its results.
function Base.take!(h::Handler)
    iscollecting(h) || return []
    # Nothing happens when a timeout passes, so a timer sends the results.
    timer = if h.expiry isa DateTime
        delay = max(0, Dates.value(h.expiry - now())) / 1000
        Timer(_ -> put!(h, results(h)), delay)
    else
        nothing
    end
    isexpired(h) && put!(h, results(h))
    try
        return take!(h.chan)
    finally
        timer === nothing || close(timer)
    end
end
