# The CRUD API: create, retrieve, update and delete, for most of Discord's objects.
# This example mirrors rest.jl, which does the same with the REST API's endpoints.
#
#   DISCORD_TOKEN=... DISCORD_CHANNEL_ID=... julia --project examples/crud.jl

module CRUD

using Discord

function main()
    c = Client(ENV["DISCORD_TOKEN"])
    channel_id = parse(Snowflake, ENV["DISCORD_CHANNEL_ID"])

    # Send a request: this returns a ResponseFuture right away.
    future = retrieve(c, DiscordChannel, channel_id)
    # Then await it, for a Response.
    resp = fetch(future)
    # Check for success.
    if !resp.ok
        println("Request error: ", sprint(showerror, resp.exception))
        error("Retrieving the channel failed")
    end

    # Get the actual DiscordChannel.
    channel = resp.val
    # If we're really confident, we can skip the error checks.
    channel = fetchval(future)
    println("Channel name: $(channel.name)")

    # Send a message to the channel.
    message = fetchval(create(c, Message, channel; content="Hello, world!"))
    # React to it.
    create(c, Reaction, message, '👍')
    # Edit it.
    message = fetchval(update(c, message; content="Goodbye, world!"))
    # Delete it.
    fetch(delete(c, message; reason="Example done"))

    # Specific to CRUD: We can omit fetch/fetchval with macros.
    @fetch retrieve begin  # Here we're only wrapping calls to retrieve in fetch.
        resp = retrieve(c, DiscordChannel, channel_id)  # We don't have to call fetch.
        println("Response success: $(resp.ok)")
        future = create(c, Message, resp.val; content="Hello")  # Still returns a ResponseFuture.
    end
    fetch(delete(c, fetchval(future)))
    @fetchval create update begin  # Wrapping calls to both create and update.
        message = create(c, Message, channel; content="Hello again")  # We get the message.
        message = update(c, message; content="Goodbye again")
        future = delete(c, message)  # Still returns a ResponseFuture.
    end
    fetch(future)
    # If we don't specify any functions to wrap, they all get wrapped.
    @fetchval begin
        message = create(c, Message, channel; content="Hello one last time")
        message = update(c, message; content="Goodbye one last time")
        delete(c, message)
    end
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    CRUD.main()
end
