export Reaction,
    ReactionCountDetails

"""
The counts of normal and super reactions of a [`Reaction`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#reaction-count-details-object).
"""
struct ReactionCountDetails
    burst::Int
    normal::Int
end
@boilerplate ReactionCountDetails :constructors :docs :lower :merge :mock

"""
A [`Message`](@ref) reaction.
More details [here](https://discord.com/developers/docs/resources/message#reaction-object).
"""
struct Reaction
    count::Int
    count_details::Optional{ReactionCountDetails}
    me::Bool
    me_burst::Optional{Bool}
    emoji::Emoji
    burst_colors::Optional{Vector{String}}
end
@boilerplate Reaction :constructors :docs :lower :merge :mock
