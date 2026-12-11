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
@endpoint DiscordChannel GET get_channel(channel) "/channels/$channel"

"""
    modify_channel(c::Client, channel::Integer; kwargs...) -> DiscordChannel

Modify a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#modify-channel).
"""
@endpoint DiscordChannel PATCH modify_channel(channel) "/channels/$channel"

"""
    delete_channel(c::Client, channel::Integer; reason=nothing) -> DiscordChannel

Delete a [`DiscordChannel`](@ref).
"""
@endpoint DiscordChannel DELETE delete_channel(channel) "/channels/$channel"

"""
    get_channel_messages(c::Client, channel::Integer; kwargs...) -> Vector{Message}

Get a list of [`Message`](@ref)s from a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#get-channel-messages).
"""
@endpoint Vector{Message} GET get_channel_messages(channel) "/channels/$channel/messages"

"""
    get_channel_message(c::Client, channel::Integer, message::Integer) -> Message

Get a [`Message`](@ref) from a [`DiscordChannel`](@ref).
"""
@endpoint(Message, GET, get_channel_message(channel, message),
    "/channels/$channel/messages/$message")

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
@endpoint Message POST create_message(channel) "/channels/$channel/messages"

"""
    create_reaction(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)

React to a [`Message`](@ref) with a Unicode emoji (e.g. `"🔥"` or `'🔥'`), or with a custom
[`Emoji`](@ref): the object itself, or a string `"name:id"`.
"""
@endpoint(Nothing, PUT, create_reaction(channel, message, emoji::EmojiLike),
    "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/@me")

"""
    delete_own_reaction(c::Client, channel::Integer, message::Integer, emoji::EmojiLike)

Delete the [`Client`](@ref) user's reaction to a [`Message`](@ref).
"""
@endpoint(Nothing, DELETE, delete_own_reaction(channel, message, emoji::EmojiLike),
    "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/@me")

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
@endpoint(Nothing, DELETE, delete_user_reaction(channel, message, emoji::EmojiLike, user),
    "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))/$user")

"""
    get_reactions(
        c::Client,
        channel::Integer,
        message::Integer,
        emoji::EmojiLike,
    ) -> Vector{User}

Get the [`User`](@ref)s who reacted to a [`Message`](@ref) with an [`Emoji`](@ref).
"""
@endpoint(Vector{User}, GET, get_reactions(channel, message, emoji::EmojiLike),
    "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))")

"""
    delete_all_reactions(c::Client, channel::Integer, message::Integer)

Delete all reactions from a [`Message`](@ref).
"""
@endpoint(Nothing, DELETE, delete_all_reactions(channel, message),
    "/channels/$channel/messages/$message/reactions")

"""
    edit_message(c::Client, channel::Integer, message::Integer; kwargs...) -> Message

Edit a [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#edit-message).
"""
@endpoint(Message, PATCH, edit_message(channel, message),
    "/channels/$channel/messages/$message")

"""
    delete_message(c::Client, channel::Integer, message::Integer)

Delete a [`Message`](@ref).
"""
@endpoint(Nothing, DELETE, delete_message(channel, message),
    "/channels/$channel/messages/$message")

"""
    bulk_delete_messages(c::Client, channel::Integer; kwargs...)

Delete multiple [`Message`](@ref)s.
More details [here](https://discord.com/developers/docs/resources/message#bulk-delete-messages).
"""
@endpoint(Nothing, POST, bulk_delete_messages(channel),
    "/channels/$channel/messages/bulk-delete")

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
@endpoint(Nothing, PUT, edit_channel_permissions(channel, overwrite),
    "/channels/$channel/permissions/$overwrite")

"""
    get_channel_invites(c::Client, channel::Integer) -> Vector{Invite}

Get the [`Invite`](@ref)s for a [`DiscordChannel`](@ref).
"""
@endpoint Vector{Invite} GET get_channel_invites(channel) "/channels/$channel/invites"

"""
    create_channel_invite(c::Client, channel::Integer; kwargs...) -> Invite

Create an [`Invite`](@ref) to a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/channel#create-channel-invite).
"""
@endpoint Invite POST create_channel_invite(channel) "/channels/$channel/invites"

"""
    delete_channel_permission(c::Client, channel::Integer, overwrite::Integer)

Delete an [`Overwrite`](@ref) from a [`DiscordChannel`](@ref).
"""
@endpoint(Nothing, DELETE, delete_channel_permission(channel, overwrite),
    "/channels/$channel/permissions/$overwrite")

"""
    trigger_typing_indicator(c::Client, channel::Integer)

Trigger the typing indicator in a [`DiscordChannel`](@ref).
"""
@endpoint Nothing POST trigger_typing_indicator(channel) "/channels/$channel/typing"

"""
    get_pinned_messages(c::Client, channel::Integer) -> Vector{Message}

Get the pinned [`Message`](@ref)s in a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`get_channel_pins`](@ref).
"""
@endpoint Vector{Message} GET get_pinned_messages(channel) "/channels/$channel/pins"

"""
    add_pinned_channel_message(c::Client, channel::Integer, message::Integer)

Pin a [`Message`](@ref) in a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`pin_message`](@ref).
"""
@endpoint(Nothing, PUT, add_pinned_channel_message(channel, message),
    "/channels/$channel/pins/$message")

"""
    delete_pinned_channel_message(c::Client, channel::Integer, message::Integer)

Unpin a [`Message`](@ref) from a [`DiscordChannel`](@ref). Deprecated by Discord: use
[`unpin_message`](@ref).
"""
@endpoint(Nothing, DELETE, delete_pinned_channel_message(channel, message),
    "/channels/$channel/pins/$message")

"""
    get_channel_pins(c::Client, channel::Integer; before=nothing, limit=nothing) -> PinnedMessages

Get a page of the pinned [`Message`](@ref)s of a [`DiscordChannel`](@ref), most recently
pinned first. For the next page, pass `before`, the `pinned_at` of the last pin.
More details [here](https://discord.com/developers/docs/resources/message#get-channel-pins).
"""
@endpoint PinnedMessages GET get_channel_pins(channel) "/channels/$channel/messages/pins"

"""
    pin_message(c::Client, channel::Integer, message::Integer; reason=nothing)

Pin a [`Message`](@ref).
"""
@endpoint(Nothing, PUT, pin_message(channel, message),
    "/channels/$channel/messages/pins/$message")

"""
    unpin_message(c::Client, channel::Integer, message::Integer; reason=nothing)

Unpin a [`Message`](@ref).
"""
@endpoint(Nothing, DELETE, unpin_message(channel, message),
    "/channels/$channel/messages/pins/$message")

"""
    crosspost_message(c::Client, channel::Integer, message::Integer) -> Message

Publish a [`Message`](@ref) of an announcement channel to the channels following it.
"""
@endpoint(Message, POST, crosspost_message(channel, message),
    "/channels/$channel/messages/$message/crosspost")

"""
    delete_all_reactions_for_emoji(c::Client, channel::Integer, message::Integer, emoji)

Delete all the reactions with one emoji from a [`Message`](@ref).
"""
@endpoint(
    Nothing, DELETE, delete_all_reactions_for_emoji(channel, message, emoji::EmojiLike),
    "/channels/$channel/messages/$message/reactions/$(encode_emoji(emoji))",
)

"""
    follow_announcement_channel(
        c::Client,
        channel::Integer;
        webhook_channel_id::Integer,
        reason=nothing,
    ) -> FollowedChannel

Follow an announcement channel: its messages are posted in the channel `webhook_channel_id`.
"""
@endpoint(FollowedChannel, POST, follow_announcement_channel(channel),
    "/channels/$channel/followers")

"""
    group_dm_add_recipient(c::Client, channel::Integer, user::Integer; access_token, nick)

Add a [`User`](@ref) to a group DM, with an OAuth2 access token of that user with the
`gdm.join` scope.
"""
@endpoint(Nothing, PUT, group_dm_add_recipient(channel, user),
    "/channels/$channel/recipients/$user")

"""
    group_dm_remove_recipient(c::Client, channel::Integer, user::Integer)

Remove a [`User`](@ref) from a group DM.
"""
@endpoint(Nothing, DELETE, group_dm_remove_recipient(channel, user),
    "/channels/$channel/recipients/$user")

"""
    set_voice_channel_status(c::Client, channel::Integer; status, reason=nothing)

Set the status of a voice channel (`nothing` to clear it).
"""
@endpoint Nothing PUT set_voice_channel_status(channel) "/channels/$channel/voice-status"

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
@endpoint(Permissions, GET, get_channel_member_permissions(channel, user),
    "/channels/$channel/permissions/member/$user", unwrap=:permissions)

"""
    get_channel_role_permissions(c::Client, channel::Integer, role::Integer) -> Permissions

Get the permissions of a [`Role`](@ref) in a [`DiscordChannel`](@ref).
"""
@endpoint(Permissions, GET, get_channel_role_permissions(channel, role),
    "/channels/$channel/permissions/role/$role", unwrap=:permissions)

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
@endpoint(DiscordChannel, POST, start_thread_from_message(channel, message),
    "/channels/$channel/messages/$message/threads")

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
@endpoint(DiscordChannel, POST, start_thread_without_message(channel),
    "/channels/$channel/threads")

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
@endpoint(DiscordChannel, POST, start_thread_in_forum_or_media_channel(channel),
    "/channels/$channel/threads")

"""
    join_thread(c::Client, channel::Integer)

Add the [`Client`](@ref) to a thread.
"""
@endpoint Nothing PUT join_thread(channel) "/channels/$channel/thread-members/@me"

"""
    add_thread_member(c::Client, channel::Integer, user::Integer)

Add a [`User`](@ref) to a thread.
"""
@endpoint(Nothing, PUT, add_thread_member(channel, user),
    "/channels/$channel/thread-members/$user")

"""
    leave_thread(c::Client, channel::Integer)

Remove the [`Client`](@ref) from a thread.
"""
@endpoint Nothing DELETE leave_thread(channel) "/channels/$channel/thread-members/@me"

"""
    remove_thread_member(c::Client, channel::Integer, user::Integer)

Remove a [`User`](@ref) from a thread.
"""
@endpoint(Nothing, DELETE, remove_thread_member(channel, user),
    "/channels/$channel/thread-members/$user")

"""
    get_thread_member(
        c::Client,
        channel::Integer,
        user::Integer;
        with_member::Bool=false,
    ) -> ThreadMember

Get a [`ThreadMember`](@ref), with their guild [`Member`](@ref) if `with_member` is set.
"""
@endpoint(ThreadMember, GET, get_thread_member(channel, user),
    "/channels/$channel/thread-members/$user")

"""
    list_thread_members(c::Client, channel::Integer; kwargs...) -> Vector{ThreadMember}

List the [`ThreadMember`](@ref)s of a thread. Needs `INTENT_GUILD_MEMBERS`. With
`with_member=true`, results are paginated with `after` and `limit`.
"""
@endpoint(Vector{ThreadMember}, GET, list_thread_members(channel),
    "/channels/$channel/thread-members")

"""
    list_public_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the public archived threads of a channel, most recently archived first. `before` is a
`DateTime`, or an ISO 8601 timestamp.
"""
@endpoint(ThreadList, GET, list_public_archived_threads(channel),
    "/channels/$channel/threads/archived/public")

"""
    list_private_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the private archived threads of a channel. Needs the `MANAGE_THREADS` permission.
"""
@endpoint(ThreadList, GET, list_private_archived_threads(channel),
    "/channels/$channel/threads/archived/private")

"""
    list_joined_private_archived_threads(c::Client, channel::Integer; before, limit) -> ThreadList

List the private archived threads of a channel that the [`Client`](@ref) has joined.
`before` is a thread ID.
"""
@endpoint(ThreadList, GET, list_joined_private_archived_threads(channel),
    "/channels/$channel/users/@me/threads/archived/private")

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
@endpoint(Vector{User}, GET, get_answer_voters(channel, message, answer),
    "/channels/$channel/polls/$message/answers/$answer", unwrap=:users)

"""
    end_poll(c::Client, channel::Integer, message::Integer) -> Message

End a [`Poll`](@ref) sent by the [`Client`](@ref) now.
"""
@endpoint Message POST end_poll(channel, message) "/channels/$channel/polls/$message/expire"
