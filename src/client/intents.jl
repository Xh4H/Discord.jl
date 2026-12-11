export Intent,
    INTENTS_DEFAULT,
    INTENTS_PRIVILEGED,
    INTENTS_ALL,
    has_intent

"""
Gateway intents: which groups of events the gateway sends to a [`Client`](@ref).
Combine them with `|` and pass them to the `intents` keyword of [`Client`](@ref).
More details [here](https://discord.com/developers/docs/events/gateway#gateway-intents).

`INTENT_GUILD_MEMBERS`, `INTENT_GUILD_PRESENCES` and `INTENT_MESSAGE_CONTENT` are
privileged: they must also be enabled for your bot in the Developer Portal, or the gateway
closes the connection with code 4014.
"""
@enum Intent::UInt32 begin
    INTENT_GUILDS=1 << 0
    INTENT_GUILD_MEMBERS=1 << 1
    INTENT_GUILD_MODERATION=1 << 2
    INTENT_GUILD_EXPRESSIONS=1 << 3
    INTENT_GUILD_INTEGRATIONS=1 << 4
    INTENT_GUILD_WEBHOOKS=1 << 5
    INTENT_GUILD_INVITES=1 << 6
    INTENT_GUILD_VOICE_STATES=1 << 7
    INTENT_GUILD_PRESENCES=1 << 8
    INTENT_GUILD_MESSAGES=1 << 9
    INTENT_GUILD_MESSAGE_REACTIONS=1 << 10
    INTENT_GUILD_MESSAGE_TYPING=1 << 11
    INTENT_DIRECT_MESSAGES=1 << 12
    INTENT_DIRECT_MESSAGE_REACTIONS=1 << 13
    INTENT_DIRECT_MESSAGE_TYPING=1 << 14
    INTENT_MESSAGE_CONTENT=1 << 15
    INTENT_GUILD_SCHEDULED_EVENTS=1 << 16
    INTENT_AUTO_MODERATION_CONFIGURATION=1 << 20
    INTENT_AUTO_MODERATION_EXECUTION=1 << 21
    INTENT_GUILD_MESSAGE_POLLS=1 << 24
    INTENT_DIRECT_MESSAGE_POLLS=1 << 25
end
@boilerplate Intent :export :lower

Base.:|(a::Intent, b::Intent) = UInt32(a) | UInt32(b)
Base.:|(a::Integer, b::Intent) = UInt32(a) | UInt32(b)
Base.:|(a::Intent, b::Integer) = UInt32(a) | UInt32(b)

"""
Intents that need to be enabled in the Developer Portal before they can be used.
"""
const INTENTS_PRIVILEGED =
    INTENT_GUILD_MEMBERS | INTENT_GUILD_PRESENCES | INTENT_MESSAGE_CONTENT

"""
Every intent, privileged ones included.
"""
const INTENTS_ALL = |(UInt32.(instances(Intent))...)

"""
Every non-privileged intent. This is the default for a [`Client`](@ref).
"""
const INTENTS_DEFAULT = INTENTS_ALL & ~INTENTS_PRIVILEGED

# Normalize the ways intents can be given into a bitfield.
intent_bits(x::Integer) = UInt32(x)
intent_bits(x::Intent) = UInt32(x)
function intent_bits(xs::Union{AbstractVector, Tuple})
    return reduce(|, map(intent_bits, xs); init=UInt32(0))
end

"""
    has_intent(c::Client, i::Intent) -> Bool

Determine whether a [`Client`](@ref) requests an [`Intent`](@ref) when connecting.
"""
has_intent(c, i::Intent) = c.intents & UInt32(i) == UInt32(i)
