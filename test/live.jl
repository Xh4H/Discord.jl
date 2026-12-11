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
    sounds, infos = Channel{SoundboardSounds}(Inf), Channel{ChannelInfo}(Inf)
    add_handler!(c, SoundboardSounds, (c, e) -> put!(sounds, e))
    add_handler!(c, ChannelInfo, (c, e) -> put!(infos, e))
    received = Set{Type}()
    add_handler!(c, AbstractEvent, (c, e) -> push!(received, typeof(e)))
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

    @testset "Gateway requests" begin
        ids = collect(keys(c.state.guilds))
        @test request_soundboard_sounds(c, ids)
        for _ in ids
            e = timedtake(sounds, 30)
            @test e isa SoundboardSounds
            e isa SoundboardSounds && @test e.guild_id in ids
        end
        @test request_channel_info(c, first(ids))
        e = timedtake(infos, 30)
        # Channel info may not be available to every bot.
        e === nothing && @info "No CHANNEL_INFO response"
        e === nothing || @test e.guild_id == first(ids)
    end

    @testset "Application commands" begin
        # The application ID comes with READY.
        @test c.application_id !== nothing
        guild = first(keys(c.state.guilds))

        # Don't clobber real commands: only use a guild where the bot has none.
        r = fetch(get_guild_application_commands(c, guild))
        @test r.ok
        if r.ok && isempty(r.val)
            add_slash_command!(c, "djl-test", "Discord.jl live test"; guild=guild, options=[
                ApplicationCommandOption(;
                    type=OPT_STRING, name="text", description="Some text", required=true,
                    choices=["A" => "a", "B" => "b"],
                ),
            ]) do c, i
                reply(c, i, option(i, "text"); ephemeral=true)
            end
            add_context_command!(c, ACT_USER, "DJL test", (c, i) -> nothing; guild=guild)

            r = sync_commands!(c)[guild]
            @test r.ok
            @test sort(map(x -> x.name, r.val)) == ["DJL test", "djl-test"]
            cmd = only(filter(x -> x.type === ACT_CHAT_INPUT, r.val))
            @test cmd.application_id == c.application_id
            @test cmd.options[1].choices[2].value == "b"

            r = fetch(edit_guild_application_command(c, guild, cmd.id; description="Edited"))
            @test r.ok && r.val.description == "Edited"
            r = fetch(get_guild_application_command(c, guild, cmd.id))
            @test r.ok && r.val.description == "Edited"

            # Clean up.
            r = fetch(bulk_overwrite_guild_application_commands(c, guild, []))
            @test r.ok && isempty(r.val)
        else
            @info "Skipping application command tests: the bot has commands in guild $guild"
        end

        # Responding to an interaction that doesn't exist is an error from Discord, not
        # from us: the request is well-formed.
        r = fetch(create_interaction_response(c, 1, "token"; type=IRT_CHANNEL_MESSAGE_WITH_SOURCE, data=Dict(:content => "x")))
        @test !r.ok && r.exception isa DiscordError
        @info "Responding to a fake interaction" status=r.exception.status code=r.exception.code message=r.exception.message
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
    @info "Events received" types=sort(map(string, collect(received)))
    # Every event sent by Discord was parsed.
    @test isempty(unknown)
    isempty(unknown) || @info "Events received as UnknownEvent" unknown
end
