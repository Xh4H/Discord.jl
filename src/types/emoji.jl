export Emoji

"""
An emoji.
More details [here](https://discord.com/developers/docs/resources/emoji#emoji-object).
"""
struct Emoji
    id::OptionalNullable{Snowflake}  # Unicode emojis have no ID.
    name::Nullable{String}  # Null for deleted custom emojis in reactions.
    roles::Optional{Vector{Snowflake}}
    user::Optional{User}
    require_colons::Optional{Bool}
    managed::Optional{Bool}
    animated::Optional{Bool}
    available::Optional{Bool}
end
@boilerplate Emoji :constructors :docs :lower :merge :mock
# A Unicode emoji, e.g. for a button: Emoji("🔥").
Emoji(name::AbstractString) = Emoji(; id=nothing, name=name)

# Whether an emoji is a Unicode emoji rather than a custom one.
isunicode(e::Emoji) = e.id === nothing || ismissing(e.id)
