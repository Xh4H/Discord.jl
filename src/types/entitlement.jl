export Entitlement,
    EntitlementType,
    Subscription,
    SubscriptionStatus

"""
How an [`Entitlement`](@ref) was obtained.
More details [here](https://discord.com/developers/docs/resources/entitlement#entitlement-object-entitlement-types).
"""
@enum EntitlementType begin
    ET_PURCHASE=1
    ET_PREMIUM_SUBSCRIPTION=2
    ET_DEVELOPER_GIFT=3
    ET_TEST_MODE_PURCHASE=4
    ET_FREE_PURCHASE=5
    ET_USER_GIFT=6
    ET_PREMIUM_PURCHASE=7
    ET_APPLICATION_SUBSCRIPTION=8
end
@boilerplate EntitlementType :export :lower

"""
Access of a [`User`](@ref) or [`Guild`](@ref) to a premium offering of the application.
More details [here](https://discord.com/developers/docs/resources/entitlement#entitlement-object).
"""
struct Entitlement
    id::Snowflake
    sku_id::Snowflake
    application_id::Snowflake
    user_id::Optional{Snowflake}
    type::EntitlementType
    deleted::Bool
    starts_at::OptionalNullable{DateTime}
    ends_at::OptionalNullable{DateTime}
    guild_id::Optional{Snowflake}
    consumed::Optional{Bool}
end
@boilerplate Entitlement :constructors :docs :lower :merge :mock

"""
The status of a [`Subscription`](@ref).
More details [here](https://discord.com/developers/docs/resources/subscription#subscription-statuses).
"""
@enum SubscriptionStatus SST_ACTIVE=0 SST_INACTIVE=1 SST_ENDING=2
@boilerplate SubscriptionStatus :export :lower

"""
A [`User`](@ref)'s subscription to the application's premium offerings.
More details [here](https://discord.com/developers/docs/resources/subscription#subscription-object).
"""
struct Subscription
    id::Snowflake
    user_id::Snowflake
    sku_ids::Vector{Snowflake}
    entitlement_ids::Vector{Snowflake}
    renewal_sku_ids::Nullable{Vector{Snowflake}}
    current_period_start::DateTime
    current_period_end::DateTime
    status::SubscriptionStatus
    canceled_at::Nullable{DateTime}
    country::Optional{String}
end
@boilerplate Subscription :constructors :docs :lower :merge :mock
