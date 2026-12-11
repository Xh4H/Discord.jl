using Base64
using Dates
using Distributed
using InteractiveUtils
using HTTP
using JSON
using Test

using Discord
using Discord:
    EVENTS_FIRED,
    CLOSE_CODES,
    Conn,
    Empty,
    Handler,
    JobQueue,
    Limiter,
    Response,
    Snowflake,
    TTL,
    allhandlers,
    alwaystrue,
    datetime,
    dispatch,
    dec!,
    enqueue!,
    get_channel_message,
    handle_payload,
    handle_read_exception,
    handler,
    handlers,
    hasdefault,
    identify_payload,
    increment,
    insert_or_update!,
    iscollecting,
    isexpired,
    logkws,
    mock,
    parse_endpoint,
    predicate,
    process_id,
    readjson,
    resume_payload,
    reset_time,
    results,
    should_put,
    snowflake,
    snowflake2datetime,
    split_message,
    trywritejson,
    update_limits!,
    validate_fetch,
    wait_send_limit,
    worker_id,
    wrapfn!,
    writejson,
    @boilerplate,
    @constructors,
    @lower,
    @merge

c = Client("token")

# Wait for something another task does, without depending on how fast the machine is (on
# CI, compiling and logging an exception for the first time can take most of a second).
function waitfor(cond; timeout=10)
    t = time()
    while !cond() && time() - t < timeout
        sleep(0.01)
    end
    return cond()
end

@testset "Discord.jl" begin
    include("client.jl")
    include("parsing.jl")
    include("json.jl")
    include("helpers.jl")
    include("rest.jl")
    include("ratelimits.jl")
    include("boilerplate.jl")
    include("handlers.jl")
    include("commands.jl")
    include("state.jl")
    include("ttl.jl")
    include("permissions.jl")
    include("gateway.jl")
    include("fixtures.jl")
    include("interactions.jl")
    include("models.jl")
    include("events.jl")
    include("requests.jl")
    include("examples.jl")
    # Live tests only run with a bot token; see live.jl.
    haskey(ENV, "DISCORD_TOKEN") && include("live.jl")
end
