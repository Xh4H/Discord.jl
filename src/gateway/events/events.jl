export AbstractEvent,
    FallbackEvent,
    UnknownEvent,
    RateLimited

"""
An incoming event sent over the gateway. Also a catch-all event: Handlers defined on this
type will execute on all events.
"""
abstract type AbstractEvent end

"""
A type for defining handlers on any events which would otherwise have no non-default
handler. Handlers for this type must accept an [`AbstractEvent`](@ref).
"""
abstract type FallbackEvent <: AbstractEvent end

function mock(::Union{Type{AbstractEvent}, Type{FallbackEvent}})
    subs = subtypes(AbstractEvent)
    return mock(subs[rand(1:length(subs))])
end

"""
An unknown event. When an event can't be parsed, due to an unknown type or any other error,
it will appear as an `UnknownEvent`. The fields follow the schema defined
[here](https://discordapp.com/developers/docs/topics/gateway#payloads).
"""
struct UnknownEvent <: AbstractEvent
    t::String
    d::Dict{Symbol, Any}
    s::Nullable{Int}
end
@boilerplate UnknownEvent :mock
UnknownEvent(; kwargs...) = UnknownEvent(kwargs[:t], kwargs[:d], kwargs[:s])
UnknownEvent(d::Dict{Symbol, Any}) = UnknownEvent(; d...)

"""
Sent when a gateway command is rate limited, e.g. [`request_guild_members`](@ref). `meta`
depends on the command: for `opcode` 8 (guild members), it has `guild_id` and `nonce`.
"""
struct RateLimited <: AbstractEvent
    opcode::Int
    retry_after::Float64
    meta::Dict{Symbol, Any}
end
@boilerplate RateLimited :constructors :docs :mock

include("ready.jl")
include("resumed.jl")
include("channels.jl")
include("guilds.jl")
include("messages.jl")
include("presence.jl")
include("voice.jl")
include("webhooks.jl")
include("interactions.jl")
include("threads.jl")
include("moderation.jl")
include("scheduled_events.jl")
include("soundboard.jl")
include("integrations.jl")
include("invites.jl")
include("stage_instances.jl")
include("monetization.jl")

const EVENT_TYPES = Dict{String, Type{<:AbstractEvent}}(
    "READY"                       => Ready,
    "RESUMED"                     => Resumed,
    "CHANNEL_CREATE"              => ChannelCreate,
    "CHANNEL_UPDATE"              => ChannelUpdate,
    "CHANNEL_DELETE"              => ChannelDelete,
    "CHANNEL_PINS_UPDATE"         => ChannelPinsUpdate,
    "GUILD_CREATE"                => GuildCreate,
    "GUILD_UPDATE"                => GuildUpdate,
    "GUILD_DELETE"                => GuildDelete,
    "GUILD_BAN_ADD"               => GuildBanAdd,
    "GUILD_BAN_REMOVE"            => GuildBanRemove,
    "GUILD_EMOJIS_UPDATE"         => GuildEmojisUpdate,
    "GUILD_INTEGRATIONS_UPDATE"   => GuildIntegrationsUpdate,
    "GUILD_MEMBER_ADD"            => GuildMemberAdd,
    "GUILD_MEMBER_REMOVE"         => GuildMemberRemove,
    "GUILD_MEMBER_UPDATE"         => GuildMemberUpdate,
    "GUILD_MEMBERS_CHUNK"         => GuildMembersChunk,
    "GUILD_ROLE_CREATE"           => GuildRoleCreate,
    "GUILD_ROLE_UPDATE"           => GuildRoleUpdate,
    "GUILD_ROLE_DELETE"           => GuildRoleDelete,
    "MESSAGE_CREATE"              => MessageCreate,
    "MESSAGE_UPDATE"              => MessageUpdate,
    "MESSAGE_DELETE"              => MessageDelete,
    "MESSAGE_DELETE_BULK"         => MessageDeleteBulk,
    "MESSAGE_REACTION_ADD"        => MessageReactionAdd,
    "MESSAGE_REACTION_REMOVE"     => MessageReactionRemove,
    "MESSAGE_REACTION_REMOVE_ALL" => MessageReactionRemoveAll,
    "PRESENCE_UPDATE"             => PresenceUpdate,
    "TYPING_START"                => TypingStart,
    "USER_UPDATE"                 => UserUpdate,
    "VOICE_STATE_UPDATE"          => VoiceStateUpdate,
    "VOICE_SERVER_UPDATE"         => VoiceServerUpdate,
    "WEBHOOKS_UPDATE"             => WebhooksUpdate,
    "INTERACTION_CREATE"          => InteractionCreate,
    "APPLICATION_COMMAND_PERMISSIONS_UPDATE" => ApplicationCommandPermissionsUpdate,
    "AUTO_MODERATION_RULE_CREATE"            => AutoModerationRuleCreate,
    "AUTO_MODERATION_RULE_UPDATE"            => AutoModerationRuleUpdate,
    "AUTO_MODERATION_RULE_DELETE"            => AutoModerationRuleDelete,
    "AUTO_MODERATION_ACTION_EXECUTION"       => AutoModerationActionExecution,
    "CHANNEL_INFO"                           => ChannelInfo,
    "VOICE_CHANNEL_STATUS_UPDATE"            => VoiceChannelStatusUpdate,
    "VOICE_CHANNEL_START_TIME_UPDATE"        => VoiceChannelStartTimeUpdate,
    "VOICE_CHANNEL_EFFECT_SEND"              => VoiceChannelEffectSend,
    "THREAD_CREATE"                          => ThreadCreate,
    "THREAD_UPDATE"                          => ThreadUpdate,
    "THREAD_DELETE"                          => ThreadDelete,
    "THREAD_LIST_SYNC"                       => ThreadListSync,
    "THREAD_MEMBER_UPDATE"                   => ThreadMemberUpdate,
    "THREAD_MEMBERS_UPDATE"                  => ThreadMembersUpdate,
    "ENTITLEMENT_CREATE"                     => EntitlementCreate,
    "ENTITLEMENT_UPDATE"                     => EntitlementUpdate,
    "ENTITLEMENT_DELETE"                     => EntitlementDelete,
    "GUILD_AUDIT_LOG_ENTRY_CREATE"           => GuildAuditLogEntryCreate,
    "GUILD_STICKERS_UPDATE"                  => GuildStickersUpdate,
    "GUILD_SCHEDULED_EVENT_CREATE"           => GuildScheduledEventCreate,
    "GUILD_SCHEDULED_EVENT_UPDATE"           => GuildScheduledEventUpdate,
    "GUILD_SCHEDULED_EVENT_DELETE"           => GuildScheduledEventDelete,
    "GUILD_SCHEDULED_EVENT_USER_ADD"         => GuildScheduledEventUserAdd,
    "GUILD_SCHEDULED_EVENT_USER_REMOVE"      => GuildScheduledEventUserRemove,
    "GUILD_SOUNDBOARD_SOUND_CREATE"          => GuildSoundboardSoundCreate,
    "GUILD_SOUNDBOARD_SOUND_UPDATE"          => GuildSoundboardSoundUpdate,
    "GUILD_SOUNDBOARD_SOUND_DELETE"          => GuildSoundboardSoundDelete,
    "GUILD_SOUNDBOARD_SOUNDS_UPDATE"         => GuildSoundboardSoundsUpdate,
    "SOUNDBOARD_SOUNDS"                      => SoundboardSounds,
    "INTEGRATION_CREATE"                     => IntegrationCreate,
    "INTEGRATION_UPDATE"                     => IntegrationUpdate,
    "INTEGRATION_DELETE"                     => IntegrationDelete,
    "INVITE_CREATE"                          => InviteCreate,
    "INVITE_DELETE"                          => InviteDelete,
    "MESSAGE_REACTION_REMOVE_EMOJI"          => MessageReactionRemoveEmoji,
    "MESSAGE_POLL_VOTE_ADD"                  => MessagePollVoteAdd,
    "MESSAGE_POLL_VOTE_REMOVE"               => MessagePollVoteRemove,
    "STAGE_INSTANCE_CREATE"                  => StageInstanceCreate,
    "STAGE_INSTANCE_UPDATE"                  => StageInstanceUpdate,
    "STAGE_INSTANCE_DELETE"                  => StageInstanceDelete,
    "SUBSCRIPTION_CREATE"                    => SubscriptionCreate,
    "SUBSCRIPTION_UPDATE"                    => SubscriptionUpdate,
    "SUBSCRIPTION_DELETE"                    => SubscriptionDelete,
    "RATE_LIMITED"                           => RateLimited,
)
