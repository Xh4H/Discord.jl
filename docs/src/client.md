```@meta
CurrentModule = Discord
```

# Client

```@docs
Client
enable_cache!
disable_cache!
me
```

## Gateway

```@docs
Base.open
Base.isopen
Base.close
Base.wait
request_guild_members
request_soundboard_sounds
request_channel_info
update_voice_state
update_presence
heartbeat_ping
Intent
INTENTS_DEFAULT
INTENTS_PRIVILEGED
INTENTS_ALL
has_intent
```

## Event Handlers

See [Events](@ref) for more details.

```@docs
add_handler!
delete_handler!
DEFAULT_HANDLER_TAG
```

## Bot Commands

```@docs
add_command!
@command
delete_command!
add_help!
set_prefix!
Splat
```

## Caching

```@docs
CacheStrategy
CacheForever
CacheNever
CacheTTL
CacheLRU
CacheFilter
```
