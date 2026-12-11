export Webhook

"""
A Webhook.
More details [here](https://discord.com/developers/docs/resources/webhook#webhook-object).
"""
struct Webhook
    id::Snowflake
    type::Optional{Int}  # 1: incoming, 2: channel follower, 3: application.
    guild_id::OptionalNullable{Snowflake}
    channel_id::Nullable{Snowflake}
    user::Optional{User}
    name::Nullable{String}
    avatar::Nullable{String}
    token::Optional{String}  # Missing in audit log entries.
    application_id::OptionalNullable{Snowflake}
    source_guild::Optional{Guild}
    source_channel::Optional{Dict{Symbol, Any}}  # Partial: ID and name only.
    url::Optional{String}
end
@boilerplate Webhook :constructors :docs :lower :merge :mock
