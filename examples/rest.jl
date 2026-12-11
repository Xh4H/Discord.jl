# REST API calls: send, edit and delete messages, files, replies, reactions and threads.
# This example mirrors crud.jl, which does the same with the CRUD API.
#
#   DISCORD_TOKEN=... DISCORD_CHANNEL_ID=... julia --project examples/rest.jl
#
# REST calls don't need a gateway connection.

module REST

using Discord

function main()
    c = Client(ENV["DISCORD_TOKEN"])
    channel_id = parse(Snowflake, ENV["DISCORD_CHANNEL_ID"])

    # Send a request: this returns a ResponseFuture right away.
    future = get_channel(c, channel_id)
    # Then await it, for a Response.
    resp = fetch(future)
    # Check for success.
    if !resp.ok
        # You can access the HTTP response if it went through.
        if resp.http_response !== nothing
            println("HTTP status: ", resp.http_response.status)
        end
        # Errors from Discord are DiscordErrors, with Discord's error code and message.
        println("Request error: ", sprint(showerror, resp.exception))
        error("Retrieving the channel failed")
    end

    # Get the actual DiscordChannel.
    channel = resp.val
    # If we're really confident, we can skip the error checks.
    channel = fetchval(future)
    println("Channel name: $(channel.name)")

    # Send a message to the channel.
    message = fetchval(create_message(c, channel.id; content="Hello, world!"))
    # React to it, with emojis or Emoji objects.
    create_reaction(c, channel.id, message.id, '👍')
    # Edit it.
    edit_message(c, channel.id, message.id; content="Goodbye, world!")

    # Send files, from paths or from memory (name => content), and reply to the message.
    reply_msg = fetchval(create_message(c, channel.id;
        content="Some files",
        files=["notes.txt" => "Some notes", "data.csv" => "x,y\n1,2\n"],
        message_reference=(; message_id=message.id),
    ))

    # Start a thread from the message, and post in it.
    thread = fetchval(start_thread_from_message(c, channel.id, message.id; name="A thread"))
    create_message(c, thread.id; content="In the thread")

    # Delete it all. The audit log shows the reason.
    fetch(delete_channel(c, thread.id; reason="Example done"))
    fetch(bulk_delete_messages(c, channel.id; messages=[message.id, reply_msg.id], reason="Example done"))
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    REST.main()
end
