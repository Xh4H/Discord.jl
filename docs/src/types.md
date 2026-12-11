```@meta
CurrentModule = Discord
```

# Types

This page is organized in mostly-alphabetical order.
Note that `Snowflake ===  UInt64`, `Optional{T} === Union{T, Missing}`, `Nullable{T} === Union{T, Nothing}`, and `OptionalNullable{T} === Union{T, Missing, Nothing}`.
More details [here](https://discord.com/developers/docs/reference#nullable-and-optional-resource-fields).

Most of the time, you'll receive objects of these types as return values rather than creating them yourself.
However, should you wish to create your own instances from scratch, all of these types have keyword constructors.
If a field value can be `missing`, then its keyword is optional.

```@docs
Snowflake
Permissions
Activity
ActivityTimestamps
ActivityEmoji
ActivityParty
ActivityAssets
ActivitySecrets
ActivityType
ActivityFlags
Attachment
AvatarDecorationData
AuditLog
AuditLogEntry
AuditLogChange
AuditLogOptions
ActionType
AutoModerationRule
AutoModerationTriggerMetadata
AutoModerationAction
AutoModerationActionMetadata
AutoModerationTriggerType
AutoModerationKeywordPresetType
AutoModerationEventType
AutoModerationActionType
Ban
DiscordChannel
ChannelType
ForumTag
DefaultReaction
ThreadMetadata
ThreadMember
ChannelMention
FollowedChannel
ThreadList
ClientStatus
Connection
Embed
Entitlement
EntitlementType
EmbedThumbnail
EmbedVideo
EmbedImage
EmbedProvider
EmbedAuthor
EmbedFooter
EmbedField
Emoji
AbstractGuild
Guild
UnavailableGuild
VerificationLevel
MessageNotificationLevel
ExplicitContentFilterLevel
MFALevel
PremiumTier
GuildPreview
GuildOnboarding
OnboardingPrompt
PromptOption
OnboardingMode
PromptType
GuildTemplate
WelcomeScreen
WelcomeScreenChannel
GuildWidgetSettings
GuildScheduledEvent
GuildScheduledEventEntityMetadata
GuildScheduledEventRecurrenceRule
GuildScheduledEventUser
GuildScheduledEventEntityType
GuildScheduledEventStatus
PrivacyLevel
Integration
IntegrationAccount
Invite
InviteType
Member
Message
MessageActivity
MessageType
MessageActivityType
MessageReference
MessageReferenceType
MessagePin
PinnedMessages
MessageSnapshot
MessageInteractionMetadata
MessageInteraction
MessageCall
RoleSubscriptionData
Poll
PollMedia
PollAnswer
PollAnswerCount
PollResults
Overwrite
OverwriteType
Presence
PresenceStatus
Reaction
ReactionCountDetails
ReactionType
Role
RoleTags
RoleColors
SoundboardSound
StageInstance
Sticker
StickerItem
StickerType
StickerFormatType
StickerPack
SKU
SKUType
Subscription
SubscriptionStatus
User
VoiceRegion
VoiceState
Webhook
```

## Interactions

```@docs
Interaction
InteractionType
InteractionData
InteractionDataOption
InteractionCallbackType
ResolvedData
ApplicationCommand
ApplicationCommandType
ApplicationCommandOption
ApplicationCommandOptionType
ApplicationCommandOptionChoice
ApplicationCommandPermission
ApplicationCommandPermissionType
GuildApplicationCommandPermissions
InteractionContextType
OptionValue
```

## Components

```@docs
Component
ComponentType
ButtonStyle
TextInputStyle
SelectOption
SelectDefaultValue
UnfurledMediaItem
MediaGalleryItem
MessageFlag
```
