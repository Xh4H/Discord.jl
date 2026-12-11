export get_guild_audit_log

"""
    get_guild_audit_log(c::Client, guild::Integer; kwargs...) -> AuditLog

Get a [`Guild`](@ref)'s [`AuditLog`](@ref).
More details [here](https://discord.com/developers/docs/resources/audit-log#get-guild-audit-log).
"""
@endpoint AuditLog GET get_guild_audit_log(guild) "/guilds/$guild/audit-logs"
