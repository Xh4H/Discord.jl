```@meta
CurrentModule = Discord
```

# Events

Note that `Snowflake === UInt64`.
`Union`s with `Nothing` indicate that a field is nullable, whereas `Union`s with `Missing` indicate that a field is optional.
More details [here](https://discord.com/developers/docs/reference#nullable-and-optional-resource-fields).

```@docs
AbstractEvent
FallbackEvent
UnknownEvent
RateLimited
```

## Channels

```@docs
ChannelCreate
ChannelUpdate
ChannelDelete
ChannelPinsUpdate
```

## Threads

```@docs
ThreadCreate
ThreadUpdate
ThreadDelete
ThreadListSync
ThreadMemberUpdate
ThreadMembersUpdate
```

## Guilds

```@docs
GuildCreate
GuildUpdate
GuildDelete
GuildBanAdd
GuildBanRemove
GuildEmojisUpdate
GuildStickersUpdate
GuildIntegrationsUpdate
GuildMemberAdd
GuildMemberRemove
GuildMemberUpdate
GuildMembersChunk
GuildRoleCreate
GuildRoleUpdate
GuildRoleDelete
GuildAuditLogEntryCreate
GuildScheduledEventCreate
GuildScheduledEventUpdate
GuildScheduledEventDelete
GuildScheduledEventUserAdd
GuildScheduledEventUserRemove
GuildSoundboardSoundCreate
GuildSoundboardSoundUpdate
GuildSoundboardSoundDelete
GuildSoundboardSoundsUpdate
SoundboardSounds
IntegrationCreate
IntegrationUpdate
IntegrationDelete
InviteCreate
InviteDelete
```

## Auto Moderation

```@docs
AutoModerationRuleCreate
AutoModerationRuleUpdate
AutoModerationRuleDelete
AutoModerationActionExecution
```

## Messages

```@docs
MessageCreate
MessageUpdate
MessageDelete
MessageDeleteBulk
MessageReactionAdd
MessageReactionRemove
MessageReactionRemoveAll
MessageReactionRemoveEmoji
MessagePollVoteAdd
MessagePollVoteRemove
```

## Presence

```@docs
PresenceUpdate
TypingStart
UserUpdate
```

## Voice

```@docs
VoiceStateUpdate
VoiceServerUpdate
VoiceChannelEffectSend
VoiceChannelEffectAnimationType
VoiceChannelStatusUpdate
VoiceChannelStartTimeUpdate
ChannelInfo
ChannelInfoChannel
StageInstanceCreate
StageInstanceUpdate
StageInstanceDelete
```

## Webhooks

```@docs
WebhooksUpdate
```

## Interactions

```@docs
InteractionCreate
ApplicationCommandPermissionsUpdate
```

## Monetization

```@docs
EntitlementCreate
EntitlementUpdate
EntitlementDelete
SubscriptionCreate
SubscriptionUpdate
SubscriptionDelete
```

## Connecting

```@docs
Ready
Resumed
```
