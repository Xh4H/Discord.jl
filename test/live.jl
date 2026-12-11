# Live tests against the real Discord API. They only run when DISCORD_TOKEN is set:
#
#   DISCORD_TOKEN=... julia --project -e 'using Pkg; Pkg.test()'
#
# Optional:
#   DISCORD_INTENTS       Intents bitfield (default: INTENTS_DEFAULT).
#   DISCORD_TEST_CHANNEL  ID of a text channel the bot can write to; a message is sent there.
@testset "Live" begin
    # Take from a channel, or fail after a timeout.
    function timedtake(ch::Channel, timeout::Real)
        t = time()
        while !isready(ch) && time() - t < timeout
            sleep(0.05)
        end
        return isready(ch) ? take!(ch) : nothing
    end

    intents = parse(UInt32, get(ENV, "DISCORD_INTENTS", string(INTENTS_DEFAULT)))
    c = Client(ENV["DISCORD_TOKEN"]; intents=intents)
    ready, resumed = Channel{Ready}(1), Channel{Resumed}(1)
    guilds = Channel{GuildCreate}(Inf)
    unknown = Dict{String, Int}()
    add_handler!(c, Ready, (c, e) -> put!(ready, e))
    add_handler!(c, Resumed, (c, e) -> put!(resumed, e))
    add_handler!(c, GuildCreate, (c, e) -> put!(guilds, e))
    # Events that aren't implemented yet, or that failed to parse.
    add_handler!(c, UnknownEvent, (c, e) -> (unknown[e.t] = get(unknown, e.t, 0) + 1))

    @testset "Connecting" begin
        open(c)
        e = timedtake(ready, 30)
        @test e isa Ready
        @test e.v == 10
        @test me(c) isa User
        @test c.state.resume_gateway_url !== nothing
        @info "Logged in" user=me(c).username guilds=length(e.guilds)

        # Every guild should arrive as a parsed GuildCreate.
        for _ in e.guilds
            @test timedtake(guilds, 30) isa GuildCreate
        end
        @test length(c.state.guilds) == length(e.guilds)
    end

    @testset "REST" begin
        r = fetch(get_current_user(c))
        @test r.ok
        @test r.val.id == me(c).id

        # Errors are parsed.
        r = fetch(get_channel(c, 1))
        @test !r.ok
        @test r.exception isa DiscordError
        @test r.exception.code !== nothing

        if haskey(ENV, "DISCORD_TEST_CHANNEL")
            ch = parse(Snowflake, ENV["DISCORD_TEST_CHANNEL"])
            r = fetch(create_message(c, ch; content="Discord.jl live test ($(now(UTC)) UTC)"))
            @test r.ok
            @test r.val isa Message
        end
    end

    @testset "Presence" begin
        @test update_presence(c; status=PS_IDLE, activities=[Dict("name" => "tests", "type" => 0)])
    end

    @testset "Resuming" begin
        seq = c.hb_seq
        Discord.reconnect(c; resume=true)
        @test timedtake(resumed, 30) isa Resumed
        @test isopen(c)
        @test c.hb_seq >= something(seq, 0)
        # The heartbeat keeps going after resuming.
        sleep(c.hb_interval / 1000 + 2)
        @test c.last_ack >= c.last_hb
    end

    close(c)
    @test !isopen(c)
    isempty(unknown) || @info "Events received as UnknownEvent" unknown
end
