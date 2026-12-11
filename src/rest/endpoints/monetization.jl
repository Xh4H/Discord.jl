export list_skus,
    list_entitlements,
    get_entitlement,
    consume_entitlement,
    create_test_entitlement,
    delete_test_entitlement,
    list_sku_subscriptions,
    get_sku_subscription

"""
    list_skus(c::Client) -> Vector{SKU}

List the [`SKU`](@ref)s of the application.
"""
@endpoint Vector{SKU} GET list_skus() "/applications/$(application_id(c))/skus"

"""
    list_entitlements(c::Client; kwargs...) -> Vector{Entitlement}

List the [`Entitlement`](@ref)s of the application, filtered with `user_id`, `sku_ids`, `guild_id`,
`exclude_ended` or `exclude_deleted`, and paginated with `before`, `after` and `limit`.
More details [here](https://discord.com/developers/docs/resources/entitlement#list-entitlements).
"""
@endpoint(Vector{Entitlement}, GET, list_entitlements(),
    "/applications/$(application_id(c))/entitlements")

"""
    get_entitlement(c::Client, entitlement::Integer) -> Entitlement

Get an [`Entitlement`](@ref).
"""
@endpoint(Entitlement, GET, get_entitlement(entitlement),
    "/applications/$(application_id(c))/entitlements/$entitlement")

"""
    consume_entitlement(c::Client, entitlement::Integer)

Mark an [`Entitlement`](@ref) of a consumable [`SKU`](@ref) as used.
"""
@endpoint(Nothing, POST, consume_entitlement(entitlement),
    "/applications/$(application_id(c))/entitlements/$entitlement/consume")

"""
    create_test_entitlement(c::Client; kwargs...) -> Entitlement

Create a test [`Entitlement`](@ref) for an [`SKU`](@ref), with `sku_id`, `owner_id` and `owner_type`
(1 for a guild, 2 for a user).
"""
@endpoint(Entitlement, POST, create_test_entitlement(),
    "/applications/$(application_id(c))/entitlements")

"""
    delete_test_entitlement(c::Client, entitlement::Integer)

Delete a test [`Entitlement`](@ref).
"""
@endpoint(Nothing, DELETE, delete_test_entitlement(entitlement),
    "/applications/$(application_id(c))/entitlements/$entitlement")

"""
    list_sku_subscriptions(c::Client, sku::Integer; kwargs...) -> Vector{Subscription}

List the [`Subscription`](@ref)s to an [`SKU`](@ref), for a `user_id`, paginated with
`before`, `after` and `limit`.
"""
@endpoint Vector{Subscription} GET list_sku_subscriptions(sku) "/skus/$sku/subscriptions"

"""
    get_sku_subscription(c::Client, sku::Integer, subscription::Integer) -> Subscription

Get a [`Subscription`](@ref).
"""
@endpoint(Subscription, GET, get_sku_subscription(sku, subscription),
    "/skus/$sku/subscriptions/$subscription")
