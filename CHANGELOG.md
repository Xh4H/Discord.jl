# Changelog

## 1.0.0

Discord.jl is updated to version 10 of the Discord API, the only one Discord supports, and
to current Julia. This release has many breaking changes: the API it was written for (v6)
no longer exists, and neither do many of its endpoints, fields and events. It follows
0.1.x: there was no 0.2 release.

The package now has the UUID `e67e5439-1494-44b2-b9ab-d191a16377ec`, under which the name
`Discord` is registered in the General registry. Versions 0.1.0 and 0.1.1 under that UUID
are a separate package (christopher-dG/Discord.jl), which its author has handed over to this
repository. Their code is kept under the tags `v0.1.0` and `v0.1.1`.

### Requirements

- Julia 1.10 or newer.
- HTTP.jl 2 and JSON.jl 1.
- The API is v10, at `discord.com`.

### Added

- **Gateway intents**: [`Intent`](https://xh4h.github.io/Discord.jl/dev/client/#Discord.Intent)
  flags and the `intents` keyword of `Client`, `has_intent`.
- **Interactions**: slash commands (with options and autocomplete), user and message context
  menu commands, buttons, select menus, modals, all through `add_slash_command!`,
  `add_context_command!`, `add_component_handler!`, `add_modal_handler!` and
  `sync_commands!`, and answered with `reply`, `respond`, `defer`, `edit_response`,
  `update_message`, `show_modal` or `autocomplete`. Components are built with `action_row`,
  `button`, `string_select`, `text_input`, `label` and the other component helpers.
- **Every gateway event of API v10**: threads, polls, auto moderation, scheduled events,
  stage instances, soundboard, invites, integrations, entitlements and subscriptions, audit
  log entries, voice channel effects and statuses, and more. Unknown events still arrive as
  `UnknownEvent`. New gateway commands: `request_soundboard_sounds`, `request_channel_info`.
- **Every REST endpoint usable by bots**, including threads, pins, polls, stickers, scheduled
  events, stage instances, auto moderation, soundboard sounds, guild templates, welcome
  screens, onboarding, computed permissions, voice states, application emojis, entitlements,
  SKUs and subscriptions, and guild message search. CRUD methods for the new objects.
- **File uploads** for every endpoint with a JSON body: `files=["chart.png", "notes.txt" =>
  "content"]`, with attachment descriptions.
- **Audit log reasons**: a `reason` keyword on every endpoint that changes something.
- `data_uri` turns images and sounds into the data URIs that JSON bodies use.
- New types for the new objects (`Interaction`, `Component`, `ApplicationCommand`, `Poll`,
  `AutoModerationRule`, `GuildScheduledEvent`, `StageInstance`, `SoundboardSound`,
  `Entitlement`, `ThreadList`, and many more), and the new fields of existing ones.
- `DiscordError`: failed requests carry Discord's status, error code, message and field
  errors.
- A rewritten gateway: resumes with `resume_gateway_url`, close codes handled per the docs,
  a send rate limit, zombie connection detection, and events processed in order.
- A rewritten REST rate limiter, with Discord's rate limit buckets and global limits; rate
  limited requests are retried in order.
- A tutorial built around slash commands, and updated examples.

### Changed (breaking)

**Client and gateway**

- `Client(token; intents=INTENTS_DEFAULT)`: privileged intents (members, presences, message
  content) must be enabled in the Developer Portal and requested explicitly. Text commands
  (`add_command!`) need `INTENT_MESSAGE_CONTENT`.
- `update_status(c, since, game, status, afk)` is now `update_presence(c; status,
  activities, since, afk)`. `Client(presence=...)` uses `activities` instead of `game`.
  `set_game(c, name; type, status, kwargs...)` no longer takes `since` or `afk`.
- `request_guild_members` takes one guild ID, with the keywords `query`, `limit`,
  `presences`, `user_ids` and `nonce`; the method for several guilds is gone.
- `update_voice_state(c, guild, channel, mute=false, deaf=false)` was exported under the
  wrong name, `update_voice_status`.
- `close(c)` no longer takes the `statuscode` and `zombie` keywords.
- The `count` of a handler (`add_handler!`, `add_command!`) is the number of times it runs:
  events that fail its predicate (e.g. messages that aren't the command) no longer count.
- Expired handlers are removed from `c.handlers` (they used to stay there, skipped).
- Interaction handlers (`add_slash_command!`, `add_context_command!`,
  `add_component_handler!`, `add_modal_handler!`) go through one `InteractionCreate`
  handler: one handler runs per interaction, an exact `custom_id` wins over a `Regex`, then the
  first matching `Regex`. They're no longer separate tagged event handlers.
- `Client` takes a `shard=(index, count)` keyword. The default is still one shard per Julia
  process; a warning says when Discord recommends more shards.
- A text command's default pattern needs a space or the end of the message after the name
  (`!echoes` no longer runs `echo`), and special characters in names and separators are
  literal.

**Types**

- Permissions are `Permissions` (`UInt128`) values: `Role.permissions`,
  `Guild.permissions` and `Overwrite.allow`/`deny` changed type, and `Permission` is backed
  by `UInt128`. `PERM_MANAGE_EMOJIS` is now `PERM_MANAGE_GUILD_EXPRESSIONS`, and
  `PERM_START_EMBEDDED_ACTIVITIES` is now `PERM_USE_EMBEDDED_ACTIVITIES`.
- `OverwriteType` values are `OT_ROLE = 0` and `OT_MEMBER = 1`; `OT_UNKNOWN` is gone.
- `MessageType` values match Discord's (the old enum was off by one from 13 on) and its
  names too: `MT_GUILD_MEMBER_JOIN` is `MT_USER_JOIN`, and `MT_USER_PREMIUM_GUILD_SUBSCRIPTION*`
  are `MT_GUILD_BOOST*`.
- Channel types: `CT_GUILD_NEWS` is `CT_GUILD_ANNOUNCEMENT`, `CT_GUILD_NEWS_THREAD` is
  `CT_ANNOUNCEMENT_THREAD`, `CT_GUILD_PUBLIC_THREAD` is `CT_PUBLIC_THREAD` and
  `CT_GUILD_PRIVATE_THREAD` is `CT_PRIVATE_THREAD`; `CT_GUILD_STORE` is gone.
- `GuildEmbed`, `get_guild_embed` and `modify_guild_embed` are `GuildWidgetSettings`,
  `get_guild_widget_settings` and `modify_guild_widget`. `InviteMetadata` is merged into
  `Invite`. `MessageApplication` is gone (`Message.application` is a `Dict`).
  `Integration.expire_behaviour` is `expire_behavior`. `VoiceRegion.vip` is gone.
- `Presence` lost `game` and `roles`, and gained `client_status`. `Ready` lost `_trace`, and
  gained `resume_gateway_url`, `shard` and `application`. `Resumed` has no fields.
- Many fields became optional or nullable, as in Discord's documentation (e.g.
  `Emoji.id`, `Member.deaf`/`mute`, `Attachment.height`/`width`, `Webhook.channel_id`,
  `AuditLogEntry.user_id`), and types gained fields, so positional constructors take more
  arguments. Events with new fields: `GuildMemberUpdate`, `GuildMembersChunk`,
  `MessageReactionAdd`/`Remove`, `TypingStart`, `ChannelPinsUpdate`; `VoiceServerUpdate.endpoint`
  can be `nothing`.
- Objects that were `Dict`s are typed: `Guild.stage_instances`,
  `guild_scheduled_events` and `soundboard_sounds`, `AuditLog.guild_scheduled_events` and
  `auto_moderation_rules`, `Invite.guild_scheduled_event`.
- Threads are cached, but not added to their guild's channels.
- `Snowflake` is exported.
- A `Member` prints as `<@id>`, like a `User` (Discord deprecated `<@!id>`). `plaintext`
  shows users by display name, and members by nickname for both mention forms.

**REST**

- Endpoint functions return a `ResponseFuture{T}` instead of a `Distributed.Future`: `fetch`,
  `fetchval`, `wait` and `isready` work as before, and the type says what the response holds.
- `modify_current_user_nick` uses Discord's current endpoint (`modify_current_member`) and
  returns a `Member`.
- `delete(c, messages::Vector{Message})` throws an `ArgumentError` for an empty vector or
  messages from several channels, and deletes a single message with `delete_message` (bulk
  delete needs at least 2).
- Removed endpoints that Discord removed: `create_guild`, `delete_guild`,
  `create_guild_integration`, `modify_guild_integration` and `sync_guild_integration`, and
  the CRUD methods using them (`create(c, Guild)`, `delete(c, ::Guild)`, and `create` and
  `update` for integrations).
- Failed `Response`s carry a `DiscordError` in `exception`.
- `modify_guild_member` returns a `Member`.
- `reply(c, ::Message, ...)` sends a real reply (pass `reference=false` for a plain
  message), and `reply(c, m, embed)` sends `embeds=[embed]`.
- Timestamps are sent as ISO 8601 strings, in UTC.
- `create_message` takes `files`; the `file` keyword still works. The old pin endpoints
  (`get_pinned_messages`, `add_pinned_channel_message`, `delete_pinned_channel_message`) are
  deprecated by Discord: use `get_channel_pins`, `pin_message` and `unpin_message`.
  `retrieve(c, Message, channel; pinned=true)` uses `get_channel_pins`, so it returns
  `PinnedMessages`.
- Every endpoint function takes keywords: the JSON body for POST, PUT and PATCH, query
  parameters for GET and DELETE, and `reason` everywhere. Requests with no parameters send
  an empty JSON object as their body.
- `edit_response` takes `embed`, like `respond`. `sync_commands!` returns
  `Dict{Nullable{Snowflake}, Response{Vector{ApplicationCommand}}}`.
- `get_guild_member` (and `retrieve(c, Member, ...)`) is served from the cache when it can.

### Deprecated

- The `compile` keyword of `add_handler!` and `add_command!`, and the keywords it passed to
  mock events, are ignored, with a deprecation warning. Forced compilation ran handlers on
  randomized events, which could have side effects: the help command made a REST call when
  it was added. Handlers are still precompiled, without being run.

### Fixed

- `create_channel_invite` never sent its options; `create_guild_ban` and
  `begin_guild_prune` sent theirs in the query string.
- `ActivityTimestamps.stop` never read Discord's `end`.
- Activities with buttons broke `PresenceUpdate` and `GuildCreate`.
- Deleted channels and bulk-deleted messages were not removed from the cache correctly.
- Enums were sent by name instead of by value.
- A predicate that threw skipped all later handlers, and expired handlers made `dispatch`
  fail.
- `add_command!` dropped `fallback_allowed`, `fallback_permissions` and
  `fallback_cooldown`.
- `set_prefix!(c, '!', guild)` set the global prefix to `"!<guild ID>"`.
- `add_handler!` with a `Union` of event types dropped `until`, and unions of three or more
  types weren't split correctly.
- An expired handler could still run once, and handlers with `count` or `timeout` stayed in
  `c.handlers` forever.
- `disable_cache!(f, c)` could leak into calls made outside `f`, and needed a sleep.
- Removing a member (or a ban) in an unavailable guild threw; reactions with an emoji
  without an `id` field threw.
- `upload_file` never closed the file it opened.
- The help command (`add_help!`) didn't sort the commands it lists.
- A guild outage (`GuildDelete` with `unavailable`) dropped the guild from the cache; it's
  now kept and marked unavailable. Leaving a guild also removes its threads from the cache.
- Scheduled events, stage instances and soundboard sounds of cached guilds are kept up to
  date by their events.
- Type docstrings showed as `Base.Docs.DocStr(...)` in the REPL on Julia 1.11+.
- `split_message` took minutes on long texts (it's linear now) and its doc examples didn't
  match its output.
- Every `GuildUpdate` emptied the cached guild's channels and members.
- Messages cached with `CacheTTL` (the default for messages) and command cooldowns were
  never purged once expired, so they grew for as long as the bot ran.
- Reactions arriving before `Ready` threw in the cache handlers.
- `add_command!(...; permissions=PERM_MANAGE_MESSAGES)` threw a `TypeError`: only integers
  were accepted. In a thread, the parent channel's permissions are checked.
- `permissions_in` applies Discord's implicit rules: no permissions without View Channel,
  none of the sending permissions without Send Messages, and only reading while timed out.
- `heartbeat_ping` could be negative, and heartbeat times used local time, so a daylight
  saving change could look like a missed heartbeat ACK and force a reconnection.
- A failed handshake left its WebSocket open (for every reconnection attempt).
- A REST call could wait forever if reading the cache threw, or if a rate limit response had
  headers that couldn't be read; such headers also stopped the route's queue for good.
- Many more, found by testing against the documentation's examples and a live bot.
