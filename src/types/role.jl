export Role,
    RoleTags,
    RoleColors

"""
What a [`Role`](@ref) is managed by, if anything.
More details [here](https://discord.com/developers/docs/topics/permissions#role-object-role-tags-structure).
"""
struct RoleTags
    bot_id::Optional{Snowflake}
    integration_id::Optional{Snowflake}
    premium_subscriber::Bool        # The guild's Booster role.
    subscription_listing_id::Optional{Snowflake}
    available_for_purchase::Bool
    guild_connections::Bool         # A linked role.
end
@boilerplate RoleTags :docs :merge :mock
# The flags are `null` when true, and absent when false.
function RoleTags(; kwargs...)
    opt(k) = haskey(kwargs, k) ? snowflake(kwargs[k]) : missing
    flag(k) = haskey(kwargs, k) && kwargs[k] !== false
    return RoleTags(
        opt(:bot_id), opt(:integration_id), flag(:premium_subscriber),
        opt(:subscription_listing_id), flag(:available_for_purchase), flag(:guild_connections),
    )
end
RoleTags(d::Dict{Symbol, Any}) = RoleTags(; d...)
RoleTags(x::RoleTags) = x
function JSON.lower(x::RoleTags)
    d = Dict{Symbol, Any}()
    for f in (:bot_id, :integration_id, :subscription_listing_id)
        ismissing(getfield(x, f)) || (d[f] = string(getfield(x, f)))
    end
    for f in (:premium_subscriber, :available_for_purchase, :guild_connections)
        getfield(x, f) && (d[f] = nothing)
    end
    return d
end

"""
The colors of a [`Role`](@ref): a secondary color makes a gradient, and a tertiary color a
holographic style.
More details [here](https://discord.com/developers/docs/topics/permissions#role-object-role-colors-object).
"""
struct RoleColors
    primary_color::Int
    secondary_color::OptionalNullable{Int}
    tertiary_color::OptionalNullable{Int}
end
@boilerplate RoleColors :constructors :docs :lower :merge :mock

"""
A [`User`](@ref) role.
More details [here](https://discord.com/developers/docs/topics/permissions#role-object).
"""
struct Role
    id::Snowflake
    name::String
    color::Optional{Int}  # These fields are missing in audit log entries and partial roles.
    colors::Optional{RoleColors}
    hoist::Optional{Bool}
    icon::OptionalNullable{String}
    unicode_emoji::OptionalNullable{String}
    position::Optional{Int}
    permissions::Optional{Permissions}
    managed::Optional{Bool}
    mentionable::Optional{Bool}
    tags::Optional{RoleTags}
    flags::Optional{Int}
end
@boilerplate Role :constructors :docs :lower :merge :mock
