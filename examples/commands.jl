# Text commands with a prefix: "!echo hello", "!add 1 2", "!help".
#
#   DISCORD_TOKEN=... julia --project examples/commands.jl
#
# Text commands need the privileged MESSAGE_CONTENT intent: enable "Message Content Intent"
# in the Bot tab of the Developer Portal. For new bots, slash commands are usually better:
# see interactions.jl.

module Commands

using Discord

function main()
    c = Client(ENV["DISCORD_TOKEN"]; prefix='!', intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)

    # The captures of the pattern (which doesn't include the prefix) are passed to the handler.
    add_command!(c, :echo; help="Repeat a message", pattern=r"^echo (.+)") do c, msg, text
        reply(c, msg, text)
    end

    # Arguments separated by spaces, parsed into numbers, with a reply when they're not.
    add_command!(c, :add;
        help="Add two numbers", parsers=[Int, Int],
        fallback_parsers=(c, msg) -> reply(c, msg, "Usage: !add <number> <number>"),
    ) do c, msg, a, b
        reply(c, msg, "$a + $b = $(a + b)")
    end

    # Help for all commands, from their help strings.
    add_help!(c)

    open(c)
    return c
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    c = Commands.main()
    wait(c)
end
