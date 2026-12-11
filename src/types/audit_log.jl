export AuditLog,
    AuditLogEntry,
    AuditLogChange,
    AuditLogOptions

const AUDIT_LOG_CHANGE_TYPES = Dict(
    "name"                          => (String, Guild),
    "icon_hash"                     => (String, Guild) ,
    "splash_hash"                   => (String, Guild),
    "owner_id"                      => (Snowflake, Guild),
    "region"                        => (String, Guild),
    "afk_channel_id"                => (Snowflake, Guild),
    "afk_timeout"                   => (Int, Guild),
    "mfa_level"                     => (MFALevel, Guild),
    "verification_level"            => (VerificationLevel, Guild),
    "explicit_content_filter"       => (ExplicitContentFilterLevel, Guild),
    "default_message_notifications" => (MessageNotificationLevel, Guild),
    "vanity_url_code"               => (String, Guild),
    "\$add"                         => (Vector{Role}, Guild),
    "\$remove"                      => (Vector{Role}, Guild),
    "prune_delete_days"             => (Int, Guild),
    "widget_enabled"                => (Bool, Guild),
    "widget_channel_id"             => (Snowflake, Guild),
    "position"                      => (Int, DiscordChannel),
    "topic"                         => (String, DiscordChannel),
    "bitrate"                       => (Int, DiscordChannel),
    "permission_overwrites"         => (Vector{Overwrite}, DiscordChannel),
    "nsfw"                          => (Bool, DiscordChannel),
    "application_id"                => (Snowflake, DiscordChannel),
    "permissions"                   => (Permissions, Role),
    "color"                         => (Int, Role),
    "hoist"                         => (Bool, Role),
    "mentionable"                   => (Bool, Role),
    "allow"                         => (Permissions, Role),
    "deny"                          => (Permissions, Role),
    "code"                          => (String, Invite),
    "channel_id"                    => (Snowflake, Invite),
    "inviter_id"                    => (Snowflake, Invite),
    "max_uses"                      => (Int, Invite),
    "uses"                          => (Int, Invite),
    "max_age"                       => (Int, Invite),
    "temporary"                     => (Bool, Invite),
    "deaf"                          => (Bool, User),
    "mute"                          => (Bool, User),
    "nick"                          => (String, User),
    "avatar_hash"                   => (String, User),
    "id"                            => (Snowflake, Any),
    "type"                          => (Any, Any),
    # Undocumented.
    "rate_limit_per_user"           => (Int, DiscordChannel),
)

"""
[`AuditLog`](@ref) action types.
More details [here](https://discord.com/developers/docs/resources/audit-log#audit-log-entry-object-audit-log-events).
"""
@enum ActionType begin
    AT_GUILD_UPDATE=1
    AT_CHANNEL_CREATE=10
    AT_CHANNEL_UPDATE=11
    AT_CHANNEL_DELETE=12
    AT_CHANNEL_OVERWRITE_CREATE=13
    AT_CHANNEL_OVERWRITE_UPDATE=14
    AT_CHANNEL_OVERWRITE_DELETE=15
    AT_CHANNEL_POSITION_UPDATE=16
    AT_MEMBER_KICK=20
    AT_MEMBER_PRUNE=21
    AT_MEMBER_BAN_ADD=22
    AT_MEMBER_BAN_REMOVE=23
    AT_MEMBER_UPDATE=24
    AT_MEMBER_ROLE_UPDATE=25
    AT_MEMBER_MOVE=26
    AT_MEMBER_DISCONNECT=27
    AT_BOT_ADD=28
    AT_ROLE_CREATE=30
    AT_ROLE_UPDATE=31
    AT_ROLE_DELETE=32
    AT_ROLE_POSITION_UPDATE=33
    AT_INVITE_CREATE=40
    AT_INVITE_UPDATE=41
    AT_INVITE_DELETE=42
    AT_WEBHOOK_CREATE=50
    AT_WEBHOOK_UPDATE=51
    AT_WEBHOOK_DELETE=52
    AT_EMOJI_CREATE=60
    AT_EMOJI_UPDATE=61
    AT_EMOJI_DELETE=62
    AT_MESSAGE_DELETE=72
    AT_MESSAGE_BULK_DELETE=73
    AT_MESSAGE_PIN=74
    AT_MESSAGE_UNPIN=75
    AT_INTEGRATION_CREATE=80
    AT_INTEGRATION_UPDATE=81
    AT_INTEGRATION_DELETE=82
    AT_STAGE_INSTANCE_CREATE=83
    AT_STAGE_INSTANCE_UPDATE=84
    AT_STAGE_INSTANCE_DELETE=85
    AT_STICKER_CREATE=90
    AT_STICKER_UPDATE=91
    AT_STICKER_DELETE=92
    AT_GUILD_SCHEDULED_EVENT_CREATE=100
    AT_GUILD_SCHEDULED_EVENT_UPDATE=101
    AT_GUILD_SCHEDULED_EVENT_DELETE=102
    AT_THREAD_CREATE=110
    AT_THREAD_UPDATE=111
    AT_THREAD_DELETE=112
    AT_APPLICATION_COMMAND_PERMISSION_UPDATE=121
    AT_SOUNDBOARD_SOUND_CREATE=130
    AT_SOUNDBOARD_SOUND_UPDATE=131
    AT_SOUNDBOARD_SOUND_DELETE=132
    AT_AUTO_MODERATION_RULE_CREATE=140
    AT_AUTO_MODERATION_RULE_UPDATE=141
    AT_AUTO_MODERATION_RULE_DELETE=142
    AT_AUTO_MODERATION_BLOCK_MESSAGE=143
    AT_AUTO_MODERATION_FLAG_TO_CHANNEL=144
    AT_AUTO_MODERATION_USER_COMMUNICATION_DISABLED=145
    AT_AUTO_MODERATION_QUARANTINE_USER=146
    AT_CREATOR_MONETIZATION_REQUEST_CREATED=150
    AT_CREATOR_MONETIZATION_TERMS_ACCEPTED=151
    AT_ONBOARDING_PROMPT_CREATE=163
    AT_ONBOARDING_PROMPT_UPDATE=164
    AT_ONBOARDING_PROMPT_DELETE=165
    AT_ONBOARDING_CREATE=166
    AT_ONBOARDING_UPDATE=167
    AT_HOME_SETTINGS_CREATE=190
    AT_HOME_SETTINGS_UPDATE=191
    AT_VOICE_CHANNEL_STATUS_CREATE=192
    AT_VOICE_CHANNEL_STATUS_DELETE=193
end
@boilerplate ActionType :export :lower

"""
A change item in an [`AuditLogEntry`](@ref).

The first type parameter is the type of `new_value` and `old_value`. The second is the type
of the entity that `new_value` and `old_value` belong(ed) to.

More details [here](https://discord.com/developers/docs/resources/audit-log#audit-log-change-object).
"""
struct AuditLogChange{T, U}
    new_value::Optional{T}
    old_value::Optional{T}
    key::String
    type::Type{U}
end
@boilerplate AuditLogChange :docs
function mock(::Type{AuditLogChange}; kwargs...)
    return AuditLogChange(; key="name", new_value=randstring(), old_value=randstring(), kwargs...)
end

AuditLogChange(d::Dict{Symbol, Any}) = AuditLogChange(; d...)
function AuditLogChange(; kwargs...)
    return if haskey(AUDIT_LOG_CHANGE_TYPES, kwargs[:key])
        T, U = AUDIT_LOG_CHANGE_TYPES[kwargs[:key]]
        func = if T === Any
            identity
        elseif T === Snowflake
            snowflake
        elseif T === Permissions
            permissions
        elseif T <: Vector
            eltype(T)
        else
            T
        end

        new_value = if haskey(kwargs, :new_value)
            if kwargs[:new_value] isa Vector
                func.(kwargs[:new_value])
            else
                func(kwargs[:new_value])
            end
        else
            missing
        end
        old_value = if haskey(kwargs, :old_value)
            if kwargs[:old_value] isa Vector
                func.(kwargs[:old_value])
            else
                func(kwargs[:old_value])
            end
        else
            missing
        end

        AuditLogChange{T, U}(new_value, old_value, kwargs[:key], U)
    else
        AuditLogChange{Any, Any}(
            get(kwargs, :new_value, missing),
            get(kwargs, :old_value, missing),
            kwargs[:key],
            Any,
        )
    end
end

function JSON.lower(x::AuditLogChange)
    d = Dict{Symbol, Any}()
    if !ismissing(x.new_value)
        d[:new_value] = x.new_value
    end
    if !ismissing(x.old_value)
        d[:old_value] = x.old_value
    end
    d[:key] = x.key
    return d
end

"""
Optional information in an [`AuditLogEntry`](@ref). Which fields are set depends on the
entry's `action_type`.
More details [here](https://discord.com/developers/docs/resources/audit-log#audit-log-entry-object-optional-audit-entry-info).
"""
struct AuditLogOptions
    application_id::Optional{Snowflake}
    auto_moderation_rule_name::Optional{String}
    auto_moderation_rule_trigger_type::Optional{String}
    channel_id::Optional{Snowflake}
    count::Optional{Int}
    delete_member_days::Optional{Int}
    id::Optional{Snowflake}
    members_removed::Optional{Int}
    message_id::Optional{Snowflake}
    role_name::Optional{String}
    type::Optional{OverwriteType}
    integration_type::Optional{String}
    status::Optional{String}
end
@boilerplate AuditLogOptions :docs :merge :mock

# Numbers come as strings.
const AUDIT_LOG_OPTION_INTS = (:count, :delete_member_days, :members_removed)
const AUDIT_LOG_OPTION_IDS = (:application_id, :channel_id, :id, :message_id)

AuditLogOptions(d::Dict{Symbol, Any}) = AuditLogOptions(; d...)
function AuditLogOptions(; kwargs...)
    toint(x) = x isa Integer ? Int(x) : parse(Int, x)
    vals = map(fieldnames(AuditLogOptions)) do f
        haskey(kwargs, f) || return missing
        v = kwargs[f]
        f in AUDIT_LOG_OPTION_INTS && return toint(v)
        f in AUDIT_LOG_OPTION_IDS && return snowflake(v)
        f === :type && return enumvalue(OverwriteType, toint(v))
        return string(v)
    end
    return AuditLogOptions(vals...)
end

function JSON.lower(x::AuditLogOptions)
    d = Dict{Symbol, Any}()
    for f in fieldnames(AuditLogOptions)
        v = getfield(x, f)
        ismissing(v) && continue
        d[f] = v isa Enum ? string(Int(v)) : string(v)
    end
    return d
end

"""
An entry in an [`AuditLog`](@ref).
More details [here](https://discord.com/developers/docs/resources/audit-log#audit-log-entry-object).
"""
struct AuditLogEntry
    target_id::Nullable{Snowflake}
    changes::Optional{Vector{AuditLogChange}}
    user_id::Nullable{Snowflake}
    id::Snowflake
    action_type::ActionType
    options::Optional{AuditLogOptions}
    reason::Optional{String}
end
@boilerplate AuditLogEntry :constructors :docs :lower :merge :mock

"""
An audit log.
More details [here](https://discord.com/developers/docs/resources/audit-log#audit-log-object).
"""
struct AuditLog
    application_commands::Optional{Vector{ApplicationCommand}}
    audit_log_entries::Vector{AuditLogEntry}
    auto_moderation_rules::Optional{Vector{AutoModerationRule}}
    guild_scheduled_events::Optional{Vector{GuildScheduledEvent}}
    integrations::Optional{Vector{Dict{Symbol, Any}}}  # Partial integrations.
    threads::Optional{Vector{DiscordChannel}}
    users::Vector{User}
    webhooks::Vector{Webhook}
end
@boilerplate AuditLog :constructors :docs :lower :merge :mock
