# Auto moderation rules.
function create(c::Client, ::Type{AutoModerationRule}, g::AbstractGuild; kwargs...)
    return create_auto_moderation_rule(c, g.id; kwargs...)
end
retrieve(c::Client, ::Type{AutoModerationRule}, g::AbstractGuild) = list_auto_moderation_rules(c, g.id)
update(c::Client, r::AutoModerationRule; kwargs...) = modify_auto_moderation_rule(c, r.guild_id, r.id; kwargs...)
delete(c::Client, r::AutoModerationRule; kwargs...) = delete_auto_moderation_rule(c, r.guild_id, r.id; kwargs...)

# Scheduled events.
function create(c::Client, ::Type{GuildScheduledEvent}, g::AbstractGuild; kwargs...)
    return create_guild_scheduled_event(c, g.id; kwargs...)
end
function retrieve(c::Client, ::Type{GuildScheduledEvent}, g::AbstractGuild; kwargs...)
    return list_scheduled_events_for_guild(c, g.id; kwargs...)
end
function update(c::Client, e::GuildScheduledEvent; kwargs...)
    return modify_guild_scheduled_event(c, e.guild_id, e.id; kwargs...)
end
function delete(c::Client, e::GuildScheduledEvent; kwargs...)
    return delete_guild_scheduled_event(c, e.guild_id, e.id; kwargs...)
end

# Stage instances.
function create(c::Client, ::Type{StageInstance}, ch::DiscordChannel; kwargs...)
    return create_stage_instance(c; channel_id=ch.id, kwargs...)
end
retrieve(c::Client, ::Type{StageInstance}, ch::DiscordChannel) = get_stage_instance(c, ch.id)
update(c::Client, s::StageInstance; kwargs...) = modify_stage_instance(c, s.channel_id; kwargs...)
delete(c::Client, s::StageInstance; kwargs...) = delete_stage_instance(c, s.channel_id; kwargs...)

# Guild stickers.
create(c::Client, ::Type{Sticker}, g::AbstractGuild; kwargs...) = create_guild_sticker(c, g.id; kwargs...)
retrieve(c::Client, ::Type{Sticker}, g::AbstractGuild) = list_guild_stickers(c, g.id)
retrieve(c::Client, ::Type{Sticker}, sticker::Integer) = get_sticker(c, sticker)
function update(c::Client, s::Sticker; kwargs...)
    return modify_guild_sticker(c, coalesce(s.guild_id, 0), s.id; kwargs...)
end
delete(c::Client, s::Sticker; kwargs...) = delete_guild_sticker(c, coalesce(s.guild_id, 0), s.id; kwargs...)

# Guild soundboard sounds.
function create(c::Client, ::Type{SoundboardSound}, g::AbstractGuild; kwargs...)
    return create_guild_soundboard_sound(c, g.id; kwargs...)
end
retrieve(c::Client, ::Type{SoundboardSound}, g::AbstractGuild) = list_guild_soundboard_sounds(c, g.id)
retrieve(c::Client, ::Type{SoundboardSound}) = list_default_soundboard_sounds(c)
function update(c::Client, s::SoundboardSound; kwargs...)
    return modify_guild_soundboard_sound(c, coalesce(s.guild_id, 0), s.sound_id; kwargs...)
end
function delete(c::Client, s::SoundboardSound; kwargs...)
    return delete_guild_soundboard_sound(c, coalesce(s.guild_id, 0), s.sound_id; kwargs...)
end

# Guild templates.
create(c::Client, ::Type{GuildTemplate}, g::AbstractGuild; kwargs...) = create_guild_template(c, g.id; kwargs...)
retrieve(c::Client, ::Type{GuildTemplate}, g::AbstractGuild) = get_guild_templates(c, g.id)
retrieve(c::Client, ::Type{GuildTemplate}, code::AbstractString) = get_guild_template(c, code)
update(c::Client, t::GuildTemplate; kwargs...) = modify_guild_template(c, t.source_guild_id, t.code; kwargs...)
delete(c::Client, t::GuildTemplate) = delete_guild_template(c, t.source_guild_id, t.code)
