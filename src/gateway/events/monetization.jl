export EntitlementCreate,
    EntitlementUpdate,
    EntitlementDelete,
    SubscriptionCreate,
    SubscriptionUpdate,
    SubscriptionDelete

"""
Sent when an [`Entitlement`](@ref) is created, e.g. when a user buys an SKU.
"""
struct EntitlementCreate <: AbstractEvent
    entitlement::Entitlement
end
@boilerplate EntitlementCreate :docs :mock
EntitlementCreate(; kwargs...) = EntitlementCreate(Entitlement(; kwargs...))
EntitlementCreate(d::Dict{Symbol, Any}) = EntitlementCreate(; d...)

"""
Sent when an [`Entitlement`](@ref) is updated, e.g. when a subscription renews.
"""
struct EntitlementUpdate <: AbstractEvent
    entitlement::Entitlement
end
@boilerplate EntitlementUpdate :docs :mock
EntitlementUpdate(; kwargs...) = EntitlementUpdate(Entitlement(; kwargs...))
EntitlementUpdate(d::Dict{Symbol, Any}) = EntitlementUpdate(; d...)

"""
Sent when an [`Entitlement`](@ref) is deleted, e.g. when it is refunded.
"""
struct EntitlementDelete <: AbstractEvent
    entitlement::Entitlement
end
@boilerplate EntitlementDelete :docs :mock
EntitlementDelete(; kwargs...) = EntitlementDelete(Entitlement(; kwargs...))
EntitlementDelete(d::Dict{Symbol, Any}) = EntitlementDelete(; d...)

"""
Sent when a [`Subscription`](@ref) is created.
"""
struct SubscriptionCreate <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionCreate :docs :mock
SubscriptionCreate(; kwargs...) = SubscriptionCreate(Subscription(; kwargs...))
SubscriptionCreate(d::Dict{Symbol, Any}) = SubscriptionCreate(; d...)

"""
Sent when a [`Subscription`](@ref) is updated.
"""
struct SubscriptionUpdate <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionUpdate :docs :mock
SubscriptionUpdate(; kwargs...) = SubscriptionUpdate(Subscription(; kwargs...))
SubscriptionUpdate(d::Dict{Symbol, Any}) = SubscriptionUpdate(; d...)

"""
Sent when a [`Subscription`](@ref) is deleted.
"""
struct SubscriptionDelete <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionDelete :docs :mock
SubscriptionDelete(; kwargs...) = SubscriptionDelete(Subscription(; kwargs...))
SubscriptionDelete(d::Dict{Symbol, Any}) = SubscriptionDelete(; d...)
