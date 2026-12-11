retrieve(c::Client, ::Type{Guild}, guild::Integer; kwargs...) = get_guild(c, guild; kwargs...)
retrieve(c::Client, ::Type{Guild}; kwargs...) = get_current_user_guilds(c; kwargs...)

update(c::Client, g::AbstractGuild; kwargs...) = modify_guild(c, g.id; kwargs...)
