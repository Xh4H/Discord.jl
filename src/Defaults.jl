module Defaults

export handler_cached,
    mandatory

using Discord
using Discord: logkws, withsem, snowflake, sameemoji, isthread
using Setfield

function mandatory(c::Client, e::Ready)
    @info "Logged in as $(e.user.username)" logkws(c)...

    # The session ID and resume URL are stored by the gateway itself.
    c.state.v = e.v
    c.state.user = e.user
    haskey(e.application, :id) && (c.application_id = snowflake(e.application[:id]))

    c.use_cache || return

    foreach(ch -> put!(c.state, ch), coalesce(e.private_channels, DiscordChannel[]))
    for  g in e.guilds
        # Don't use put! normally here because these guilds are unavailable.
        if !haskey(c.state.guilds, g.id)
            c.state.guilds[g.id] = g
        end
    end
end
mandatory(c::Client, e::Resumed) = @info "Resumed the session" logkws(c)...

handler(c::Client, e::Union{ChannelCreate, ChannelUpdate}) = put!(c.state, e.channel)
handler(c::Client, e::Union{GuildCreate, GuildUpdate}) = put!(c.state, e.guild)
handler(c::Client, e::GuildEmojisUpdate) = put!(c.state, e.emojis; guild=e.guild_id)
handler(c::Client, e::GuildMemberAdd) = put!(c.state, e.member; guild=e.guild_id)
handler(c::Client, e::Union{ThreadCreate, ThreadUpdate}) = put!(c.state, e.channel)

function handler(c::Client, e::GuildMembersChunk)
    put!(c.state, e.members; guild=e.guild_id)
    foreach(p -> put!(c.state, p; guild=e.guild_id), coalesce(e.presences, Presence[]))
end

function handler(c::Client, e::ThreadListSync)
    # Threads of the synced channels that aren't listed anymore are archived.
    synced = coalesce(e.channel_ids, nothing)
    for (id, ch) in collect(c.state.channels)
        isthread(ch) && ch.guild_id == e.guild_id || continue
        if synced === nothing || coalesce(ch.parent_id, nothing) in synced
            delete!(c.state.channels, id)
        end
    end
    put!(c.state, e.threads; guild=e.guild_id)
end

handler(c::Client, e::ThreadDelete) = delete!(c.state.channels, e.channel.id)

function handler(c::Client, e::GuildStickersUpdate)
    g = get(c.state.guilds, e.guild_id, nothing)
    g isa Guild && (c.state.guilds[e.guild_id] = @set g.stickers = e.stickers)
end
handler(c::Client, e::Union{MessageCreate, MessageUpdate}) = put!(c.state, e.message)
handler(c::Client, e::PresenceUpdate) = put!(c.state, e.presence)
handler(c::Client, e::UserUpdate) = put!(c.state, e.user)

function handler(c::Client, e::ChannelPinsUpdate)
    haskey(c.state.channels, e.channel_id) || return

    ch = c.state.channels[e.channel_id]

    if !ismissing(e.last_pin_timestamp)
        c.state.channels[ch.id] = @set ch.last_pin_timestamp = e.last_pin_timestamp
    end
end

function handler(c::Client, e::Union{GuildIntegrationsUpdate, GuildBanRemove})
    touch(c.state.guilds, e.guild_id)
end

function handler(c::Client, e::MessageDelete)
    delete!(c.state.messages, e.id)
    touch(c.state.channels, e.channel_id)
    touch(c.state.guilds, e.guild_id)
end

function handler(c::Client, e::ChannelDelete)
    delete!(c.state.channels, e.channel.id)

    g = ismissing(e.channel.guild_id) ? nothing : get(c.state.guilds, e.channel.guild_id, nothing)
    g isa Guild && delete!(g.djl_channels, e.channel.id)
end

function handler(c::Client, e::GuildDelete)
    delete!(c.state.guilds, e.guild.id)
    delete!(c.state.members, e.guild.id)
    delete!(c.state.presences, e.guild.id)

    if e.guild isa Guild && !ismissing(e.guild.channels)
        for channel in map(ch -> ch.id, e.guild.channels)
            delete!(c.state.channels, channel)
        end
    end
end

function handler(c::Client, e::GuildMemberUpdate)
    if haskey(c.state.guilds, e.guild_id)
        g = c.state.guilds[e.guild_id]
        g isa Guild && push!(g.djl_users, e.user.id)
    end

    haskey(c.state.members, e.guild_id) || return
    haskey(c.state.members[e.guild_id], e.user.id) || return

    # Fields that the event doesn't have are kept.
    ms = c.state.members[e.guild_id]
    fields = filter(f -> f !== :guild_id && hasfield(Member, f), fieldnames(GuildMemberUpdate))
    kwargs = (f => getfield(e, f) for f in fields if !ismissing(getfield(e, f)))
    ms[e.user.id] = merge(ms[e.user.id], Member(; kwargs...))

    put!(c.state, e.user)
end

function handler(c::Client, e::GuildMemberRemove)
    ismissing(e.user) && return

    if haskey(c.state.members, e.guild_id)
        delete!(c.state.members[e.guild_id], e.user.id)
    end

    if haskey(c.state.guilds, e.guild_id)
        delete!(c.state.guilds[e.guild_id].djl_users, e.user.id)
    end
end

function handler(c::Client, e::Union{GuildRoleCreate, GuildRoleUpdate})
    put!(c.state, e.role; guild=e.guild_id)
end

function handler(c::Client, e::GuildRoleDelete)
    haskey(c.state.guilds, e.guild_id) || return
    c.state.guilds[e.guild_id] isa Guild || return

    rs = c.state.guilds[e.guild_id].roles
    ismissing(rs) && return

    idx = findfirst(r -> r.id == e.role_id, rs)
    idx === nothing || deleteat!(rs, idx)
end

function handler(c::Client, e::MessageDeleteBulk)
    foreach(id -> delete!(c.state.messages, id), e.ids)
    touch(c.state.channels, e.channel_id)
    touch(c.state.guilds, e.guild_id)
end

function handler(c::Client, e::MessageReactionAdd)
    put!(c.state, e.emoji; message=e.message_id, user=e.user_id)
    touch(c.state.channels, e.channel_id)
    touch(c.state.guilds, e.guild_id)
    touch(c.state.users, e.user_id)
    haskey(c.state.members, e.guild_id) && touch(c.state.members[e.guild_id], e.user_id)
end

function handler(c::Client, e::MessageReactionRemove)
    withsem(c.state.sem) do
        haskey(c.state.messages, e.message_id) || return
        ismissing(c.state.messages[e.message_id].reactions) && return

        rs = c.state.messages[e.message_id].reactions
        idx = findfirst(r -> sameemoji(r.emoji, e.emoji), rs)

        if idx !== nothing
            if rs[idx].count == 1
                deleteat!(rs, idx)
            else
                r = rs[idx]
                r = @set r.count -= 1
                r = @set r.me &= ismissing(c.state.user) || c.state.user.id != e.user_id
                rs[idx] = r
            end
        end
    end

    touch(c.state.channels, e.channel_id)
    touch(c.state.guilds, e.guild_id)
    touch(c.state.users, e.user_id)
    haskey(c.state.members, e.guild_id) && touch(c.state.members[e.guild_id], e.user_id)
end

function handler(c::Client, e::MessageReactionRemoveAll)
    haskey(c.state.messages, e.message_id) || return
    ismissing(c.state.messages[e.message_id].reactions) && return

    withsem(c.state.sem) do
        empty!(c.state.messages[e.message_id].reactions)
    end

    touch(c.state.channels, e.channel_id)
    touch(c.state.guilds, e.guild_id)
end

function handler(c::Client, e::MessageReactionRemoveEmoji)
    withsem(c.state.sem) do
        m = get(c.state.messages, e.message_id, nothing)
        (m === nothing || ismissing(m.reactions)) && return
        filter!(r -> !sameemoji(r.emoji, e.emoji), m.reactions)
    end
end

function handler(c::Client, e::GuildBanAdd)
    if haskey(c.state.members, e.guild_id)
        delete!(c.state.members[e.guild_id], e.user.id)
    end

    if haskey(c.state.guilds, e.guild_id)
        delete!(c.state.guilds[e.guild_id].djl_users, e.user.id)
    end
end

# For each handler, define an identical method for handler_cached
# which only runs when the client has its cache enabled.
for T in map(m -> m.sig.types[3], methods(handler))
    @eval handler_cached(c::Client, e::$T) = c.use_cache && handler(c, e)
end

end
