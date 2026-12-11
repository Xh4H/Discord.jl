export Ban

"""
A [`User`](@ref) ban.
More details [here](https://discord.com/developers/docs/resources/guild#ban-object).
"""
struct Ban
    reason::Nullable{String}
    user::User
end
@boilerplate Ban :constructors :docs :lower :merge :mock
