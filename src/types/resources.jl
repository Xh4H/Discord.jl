export GuildPreview,
    GuildOnboarding,
    OnboardingPrompt,
    PromptOption,
    OnboardingMode,
    PromptType,
    GuildTemplate,
    SKU,
    SKUType,
    StickerPack,
    ThreadList,
    MessagePin,
    PinnedMessages,
    FollowedChannel

"""
A preview of a [`Guild`](@ref), available for discoverable guilds and the guilds of the
[`Client`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#guild-preview-object).
"""
struct GuildPreview
    id::Snowflake
    name::String
    icon::Nullable{String}
    splash::Nullable{String}
    discovery_splash::Nullable{String}
    emojis::Vector{Emoji}
    features::Vector{String}
    approximate_member_count::Int
    approximate_presence_count::Int
    description::Nullable{String}
    stickers::Vector{Sticker}
end
@boilerplate GuildPreview :constructors :docs :lower :merge :mock

"""
Which channels count towards the onboarding constraints of a [`Guild`](@ref):
`OM_ONBOARDING_DEFAULT` (only the default channels) or `OM_ONBOARDING_ADVANCED` (the default
channels and the ones of the questions).
"""
@enum OnboardingMode OM_ONBOARDING_DEFAULT=0 OM_ONBOARDING_ADVANCED=1
@boilerplate OnboardingMode :export :lower

"""
How an [`OnboardingPrompt`](@ref) is shown: `PRT_MULTIPLE_CHOICE` or `PRT_DROPDOWN`.
"""
@enum PromptType PRT_MULTIPLE_CHOICE=0 PRT_DROPDOWN=1
@boilerplate PromptType :export :lower

"""
An answer to an [`OnboardingPrompt`](@ref), which gives channels and roles.
More details [here](https://discord.com/developers/docs/resources/guild#guild-onboarding-object-prompt-option-structure).
"""
struct PromptOption
    id::Snowflake
    channel_ids::Vector{Snowflake}
    role_ids::Vector{Snowflake}
    emoji::Optional{Emoji}
    emoji_id::Optional{Snowflake}
    emoji_name::Optional{String}
    emoji_animated::Optional{Bool}
    title::String
    description::Nullable{String}
end
@boilerplate PromptOption :constructors :docs :lower :merge :mock

"""
A question asked to new members of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#guild-onboarding-object-onboarding-prompt-structure).
"""
struct OnboardingPrompt
    id::Snowflake
    type::PromptType
    options::Vector{PromptOption}
    title::String
    single_select::Bool
    required::Bool
    in_onboarding::Bool
end
@boilerplate OnboardingPrompt :constructors :docs :lower :merge :mock

"""
The onboarding flow of a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/guild#guild-onboarding-object).
"""
struct GuildOnboarding
    guild_id::Snowflake
    prompts::Vector{OnboardingPrompt}
    default_channel_ids::Vector{Snowflake}
    enabled::Bool
    mode::OnboardingMode
end
@boilerplate GuildOnboarding :constructors :docs :lower :merge :mock

"""
A template to create a [`Guild`](@ref) from. `serialized_source_guild` is a partial guild,
as a `Dict`.
More details [here](https://discord.com/developers/docs/resources/guild-template#guild-template-object).
"""
struct GuildTemplate
    code::String
    name::String
    description::Nullable{String}
    usage_count::Int
    creator_id::Snowflake
    creator::User
    created_at::DateTime
    updated_at::DateTime
    source_guild_id::Snowflake
    serialized_source_guild::Dict{Symbol, Any}
    is_dirty::Nullable{Bool}
end
@boilerplate GuildTemplate :constructors :docs :lower :merge :mock

"""
The type of an [`SKU`](@ref).
More details [here](https://discord.com/developers/docs/resources/sku#sku-object-sku-types).
"""
@enum SKUType SKUT_DURABLE=2 SKUT_CONSUMABLE=3 SKUT_SUBSCRIPTION=5 SKUT_SUBSCRIPTION_GROUP=6
@boilerplate SKUType :export :lower

"""
A premium offering of the application that users or guilds can buy.
More details [here](https://discord.com/developers/docs/resources/sku#sku-object).
"""
struct SKU
    id::Snowflake
    type::SKUType
    application_id::Snowflake
    name::String
    slug::String
    flags::Int
end
@boilerplate SKU :constructors :docs :lower :merge :mock

"""
A pack of standard [`Sticker`](@ref)s.
More details [here](https://discord.com/developers/docs/resources/sticker#sticker-pack-object).
"""
struct StickerPack
    id::Snowflake
    stickers::Vector{Sticker}
    name::String
    sku_id::Snowflake
    cover_sticker_id::Optional{Snowflake}
    description::String
    banner_asset_id::Optional{Snowflake}
end
@boilerplate StickerPack :constructors :docs :lower :merge :mock

"""
A list of threads, with the [`ThreadMember`](@ref)s of the [`Client`](@ref) in them.
`has_more` tells whether there are more threads to get, for archived threads.
"""
struct ThreadList
    threads::Vector{DiscordChannel}
    members::Vector{ThreadMember}
    has_more::Optional{Bool}
end
@boilerplate ThreadList :constructors :docs :lower :mock

"""
A pinned [`Message`](@ref).
More details [here](https://discord.com/developers/docs/resources/message#message-pin-object).
"""
struct MessagePin
    pinned_at::DateTime
    message::Message
end
@boilerplate MessagePin :constructors :docs :lower :mock

"""
A page of the pinned [`Message`](@ref)s of a channel, from [`get_channel_pins`](@ref).
"""
struct PinnedMessages
    items::Vector{MessagePin}
    has_more::Bool
end
@boilerplate PinnedMessages :constructors :docs :lower :mock

"""
An announcement channel followed in another channel, with the [`Webhook`](@ref) that
posts its messages.
More details [here](https://discord.com/developers/docs/resources/channel#followed-channel-object).
"""
struct FollowedChannel
    channel_id::Snowflake
    webhook_id::Snowflake
end
@boilerplate FollowedChannel :constructors :docs :lower :mock
