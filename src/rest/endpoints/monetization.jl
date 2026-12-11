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
function list_skus(c::Client)
    return Response{Vector{SKU}}(c, :GET, "/applications/$(application_id(c))/skus")
end

"""
    list_entitlements(c::Client; kwargs...) -> Vector{Entitlement}

List the [`Entitlement`](@ref)s of the application, filtered with `user_id`, `sku_ids`, `guild_id`,
`exclude_ended` or `exclude_deleted`, and paginated with `before`, `after` and `limit`.
More details [here](https://discord.com/developers/docs/resources/entitlement#list-entitlements).
"""
function list_entitlements(c::Client; kwargs...)
    endpoint = "/applications/$(application_id(c))/entitlements"
    return Response{Vector{Entitlement}}(c, :GET, endpoint; kwargs...)
end

"""
    get_entitlement(c::Client, entitlement::Integer) -> Entitlement

Get an [`Entitlement`](@ref).
"""
function get_entitlement(c::Client, entitlement::Integer)
    endpoint = "/applications/$(application_id(c))/entitlements/$entitlement"
    return Response{Entitlement}(c, :GET, endpoint)
end

"""
    consume_entitlement(c::Client, entitlement::Integer)

Mark an [`Entitlement`](@ref) of a consumable [`SKU`](@ref) as used.
"""
function consume_entitlement(c::Client, entitlement::Integer)
    endpoint = "/applications/$(application_id(c))/entitlements/$entitlement/consume"
    return Response(c, :POST, endpoint)
end

"""
    create_test_entitlement(c::Client; kwargs...) -> Entitlement

Create a test [`Entitlement`](@ref) for an [`SKU`](@ref), with `sku_id`, `owner_id` and `owner_type`
(1 for a guild, 2 for a user).
"""
function create_test_entitlement(c::Client; kwargs...)
    endpoint = "/applications/$(application_id(c))/entitlements"
    return Response{Entitlement}(c, :POST, endpoint; body=kwargs)
end

"""
    delete_test_entitlement(c::Client, entitlement::Integer)

Delete a test [`Entitlement`](@ref).
"""
function delete_test_entitlement(c::Client, entitlement::Integer)
    endpoint = "/applications/$(application_id(c))/entitlements/$entitlement"
    return Response(c, :DELETE, endpoint)
end

"""
    list_sku_subscriptions(c::Client, sku::Integer; kwargs...) -> Vector{Subscription}

List the [`Subscription`](@ref)s to an [`SKU`](@ref), for a `user_id`, paginated with
`before`, `after` and `limit`.
"""
function list_sku_subscriptions(c::Client, sku::Integer; kwargs...)
    return Response{Vector{Subscription}}(c, :GET, "/skus/$sku/subscriptions"; kwargs...)
end

"""
    get_sku_subscription(c::Client, sku::Integer, subscription::Integer) -> Subscription

Get a [`Subscription`](@ref).
"""
function get_sku_subscription(c::Client, sku::Integer, subscription::Integer)
    return Response{Subscription}(c, :GET, "/skus/$sku/subscriptions/$subscription")
end
