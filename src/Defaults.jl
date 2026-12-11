module Defaults

export handler_cached,
    mandatory

using Discord
using Discord: cache!, insert_or_update!, isthread, logkws, sameemoji, snowflake
using Setfield

function mandatory(c::Client, e::Ready)
    @info "Logged in as $(e.user.username)" logkws(c)...

    # The session ID and resume URL are stored by the gateway itself.
    c.state.v = e.v
    c.state.user = e.user
    haskey(e.application, :id) && (c.application_id = snowflake(e.application[:id]))

    c.use_cache || return

    foreach(ch -> put!(c.state, ch), coalesce(e.private_channels, DiscordChannel[]))
    for g in e.guilds
        # Don't use put! normally here because these guilds are unavailable.
        if !haskey(c.state.guilds, g.id)
            c.state.guilds[g.id] = g
        end
    end
end
mandatory(c::Client, e::Resumed) = @info "Resumed the session" logkws(c)...

# Helpers.

# A cached guild, if it's a full one (not unavailable).
function cached_guild(c::Client, guild)
    g = ismissing(guild) ? nothing : get(c.state.guilds, guild, nothing)
    return g isa Guild ? g : nothing
end

# Mark cached values as used, for caches that evict unused values.
function touch_ids(c::Client; guild=missing, channel=missing, user=missing)
    touch(c.state.guilds, guild)
    touch(c.state.channels, channel)
    ismissing(user) && return
    touch(c.state.users, user)
    ismissing(guild) || !haskey(c.state.members, guild) || touch(c.state.members[guild], user)
end

# Forget that a user is a member of a guild.
function remove_member!(c::Client, guild::Snowflake, user::Snowflake)
    haskey(c.state.members, guild) && delete!(c.state.members[guild], user)
    g = cached_guild(c, guild)
    g === nothing || delete!(g.djl_users, user)
end

# Insert or update (or with `remove`, delete) an element of a list field of a cached guild.
function update_guild_list!(c::Client, guild, field::Symbol, x; key=x -> x.id, remove::Bool=false)
    g = cached_guild(c, guild)
    g === nothing && return
    xs = getfield(g, field)
    if remove
        ismissing(xs) || filter!(y -> key(y) != key(x), xs)
    elseif ismissing(xs)
        c.state.guilds[g.id] = Setfield.set(g, Setfield.PropertyLens{field}(), [x])
    else
        insert_or_update!(xs, key(x), x; key=key)
    end
    return
end

# Replace a list field of a cached guild.
function set_guild_list!(c::Client, guild, field::Symbol, xs)
    g = cached_guild(c, guild)
    g === nothing || (c.state.guilds[g.id] = Setfield.set(g, Setfield.PropertyLens{field}(), xs))
    return
end

# Guilds.

handler(c::Client, e::Union{GuildCreate, GuildUpdate}) = cache!(c.state, e.guild)
handler(c::Client, e::GuildEmojisUpdate) = put!(c.state, e.emojis; guild=e.guild_id)
handler(c::Client, e::GuildStickersUpdate) = set_guild_list!(c, e.guild_id, :stickers, e.stickers)
handler(c::Client, e::Union{GuildIntegrationsUpdate, GuildBanRemove}) = touch_ids(c; guild=e.guild_id)

function handler(c::Client, e::GuildDelete)
    if coalesce(e.guild.unavailable, false) === true
        # An outage: the guild comes back with a GUILD_CREATE. Keep what we know.
        g = cached_guild(c, e.guild.id)
        g === nothing || (c.state.guilds[g.id] = @set g.unavailable = true)
        return
    end

    # The bot left the guild, or was removed from it. Its channels and threads go too.
    filter!(p -> coalesce(p.second.guild_id, nothing) != e.guild.id, c.state.channels)
    delete!(c.state.guilds, e.guild.id)
    delete!(c.state.members, e.guild.id)
    delete!(c.state.presences, e.guild.id)
end

handler(c::Client, e::Union{GuildRoleCreate, GuildRoleUpdate}) = put!(c.state, e.role; guild=e.guild_id)
function handler(c::Client, e::GuildRoleDelete)
    g = cached_guild(c, e.guild_id)
    g === nothing || ismissing(g.roles) || filter!(r -> r.id != e.role_id, g.roles)
end

# Members.

handler(c::Client, e::GuildMemberAdd) = put!(c.state, e.member; guild=e.guild_id)
handler(c::Client, e::Union{GuildMemberRemove, GuildBanAdd}) = remove_member!(c, e.guild_id, e.user.id)

function handler(c::Client, e::GuildMembersChunk)
    put!(c.state, e.members; guild=e.guild_id)
    foreach(p -> put!(c.state, p; guild=e.guild_id), coalesce(e.presences, Presence[]))
end

function handler(c::Client, e::GuildMemberUpdate)
    g = cached_guild(c, e.guild_id)
    g === nothing || push!(g.djl_users, e.user.id)

    haskey(c.state.members, e.guild_id) || return
    haskey(c.state.members[e.guild_id], e.user.id) || return

    # Fields that the event doesn't have are kept.
    ms = c.state.members[e.guild_id]
    fields = filter(f -> f !== :guild_id && hasfield(Member, f), fieldnames(GuildMemberUpdate))
    kwargs = (f => getfield(e, f) for f in fields if !ismissing(getfield(e, f)))
    ms[e.user.id] = merge(ms[e.user.id], Member(; kwargs...))

    put!(c.state, e.user)
end

handler(c::Client, e::PresenceUpdate) = put!(c.state, e.presence)
handler(c::Client, e::UserUpdate) = put!(c.state, e.user)

# Channels and threads.

handler(c::Client, e::Union{ChannelCreate, ChannelUpdate}) = put!(c.state, e.channel)
handler(c::Client, e::Union{ThreadCreate, ThreadUpdate}) = put!(c.state, e.channel)
handler(c::Client, e::ThreadDelete) = delete!(c.state.channels, e.channel.id)

function handler(c::Client, e::ChannelDelete)
    delete!(c.state.channels, e.channel.id)
    g = cached_guild(c, e.channel.guild_id)
    g === nothing || delete!(g.djl_channels, e.channel.id)
end

function handler(c::Client, e::ChannelPinsUpdate)
    ch = get(c.state.channels, e.channel_id, nothing)
    (ch === nothing || ismissing(e.last_pin_timestamp)) && return
    c.state.channels[ch.id] = @set ch.last_pin_timestamp = e.last_pin_timestamp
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

# Messages and reactions.

handler(c::Client, e::Union{MessageCreate, MessageUpdate}) = put!(c.state, e.message)

function handler(c::Client, e::MessageDelete)
    delete!(c.state.messages, e.id)
    touch_ids(c; guild=e.guild_id, channel=e.channel_id)
end

function handler(c::Client, e::MessageDeleteBulk)
    foreach(id -> delete!(c.state.messages, id), e.ids)
    touch_ids(c; guild=e.guild_id, channel=e.channel_id)
end

function handler(c::Client, e::MessageReactionAdd)
    put!(c.state, e.emoji; message=e.message_id, user=e.user_id)
    touch_ids(c; guild=e.guild_id, channel=e.channel_id, user=e.user_id)
end

function handler(c::Client, e::MessageReactionRemove)
    lock(c.state.lock) do
        m = get(c.state.messages, e.message_id, nothing)
        (m === nothing || ismissing(m.reactions)) && return
        rs = m.reactions
        idx = findfirst(r -> sameemoji(r.emoji, e.emoji), rs)
        idx === nothing && return
        if rs[idx].count == 1
            deleteat!(rs, idx)
        else
            r = rs[idx]
            r = @set r.count -= 1
            r = @set r.me &= c.state.user === nothing || c.state.user.id != e.user_id
            rs[idx] = r
        end
    end
    touch_ids(c; guild=e.guild_id, channel=e.channel_id, user=e.user_id)
end

function handler(c::Client, e::MessageReactionRemoveAll)
    lock(c.state.lock) do
        m = get(c.state.messages, e.message_id, nothing)
        (m === nothing || ismissing(m.reactions)) || empty!(m.reactions)
    end
    touch_ids(c; guild=e.guild_id, channel=e.channel_id)
end

function handler(c::Client, e::MessageReactionRemoveEmoji)
    lock(c.state.lock) do
        m = get(c.state.messages, e.message_id, nothing)
        (m === nothing || ismissing(m.reactions)) && return
        filter!(r -> !sameemoji(r.emoji, e.emoji), m.reactions)
    end
end

# Guild lists that GUILD_CREATE includes: scheduled events, stage instances, soundboard sounds.

function handler(c::Client, e::Union{GuildScheduledEventCreate, GuildScheduledEventUpdate})
    update_guild_list!(c, e.event.guild_id, :guild_scheduled_events, e.event)
end
function handler(c::Client, e::GuildScheduledEventDelete)
    update_guild_list!(c, e.event.guild_id, :guild_scheduled_events, e.event; remove=true)
end

function handler(c::Client, e::Union{StageInstanceCreate, StageInstanceUpdate})
    update_guild_list!(c, e.stage.guild_id, :stage_instances, e.stage)
end
function handler(c::Client, e::StageInstanceDelete)
    update_guild_list!(c, e.stage.guild_id, :stage_instances, e.stage; remove=true)
end

const SOUND_KEY = s -> s.sound_id
function handler(c::Client, e::Union{GuildSoundboardSoundCreate, GuildSoundboardSoundUpdate})
    update_guild_list!(c, e.sound.guild_id, :soundboard_sounds, e.sound; key=SOUND_KEY)
end
function handler(c::Client, e::GuildSoundboardSoundDelete)
    g = cached_guild(c, e.guild_id)
    g === nothing || ismissing(g.soundboard_sounds) || filter!(s -> s.sound_id != e.sound_id, g.soundboard_sounds)
end
function handler(c::Client, e::GuildSoundboardSoundsUpdate)
    foreach(s -> update_guild_list!(c, e.guild_id, :soundboard_sounds, s; key=SOUND_KEY), e.soundboard_sounds)
end
handler(c::Client, e::SoundboardSounds) = set_guild_list!(c, e.guild_id, :soundboard_sounds, e.soundboard_sounds)

# For each handler, define an identical method for handler_cached
# which only runs when the client has its cache enabled.
for T in map(m -> m.sig.types[3], methods(handler))
    @eval handler_cached(c::Client, e::$T) = c.use_cache && handler(c, e)
end

end
