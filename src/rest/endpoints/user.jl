export get_current_user,
    get_user,
    modify_current_user,
    get_current_user_guilds,
    leave_guild,
    create_dm

"""
    get_current_user(c::Client) -> User

Get the [`Client`](@ref) [`User`](@ref).
"""
@endpoint User GET get_current_user() "/users/@me"

"""
    get_user(c::Client, user::Integer) -> User

Get a [`User`](@ref).
"""
@endpoint User GET get_user(user) "/users/$user"

"""
    modify_current_user(c::Client; kwargs...) -> User

Modify the [`Client`](@ref) [`User`](@ref).
More details [here](https://discord.com/developers/docs/resources/user#modify-current-user).
"""
@endpoint User PATCH modify_current_user() "/users/@me"

"""
    get_user_guilds(c::Client; kwargs...) -> Vector{Guild}

Get a list of [`Guild`](@ref)s the [`Client`](@ref) [`User`](@ref) is a member of.
More details [here](https://discord.com/developers/docs/resources/user#get-current-user-guilds).
"""
@endpoint Vector{Guild} GET get_current_user_guilds() "/users/@me/guilds"

"""
    leave_guild(c::Client, guild::Integer)

Leave a [`Guild`](@ref).
"""
@endpoint Nothing DELETE leave_guild(guild) "/users/@me/guilds/$guild"

"""
    create_dm(c::Client; kwargs...) -> DiscordChannel

Create a DM [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/user#create-dm).
"""
@endpoint DiscordChannel POST create_dm() "/users/@me/channels"
