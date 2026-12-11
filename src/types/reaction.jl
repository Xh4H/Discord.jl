export Reaction,
    ReactionCountDetails,
    ReactionType

"""
Whether a reaction is a normal one or a super reaction.
More details [here](https://discord.com/developers/docs/resources/message#get-reactions-reaction-types).
"""
@enum ReactionType RT_NORMAL=0 RT_BURST=1
@boilerplate ReactionType :export :lower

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
