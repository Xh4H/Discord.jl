# Parsing of example objects from the Discord API documentation (see fixtures/README.md).
@testset "Fixtures" begin
    fixture(name) = JSON.parse(
        read(joinpath(@__DIR__, "fixtures", "$name.json"), String);
        dicttype=Dict{Symbol, Any},
    )

    @testset "Objects" begin
        u = User(fixture("user"))
        @test u.id == 80351110224678912
        @test u.username == "Nelly"

        r = Role(fixture("role"))
        @test r.permissions == Permissions(66321471)
        @test has_permission(r.permissions, PERM_SEND_MESSAGES)

        for name in ["channel_text", "channel_voice", "channel_dm", "channel_category", "channel_thread"]
            @test DiscordChannel(fixture(name)) isa DiscordChannel
        end
        @test DiscordChannel(fixture("channel_text")).type === CT_GUILD_TEXT
        @test DiscordChannel(fixture("channel_voice")).type === CT_GUILD_VOICE
        # Seen in real GUILD_CREATE payloads: null application_id (and null names in DMs).
        d = fixture("channel_voice")
        d[:application_id] = nothing
        d[:name] = nothing
        ch = DiscordChannel(d)
        @test ch.application_id === nothing
        @test ch.name === nothing

        m = Message(fixture("message"))
        @test m.author isa User
        @test Message(fixture("message_crossposted")) isa Message

        @test Activity(fixture("activity")).type === AT_STREAMING
        @test Activity(fixture("activity_rich")) isa Activity

        # The documentation's example member has an empty user object.
        d = fixture("member")
        d[:user] = fixture("user")
        @test Member(d).user.id == 80351110224678912

        g = Guild(fixture("guild"))
        @test g.id == 197038439483310086
        # The deprecated region field is null.
        @test g.region === nothing
    end

    @testset "READY" begin
        d = Dict{Symbol, Any}(
            :v => 10,
            :user => fixture("user"),
            :guilds => [fixture("unavailable_guild")],
            :session_id => "abc",
            :resume_gateway_url => "wss://gateway-us-east1-b.discord.gg",
            :shard => [0, 1],
            :application => Dict{Symbol, Any}(:id => "1", :flags => 0),
        )
        e = Ready(d)
        @test e.v == 10
        @test e.resume_gateway_url == "wss://gateway-us-east1-b.discord.gg"
        @test only(e.guilds).unavailable === true
        @test ismissing(e.private_channels)
        @test Resumed(nothing) isa Resumed
    end

    @testset "GUILD_CREATE" begin
        member = fixture("member")
        member[:user] = fixture("user")
        d = merge(fixture("guild"), Dict{Symbol, Any}(
            :joined_at => "2021-03-31T18:45:31.297561+00:00",
            :large => false,
            :member_count => 1,
            :members => [member],
            :channels => [fixture("channel_text"), fixture("channel_voice")],
            :threads => [fixture("channel_thread")],
            :voice_states => [Dict{Symbol, Any}(
                :channel_id => "155101607195836416",
                :user_id => "80351110224678912",
                :session_id => "90326bd25d71d39b9ef95b299e3872ff",
                :deaf => false, :mute => false, :self_deaf => false, :self_mute => true,
                :suppress => false,
                :request_to_speak_timestamp => nothing,
            )],
            # Presences in GUILD_CREATE are partial: the user only has an ID.
            :presences => [Dict{Symbol, Any}(
                :user => Dict{Symbol, Any}(:id => "80351110224678912"),
                :status => "online",
                :activities => [fixture("activity")],
                :client_status => Dict{Symbol, Any}(:desktop => "online"),
            )],
            :stage_instances => [],
            :guild_scheduled_events => [],
            :soundboard_sounds => [],
        ))
        e = GuildCreate(d)
        g = e.guild
        @test length(g.members) == 1
        @test length(g.channels) == 2
        @test only(g.presences).status === PS_ONLINE
        @test only(g.presences).client_status.desktop == "online"
        @test only(g.voice_states).self_mute

        # Through the gateway, it reaches handlers as a GuildCreate, not an UnknownEvent.
        c = Client("token")
        seen = Channel{Any}(1)
        add_handler!(c, AbstractEvent, (c, e) -> put!(seen, e); priority=typemax(Int))
        dispatch(c, Dict{Symbol, Any}(:op => 0, :s => 1, :t => "GUILD_CREATE", :d => d))
        @test take!(seen) isa GuildCreate
    end

    @testset "PRESENCE_UPDATE" begin
        d = Dict{Symbol, Any}(
            :user => Dict{Symbol, Any}(:id => "80351110224678912"),
            :guild_id => "197038439483310086",
            :status => "idle",
            :activities => [fixture("activity_rich")],
            :client_status => Dict{Symbol, Any}(:mobile => "idle"),
        )
        p = PresenceUpdate(d).presence
        @test p.status === PS_IDLE
        @test p.client_status.mobile == "idle"
        @test ismissing(p.client_status.desktop)
    end

    @testset "Errors" begin
        body = """{
            "code": 50035,
            "message": "Invalid Form Body",
            "errors": {"activities": {"0": {"type": {"_errors": [
                {"code": "BASE_TYPE_CHOICES", "message": "Value must be one of (0, 1)."}
            ]}}}}
        }"""
        r = HTTP.Response(400, ["Content-Type" => "application/json"], body)
        e = DiscordError(r)
        @test e.status == 400
        @test e.code == 50035
        @test e.message == "Invalid Form Body"
        s = sprint(showerror, e)
        @test occursin("code 50035", s)
        @test occursin("activities.0.type: BASE_TYPE_CHOICES", s)

        # Not every error has a JSON body.
        e = DiscordError(HTTP.Response(502, [], "Bad Gateway"))
        @test e.status == 502
        @test e.code === nothing
        @test e.message == "Bad Gateway"
    end
end
