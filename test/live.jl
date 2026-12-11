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
            r.ok && @test fetch(delete_message(c, ch, r.val.id)).ok
        end
    end

    # Writes in a test channel: messages with files, replies, reactions, pins, polls,
    # threads, invites, scheduled events. Everything created is deleted (threads, which the
    # bot may not be allowed to delete, are archived).
    if haskey(ENV, "DISCORD_TEST_CHANNEL")
        @testset "Writing" begin
            ch = parse(Snowflake, ENV["DISCORD_TEST_CHANNEL"])
            guild = fetchval(get_channel(c, ch)).guild_id
            # A 1x1 PNG.
            png = base64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
            created = Snowflake[]
            ok(f) = (r = fetch(f); r.ok || @warn "Request failed" r.exception; r)

            @testset "Messages with files" begin
                r = ok(create_message(c, ch;
                    content="Discord.jl live test: files",
                    files=["dot.png" => png, "notes.txt" => "Some notes"],
                    attachments=[Dict(:id => 0, :description => "A dot")],
                    reason="Live test",
                ))
                @test r.ok
                m = r.val
                push!(created, m.id)
                @test sort(map(a -> a.filename, m.attachments)) == ["dot.png", "notes.txt"]
                dot = only(filter(a -> a.filename == "dot.png", m.attachments))
                @test dot.description == "A dot"
                @test dot.width == 1

                # A real reply, then an edit.
                r = ok(reply(c, m, "A reply"))
                @test r.ok
                push!(created, r.val.id)
                @test r.val.message_reference.message_id == m.id
                @test r.val.referenced_message.id == m.id
                r = ok(edit_message(c, ch, r.val.id; content="An edited reply"))
                @test r.val.content == "An edited reply"
                @test r.val.edited_timestamp isa DateTime

                # Reactions, by name and with Emoji objects.
                @test ok(create_reaction(c, ch, m.id, "👍")).ok
                @test ok(create_reaction(c, ch, m.id, Emoji(; id=nothing, name="🔥"))).ok
                r = ok(get_reactions(c, ch, m.id, "👍"; type=0))
                @test only(r.val).id == me(c).id
                @test ok(delete_all_reactions_for_emoji(c, ch, m.id, "🔥")).ok
                @test isempty(fetchval(get_reactions(c, ch, m.id, "🔥")))
                # The cached message is updated by the gateway events.
                sleep(2)
                reactions = fetchval(get_channel_message(c, ch, m.id)).reactions
                @test map(r -> r.emoji.name, reactions) == ["👍"]

                # Pins, which need a permission that bots often don't have.
                perms = fetchval(get_channel_member_permissions(c, ch, me(c).id))
                if has_permission(perms, PERM_PIN_MESSAGES)
                    @test ok(pin_message(c, ch, m.id; reason="Live test")).ok
                    r = ok(get_channel_pins(c, ch; limit=5))
                    @test any(p -> p.message.id == m.id, r.val.items)
                    @test ok(unpin_message(c, ch, m.id)).ok
                else
                    @info "Skipping pins: the bot lacks PERM_PIN_MESSAGES"
                end
                @test ok(trigger_typing_indicator(c, ch)).ok
            end

            @testset "Polls" begin
                r = ok(create_message(c, ch; poll=Dict(
                    :question => Dict(:text => "Discord.jl live test: tabs or spaces?"),
                    :answers => [
                        Dict(:poll_media => Dict(:text => "Tabs")),
                        Dict(:poll_media => Dict(:text => "Spaces", :emoji => Dict(:name => "🚀"))),
                    ],
                    :duration => 1,
                )))
                @test r.ok
                m = r.val
                push!(created, m.id)
                @test length(m.poll.answers) == 2
                @test m.poll.answers[2].poll_media.emoji.name == "🚀"
                @test isempty(fetchval(get_answer_voters(c, ch, m.id, 1)))
                r = ok(end_poll(c, ch, m.id))
                @test r.ok
            end

            @testset "Threads" begin
                m = fetchval(create_message(c, ch; content="Discord.jl live test: thread"))
                push!(created, m.id)
                r = ok(start_thread_from_message(c, ch, m.id; name="Discord.jl live test", auto_archive_duration=60))
                @test r.ok
                th = r.val
                @test th.type === CT_PUBLIC_THREAD
                @test th.parent_id == ch
                @test ok(create_message(c, th.id; content="In the thread")).ok
                members = fetchval(list_thread_members(c, th.id))
                @test any(tm -> tm.user_id == me(c).id, members)
                @test fetchval(get_thread_member(c, th.id, me(c).id)).user_id == me(c).id
                r = ok(start_thread_without_message(c, ch; name="Discord.jl live test (private)", type=CT_PRIVATE_THREAD))
                @test r.ok
                private = r.val
                @test private.type === CT_PRIVATE_THREAD
                @test any(t -> t.id == th.id, fetchval(list_active_guild_threads(c, guild)).threads)
                for t in (th, private)
                    if !fetch(delete_channel(c, t.id; reason="Live test")).ok
                        @test ok(modify_channel(c, t.id; archived=true)).ok
                    end
                end
                # Thread events arrive and parse.
                sleep(1)
                @test ThreadCreate in received
            end

            @testset "Invites" begin
                # The options are sent (they were ignored before).
                r = ok(create_channel_invite(c, ch; max_age=60, max_uses=1, unique=true))
                @test r.ok
                @test r.val.max_uses == 1
                @test r.val.max_age == 60
                @test ok(delete_invite(c, r.val.code; reason="Live test")).ok
            end

            @testset "Scheduled events" begin
                start = floor(now(UTC), Minute) + Day(1)
                r = ok(create_guild_scheduled_event(c, guild;
                    name="Discord.jl live test", privacy_level=PL_GUILD_ONLY,
                    entity_type=GSET_EXTERNAL, entity_metadata=Dict(:location => "Julia"),
                    scheduled_start_time=start, scheduled_end_time=start + Hour(1),
                    reason="Live test",
                ))
                @test r.ok
                if r.ok
                    e = r.val
                    # Dates are sent in UTC.
                    @test e.scheduled_start_time == start
                    @test e.entity_metadata.location == "Julia"
                    r = ok(modify_guild_scheduled_event(c, guild, e.id; description="Updated"))
                    @test r.val.description == "Updated"
                    @test isempty(fetchval(get_guild_scheduled_event_users(c, guild, e.id)))
                    @test ok(delete_guild_scheduled_event(c, guild, e.id)).ok
                    sleep(1)
                    @test GuildScheduledEventCreate in received
                end
            end

            @testset "Application emojis" begin
                r = ok(create_application_emoji(c; name="djl_test_$(rand(1000:9999))", image=data_uri(png, "image/png")))
                @test r.ok
                if r.ok
                    @test any(e -> e.id == r.val.id, fetchval(list_application_emojis(c)))
                    @test ok(delete_application_emoji(c, r.val.id)).ok
                end
            end

            # Clean up.
            r = ok(bulk_delete_messages(c, ch; messages=created, reason="Live test"))
            @test r.ok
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
