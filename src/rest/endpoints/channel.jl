export encode_emoji,
    get_channel,
    modify_channel,
    delete_channel,
    get_channel_messages,
    get_channel_message,
    create_message,
    create_reaction,
    delete_own_reaction,
    delete_user_reaction,
    get_reactions,
    delete_all_reactions,
    edit_message,
    delete_message,
    bulk_delete_messages,
    edit_channel_permissions,
    get_channel_invites,
    create_channel_invite,
    delete_channel_permission,
    trigger_typing_indicator,
    get_pinned_messages,
    add_pinned_channel_message,
    delete_pinned_channel_message,
    get_channel_pins,
    pin_message,
    unpin_message,
    crosspost_message,
    delete_all_reactions_for_emoji,
    follow_announcement_channel,
    group_dm_add_recipient,
    group_dm_remove_recipient,
    set_voice_channel_status,
    get_channel_member_permissions,
    get_channel_role_permissions,
    start_thread_from_message,
    start_thread_without_message,
    start_thread_in_forum_or_media_channel,
    join_thread,
    add_thread_member,
    leave_thread,
    remove_thread_member,
    get_thread_member,
    list_thread_members,
    list_public_archived_threads,
    list_private_archived_threads,
    list_joined_private_archived_threads,
    get_answer_voters,
    end_poll

"""
    encode_emoji(emoji::Union{AbstractString, AbstractChar, Emoji}) -> String

Encode an emoji for a URL, e.g. for [`create_reaction`](@ref). A custom emoji is given as
an [`Emoji`](@ref) or as a string `"name:id"`.
"""
encode_emoji(emoji::AbstractString) = HTTP.escapeuri(emoji)
const EmojiLike = Union{AbstractString, AbstractChar, Emoji}
encode_emoji(emoji::AbstractChar) = encode_emoji(string(emoji))
encode_emoji(e::Emoji) = isunicode(e) ? encode_emoji(e.name) : encode_emoji("$(e.name):$(e.id)")

"""
    get_channel(c::Client, channel::Integer) -> DiscordChannel

Get a [`DiscordChannel`](@ref).
"""
function get_channel(c::Client, channel::Integer)
    return Response{DiscordChannel}(c, :GET, "/channels/$channel")
end

"""
    modify_channel(c::Client, channel::Integer; kwargs...) -> DiscordChannel

Modify a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#modify-channel).
"""
function modify_channel(c::Client, channel::Integer; kwargs...)
    return Response{DiscordChannel}(c, :PATCH, "/channels/$channel"; body=kwargs)
end

"""
    delete_channel(c::Client, channel::Integer; reason=nothing) -> DiscordChannel

Delete a [`DiscordChannel`](@ref).
"""
function delete_channel(c::Client, channel::Integer; kwargs...)
    return Response{DiscordChannel}(c, :DELETE, "/channels/$channel"; kwargs...)
end

"""
    get_channel_messages(c::Client, channel::Integer; kwargs...) -> Vector{Message}

Get a list of [`Message`](@ref)s from a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#get-channel-messages).
"""
function get_channel_messages(c::Client, channel::Integer; kwargs...)
    return Response{Vector{Message}}(c, :GET, "/channels/$channel/messages"; kwargs...)
end

"""
    get_channel_message(c::Client, channel::Integer, message::Integer) -> Message

Get a [`Message`](@ref) from a [`DiscordChannel`](@ref).
"""
function get_channel_message(c::Client, channel::Integer, message::Integer)
    return Response{Message}(c, :GET, "/channels/$channel/messages/$message")
end

"""
    create_message(c::Client, channel::Integer; kwargs...) -> Message

Send a [`Message`](@ref) to a [`DiscordChannel`](@ref).

Keywords are sent as the message's JSON params, e.g. `content`, `embeds`, `components`,
`allowed_mentions`, `flags`, `poll`, or `message_reference` for a reply (see also
[`reply`](@ref)). Files are uploaded with `files`: a path, `filename => content` (an `IO`,
bytes or a string), or a vector of them. Each file gets an entry in `attachments`; to give a
file a description, pass `attachments=[Dict(:id => 0, :description => "...")]`, where `id`
is the index of the file, starting at 0.

The same file and `reason` (audit log reason) keywords work with every endpoint that sends
a JSON body, e.g. [`edit_message`](@ref), [`execute_webhook`](@ref) and interaction
responses.
More details [here](https://discord.com/developers/docs/resources/message#create-message).
"""
function create_message(c::Client, channel::Integer; kwargs...)
    return Response{Message}(c, :POST, "/channels/$channel/messages"; body=kwargs)
end

"""
    create_reaction(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)

React to a [`Message`](@ref). If `emoji` is a custom [`Emoji`](@ref), it should be
formatted "name:id".
"""
function create_reaction(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)
    return Response(
        c,
        :PUT,
        "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/@me",
    )
end

"""
    delete_own_reaction(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)

Delete the [`Client`](@ref) user's reaction to a [`Message`](@ref).
"""
delete_own_reaction(
    c::Client,
    channel::Integer,
    message::Integer,
    emoji::EmojiLike,
) = Response(
        c,
        :DELETE,
        "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/@me",
    )

"""
    delete_user_reaction(
        c::Client,
        channel::Integer,
        message::Integer,
        emoji::EmojiLike,
        user::Integer,
    )

Delete a [`User`](@ref)'s reaction to a [`Message`](@ref).
"""
delete_user_reaction(
    c::Client,
    channel::Integer,
    message::Integer,
    emoji::EmojiLike,
    user::Integer,
) = Response(
        c,
        :DELETE,
        "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/$user",
    )

"""
    get_reactions(
        c::Client,
        channel::Integer,
        message::Integer,
        emoji::EmojiLike,
    ) -> Vector{User}

Get the [`User`](@ref)s who reacted to a [`Message`](@ref) with an [`Emoji`](@ref).
"""
get_reactions(c::Client, channel::Integer, message::Integer, emoji::EmojiLike; kwargs...) = Response{Vector{User}}(
        c,
        :GET,
        "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))";
        kwargs...,
    )

"""
    delete_all_reactions(c::Client, channel::Integer, message::Integer)

Delete all reactions from a [`Message`](@ref).
"""
delete_all_reactions(c::Client, channel::Integer, message::Integer; kwargs...) = Response(c, :DELETE, "/channels/$channel/messages/$message/reactions"; kwargs...)

"""
    edit_message(c::Client, channel::Integer, message::Integer; kwargs...) -> Message

Edit a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#edit-message).
"""
edit_message(c::Client, channel::Integer, message::Integer; kwargs...) = Response{Message}(c, :PATCH, "/channels/$channel/messages/$message"; body = kwargs)

"""
    delete_message(c::Client, channel::Integer, message::Integer)

Delete a [`Message`](@ref).
"""
delete_message(c::Client, channel::Integer, message::Integer; kwargs...) = Response(c, :DELETE, "/channels/$channel/messages/$message"; kwargs...)

"""
    bulk_delete_messages(c::Client, channel::Integer; kwargs...)

Delete multiple [`Message`](@ref)s.
More details [here](https://discord.com/developers/docs/resources/message#bulk-delete-messages).
"""
bulk_delete_messages(c::Client, channel::Integer; kwargs...) = Response(c, :POST, "/channels/$channel/messages/bulk-delete"; body = kwargs)

"""
    edit_channel_permissions(
        c::Client,
        channel::Integer,
        overwrite::Integer;
        kwargs...,
    )

Edit permissions for a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#edit-channel-permissions).
"""
edit_channel_permissions(
    c::Client,
    channel::Integer,
    overwrite::Integer;
    kwargs...,
) = Response(c, :PUT, "/channels/$channel/permissions/$overwrite"; body = kwargs)

"""
    get_channel_invites(c::Client, channel::Integer) -> Vector{Invite}

Get the [`Invite`](@ref)s for a [`DiscordChannel`](@ref).
"""
get_channel_invites(c::Client, channel::Integer) = Response{Vector{Invite}}(c, :GET, "/channels/$channel/invites")

"""
    create_channel_invite(c::Client, channel::Integer; kwargs...) -> Invite

Create an [`Invite`](@ref) to a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#create-channel-invite).
"""
create_channel_invite(c::Client, channel::Integer; kwargs...) = Response{Invite}(c, :POST, "/channels/$channel/invites"; body = kwargs)

"""
    delete_channel_permission(c::Client, channel::Integer, overwrite::Integer)

Delete an [`Overwrite`](@ref) from a [`DiscordChannel`](@ref).
"""
delete_channel_permission(c::Client, channel::Integer, overwrite::Integer; kwargs...) = Response(c, :DELETE, "/channels/$channel/permissions/$overwrite"; kwargs...)

"""
    trigger_typing_indicator(c::Client, channel::Integer)

Trigger the typing indicator in a [`DiscordChannel`](@ref).
"""
trigger_typing_indicator(c::Client, channel::Integer) = Response(c, :POST, "/channels/$channel/typing")

"""
    get_pinned_messages(c::Client, channel::Integer) -> Vector{Message}

Get the pinned [`Message`](@ref)s in a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`get_channel_pins`](@ref).
"""
get_pinned_messages(c::Client, channel::Integer) = Response{Vector{Message}}(c, :GET, "/channels/$channel/pins")

"""
    add_pinned_channel_message(c::Client, channel::Integer, message::Integer)

Pin a [`Message`](@ref) in a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`pin_message`](@ref).
"""
add_pinned_channel_message(c::Client, channel::Integer, message::Integer; kwargs...) = Response(c, :PUT, "/channels/$channel/pins/$message"; kwargs...)

"""
    delete_pinned_channel_message(c::Client, channel::Integer, message::Integer)

Unpin a [`Message`](@ref) from a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`unpin_message`](@ref).
"""
delete_pinned_channel_message(c::Client, channel::Integer, message::Integer; kwargs...) = Response(c, :DELETE, "/channels/$channel/pins/$message"; kwargs...)

"""
    get_channel_pins(c::Client, channel::Integer; before=nothing, limit=nothing) -> PinnedMessages

Get a page of the pinned [`Message`](@ref)s of a [`DiscordChannel`](@ref), most recently
pinned first. For the next page, pass `before`, the `pinned_at` of the last pin.
More details [here](https://discord.com/developers/docs/resources/message#get-channel-pins).
"""
function get_channel_pins(c::Client, channel::Integer; kwargs...)
    return Response{PinnedMessages}(c, :GET, "/channels/$channel/messages/pins"; kwargs...)
end

"""
    pin_message(c::Client, channel::Integer, message::Integer; reason=nothing)

Pin a [`Message`](@ref).
"""
function pin_message(c::Client, channel::Integer, message::Integer; kwargs...)
    return Response(c, :PUT, "/channels/$channel/messages/pins/$message"; kwargs...)
end

"""
    unpin_message(c::Client, channel::Integer, message::Integer; reason=nothing)

Unpin a [`Message`](@ref).
"""
function unpin_message(c::Client, channel::Integer, message::Integer; kwargs...)
    return Response(c, :DELETE, "/channels/$channel/messages/pins/$message"; kwargs...)
end

"""
    crosspost_message(c::Client, channel::Integer, message::Integer) -> Message

Publish a [`Message`](@ref) of an announcement channel to the channels following it.
"""
function crosspost_message(c::Client, channel::Integer, message::Integer)
    return Response{Message}(c, :POST, "/channels/$channel/messages/$message/crosspost")
end

"""
    delete_all_reactions_for_emoji(c::Client, channel::Integer, message::Integer, emoji)

Delete all the reactions with one emoji from a [`Message`](@ref).
"""
function delete_all_reactions_for_emoji(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)
    endpoint = "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))"
    return Response(c, :DELETE, endpoint)
end

"""
    follow_announcement_channel(
        c::Client,
        channel::Integer;
        webhook_channel_id::Integer,
        reason=nothing,
    ) -> FollowedChannel

Follow an announcement channel: its messages are posted in the channel `webhook_channel_id`.
"""
function follow_announcement_channel(c::Client, channel::Integer; kwargs...)
    return Response{FollowedChannel}(c, :POST, "/channels/$channel/followers"; body=kwargs)
end

"""
    group_dm_add_recipient(c::Client, channel::Integer, user::Integer; access_token, nick)

Add a [`User`](@ref) to a group DM, with an OAuth2 access token of that user with the
`gdm.join` scope.
"""
function group_dm_add_recipient(c::Client, channel::Integer, user::Integer; kwargs...)
    return Response(c, :PUT, "/channels/$channel/recipients/$user"; body=kwargs)
end

"""
    group_dm_remove_recipient(c::Client, channel::Integer, user::Integer)

Remove a [`User`](@ref) from a group DM.
"""
function group_dm_remove_recipient(c::Client, channel::Integer, user::Integer)
    return Response(c, :DELETE, "/channels/$channel/recipients/$user")
end

"""
    set_voice_channel_status(c::Client, channel::Integer; status, reason=nothing)

Set the status of a voice channel (`nothing` to clear it).
"""
function set_voice_channel_status(c::Client, channel::Integer; kwargs...)
    return Response(c, :PUT, "/channels/$channel/voice-status"; body=kwargs)
end

"""
    get_channel_member_permissions(
        c::Client,
        channel::Integer,
        user::Integer;
        implicit::Bool=true,
    ) -> Permissions

Get the permissions of a [`Member`](@ref) in a [`DiscordChannel`](@ref), computed by
Discord from their roles and the channel's overwrites. See also [`permissions_in`](@ref).
"""
function get_channel_member_permissions(c::Client, channel::Integer, user::Integer; kwargs...)
    endpoint = "/channels/$channel/permissions/member/$user"
    return Response{Permissions}(c, :GET, endpoint; unwrap=:permissions, kwargs...)
end

"""
    get_channel_role_permissions(c::Client, channel::Integer, role::Integer) -> Permissions

Get the permissions of a [`Role`](@ref) in a [`DiscordChannel`](@ref).
"""
function get_channel_role_permissions(c::Client, channel::Integer, role::Integer)
    endpoint = "/channels/$channel/permissions/role/$role"
    return Response{Permissions}(c, :GET, endpoint; unwrap=:permissions)
end

"""
    start_thread_from_message(
        c::Client,
        channel::Integer,
        message::Integer;
        name::AbstractString,
        kwargs...,
    ) -> DiscordChannel

Start a thread from a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#start-thread-from-message).
"""
function start_thread_from_message(c::Client, channel::Integer, message::Integer; kwargs...)
    endpoint = "/channels/$channel/messages/$message/threads"
    return Response{DiscordChannel}(c, :POST, endpoint; body=kwargs)
end

"""
    start_thread_without_message(
        c::Client,
        channel::Integer;
        name::AbstractString,
        type::ChannelType=CT_PRIVATE_THREAD,
        kwargs...,
    ) -> DiscordChannel

Start a thread that isn't attached to a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#start-thread-without-message).
"""
function start_thread_without_message(c::Client, channel::Integer; kwargs...)
    return Response{DiscordChannel}(c, :POST, "/channels/$channel/threads"; body=kwargs)
end

"""
    start_thread_in_forum_or_media_channel(
        c::Client,
        channel::Integer;
        name::AbstractString,
        message::AbstractDict,
        files=nothing,
        kwargs...,
    ) -> DiscordChannel

Create a post in a forum or media channel: a thread, with a first message given by
`message` (e.g. `Dict(:content => "...")`). Files are uploaded with `files`, as with
[`create_message`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#start-thread-in-forum-or-media-channel).
"""
function start_thread_in_forum_or_media_channel(c::Client, channel::Integer; kwargs...)
    return Response{DiscordChannel}(c, :POST, "/channels/$channel/threads"; body=kwargs)
end

"""
    join_thread(c::Client, channel::Integer)

Add the [`Client`](@ref) to a thread.
"""
join_thread(c::Client, channel::Integer; kwargs...) = Response(c, :PUT, "/channels/$channel/thread-members/@me"; kwargs...)

"""
    add_thread_member(c::Client, channel::Integer, user::Integer)

Add a [`User`](@ref) to a thread.
"""
function add_thread_member(c::Client, channel::Integer, user::Integer)
    return Response(c, :PUT, "/channels/$channel/thread-members/$user")
end

"""
    leave_thread(c::Client, channel::Integer)

Remove the [`Client`](@ref) from a thread.
"""
leave_thread(c::Client, channel::Integer; kwargs...) = Response(c, :DELETE, "/channels/$channel/thread-members/@me"; kwargs...)

"""
    remove_thread_member(c::Client, channel::Integer, user::Integer)

Remove a [`User`](@ref) from a thread.
"""
function remove_thread_member(c::Client, channel::Integer, user::Integer)
    return Response(c, :DELETE, "/channels/$channel/thread-members/$user")
end

"""
    get_thread_member(
        c::Client,
        channel::Integer,
        user::Integer;
        with_member::Bool=false,
    ) -> ThreadMember

Get a [`ThreadMember`](@ref), with their guild [`Member`](@ref) if `with_member` is set.
"""
function get_thread_member(c::Client, channel::Integer, user::Integer; kwargs...)
    endpoint = "/channels/$channel/thread-members/$user"
    return Response{ThreadMember}(c, :GET, endpoint; kwargs...)
end

"""
    list_thread_members(c::Client, channel::Integer; kwargs...) -> Vector{ThreadMember}

List the [`ThreadMember`](@ref)s of a thread. Needs `INTENT_GUILD_MEMBERS`. With
`with_member=true`, results are paginated with `after` and `limit`.
"""
function list_thread_members(c::Client, channel::Integer; kwargs...)
    endpoint = "/channels/$channel/thread-members"
    return Response{Vector{ThreadMember}}(c, :GET, endpoint; kwargs...)
end

"""
    list_public_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the public archived threads of a channel, most recently archived first. `before` is a
`DateTime`, or an ISO 8601 timestamp.
"""
function list_public_archived_threads(c::Client, channel::Integer; kwargs...)
    endpoint = "/channels/$channel/threads/archived/public"
    return Response{ThreadList}(c, :GET, endpoint; kwargs...)
end

"""
    list_private_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the private archived threads of a channel. Needs the `MANAGE_THREADS` permission.
"""
function list_private_archived_threads(c::Client, channel::Integer; kwargs...)
    endpoint = "/channels/$channel/threads/archived/private"
    return Response{ThreadList}(c, :GET, endpoint; kwargs...)
end

"""
    list_joined_private_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the private archived threads of a channel that the [`Client`](@ref) has joined.
`before` is a thread ID.
"""
function list_joined_private_archived_threads(c::Client, channel::Integer; kwargs...)
    endpoint = "/channels/$channel/users/@me/threads/archived/private"
    return Response{ThreadList}(c, :GET, endpoint; kwargs...)
end

"""
    get_answer_voters(
        c::Client,
        channel::Integer,
        message::Integer,
        answer::Integer;
        after=nothing,
        limit=nothing,
    ) -> Vector{User}

Get the [`User`](@ref)s who voted for an answer of a [`Poll`](@ref).
"""
function get_answer_voters(c::Client, channel::Integer, message::Integer, answer::Integer; kwargs...)
    endpoint = "/channels/$channel/polls/$message/answers/$answer"
    return Response{Vector{User}}(c, :GET, endpoint; unwrap=:users, kwargs...)
end

"""
    end_poll(c::Client, channel::Integer, message::Integer) -> Message

End a [`Poll`](@ref) sent by the [`Client`](@ref) now.
"""
function end_poll(c::Client, channel::Integer, message::Integer)
    return Response{Message}(c, :POST, "/channels/$channel/polls/$message/expire")
end
