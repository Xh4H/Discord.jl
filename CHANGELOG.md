# Changelog

## 0.2.0

Discord.jl is updated to version 10 of the Discord API, the only one Discord supports, and
to current Julia. This release has many breaking changes: the API it was written for (v6)
no longer exists, and neither do many of its endpoints, fields and events.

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

**REST**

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

### Fixed

- `create_channel_invite` never sent its options; `create_guild_ban` and
  `begin_guild_prune` sent theirs in the query string.
- `ActivityTimestamps.stop` never read Discord's `end`.
- Activities with buttons broke `PresenceUpdate` and `GuildCreate`.
- Deleted channels and bulk-deleted messages were not removed from the cache correctly.
- Enums were sent by name instead of by value.
- A predicate that threw skipped all later handlers, and expired handlers made `dispatch`
  fail.
- Many more, found by testing against the documentation's examples and a live bot.
