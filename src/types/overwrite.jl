export Overwrite

"""
An [`Overwrite`](@ref)'s type.
More details [here](https://discord.com/developers/docs/resources/channel#overwrite-object).
"""
@enum OverwriteType OT_ROLE=0 OT_MEMBER=1
@boilerplate OverwriteType :export :lower

"""
A permission overwrite.
More details [here](https://discord.com/developers/docs/resources/channel#overwrite-object).
"""
struct Overwrite
    id::Snowflake
    type::OverwriteType
    allow::Permissions
    deny::Permissions
end
@boilerplate Overwrite :constructors :docs :lower :merge :mock
