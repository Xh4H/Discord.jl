<div align="center">
    <p> <img src="https://raw.githubusercontent.com/Xh4H/Discord.jl/master/banner.png" alt="Discord.jl"/> </p>
</div>

| **Documentation** | **Build Status** | **Information** |
|:-:|:-:|:-:|
| [![Docs](https://img.shields.io/badge/docs-stable-blue.svg)](https://xh4h.github.io/Discord.jl/stable) [![Docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://xh4h.github.io/Discord.jl/dev) | [![CI](https://github.com/Xh4H/Discord.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/Xh4H/Discord.jl/actions/workflows/CI.yml) | [![Discord](https://img.shields.io/badge/discord-join-7289da.svg)](https://discord.gg/ng9TjYd) [![License](https://img.shields.io/github/license/Xh4H/Discord.jl.svg)](https://github.com/Xh4H/Discord.jl/blob/master/LICENSE) |

Discord.jl is the solution for creating [Discord](https://discord.com) bots with the [Julia programming language](https://julialang.org).

* Up to date: Discord API v10, with slash commands, buttons, select menus, modals, threads, polls, file uploads and every gateway event.
* Strong, expressive type system: No fast-and-loose JSON objects here.
* Non-blocking: API calls return immediately and can be awaited when necessary.
* Simple: Multiple dispatch allows for a [small, elegant core API](https://xh4h.github.io/Discord.jl/dev/rest/#CRUD-API).
* Fast: Julia is [fast like C but still easy like Python](https://julialang.org/blog/2012/02/why-we-created-julia).
* Robust: Resistant to bad event handlers and/or requests, and to rate limits. Errors are introspectible for debugging.
* Lightweight: Cache what is important but shed dead weight with [TTL](https://en.wikipedia.org/wiki/Time_to_live).
* Gateway independent: Ability to interact with Discord's API without establishing a gateway connection.
* Distributed: [Process-based sharding](https://xh4h.github.io/Discord.jl/dev/client/#Discord.Client) requires next to no intervention and you can even run shards on separate machines.

## Installation

Discord.jl needs [Julia](https://julialang.org/downloads/) 1.10 or newer. It is registered in the General registry, so you can install it with Julia's package manager:

```julia
# Enter ']' from the REPL to enter Pkg mode.
pkg> add Discord
```

or, equivalently:

```julia
julia> using Pkg; Pkg.add("Discord")
```

## Setting up a bot

1. Create an application in the [Discord Developer Portal](https://discord.com/developers/applications).
2. In its **Bot** tab, get the bot's token. Keep it secret: pass it to your bot in an environment variable, not in your code.
3. In its **OAuth2** tab, generate an invite URL with the `bot` and `applications.commands` scopes, and open it to add the bot to a server.
4. If the bot needs privileged [intents](https://xh4h.github.io/Discord.jl/dev/client/#Discord.Intent) (the content of messages, member lists or presences), enable them in the **Bot** tab, and pass them to the `Client`, e.g. `Client(token; intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)`.
   Slash commands and other interactions don't need any of them.

## Example

```julia
using Discord

c = Client(ENV["DISCORD_TOKEN"])

# A slash command: /roll [sides]
add_slash_command!(c, "roll", "Roll a die"; options=[
    ApplicationCommandOption(; type=OPT_INTEGER, name="sides", description="Number of sides", min_value=2),
]) do c, i
    reply(c, i, "🎲 You rolled $(rand(1:option(i, "sides", 6)))")
end

# An event handler: welcome new threads.
add_handler!(c, ThreadCreate) do c, e
    e.newly_created === true && create_message(c, e.channel.id; content="Welcome to the thread!")
end

# Connect to the gateway, send the commands to Discord, and wait.
open(c)
sync_commands!(c)
wait(c)
```

The [tutorial](https://xh4h.github.io/Discord.jl/dev/tutorial/) builds a complete bot step by step, and the [`examples/`](examples) directory has more.

## Contributing

Pull requests are welcome!
In most cases, it will be helpful to discuss the change you would like to make on [Discord](https://discord.gg/ng9TjYd) before diving in too deep.

The tests run without a connection to Discord. To also run the live tests, set `DISCORD_TOKEN` to a test bot's token, and optionally `DISCORD_TEST_CHANNEL` to the ID of a channel it may post in.

## Credits

Big thanks to [christopher-dG](https://github.com/christopher-dG) for developing this project with me, and also [TheOnlyArtz](https://github.com/TheOnlyArtz) for initially starting up this repository with me.
