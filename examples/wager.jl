# A currency bot: members get tokens over time, and can give them away or wager them.
# It's the bot built in the tutorial (docs/src/tutorial.md).
#
#   DISCORD_TOKEN=... DISCORD_GUILD=... julia --project examples/wager.jl
#
# With DISCORD_GUILD (a guild ID), the commands are created in that guild and are available
# immediately. Without it, they're global.

module Wager

using Dates
using Discord

const TOKEN_START = 100
const TOKEN_INCREMENT = 10
const TOKEN_INTERVAL = Minute(30)

# Guild ID => user ID => token count. Kept in memory: it's lost when the bot stops.
const TOKENS = Dict{Snowflake, Dict{Snowflake, Int}}()

# The token counts of a guild's members.
balances(guild::Snowflake) = get!(Dict{Snowflake, Int}, TOKENS, guild)
# A member's token count. Members start with TOKEN_START tokens.
tokens(guild::Snowflake, user::Snowflake) = get!(balances(guild), user, TOKEN_START)

# Give tokens to everyone, every TOKEN_INTERVAL.
function distribute_tokens(c::Client)
    while isopen(c)
        sleep(TOKEN_INTERVAL)
        for guild in values(TOKENS), user in keys(guild)
            guild[user] += TOKEN_INCREMENT
        end
    end
end

# /tokens
function show_tokens(c::Client, i::Interaction)
    reply(c, i, "You have $(tokens(i.guild_id, invoker(i).id)) tokens."; ephemeral=true)
end

# /leaderboard
function show_leaderboard(c::Client, i::Interaction)
    top = first(sort(collect(balances(i.guild_id)); by=last, rev=true), 10)
    isempty(top) && return reply(c, i, "Nobody has played yet.")
    lines = ["$n. <@$user>: $count" for (n, (user, count)) in enumerate(top)]
    # Mentions show names, but don't notify anyone.
    reply(c, i, join(lines, "\n"); allowed_mentions=(; parse=[]))
end

# /give user amount
function give_tokens(c::Client, i::Interaction)
    sender = invoker(i).id
    # User options are IDs; the users themselves are in the interaction's resolved data.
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

# Flip a coin for a member's tokens: the result, and a button to play again.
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

# /wager amount
function wager_tokens(c::Client, i::Interaction)
    respond(c, i; wager(i.guild_id, invoker(i).id, option(i, "amount"))...)
end

# The button under a wager: whoever clicks it wagers the same amount.
function wager_again(c::Client, i::Interaction)
    amount = parse(Int, split(i.data.custom_id, ':')[2])
    respond(c, i; wager(i.guild_id, invoker(i).id, amount)...)
end

# Define the commands, globally or in one guild.
function define_commands!(c::Client; guild=nothing)
    # The commands only make sense in guilds.
    defaults = (; guild=guild, contexts=[ICT_GUILD])

    add_slash_command!(c, "tokens", "See how many tokens you have", show_tokens; defaults...)
    add_slash_command!(c, "leaderboard", "See who has the most tokens", show_leaderboard; defaults...)
    add_slash_command!(c, "give", "Give tokens to someone", give_tokens; defaults..., options=[
        ApplicationCommandOption(; type=OPT_USER, name="user", description="Who to give tokens to", required=true),
        ApplicationCommandOption(; type=OPT_INTEGER, name="amount", description="How many", required=true, min_value=1),
    ])
    add_slash_command!(c, "wager", "Bet tokens on a coin flip", wager_tokens; defaults..., options=[
        ApplicationCommandOption(; type=OPT_INTEGER, name="amount", description="How many", required=true, min_value=1),
    ])
    add_component_handler!(c, r"^wager:\d+$", wager_again)
end

function main()
    c = Client(ENV["DISCORD_TOKEN"]; presence=(; activities=[(; name="/wager", type=AT_GAME)]))
    guild = haskey(ENV, "DISCORD_GUILD") ? parse(Snowflake, ENV["DISCORD_GUILD"]) : nothing
    define_commands!(c; guild=guild)
    open(c)
    for (guild, r) in sync_commands!(c)
        r.ok || @error "Creating commands failed" guild exception=r.exception
    end
    @async distribute_tokens(c)
    return c
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    c = Wager.main()
    wait(c)
end
