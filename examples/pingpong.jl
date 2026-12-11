# Reply to "ping" with "Pong!", and to "pong" with "Ping!".
#
#   DISCORD_TOKEN=... julia --project examples/pingpong.jl
#
# Reading messages needs the privileged MESSAGE_CONTENT intent: enable "Message Content
# Intent" in the Bot tab of the Developer Portal.

module Ping

using Discord

function on_message_create(c::Client, event::MessageCreate)
    if event.message.content == "ping"
        reply(c, event.message, "Pong!")
    elseif event.message.content == "pong"
        reply(c, event.message, "Ping!")
    end
end

function main()
    c = Client(ENV["DISCORD_TOKEN"]; intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)
    add_handler!(c, MessageCreate, on_message_create; tag=:ping)
    open(c)
    return c
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    c = Ping.main()
    wait(c)
end
