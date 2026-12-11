```@meta
CurrentModule = Discord
```

# Tutorial

In this tutorial, we're going to build a small currency bot with Discord.jl.
Members of a server get tokens over time, and the bot gives them slash commands to:

* `/tokens`: see how many tokens they have
* `/leaderboard`: see who has the most tokens
* `/give`: give tokens to someone else
* `/wager`: bet tokens on a coin flip, with a button to play again

*The complete code is in [`examples/wager.jl`](https://github.com/Xh4H/Discord.jl/blob/master/examples/wager.jl).*

## Setting up

First, create the bot:

1. Open the [Discord Developer Portal](https://discord.com/developers/applications) and
   create a **New Application**.
2. In the **Bot** tab, click **Reset Token** and copy the token. Anyone with the token
   can control the bot: keep it out of your code (we'll read it from an environment
   variable) and out of version control.
3. In the **OAuth2** tab's URL generator, check the `bot` and `applications.commands`
   scopes, and the permissions the bot needs (here, **Send Messages**). Open the generated
   URL to add the bot to a server you manage.

Then install Discord.jl, in Julia 1.10 or newer:

```julia
pkg> add https://github.com/Xh4H/Discord.jl
```

## Connecting

A [`Client`](@ref) is a bot. [`open`](@ref) connects it to the Discord gateway, which
sends it [events](events.md) as things happen, and [`wait`](@ref) blocks until it
disconnects:

```julia
using Discord

c = Client(ENV["DISCORD_TOKEN"])
add_handler!(c, Ready) do c, e
    println("Logged in as $(e.user.username), in $(length(e.guilds)) servers")
end
open(c)
wait(c)
```

The gateway only sends the events of the [`Intent`](@ref)s that the bot asks for. By
default, a `Client` asks for [`INTENTS_DEFAULT`](@ref): everything except the
*privileged* intents, which are member lists and presences, and the content of messages.
To use those, enable them in the **Bot** tab of the Developer Portal, and ask for them:

```julia
c = Client(ENV["DISCORD_TOKEN"]; intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)
```

Our bot needs none of them: slash commands bring everything they need with them. That's
one of the reasons why they are the way to go for new bots.

## Keeping score

The bot keeps everyone's tokens in a `Dict`, by server ([`Guild`](@ref)) and by user. To
keep things simple, the tokens live in memory only and are lost when the bot stops.

```julia
using Dates

const TOKEN_START = 100
const TOKEN_INCREMENT = 10
const TOKEN_INTERVAL = Minute(30)

# Guild ID => user ID => token count.
const TOKENS = Dict{Snowflake, Dict{Snowflake, Int}}()

# The token counts of a guild's members.
balances(guild::Snowflake) = get!(Dict{Snowflake, Int}, TOKENS, guild)
# A member's token count. Members start with TOKEN_START tokens.
tokens(guild::Snowflake, user::Snowflake) = get!(balances(guild), user, TOKEN_START)
```

Every so often, everyone who has played gets more tokens. This runs in the background for
as long as the client is connected:

```julia
function distribute_tokens(c::Client)
    while isopen(c)
        sleep(TOKEN_INTERVAL)
        for guild in values(TOKENS), user in keys(guild)
            guild[user] += TOKEN_INCREMENT
        end
    end
end
```

## Slash commands

A slash command is defined with [`add_slash_command!`](@ref): a name, a description, and
the function that handles it. The handler gets the client and an [`Interaction`](@ref),
which says who used the command ([`invoker`](@ref)), where (`i.guild_id`) and with which
options ([`option`](@ref)). It must answer within 3 seconds; [`reply`](@ref) answers with
a message, which can be *ephemeral*: only the user who used the command sees it.

```julia
function show_tokens(c::Client, i::Interaction)
    reply(c, i, "You have $(tokens(i.guild_id, invoker(i).id)) tokens."; ephemeral=true)
end

add_slash_command!(c, "tokens", "See how many tokens you have", show_tokens)
```

The leaderboard mentions users, which Discord shows as their names. Mentions also notify
users, unless the message's `allowed_mentions` say otherwise:

```julia
function show_leaderboard(c::Client, i::Interaction)
    top = first(sort(collect(balances(i.guild_id)); by=last, rev=true), 10)
    isempty(top) && return reply(c, i, "Nobody has played yet.")
    lines = ["$n. <@$user>: $count" for (n, (user, count)) in enumerate(top)]
    reply(c, i, join(lines, "\n"); allowed_mentions=(; parse=[]))
end

add_slash_command!(c, "leaderboard", "See who has the most tokens", show_leaderboard)
```

## Options

`/give` takes two options: a user and a number of tokens. Each is an
[`ApplicationCommandOption`](@ref). Discord checks them before the command reaches the bot:
users can only pick a member, and only type a whole number of at least 1.

```julia
add_slash_command!(c, "give", "Give tokens to someone", give_tokens; options=[
    ApplicationCommandOption(; type=OPT_USER, name="user", description="Who to give tokens to", required=true),
    ApplicationCommandOption(; type=OPT_INTEGER, name="amount", description="How many", required=true, min_value=1),
])
```

A user option's value is the user's ID. The user itself is in the interaction's resolved
data, which tells us whether it's a bot:

```julia
function give_tokens(c::Client, i::Interaction)
    sender = invoker(i).id
    recipient = parse(Snowflake, option(i, "user"))
    amount = option(i, "amount")
    if i.data.resolved.users[recipient].bot === true
        reply(c, i, "Bots don't need tokens."; ephemeral=true)
    elseif recipient == sender
        reply(c, i, "You can't give tokens to yourself."; ephemeral=true)
    elseif tokens(i.guild_id, sender) < amount
        reply(c, i, "You don't have enough tokens."; ephemeral=true)
    else
        balances(i.guild_id)[sender] -= amount
        balances(i.guild_id)[recipient] = tokens(i.guild_id, recipient) + amount
        reply(c, i, "<@$sender> gave $amount tokens to <@$recipient>.")
    end
end
```

## Buttons

`/wager` flips a coin. Its answer comes with a button, so that anyone can wager the same
amount with one click. [`button`](@ref)s go in an [`action_row`](@ref), in the message's
`components`. The `custom_id` of the button tells the bot what to do when it's clicked; here
it holds the amount.

The function `wager` returns the message to send, as keywords for [`respond`](@ref):

```julia
function wager(guild::Snowflake, user::Snowflake, amount::Int)
    tokens(guild, user) < amount && return (; content="You don't have enough tokens.", ephemeral=true)
    won = rand(Bool)
    balances(guild)[user] += won ? amount : -amount
    result = won ? "won" : "lost"
    return (;
        content="<@$user> wagered $amount tokens and $(result)! They have $(tokens(guild, user)) now.",
        allowed_mentions=(; parse=[]),
        components=[action_row(button(; label="Wager $amount", custom_id="wager:$amount", emoji="🪙"))],
    )
end

function wager_tokens(c::Client, i::Interaction)
    respond(c, i; wager(i.guild_id, invoker(i).id, option(i, "amount"))...)
end

add_slash_command!(c, "wager", "Bet tokens on a coin flip", wager_tokens; options=[
    ApplicationCommandOption(; type=OPT_INTEGER, name="amount", description="How many", required=true, min_value=1),
])
```

Clicks are interactions too. [`add_component_handler!`](@ref) handles the ones whose
`custom_id` matches a string or a regular expression:

```julia
function wager_again(c::Client, i::Interaction)
    amount = parse(Int, split(i.data.custom_id, ':')[2])
    respond(c, i; wager(i.guild_id, invoker(i).id, amount)...)
end

add_component_handler!(c, r"^wager:\d+$", wager_again)
```

## Running the bot

So far, the commands only exist in the bot. [`sync_commands!`](@ref) sends them to Discord,
once the client is connected. Commands are global by default, which can take a while to
show up everywhere. While developing, define them in one server with the `guild` keyword
instead: those are available immediately. And since this bot's commands only make sense in
servers, `contexts=[ICT_GUILD]` hides them in direct messages.

Putting it all together:

```julia
function main()
    c = Client(ENV["DISCORD_TOKEN"]; presence=(; activities=[(; name="/wager", type=AT_GAME)]))
    guild = haskey(ENV, "DISCORD_GUILD") ? parse(Snowflake, ENV["DISCORD_GUILD"]) : nothing
    defaults = (; guild=guild, contexts=[ICT_GUILD])

    add_slash_command!(c, "tokens", "See how many tokens you have", show_tokens; defaults...)
    # ... and the other commands, with the same defaults.

    open(c)
    for (guild, r) in sync_commands!(c)
        r.ok || @error "Creating commands failed" guild exception=r.exception
    end
    @async distribute_tokens(c)
    wait(c)
end
```

Run it with your token, and the ID of your server (right-click it in Discord and pick
**Copy Server ID**; this needs the Developer Mode of Discord's advanced settings):

```sh
DISCORD_TOKEN=... DISCORD_GUILD=... julia --project examples/wager.jl
```

Then type `/` in your server, and play!

## Going further

* [Interactions](interactions.md): context menu commands, select menus, modals,
  autocomplete, and slow responses with [`defer`](@ref).
* [Events](events.md): react to what happens, e.g. new members or messages.
  Text commands with a prefix, such as `!help`, are made with [`add_command!`](@ref); they
  need the `MESSAGE_CONTENT` intent.
* [REST API](rest.md): everything else a bot can do, from sending files to creating
  threads and scheduled events.
* The [examples](https://github.com/Xh4H/Discord.jl/tree/master/examples).
