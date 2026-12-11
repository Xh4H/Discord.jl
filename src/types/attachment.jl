export Attachment

"""
A [`Message`](@ref) attachment.
More details [here](https://discord.com/developers/docs/resources/message#attachment-object).
"""
struct Attachment
    id::Snowflake
    filename::String
    title::Optional{String}
    description::Optional{String}
    content_type::Optional{String}
    size::Int
    url::String
    proxy_url::String
    height::OptionalNullable{Int}
    width::OptionalNullable{Int}
    placeholder::Optional{String}
    placeholder_version::Optional{Int}
    ephemeral::Optional{Bool}
    duration_secs::Optional{Float64}  # Voice messages.
    waveform::Optional{String}        # Voice messages, base64.
    flags::Optional{Int}
    clip_participants::Optional{Vector{User}}
    clip_created_at::Optional{DateTime}
    application::OptionalNullable{Dict{Symbol, Any}}
end
@boilerplate Attachment :constructors :docs :lower :merge :mock
