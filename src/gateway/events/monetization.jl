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
@boilerplate EntitlementCreate :docs :mock :wrapper

"""
Sent when an [`Entitlement`](@ref) is updated, e.g. when a subscription renews.
"""
struct EntitlementUpdate <: AbstractEvent
    entitlement::Entitlement
end
@boilerplate EntitlementUpdate :docs :mock :wrapper

"""
Sent when an [`Entitlement`](@ref) is deleted, e.g. when it is refunded.
"""
struct EntitlementDelete <: AbstractEvent
    entitlement::Entitlement
end
@boilerplate EntitlementDelete :docs :mock :wrapper

"""
Sent when a [`Subscription`](@ref) is created.
"""
struct SubscriptionCreate <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionCreate :docs :mock :wrapper

"""
Sent when a [`Subscription`](@ref) is updated.
"""
struct SubscriptionUpdate <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionUpdate :docs :mock :wrapper

"""
Sent when a [`Subscription`](@ref) is deleted.
"""
struct SubscriptionDelete <: AbstractEvent
    subscription::Subscription
end
@boilerplate SubscriptionDelete :docs :mock :wrapper
