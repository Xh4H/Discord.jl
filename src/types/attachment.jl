"""
A [`Message`](@ref) attachment.
More details [here](https://discordapp.com/developers/docs/resources/channel#attachment-object).
"""
struct Attachment
    id::Snowflake
    filename::String
    size::Int
    url::String
    proxy_url::String
    height::OptionalNullable{Int}
    width::OptionalNullable{Int}
end
@boilerplate Attachment :constructors :docs :lower :merge :mock
