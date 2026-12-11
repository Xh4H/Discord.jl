# Discord.jl → Discord API v10 migration plan

Working branch: `discord-api-v10`. Breaking changes are allowed (target release: `1.0.0`; planned as `0.2.0` until the review).
Reference: <https://discord.com/developers/docs>

Legend: `[ ]` todo · `[~]` in progress · `[x]` done

## Decisions

- Minimum Julia: **1.10 (LTS)**; also test on the latest release.
- No backwards compatibility with API v6 behaviour.
- Phase order: 0 → 1 → 4 → 2 / 3 / 5 → 6 (working slash-command bot before full parity).
- Testing: offline unit tests with JSON fixtures taken from the current docs, plus an opt-in
  live test suite that only runs when `DISCORD_TOKEN` (and a test guild ID) are set.

## Baseline (2026-12-11)

- Local toolchain: juliaup (Homebrew), Julia 1.13.5 default.
- With today's dependency versions (HTTP 2.17, JSON 1.13, LRUCache 1.6, OpenTrick 0.2,
  Setfield 1.2, TimeToLive 0.3) the package **does not load**:
  `UndefVarError: Messages not defined in HTTP` (`src/rest/rest.jl:71`).
- Test suite has not run yet (blocked by the above).

## Status after Phase 0

- Package loads and the suite passes on Julia 1.13.5 and 1.10.14: **259/259**
  (234 original + 25 new TTL tests).
- The ported WebSocket layer was smoke-tested against the real gateway (no token):
  HELLO → heartbeat → HEARTBEAT_ACK → clean close all work.
- Running tests on 1.10: the root `Manifest.toml` is resolved by 1.13, so use a temp env:
  `julia +lts -e 'using Pkg; Pkg.activate(temp=true); Pkg.develop(path="."); Pkg.test("Discord")'`

## Notes for later phases

- HTTP.jl 2.x retries 408/429/5xx **by default**; every request must pass `retries=0`
  so our limiter sees 429s (done in `src/rest/rest.jl`; remember for any new HTTP call).
- HTTP.jl 2.x may use HTTP/2 to discord.com, so header names can arrive lowercase;
  always read headers through `HTTP.header` (case-insensitive).
- JSON.jl 1.x parses very large numbers as `BigInt`, and `json` is no longer exported
  (imported explicitly in `src/Discord.jl`).
- **JSON.jl 1.x writes Enums by name** through `StructUtils.lower(::JSONStyle, ::Enum)`, which
  wins over a one-argument `JSON.lower`. Every enum we send needs `@jsonenum T` (the
  `:lower` boilerplate does this). Enums without it are serialized as `"AT_GAME"`, etc.
- `HTTP.Response` bodies can be `String` or `Vector{UInt8}`; read them with `bodytext(r)`.
- The REST tests (`test/rest.jl`) send real requests to Discord with a fake token (401s).
  Consider mocking HTTP so the unit suite is fully offline.
- `TypingStart.timestamp` is Unix **seconds**, but `datetime(::Int)` assumes milliseconds
  (Phase 2). `ActivityTimestamps.stop` should be read from the JSON key `end` (Phase 2).
- Rate limiter: queues are per route; routes that Discord puts in the same bucket
  (same `X-RateLimit-Bucket`) are not merged yet, so they can still see occasional 429s,
  which are handled. Queues are never removed (same as before).
- Timestamps in fixtures/tests: Julia compile time makes short sleeps flaky; wait for
  conditions with a deadline instead (see `waitfor` in `test/ratelimits.jl`).
- Doc examples omit real-world nulls. For Phase 2, check every field's nullability against the
  docs tables (`?type` = nullable, `field?` = optional), not just the examples, and re-run
  the live suite (it captures nothing to disk; use a scratch script for raw payloads).
- Any user-supplied function called from a long-lived task needs `Base.invokelatest`
  (Phase 4: interaction handlers are built on `add_handler!`, so they already get it).
- Unknown enum values (added by Discord later) are kept as unnamed enum instances:
  `Int(x)` gives the value back and it round-trips, but it prints as `<invalid #N>`.
- Some nested objects are still `Dict{Symbol, Any}`: forwarded message snapshots, scheduled
  events, stage instances, soundboard sounds, auto-moderation rules, applications,
  collectibles. Model them when their endpoints/events are added (Phases 3 and 5).

## Status after Phase 1 (2026-12-11)

- Suite: **404/404** offline on Julia 1.13.5 and 1.10.14; **422/422** with the live tests.
- Verified live with the test bot (2 guilds): login, READY, every GUILD_CREATE parsed into
  the cache, REST call + parsed error, presence update, forced resume (~0.6 s, same session),
  heartbeat ACKs after resuming, no events left as `UnknownEvent`.
- Live tests: `DISCORD_TOKEN=... [DISCORD_TEST_CHANNEL=...] julia --project -e 'using Pkg; Pkg.test()'`
  (sending a message is still untested: no test channel given yet).
- Bad tokens fail fast with a clear error on `open` and REST.

## Status after Phase 4 (2026-12-11)

- Suite: **471/471** offline on Julia 1.13.5 and 1.10.14; **499/499** with the live tests.
- Doc examples: all 61 interaction/component/command JSON examples in the docs parse (the
  one exception is a doc example with a 21-digit fake ID, larger than any snowflake); 12 are
  fixtures, and several round-trip to identical JSON.
- Verified live: application ID from READY; guild command sync (slash command with choices +
  user command), get, edit, bulk-delete; the 5 commands of `examples/interactions.jl` are
  accepted by Discord; an interaction response to a fake interaction gets Discord's
  `10062 Unknown interaction` (so the request itself is well-formed).
- **Not yet verified live:** an actual interaction (needs a human to click).

## Status after Phase 2 (2026-12-11)

- Suite: **538/538** offline on Julia 1.13.5 and 1.10.14; **566/566** with the live tests (real
  READY, GUILD_CREATE and REST payloads parse with the new types).
- 30 of the 32 relevant JSON examples of the resource docs parse; the 2 others are doc
  artifacts (a member with `user: {}`, an invite metadata fragment). Run
  `DISCORD_TOKEN=... DISCORD_GUILD=<guild id> julia --project examples/interactions.jl` and
  try `/roll`, `/fruit` (autocomplete), `/poll` (buttons, select), `/feedback` (modal) and
  right-click a user > Apps > Avatar (deferred response).

## Status after Phase 3 (2026-12-11)

- Suite: **608/608** offline on Julia 1.13.5 and 1.10.14; **644/644** with the live tests.
  Live, every event Discord sent parsed (the suite now fails on any `UnknownEvent`), and
  Discord answered `request_soundboard_sounds` and `request_channel_info`.
- Not seen live yet (need a human, or permissions/features the test guilds lack): thread,
  scheduled event, auto moderation, poll vote, soundboard and monetization events. They're
  tested with payloads built from the docs' field tables.

## Status after Phase 6 (2026-12-11)

- Suite: **654/654** offline on Julia 1.13.5 and 1.10.14; **740/740** with the live tests.
- Docs build with no warnings besides deployment being skipped locally.

## Status after Phase 5 (2026-12-11)

- Suite: **644/644** offline on Julia 1.13.5 and 1.10.14; **730/730** with the live tests.
- Live, about 90 read-only endpoint calls against the two test guilds all parsed; the
  errors were missing permissions or missing state (no welcome screen, not in voice).
- Live writes in the test channel (`DISCORD_TEST_CHANNEL`): messages with files and
  attachment descriptions, replies, edits, reactions (and cache updates from their events),
  polls (voters, end), public and private threads, invites with options, scheduled events
  (dates in UTC), application emojis from a data URI, bulk delete with a reason.
  Pins are skipped: the test bot lacks `PIN_MESSAGES`. Threads are archived, not deleted
  (the bot lacks `MANAGE_THREADS`).

## Breaking changes so far (for the CHANGELOG)

- Requires Julia 1.10; API v10 on `discord.com`.
- `Client(token; intents=INTENTS_DEFAULT)`: privileged intents (members, presences, message
  content) must be requested explicitly. Prefix commands need `INTENT_MESSAGE_CONTENT`.
- `update_status(c, since, game, status, afk)` → `update_presence(c; status, activities,
  since, afk)`. `Client(presence=...)` uses `activities` instead of `game`.
  `set_game(c, name; type, status, kwargs...)` no longer takes `since`/`afk`.
- `request_guild_members` takes one guild ID (keywords `query`, `limit`, `presences`,
  `user_ids`, `nonce`); the vector-of-guilds method is gone.
- `update_voice_state(c, guild, channel, mute=false, deaf=false)` (was exported under the
  wrong name `update_voice_status`).
- `close(c)` no longer takes `statuscode`/`zombie` keywords.
- Permissions are `Permissions` (`UInt128`) values; `Role.permissions`, `Guild.permissions`,
  `Overwrite.allow/deny` changed type. `Permission` is backed by `UInt128`.
  `PERM_MANAGE_EMOJIS` → `PERM_MANAGE_GUILD_EXPRESSIONS`,
  `PERM_START_EMBEDDED_ACTIVITIES` → `PERM_USE_EMBEDDED_ACTIVITIES`; 12 new flags.
- `OverwriteType` is `OT_ROLE = 0`, `OT_MEMBER = 1` (integers on the wire); `OT_UNKNOWN` is gone.
- `Presence` lost `game` and `roles`, gained `client_status::ClientStatus`.
  `PresenceStatus` gained `PS_INVISIBLE`.
- `Ready` lost `_trace`, gained `resume_gateway_url`, `shard`, `application`;
  `private_channels` is optional. `Resumed` has no fields. `State._trace` is gone.
- Failed `Response`s carry a `DiscordError` in `exception`.
- `reply(c, m, embed)` sends `embeds=[embed]`.
- `MessageType` values now match Discord (the old enum was off by one from 13 on: a reply to
  a slash command parsed as `MT_THREAD_STARTER_MESSAGE`); renamed to Discord's names
  (`MT_GUILD_MEMBER_JOIN` → `MT_USER_JOIN`, `MT_USER_PREMIUM_GUILD_SUBSCRIPTION*` →
  `MT_GUILD_BOOST*`); 15 new types.
- `Emoji.id` is `OptionalNullable` (partial emojis may omit it). `Member.deaf`/`mute` are
  optional (resolved members lack them); `Member` gained `permissions` (positional
  constructor takes one more argument). `Attachment.height`/`width` are nullable.
- `Message` gained `application_id`, `flags`, `components`.
- `Snowflake` is exported.
- Phase 2 renames: `CT_GUILD_NEWS` → `CT_GUILD_ANNOUNCEMENT`, `CT_GUILD_NEWS_THREAD` →
  `CT_ANNOUNCEMENT_THREAD`, `CT_GUILD_PUBLIC_THREAD` → `CT_PUBLIC_THREAD`,
  `CT_GUILD_PRIVATE_THREAD` → `CT_PRIVATE_THREAD`; `CT_GUILD_STORE` and the unused types are
  gone. `GuildEmbed`/`get_guild_embed`/`modify_guild_embed` → `GuildWidgetSettings`/
  `get_guild_widget_settings`/`modify_guild_widget`. `InviteMetadata` merged into `Invite`.
  `MessageApplication` gone (`Message.application` is a Dict). `Integration.expire_behaviour`
  → `expire_behavior`. `VoiceRegion.vip` gone.
- Many fields became optional or nullable to match the docs (e.g. `Integration`'s,
  `Webhook.channel_id`, `AuditLogEntry.user_id`, `Emoji.name`, `Invite.channel`,
  `Connection.revoked`/`integrations`), and positional constructors take the new fields.
- Timestamps are sent as ISO 8601 strings (were Unix seconds).
- Phase 5: removed `create_guild`, `delete_guild`, `create_guild_integration`,
  `modify_guild_integration`, `sync_guild_integration` and the CRUD `create(c, Guild)`,
  `delete(c, ::Guild)`, `create/update` for integrations (gone from the API).
  `modify_guild_member` returns a `Member`. `reply(c, ::Message, ...)` sends a real reply
  (pass `reference=false` for the old behavior). The `file` keyword of `create_message` still
  works, but `files` is the documented way. `delete(c, m; pinned=true)` uses the new unpin
  endpoint.
- Phase 3: `GuildMemberUpdate`, `GuildMembersChunk`, `MessageReactionAdd/Remove`,
  `TypingStart` and `ChannelPinsUpdate` have new fields (positional constructors changed);
  `ChannelPinsUpdate.last_pin_timestamp` can be missing; `VoiceServerUpdate.endpoint` can be
  `nothing`. `Guild.stage_instances/guild_scheduled_events/soundboard_sounds`,
  `AuditLog.guild_scheduled_events/auto_moderation_rules` and `Invite.guild_scheduled_event`
  are typed objects instead of Dicts. Threads in GUILD_CREATE are cached but not added to the
  guild's channels.
- Vectors of enums can be given as enum values (they could only be integers before).

---

## Phase 0: Toolchain and a passing baseline

- [x] Install Julia via juliaup
- [x] Install Julia 1.10 LTS alongside (`juliaup add lts`) to test the minimum version
- [x] Add a `[compat]` section to `Project.toml` (julia = "1.10", plus bounds for every dependency)
- [x] Port to HTTP.jl 2.x: `HTTP.Messages.Response` → `HTTP.Response`, `HTTP.content_type`
      now returns a string, built-in retries disabled, WebSockets via
      `open`/`receive`/`send`/`close(ws, CloseFrameBody)`, `WebSocketError.message.code`
- [x] JSON.jl 1.x: `dicttype=Dict{Symbol, Any}` and `JSON.lower` still work; `json` imported
      explicitly; tests that relied on serializing a `Module` throwing now use `NaN`
- [x] Drop `OpenTrick` (`HTTP.WebSockets.open(url)` returns a socket directly now)
- [x] Replace `TimeToLive` (unmaintained, no `touch`) with an internal `TTL` dict
      (`src/client/ttl.jl`, tested in `test/ttl.jl`); `LRU` uses the `maxsize` keyword
- [x] Fix pre-existing bugs found on the way: `LRUCache` was never imported (so `CacheLRU`
      threw), `filter!(f, ::Store)` dropped `f`
- [x] Package loads; existing test suite runs and passes
- [x] Replace `.travis.yml` with GitHub Actions (`.github/workflows/CI.yml`: 1.10 + latest on
      Linux, latest on macOS/Windows). Docs build job deferred to Phase 6 (`docs/Manifest.toml`
      dates from Julia 1.1)

## Phase 1: Connect to v10 (critical path)

- [x] `DISCORD_API` → `https://discord.com/api`, `API_VERSION` → 10; User-Agent in Discord's
      required `DiscordBot (url, version)` format; version `0.2.0-DEV`
- [x] Gateway intents: `Intent` flags, `INTENTS_DEFAULT`/`PRIVILEGED`/`ALL`, `has_intent`,
      `intents` keyword on `Client` (integer, `Intent`, or vector/tuple); `add_command!` warns
      once if `INTENT_MESSAGE_CONTENT` is missing
- [x] IDENTIFY: `properties` without `$`, `intents`, raw token (no `Bot ` prefix), presence
- [x] Presence: `update_presence` with `activities`; `Client(presence=...)` and `set_game` ported
- [x] Opcodes refreshed (incl. 31, 43); `request_guild_members` v10 payload
- [x] `resume_gateway_url` + `session_id` stored straight from the raw READY payload; resumes
      use them, and a failed resume falls back to a new session (backoff up to 60 s)
- [x] Close codes per the docs' "Reconnect" column: 4004/4010–4014 fatal (with a readable
      message, e.g. how to fix disallowed intents); 4007/4009 re-identify; others resume
- [x] Gateway rewrite: control opcodes handled in order in the read loop, sequence numbers
      recorded there (before: in async tasks, racy); zombie detection closes without a close
      frame (session stays resumable); jittered first heartbeat; reconnects can't overlap;
      `wait(c)` returns once the client is closed for good
- [x] Gateway send rate limit (110 / 60 s for commands; heartbeats/handshake exempt)
- [x] REST rate limiter rewrite: route keys with major parameters, `X-RateLimit-Bucket`,
      fractional `Reset`/`Reset-After`, `retry_after` in seconds, global via body/header/scope,
      proactive 45 req/s global cap; workers block instead of polling every 10 ms; 429s are
      retried inline so order is kept
- [x] Permissions: `Permissions = UInt128`, parsed from strings, sent as strings; flags synced
      with the docs (through bit 52); `permissions_in` follows Discord's algorithm (role
      overwrites combined, @everyone by guild ID)
- [x] Error responses: `DiscordError` (status, code, message, flattened field errors)
- [x] Connect-time payloads parse (tested with doc examples): READY, RESUMED, GUILD_CREATE
      (members, channels, threads, voice states, partial presences), PRESENCE_UPDATE.
      Fixed `Guild.region` (now null), `Presence` (no more `game`)
- [x] Bugs fixed on the way: enums serialized by name by JSON.jl 1.x; `dispatch` deleted
      expired handlers with an undefined variable; a throwing predicate skipped all later
      handlers; `test/rest.jl` overwrote `Base.isopen` for the rest of the run (and a handler
      test silently depended on it)
- [x] Opt-in live test suite (`test/live.jl`): connect, READY, every GUILD_CREATE, REST call
      and error, optional message send, presence, resume, heartbeat after resume
- [x] Ran the live suite with the test bot. It found two bugs that the doc examples didn't:
  - Real voice channels have `application_id: null` (and DM channels can have `name: null`):
    every GUILD_CREATE failed to parse. Fixed in `DiscordChannel`.
  - World age: tasks (and tasks they spawn) run in the world they started in, so handlers
    defined after `open(c)` (e.g. in the REPL) threw `MethodError`. User callbacks and
    rate-limited jobs are now called with `Base.invokelatest`. Regression test included.

## Phase 4: Interactions and application commands

- [x] Types: `Interaction`, `InteractionData` (commands, components and modals in one type),
      `InteractionDataOption`, `ResolvedData`, `ApplicationCommand`, `ApplicationCommandOption`,
      choices, command permissions; enums for interaction, callback, command, option, context,
      component, button and text input types; `MessageFlag` (`MF_EPHEMERAL`...)
- [x] Components: one recursive `Component` type covering all 20 component types (incl. the
      layout ones: section, container, media gallery, label...), with builders
      (`action_row`, `button`, `string_select`, `text_input`, `label`, `container`...)
- [x] Modals: `show_modal`, `modal_values` (text inputs, selects, radio/checkbox groups,
      checkboxes, file uploads)
- [x] REST: global and guild command CRUD + bulk overwrite, command permissions (edit needs a
      Bearer token, as Discord requires); `application_id(c)` from READY or `/applications/@me`
- [x] REST: create interaction response (+ `with_response`), get/edit/delete original
      response, follow-up messages
- [x] `INTERACTION_CREATE` → `InteractionCreate`
- [x] High-level API: `add_slash_command!` (with autocomplete), `add_context_command!`,
      `add_component_handler!` (string or Regex custom IDs), `add_modal_handler!`,
      `sync_commands!`; `respond`/`reply`, `defer`, `defer_update`, `update_message`,
      `autocomplete`, `edit_response`, `followup`; `option`, `command_options`,
      `subcommand`, `focused_option`, `invoker`
- [x] Example bot: `examples/interactions.jl` (slash commands, autocomplete, buttons, select,
      modal, user context command, deferred response)
- [x] Docs: new "Interactions" page; endpoints, event and types added to the other pages
- [x] Rate limiter: idle queues (and their tasks) are removed after 60 s, since every
      interaction token is its own route; interaction callbacks skip the global limit
- [x] Fixed on the way: `MessageType` values (see breaking changes); vectors of enums could
      not be built from enum values; `Snowflake` wasn't exported
- [ ] Verify with a real user (see "Status after Phase 4")
- [ ] (Deferred) HTTP interactions endpoint with Ed25519 signature verification: needs a
      crypto dependency; gateway interactions cover bots that stay connected
- [ ] (Phase 5) File attachments in interaction responses and followups (multipart)

## Phase 2: Refresh the data models

Method: a script compares every struct with the field tables of the docs (missing fields,
optional `field?` and nullable `?type` markers), and every JSON example in the resource docs
is parsed with its type. All differences left are deliberate (GUILD_CREATE-only fields on
`Guild`, gateway-only fields on `Message`, invite metadata merged into `Invite`).

- [x] `User` (`global_name`, `avatar_decoration_data`, `banner`, `accent_color`, flags,
      `system`, `premium_type`, collectibles, primary guild); `AvatarDecorationData`
- [x] `Member` (`avatar`, `banner`, `communication_disabled_until`, `flags`, `pending`,
      decoration); `joined_at` nullable
- [x] `Guild` (premium tier/count, NSFW level, stickers, welcome screen, locale, public
      updates/rules/safety alerts channels, system channel flags, approximate counts, incidents;
      GUILD_CREATE `threads`, stage instances, scheduled events, soundboard sounds);
      `PremiumTier`, `WelcomeScreen`; dropped `embed_*`
- [x] `DiscordChannel` + `ChannelType` (forum/media/directory, announcement threads renamed,
      store and unused types dropped; thread metadata/member, tags, `default_*` fields, flags,
      `rtc_region`, `app_permissions`...); `ForumTag`, `DefaultReaction`, `ThreadMember.member`
- [x] `Message` (`message_reference`, `referenced_message`, `message_snapshots`,
      `interaction_metadata`, `thread`, stickers, `poll`, `call`, `mention_channels`,
      role subscriptions; string or integer `nonce`); `MessageApplication` replaced by a Dict
- [x] `MessageType` enum (fill gaps, explicit values) — done in Phase 4
- [x] `Role` (`colors`, `tags`, icon, unicode emoji, `flags`), `Emoji` (`available`, nullable
      name), `Embed` (+ media fields, flags), `Attachment` (title, description, content type,
      voice message and clip fields...), `Reaction` (super reactions), `Invite` (type, inviter,
      targets, expiry, metadata), `Webhook` (type, application, source guild/channel, url),
      `VoiceState`, `Integration`, `Connection`, `Activity`, `ClientStatus`, `Sticker`
- [x] Audit logs: all 75 action types (50 were missing), new options, nullable `user_id`,
      new lists in `AuditLog`
- [x] Remove dead types: `GuildEmbed` (→ `GuildWidgetSettings` + widget endpoints),
      `MessageApplication`, `InviteMetadata` (merged into `Invite`), store channels
- [x] Robust datetime parsing (any fraction, `Z`, offsets converted to UTC); timestamps sent
      as ISO 8601; tolerant parsing of unknown enum values
- [x] Parsing tests against JSON examples from the docs (`test/models.jl`, 7 more fixtures)
- [x] Bugs fixed on the way: `ActivityTimestamps.stop` never read Discord's `end`; ISO
      timestamps with `Z` crashed and offsets were ignored; DateTimes were sent as Unix seconds;
      audit log options with a type didn't parse and lowered from the wrong fields; audit log
      changes lowered `old_value` as the new value; some documented types weren't exported

## Phase 3: Missing gateway events

All 79 dispatch events of the docs are parsed (34 before; Hello, Reconnect and Invalid
Session are opcodes, handled by the gateway). A test checks the list against the docs.

- [x] Threads: `THREAD_CREATE/UPDATE/DELETE/LIST_SYNC/MEMBER_UPDATE/MEMBERS_UPDATE`; threads
      are cached with the channels (from GUILD_CREATE too), but not listed in a guild's channels
- [x] `INTERACTION_CREATE` (see Phase 4)
- [x] `MESSAGE_REACTION_REMOVE_EMOJI`, `MESSAGE_POLL_VOTE_ADD/REMOVE`; burst reaction fields
- [x] `GUILD_STICKERS_UPDATE` (cached), `GUILD_AUDIT_LOG_ENTRY_CREATE`
- [x] `GUILD_SCHEDULED_EVENT_*`, `STAGE_INSTANCE_*`, `INVITE_CREATE/DELETE`
- [x] `INTEGRATION_CREATE/UPDATE/DELETE`, `AUTO_MODERATION_*`
- [x] `ENTITLEMENT_*`, `SUBSCRIPTION_*`, `APPLICATION_COMMAND_PERMISSIONS_UPDATE`,
      `GUILD_SOUNDBOARD_*`, `SOUNDBOARD_SOUNDS`, `VOICE_CHANNEL_EFFECT_SEND`,
      `VOICE_CHANNEL_STATUS_UPDATE`, `VOICE_CHANNEL_START_TIME_UPDATE`, `CHANNEL_INFO`,
      `RATE_LIMITED`
- [x] New fields of existing events (`GUILD_MEMBER_UPDATE`, `GUILD_MEMBERS_CHUNK`, reactions,
      `TYPING_START`, `CHANNEL_PINS_UPDATE`, nullable `VOICE_SERVER_UPDATE` endpoint)
- [x] New types: `AutoModerationRule`, `GuildScheduledEvent`, `StageInstance`,
      `SoundboardSound`, `Entitlement`, `Subscription` (replacing Dicts in `Guild`,
      `AuditLog`, `Invite`)
- [x] Gateway commands `request_soundboard_sounds` (op 31), `request_channel_info` (op 43)
- [x] Cache handlers in `Defaults.jl` (threads, stickers, reaction emoji removal, member
      updates keep all fields, members chunk presences)
- [x] Bugs fixed on the way: activities with buttons made PRESENCE_UPDATE and GUILD_CREATE
      fail to parse; TYPING_START timestamps were read as milliseconds (dates in 1970);
      CHANNEL_DELETE deleted the cached guild with the channel's ID instead of removing the
      channel from its guild; MESSAGE_DELETE_BULK touched the guild ID in the channel cache;
      reactions were matched by name only (two custom emojis with the same name were mixed up)
- Moved to Phase 5: the `EVENTS_FIRED` table in `src/rest/rest.jl`, which maps endpoints to
  the events they fire, follows the endpoints

## Phase 5: REST coverage

Method: a script lists the routes of the docs (`<Route>` tags) and of `src/rest/endpoints/`.
Of 220 routes usable by bots, 111 were missing; all are covered now, except the ones below.

- [x] Multipart uploads, for every endpoint with a JSON body: `files` (paths, `name =>
      content`, or the old open file), `files[n]` parts + `attachments` in `payload_json`
      (in `data` for interaction responses, in `message` for forum posts); the body is built
      as bytes so that a rate-limited request can be retried
- [x] `allowed_mentions`, `message_reference`, flags, polls: passed as keywords;
      `reply(c, ::Message, ...)` now sends a real reply (`message_reference`)
- [x] `X-Audit-Log-Reason`: `reason` keyword on all mutating endpoints (and CRUD `delete`)
- [x] Thread endpoints (start from message / without / forum post, join/leave, members,
      archived lists, active guild threads); threads from REST are cached
- [x] Stickers (+ packs, multipart creation), scheduled events, stage instances,
      auto-moderation, soundboard, guild templates, welcome screen, onboarding, preview,
      widget, incident actions, member search, bulk ban, role member counts, computed
      permissions (guild and channel), voice states, voice channel status, polls (voters, end),
      new pins endpoints (old ones marked deprecated), crossposting, follow announcement
      channel, group DM recipients, delete reactions for one emoji, application emojis,
      entitlements/SKUs/subscriptions, application, role connection metadata, gateway, invite
      target users, guild message search
- [x] Reactions: `get_reactions` takes `type`/`after`/`limit`; emojis can be `Emoji` objects
- [x] Removed endpoints that are gone: `create_guild`, `delete_guild`,
      `create/modify/sync_guild_integration` (guild embed was removed in Phase 2)
- [x] CRUD layer: removed calls, new types (auto moderation, scheduled events, stage
      instances, stickers, soundboard sounds, templates), reasons on `delete`
- [x] `EVENTS_FIRED` updated (pins, threads, stickers, bulk ban, members), stray slash fixed
- [x] `encode_emoji` and `data_uri` (images/sounds for JSON bodies) documented
- [x] Responses: `unwrap` for wrapped values (`{"users": [...]}`), computed permissions,
      ID maps, CSV lists; dates sent as ISO 8601 in UTC in bodies and queries, ID lists
      joined with commas
- [x] Bugs fixed on the way: `create_channel_invite` took its options as positional
      arguments (never sent); `create_guild_ban` and `begin_guild_prune` sent their options in
      the query string instead of the body; `modify_guild_member` dropped the returned member
- Not covered, on purpose: OAuth2-only user endpoints (connections, current user guild
  member, role connections, group DM creation needs user tokens), Slack/GitHub-compatible
  webhooks, the disabled batch command permissions endpoint, and the Social SDK (lobbies,
  identity profiles)

## Phase 6: Docs, examples, release

- [x] Tutorial rewritten: Developer Portal setup, intents, and a currency bot with slash
      commands, options, ephemeral replies, allowed mentions and buttons
      (`examples/wager.jl`, checked with fake interactions)
- [x] Examples: text-command examples ask for `INTENT_MESSAGE_CONTENT` (checked with fake
      messages); `commands.jl` shows parsing, fallbacks and help; `rest.jl`/`crud.jl` work in a
      given channel (files, replies, threads, reasons) and were run live; `test/examples.jl`
      loads every example
- [x] README and docs home: requirements, bot setup, intents, a slash command example, CI badge
- [x] Docs build with Documenter 1.x (strict checks pass); stale docs Manifest removed;
      `.github/workflows/docs.yml` deploys to `gh-pages` from `master` and tags
- [x] Replace all `discordapp.com` doc links with `discord.com` (done in Phase 5)
- [x] Version `0.2.0`, `CHANGELOG.md` with the breaking changes
- [x] Chris de Graaf removed from the authors (`Project.toml`, docs); still credited in the
      README, and the LICENSE copyright line is unchanged
- Left to the maintainer: merge `discord-api-v10` into `master`, check that GitHub Pages
  serves `gh-pages`, tag `v1.0.0`, and register the package in General (see "Release")

## Review fixes (2026-12-11)

A code review of the branch, then fixes for everything it found. Suite: **716/716** offline
on Julia 1.13.5 and 1.10.14; docs build (with doctests) clean; live suite passes.

- [x] Bugs: `add_command!` dropped three fallbacks; `set_prefix!(c, ::Char, guild)` set the
      global prefix; expired handlers were never removed (and could run once more); `Union`
      handlers dropped `until`; `sameemoji` threw on a `missing` emoji ID; member removal threw
      for unavailable guilds; `upload_file` leaked a file handle; help wasn't sorted; command
      cooldowns could index `nothing`; the cache flag was read asynchronously (`set_cache`
      slept to work around it); members were never served from the cache (`/members/{id}`);
      `@fielddoc` stored `DocStr` reprs as docstrings on Julia 1.11+
- [x] Dedup: `@endpoint` macro for 200 REST wrappers (uniform keywords and `reason`);
      `:wrapper` boilerplate for 31 single-object events; one `fetchmacro` for the four
      `@fetch` macros; generated component builders; `walk_options`; `Defaults.jl` helpers
      (`cached_guild`, `touch_ids`, `remove_member!`, `update_guild_list!`); `plaintext`;
      one `Handler` constructor; `add_handler!` forwards keywords and uses `Base.uniontypes`
- [x] Design: one interaction router (O(1), one handler per interaction); default guild
      handlers use `cache!` (no full guild rebuild per GUILD_CREATE/UPDATE) and commands read
      the cached guild; `wait(c)` and waiting handlers use events/timers instead of polling;
      `Opcode` enum; `shard` keyword and a recommended-shards warning; cache handlers for
      scheduled events, stage instances and soundboard sounds; guild outages keep the guild;
      bodyless requests send `{}`; linear `split_message`; locks instead of semaphores;
      `Base.tryparse(c, ...)` → `tryparseval`
- [x] Docs and nits: stale `create_guild` examples, CRUD pins use `get_channel_pins`,
      `<@id>` member mentions, word boundary in default command patterns, typos, TODOs
- [x] Re-run the live suite: **808/808** with `DISCORD_TEST_CHANNEL` (pins included);
      **720/720** offline on Julia 1.13.5 and 1.10.14; docs build clean; `examples/rest.jl` and
      `examples/crud.jl` run live

Follow-up (same day): `ResponseFuture{T}` (a one-slot `Channel`) replaces `Distributed.Future`
for REST results; `modify_current_user_nick` goes through `modify_current_member`; CRUD
`update(c, member, role, guild)` takes `reason`; `delete(c, ::Vector{Message})` checks its
input; `add_handler!` documents that handlers of different events can interleave. Suite:
**720/720** on 1.13.5 and 1.10.14, docs build clean.
Still open, on purpose: merging routes that share a rate limit bucket; deprecating
`compile=true` (it runs handlers on mock events) and the `mock` machinery behind it.

Second pass (same day): `GUILD_UPDATE` emptied cached guild channels and
members; expired `TTL` entries (default message cache, cooldowns) were never purged;
reactions before READY threw (`nothing` checked with `ismissing`); `permissions` keyword of
`add_command!` rejected `Permission`s, threads now use their parent's overwrites;
`permissions_in` implicit rules (view, send, timeouts); UTC heartbeat times and a
non-negative `heartbeat_ping`; WebSocket closed when the handshake fails; REST futures always
resolve (cache read errors, unreadable 429 headers) and odd rate limit headers no longer kill
a queue. Suite: **735/735** on 1.13.5 and 1.10.14, docs build clean.

## Release

- [x] `compile=true` deprecated (ignored, with a deprecation warning): it ran handlers on mock
      events, and the help command made a REST call when added
- [x] Version `1.0.0`; the User-Agent reads it from `Project.toml`
- [ ] Registration: the name `Discord` is registered in General for
      `christopher-dG/Discord.jl` (archived; UUID `e67e5439-1494-44b2-b9ab-d191a16377ec`,
      versions 0.1.0 and 0.1.1). That's a separate rewrite started in 2020, with no history in
      common with this repo (UUID `fcbf000d-02fd-53f1-af91-d952191673d3`). Plan: take over the
      name, with Chris de Graaf's agreement (UUID switched to `e67e5439-…`, repo URL changed
      in General), or else register under another name.

