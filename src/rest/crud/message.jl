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
# Several messages of one channel: Discord's bulk delete takes 2 to 100 messages.
function delete(c::Client, ms::Vector{Message}; kwargs...)
    isempty(ms) && throw(ArgumentError("No messages to delete"))
    ch = first(ms).channel_id
    all(m -> m.channel_id == ch, ms) || throw(ArgumentError("Messages must be in one channel"))
    length(ms) == 1 && return delete_message(c, ch, only(ms).id; kwargs...)
    return bulk_delete_messages(c, ch; messages=map(m -> m.id, ms), kwargs...)
end
