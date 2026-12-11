create(c::Client, ::Type{Message}, ch::DiscordChannel; kwargs...) = create_message(c, ch.id; kwargs...)

retrieve(c::Client, ::Type{Message}, ch::DiscordChannel, message::Integer) = get_channel_message(c, ch.id, message)
# With `pinned`, a page of pins (see get_channel_pins).
function retrieve(c::Client, ::Type{Message}, ch::DiscordChannel; pinned::Bool=false, kwargs...)
    return if pinned
        get_channel_pins(c, ch.id; kwargs...)
    else
        get_channel_messages(c, ch.id; kwargs...)
    end
end

update(c::Client, m::Message; kwargs...) = edit_message(c, m.channel_id, m.id; kwargs...)

delete(c::Client, m::Message; pinned::Bool=false, kwargs...) = if pinned
        unpin_message(c, m.channel_id, m.id; kwargs...)
    else
        delete_message(c, m.channel_id, m.id; kwargs...)
    end
delete(c::Client, ms::Vector{Message}; kwargs...) = bulk_delete_messages(c, ms[1].channel_id; messages = map(m -> m.id, ms), kwargs...)
