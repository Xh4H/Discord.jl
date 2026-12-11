retrieve(c::Client, ::Type{Integration}, g::AbstractGuild) = get_guild_integrations(c, g.id)

delete(c::Client, i::Integration, g::AbstractGuild; kwargs...) = delete_guild_integration(c, g.id, i.id; kwargs...)
