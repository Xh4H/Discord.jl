export Presence,
    ClientStatus

const PRESENCE_STATUSES = ["idle", "dnd", "online", "offline", "invisible"]

"""
A [`User`](@ref)'s status sent in a [`Presence`](@ref). Available values are `PS_IDLE`,
`PS_DND`, `PS_ONLINE`, `PS_OFFLINE` and `PS_INVISIBLE` (which can only be sent).
More details [here](https://discord.com/developers/docs/events/gateway-events#update-presence-status-types).
"""
@enum PresenceStatus PS_IDLE PS_DND PS_ONLINE PS_OFFLINE PS_INVISIBLE PS_UNKNOWN
@boilerplate PresenceStatus :export

function PresenceStatus(x::AbstractString)
    i = findfirst(isequal(x), PRESENCE_STATUSES)
    return i === nothing ? PS_UNKNOWN : PresenceStatus(i - 1)
end

Base.string(x::PresenceStatus) = x === PS_UNKNOWN ? "" : PRESENCE_STATUSES[Int(x) + 1]
JSON.lower(x::PresenceStatus) = string(x)
@jsonenum PresenceStatus

"""
A [`User`](@ref)'s status on each platform.
More details [here](https://discord.com/developers/docs/events/gateway-events#client-status-object).
"""
struct ClientStatus
    desktop::Optional{String}
    mobile::Optional{String}
    web::Optional{String}
    vr::Optional{String}
end
@boilerplate ClientStatus :constructors :docs :lower :merge :mock

"""
A [`User`](@ref)'s presence. The `user` only has its `id` set.
More details [here](https://discord.com/developers/docs/events/gateway-events#presence-update).
"""
struct Presence
    user::User
    guild_id::Optional{Snowflake}
    status::PresenceStatus
    activities::Vector{Activity}
    client_status::Optional{ClientStatus}
end
@boilerplate Presence :constructors :docs :lower :merge :mock
