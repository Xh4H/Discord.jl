# Discord.jl → Discord API v10 migration plan

Working branch: `discord-api-v10`. Breaking changes are allowed (target release: `0.2.0`).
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
- `Base.wait(::Client)` now polls once per second (no condition to wait on); replace with a
  proper event in the Phase 1 gateway rewrite.
- `State._trace` / `Ready._trace` no longer exist in v10 READY payloads.
- `test/rest.jl:47` redefines `Base.isopen(::Client)` (method overwrite warning); clean up
  when the gateway is rewritten.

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

- [ ] `DISCORD_API` → `https://discord.com/api`, `API_VERSION` → 10
- [ ] Gateway intents: `Intent` flags enum, `intents` keyword on `Client`, sensible defaults
      (non-privileged intents; document that `MESSAGE_CONTENT` is needed for prefix commands)
- [ ] IDENTIFY: `properties` keys without `$` (`os`, `browser`, `device`), send `intents`
- [ ] Presence: `game` → `activities` (array); update `update_status`, `Client(presence=...)`,
      and the `set_game` helper
- [ ] Opcode names (`PRESENCE_UPDATE`, `VOICE_STATE_UPDATE`); `request_guild_members`
      payload (`guild_id` is a single ID, `presences`, `user_ids`, `nonce`)
- [ ] Use `resume_gateway_url` from READY when resuming; keep `session_id` and seq
- [ ] Refresh close codes and decide which ones allow a reconnect (4004, 4010–4014 are fatal)
- [ ] Rewrite the WebSocket layer for HTTP 2.x (reader task + send loop; correct zombie and
      heartbeat-ACK handling; jitter on the first heartbeat)
- [ ] Gateway send rate limit (120 events / 60 s)
- [ ] REST rate limiter: `X-RateLimit-Bucket`, fractional `X-RateLimit-Reset(-After)`,
      `retry_after` in **seconds** (float), `X-RateLimit-Scope`, global limit
- [ ] Permissions are serialized as **strings** and exceed 64 bits: parse to a wide integer type,
      add the new permission flags, fix `has_permission` / `permissions_in`
- [ ] Error responses: parse the JSON error body (`code`, `message`, `errors`) into `Response`
- [ ] Live smoke test: connect, receive READY / GUILD_CREATE, send a message, reconnect/resume

## Phase 4: Interactions and application commands

- [ ] Types: `ApplicationCommand`, `ApplicationCommandOption` (+ choices, types),
      `Interaction`, `InteractionData`, `ResolvedData`, `InteractionResponse`
- [ ] Components: `ActionRow`, `Button`, `StringSelect`/user/role/channel selects, `TextInput`;
      newer layout components (sections, containers, etc.) if in scope
- [ ] Modals
- [ ] REST: global and guild command CRUD + bulk overwrite, command permissions
- [ ] REST: create interaction response, get/edit/delete original response, follow-up messages
- [ ] `INTERACTION_CREATE` event + handler plumbing
- [ ] High-level helper for slash commands (counterpart to `add_command!`), with autocomplete
- [ ] Example bot using slash commands + buttons
- [ ] (Optional) HTTP interactions endpoint with Ed25519 signature verification

## Phase 2: Refresh the data models

- [ ] `User` (`global_name`, discriminator `"0"`, `avatar_decoration_data`, `banner`, flags)
- [ ] `Member` (`avatar`, `communication_disabled_until`, `flags`, `pending`)
- [ ] `Guild` (features, NSFW level, premium fields, `stickers`, threads, stage instances, …)
- [ ] `DiscordChannel` + `ChannelType` (forum/media, threads, tags, `default_*` fields, flags)
- [ ] `Message` (`message_reference`, `referenced_message`, `flags`, `components`,
      `sticker_items`, `thread`, `interaction_metadata`, `poll`, `message_snapshots`, …)
- [ ] `MessageType` enum (fill gaps, explicit values)
- [ ] `Role` (`tags`, icon, `flags`), `Emoji`, `Embed`, `Attachment`, `Invite`, `Webhook`,
      `Integration`, `AuditLog` (new action types), `VoiceState`, `Activity`, `Presence`
- [ ] Remove dead types: `GuildEmbed` (→ widget), `MessageApplication`, store channels
- [ ] Robust datetime parsing (microseconds, `Z`/offset); tolerant parsing of nullable fields
- [ ] Parsing tests against JSON examples from the docs

## Phase 3: Missing gateway events

- [ ] Threads: `THREAD_CREATE/UPDATE/DELETE/LIST_SYNC/MEMBER_UPDATE/MEMBERS_UPDATE`
- [ ] `INTERACTION_CREATE` (see Phase 4)
- [ ] `MESSAGE_REACTION_REMOVE_EMOJI`, `MESSAGE_POLL_VOTE_ADD/REMOVE`
- [ ] `GUILD_STICKERS_UPDATE`, `GUILD_EMOJIS_UPDATE` (check shape), `GUILD_AUDIT_LOG_ENTRY_CREATE`
- [ ] `GUILD_SCHEDULED_EVENT_*`, `STAGE_INSTANCE_*`, `INVITE_CREATE/DELETE`
- [ ] `INTEGRATION_CREATE/UPDATE/DELETE`, `AUTO_MODERATION_*`
- [ ] `ENTITLEMENT_*`, `APPLICATION_COMMAND_PERMISSIONS_UPDATE`, `GUILD_SOUNDBOARD_*`
- [ ] Update the `EVENTS_FIRED` table in `src/rest/rest.jl` and the cache handlers in `Defaults.jl`

## Phase 5: REST coverage

- [ ] Multipart uploads: `files[n]` + `attachments` in `payload_json` (messages, webhooks,
      interaction responses)
- [ ] `allowed_mentions`, replies (`message_reference`), message flags, polls
- [ ] `X-Audit-Log-Reason` header support on all mutating endpoints
- [ ] Thread endpoints (start thread, join/leave, members, archived lists)
- [ ] Stickers, scheduled events, stage instances, auto-moderation, guild widget,
      onboarding / welcome screen, guild templates
- [ ] Reactions (`type` for burst reactions), crossposting, follow announcement channel
- [ ] Remove endpoints that are gone (e.g. guild embed)
- [ ] Bring the CRUD layer (`src/rest/crud/`) in line with the new types

## Phase 6: Docs, examples, release

- [ ] Update `docs/` (Documenter), with a tutorial covering intents + slash commands
- [ ] Update `examples/`
- [ ] README (requirements, intents, privileged intent setup in the developer portal)
- [ ] Replace all `discordapp.com` doc links with `discord.com`
- [ ] Bump the version to `0.2.0`, write a CHANGELOG with the breaking changes
