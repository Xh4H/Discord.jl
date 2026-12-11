export Guild,
    UnavailableGuild,
    WelcomeScreen,
    WelcomeScreenChannel

"""
A [`Guild`](@ref)'s verification level.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object-verification-level).
"""
@enum VerificationLevel VL_NONE VL_LOW VL_MEDIUM VL_HIGH VL_VERY_HIGH
@boilerplate VerificationLevel :export :lower

"""
A [`Guild`](@ref)'s default message notification level.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object-default-message-notification-level).
"""
@enum MessageNotificationLevel MNL_ALL_MESSAGES MNL_ONLY_MENTIONS
@boilerplate MessageNotificationLevel :export :lower

"""
A [`Guild`](@ref)'s explicit content filter level.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object-explicit-content-filter-level).
"""
@enum ExplicitContentFilterLevel ECFL_DISABLED ECFL_MEMBERS_WITHOUT_ROLES ECFL_ALL_MEMBERS
@boilerplate ExplicitContentFilterLevel :export :lower

"""
A [`Guild`](@ref)'s MFA level.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object-mfa-level).
"""
@enum MFALevel ML_NONE ML_ELEVATED
@boilerplate MFALevel :export :lower

"""
A Discord guild (server).
Can either be an [`UnavailableGuild`](@ref) or a [`Guild`](@ref).
"""
abstract type AbstractGuild end
function AbstractGuild(; kwargs...)
    return if get(kwargs, :unavailable, length(kwargs) <= 2) === true
        UnavailableGuild(; kwargs...)
    else
        Guild(; kwargs...)
    end
end
AbstractGuild(d::Dict{Symbol, Any}) = AbstractGuild(; d...)
mock(::Type{AbstractGuild}) = mock(rand(Bool) ? UnavailableGuild : Guild)

"""
An unavailable Discord guild (server).
More details [here](https://discord.com/developers/docs/resources/guild#unavailable-guild-object).
"""
struct UnavailableGuild <: AbstractGuild
    id::Snowflake
    unavailable::Optional{Bool}
end
@boilerplate UnavailableGuild :constructors :docs :lower :merge :mock

"""
A [`Guild`](@ref)'s Server Boost level.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object-premium-tier).
"""
@enum PremiumTier PT_NONE=0 PT_TIER_1=1 PT_TIER_2=2 PT_TIER_3=3
@boilerplate PremiumTier :export :lower

"""
A channel shown in a [`WelcomeScreen`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#welcome-screen-object-welcome-screen-channel-structure).
"""
struct WelcomeScreenChannel
    channel_id::Snowflake
    description::String
    emoji_id::Nullable{Snowflake}
    emoji_name::Nullable{String}
end
@boilerplate WelcomeScreenChannel :constructors :docs :lower :merge :mock

"""
The welcome screen of a community [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#welcome-screen-object).
"""
struct WelcomeScreen
    description::Nullable{String}
    welcome_channels::Vector{WelcomeScreenChannel}
end
@boilerplate WelcomeScreen :constructors :docs :lower :merge :mock

"""
A Discord guild (server). The fields after `incidents_data` are only sent in
[`GuildCreate`](@ref) events.
More details [here](https://discord.com/developers/docs/resources/guild#guild-object).
"""
struct Guild <: AbstractGuild
    id::Snowflake
    name::String
    icon::Nullable{String}
    icon_hash::OptionalNullable{String}
    splash::OptionalNullable{String}
    discovery_splash::OptionalNullable{String}
    owner::Optional{Bool}
    owner_id::Optional{Snowflake}  # Missing in Invite.
    permissions::Optional{Permissions}
    region::OptionalNullable{String}  # Deprecated, null.
    afk_channel_id::OptionalNullable{Snowflake}  # Invite
    afk_timeout::Optional{Int}  # Invite
    widget_enabled::Optional{Bool}
    widget_channel_id::OptionalNullable{Snowflake}
    verification_level::Optional{VerificationLevel}
    default_message_notifications::Optional{MessageNotificationLevel}  # Invite
    explicit_content_filter::Optional{ExplicitContentFilterLevel}  # Invite
    roles::Optional{Vector{Role}}  # Invite
    emojis::Optional{Vector{Emoji}}  # Invite
    features::Optional{Vector{String}}
    mfa_level::Optional{MFALevel}  # Invite
    application_id::OptionalNullable{Snowflake}  # Invite
    system_channel_id::OptionalNullable{Snowflake}  # Invite
    system_channel_flags::Optional{Int}
    rules_channel_id::OptionalNullable{Snowflake}
    max_presences::OptionalNullable{Int}
    max_members::Optional{Int}
    vanity_url_code::OptionalNullable{String}
    description::OptionalNullable{String}
    banner::OptionalNullable{String}
    premium_tier::Optional{PremiumTier}
    premium_subscription_count::Optional{Int}
    preferred_locale::Optional{String}
    public_updates_channel_id::OptionalNullable{Snowflake}
    max_video_channel_users::Optional{Int}
    max_stage_video_channel_users::Optional{Int}
    approximate_member_count::Optional{Int}
    approximate_presence_count::Optional{Int}
    welcome_screen::Optional{WelcomeScreen}
    nsfw_level::Optional{Int}
    stickers::Optional{Vector{Sticker}}
    premium_progress_bar_enabled::Optional{Bool}
    safety_alerts_channel_id::OptionalNullable{Snowflake}
    incidents_data::OptionalNullable{Dict{Symbol, Any}}
    # GUILD_CREATE only.
    joined_at::Optional{DateTime}
    large::Optional{Bool}
    unavailable::Optional{Bool}
    member_count::Optional{Int}
    voice_states::Optional{Vector{VoiceState}}
    members::Optional{Vector{Member}}
    channels::Optional{Vector{DiscordChannel}}
    threads::Optional{Vector{DiscordChannel}}
    presences::Optional{Vector{Presence}}
    stage_instances::Optional{Vector{Dict{Symbol, Any}}}
    guild_scheduled_events::Optional{Vector{Dict{Symbol, Any}}}
    soundboard_sounds::Optional{Vector{Dict{Symbol, Any}}}
    # Discord.jl's cache.
    djl_users::Optional{Set{Snowflake}}
    djl_channels::Optional{Set{Snowflake}}
end
@boilerplate Guild :constructors :docs :lower :merge :mock

Base.merge(x::UnavailableGuild, y::Guild) = y
Base.merge(x::Guild, y::UnavailableGuild) = x
