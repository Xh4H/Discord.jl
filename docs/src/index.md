# Discord.jl

Discord.jl is the solution for creating [Discord](https://discord.com) bots with the [Julia programming language](https://julialang.org).

## Why Julia/Discord.jl?

* Up to date: Discord API v10, with slash commands, buttons, select menus, modals, threads, polls, file uploads and every gateway event.
* Strong, expressive type system: No fast-and-loose JSON objects here.
* Non-blocking: API calls return immediately and can be awaited when necessary.
* Simple: Multiple dispatch allows for a [small, elegant core API](rest.md#CRUD-API).
* Fast: Julia is [fast like C but still easy like Python](https://julialang.org/blog/2012/02/why-we-created-julia).
* Robust: Resistant to bad event handlers and/or requests, and to rate limits. Errors are introspectible for debugging.
* Lightweight: Cache what is important but shed dead weight with [TTL](https://en.wikipedia.org/wiki/Time_to_live).
* Gateway independent: Ability to interact with Discord's API without establishing a gateway connection.
* Distributed: [Process-based sharding](@ref Discord.Client) requires next to no intervention and you can even run shards on separate machines.

## Getting started

Discord.jl needs Julia 1.10 or newer. It is not registered yet: add it from the Git repository.

```julia
pkg> add https://github.com/Xh4H/Discord.jl
```

The [Tutorial](tutorial.md) shows how to set up a bot in the Discord Developer Portal, and
builds a complete bot with slash commands and buttons. For more, see the
[`examples/` directory](https://github.com/Xh4H/Discord.jl/tree/master/examples).

## Index

```@index
```
