export Member

"""
A [`Guild`](@ref) member.
More details [here](https://discord.com/developers/docs/resources/guild#guild-member-object).
"""
struct Member
    user::Optional{User}
    nick::OptionalNullable{String}
    avatar::OptionalNullable{String}
    banner::OptionalNullable{String}
    roles::Vector{Snowflake}
    joined_at::OptionalNullable{DateTime}  # Missing in some partial members, null for guests.
    premium_since::OptionalNullable{DateTime}
    deaf::Optional{Bool}  # Missing in resolved interaction data.
    mute::Optional{Bool}
    flags::Optional{Int}
    pending::Optional{Bool}
    permissions::Optional{Permissions}  # Only in interactions.
    communication_disabled_until::OptionalNullable{DateTime}
    avatar_decoration_data::OptionalNullable{AvatarDecorationData}
    collectibles::OptionalNullable{Dict{Symbol, Any}}
end
@boilerplate Member :constructors :docs :lower :merge :mock
