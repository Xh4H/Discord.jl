@testset "Gateway" begin
    # Gateway tests use a fresh client with an in-memory connection.
    function testclient(; kwargs...)
        c = Client("token"; kwargs...)
        c.conn.io = IOBuffer()
        c.ready = true
        return c
    end
    # Read back the JSON payloads written to the in-memory connection.
    written(c) = map(JSON.parse, filter(!isempty, split(String(take!(c.conn.io)), r"(?<=\})(?=\{)")))

    @testset "Intents" begin
        @test Client("token").intents == INTENTS_DEFAULT
        @test INTENTS_DEFAULT & INTENTS_PRIVILEGED == 0
        @test INTENTS_DEFAULT | INTENTS_PRIVILEGED == INTENTS_ALL
        @test Client("token"; intents=INTENT_GUILDS).intents == 1
        @test Client("token"; intents=INTENT_GUILDS | INTENT_GUILD_MESSAGES).intents == 1 | 1 << 9
        @test Client("token"; intents=[INTENT_GUILDS, INTENT_MESSAGE_CONTENT]).intents == 1 | 1 << 15
        @test Client("token"; intents=0x201).intents == 0x201
        c = Client("token"; intents=INTENTS_DEFAULT | INTENT_MESSAGE_CONTENT)
        @test has_intent(c, INTENT_MESSAGE_CONTENT)
        @test !has_intent(Client("token"), INTENT_GUILD_MEMBERS)
    end

    @testset "Payloads" begin
        c = Client("Bot abc.def"; intents=INTENT_GUILDS | INTENT_GUILD_MESSAGES,
            presence=(status="idle", activities=[Dict("name" => "chess", "type" => 0)]))
        d = JSON.parse(JSON.json(identify_payload(c)))
        @test d["op"] == 2
        # The gateway gets the raw token.
        @test d["d"]["token"] == "abc.def"
        @test d["d"]["intents"] == 1 | 1 << 9
        @test sort(collect(keys(d["d"]["properties"]))) == ["browser", "device", "os"]
        @test d["d"]["presence"]["status"] == "idle"
        @test d["d"]["presence"]["activities"][1]["name"] == "chess"
        @test !haskey(d["d"]["presence"], "game")
        @test !haskey(d["d"], "shard")

        c.state.session_id = "session"
        c.hb_seq = 42
        d = JSON.parse(JSON.json(resume_payload(c)))
        @test d == Dict("op" => 6, "d" => Dict(
            "token" => "abc.def", "session_id" => "session", "seq" => 42,
        ))
    end

    @testset "Commands" begin
        c = testclient()
        @test update_presence(c; status=PS_DND, activities=Dict("name" => "x", "type" => 0))
        d = only(written(c))
        @test d["op"] == 3
        @test d["d"]["status"] == "dnd"
        @test d["d"]["activities"] == [Dict("name" => "x", "type" => 0)]
        # The new presence is kept for the next update, and the next IDENTIFY.
        @test c.presence["status"] == PS_DND
        @test update_presence(c; activities=nothing)
        d = only(written(c))
        @test d["d"]["status"] == "dnd"
        @test d["d"]["activities"] == []

        @test set_game(c, "Julia"; type=AT_COMPETING)
        d = only(written(c))
        @test d["d"]["activities"] == [Dict("name" => "Julia", "type" => Int(AT_COMPETING))]

        @test request_guild_members(c, 123; query="ab", limit=5)
        d = only(written(c))
        @test d["op"] == 8
        @test d["d"] == Dict(
            "guild_id" => 123, "query" => "ab", "limit" => 5, "presences" => false,
        )
        @test request_guild_members(c, 123; user_ids=[1, 2], nonce="n")
        d = only(written(c))
        @test d["d"]["user_ids"] == [1, 2]
        @test d["d"]["nonce"] == "n"
        @test !haskey(d["d"], "query")

        @test update_voice_state(c, 1, nothing)
        d = only(written(c))
        @test d == Dict("op" => 4, "d" => Dict(
            "guild_id" => 1, "channel_id" => nothing, "self_mute" => false, "self_deaf" => false,
        ))

        @test request_soundboard_sounds(c, [1, 2])
        @test only(written(c)) == Dict("op" => 31, "d" => Dict("guild_ids" => ["1", "2"]))
        @test request_channel_info(c, 5)
        @test only(written(c)) == Dict("op" => 43, "d" => Dict(
            "guild_id" => "5", "fields" => ["status", "voice_start_time"],
        ))
    end

    @testset "Send rate limit" begin
        c = testclient()
        # A full window makes the next send wait for the oldest one to expire.
        t = time()
        append!(c.conn.sent, fill(t - Discord.GATEWAY_SEND_WINDOW + 0.2, Discord.GATEWAY_SEND_LIMIT))
        wait_send_limit(c)
        @test time() - t >= 0.15
        @test length(c.conn.sent) == Discord.GATEWAY_SEND_LIMIT
    end

    @testset "Opcodes" begin
        c = testclient()
        # The READY below is partial: don't let the default handlers try to parse it.
        empty!(c.handlers)
        # Heartbeat requests are answered right away, with the last sequence number.
        c.hb_seq = 7
        handle_payload(c, Dict{Symbol, Any}(:op => 1, :d => nothing))
        @test only(written(c)) == Dict("op" => 1, "d" => 7)
        @test c.last_hb > DateTime(0)

        handle_payload(c, Dict{Symbol, Any}(:op => 11))
        @test c.last_ack >= c.last_hb

        # Dispatches update the sequence number, and READY stores what resuming needs.
        ready = Dict{Symbol, Any}(
            :op => 0, :s => 1, :t => "READY",
            :d => Dict{Symbol, Any}(:session_id => "abc", :resume_gateway_url => "wss://resume"),
        )
        handle_payload(c, ready)
        @test c.hb_seq == 1
        @test c.state.session_id == "abc"
        @test c.state.resume_gateway_url == "wss://resume"
    end

    @testset "Close codes" begin
        @test CLOSE_CODES[4004][2] === :fatal
        @test all(code -> CLOSE_CODES[code][2] === :fatal, 4010:4014)
        @test CLOSE_CODES[4007][2] === :identify
        @test CLOSE_CODES[4009][2] === :identify
        @test CLOSE_CODES[4000][2] === :resume

        # A fatal close code closes the client for good.
        c = testclient()
        c.conn.closing = false
        err = HTTP.WebSockets.WebSocketError(HTTP.WebSockets.CloseFrameBody(4014, ""))
        @test_logs (:error, r"Disallowed intents") match_mode=:any handle_read_exception(c, err)
        @test c.conn.closing
        @test !isopen(c)
    end
end
