# The v10 data models: new fields and objects (parsed from examples in the Discord API
# documentation, see fixtures/README.md), and the parsing rules shared by all types.
@testset "Models" begin
    fixture(name) = JSON.parse(
        read(joinpath(@__DIR__, "fixtures", "$name.json"), String);
        dicttype=Dict{Symbol, Any},
    )
    roundtrip(x) = JSON.parse(JSON.json(x); dicttype=Dict{Symbol, Any})

    @testset "Timestamps" begin
        @test datetime("2021-02-12T18:25:07Z") == DateTime(2021, 2, 12, 18, 25, 7)
        @test datetime("2021-02-12T18:25:07.972000+00:00") == DateTime(2021, 2, 12, 18, 25, 7, 972)
        @test datetime("2021-02-12T18:25:07.5") == DateTime(2021, 2, 12, 18, 25, 7, 500)
        # Offsets are converted to UTC.
        @test datetime("2021-02-12T18:25:07+02:00") == DateTime(2021, 2, 12, 16, 25, 7)
        @test datetime("2021-02-12T18:25:07.25-05:30") == DateTime(2021, 2, 12, 23, 55, 7, 250)
        @test_throws ArgumentError datetime("yesterday")
        # Unix timestamps are in milliseconds.
        @test datetime(1700000000000) == DateTime(2023, 11, 14, 22, 13, 20)
        # Timestamps are sent as ISO 8601, in UTC.
        @test Discord.lowered(DateTime(2024, 1, 2, 3, 4, 5, 6)) == "2024-01-02T03:04:05.006Z"
    end

    @testset "Unknown enum values" begin
        # A value added by Discord later doesn't break parsing, and survives a round trip.
        m = Message(Dict{Symbol, Any}(:id => "1", :channel_id => "2", :type => 999))
        @test Int(m.type) == 999
        @test m.type ∉ instances(Discord.MessageType)
        @test roundtrip(m)[:type] == 999
        ch = DiscordChannel(Dict{Symbol, Any}(:id => "1", :type => 99))
        @test Int(ch.type) == 99
        # Enum vectors can be given as enum values or integers.
        @test ApplicationCommandOption(;
            type=OPT_CHANNEL, name="c", description="d", channel_types=[CT_GUILD_TEXT, 15],
        ).channel_types == [CT_GUILD_TEXT, CT_GUILD_FORUM]
    end

    @testset "Messages" begin
        m = Message(fixture("message_crossposted"))
        @test m.message_reference.message_id == 306588351130107906
        @test m.message_reference.type === MRT_DEFAULT
        @test only(m.mention_channels) isa ChannelMention
        r = only(m.reactions)
        @test r.count_details.normal == 1
        @test r.me_burst === false
        @test r.emoji.name == "🔥"
        @test Discord.isunicode(r.emoji)

        # Replies, forwards, polls and stickers.
        d = fixture("message")
        d[:referenced_message] = fixture("message_crossposted")
        d[:message_snapshots] = [Dict{Symbol, Any}(:message => Dict{Symbol, Any}(:content => "fwd", :type => 0))]
        d[:sticker_items] = [Dict{Symbol, Any}(:id => "1", :name => "Wave", :format_type => 3)]
        d[:poll] = Dict{Symbol, Any}(
            :question => Dict{Symbol, Any}(:text => "Tabs or spaces?"),
            :answers => [
                Dict{Symbol, Any}(:answer_id => 1, :poll_media => Dict{Symbol, Any}(:text => "Tabs")),
                Dict{Symbol, Any}(:answer_id => 2, :poll_media => Dict{Symbol, Any}(:text => "Spaces", :emoji => Dict{Symbol, Any}(:id => nothing, :name => "🚀"))),
            ],
            :expiry => "2026-12-12T10:00:00.000000+00:00",
            :allow_multiselect => false,
            :layout_type => 1,
            :results => Dict{Symbol, Any}(:is_finalized => false, :answer_counts => [
                Dict{Symbol, Any}(:id => 2, :count => 5, :me_voted => true),
            ]),
        )
        d[:nonce] = "abc"
        m = Message(d)
        @test m.referenced_message isa Message
        @test m.message_snapshots[1].message[:content] == "fwd"
        @test only(m.sticker_items).format_type === SFT_LOTTIE
        @test m.poll.answers[2].poll_media.emoji.name == "🚀"
        @test m.poll.results.answer_counts[1].me_voted
        @test m.nonce == "abc"
        @test Message(merge(fixture("message"), Dict{Symbol, Any}(:nonce => 123))).nonce == 123
        # Mocking a message doesn't recurse forever.
        @test mock(Message) isa Message
    end

    @testset "Users, members and roles" begin
        u = User(merge(fixture("user"), Dict{Symbol, Any}(
            :global_name => "Nelly!", :discriminator => "0",
            :avatar_decoration_data => Dict{Symbol, Any}(:asset => "a_1", :sku_id => "2"),
        )))
        @test u.global_name == "Nelly!"
        @test u.avatar_decoration_data.sku_id == 2

        d = fixture("member")
        d[:user] = fixture("user")
        d[:communication_disabled_until] = "2026-12-12T10:00:00Z"
        d[:flags] = 0
        m = Member(d)
        @test m.communication_disabled_until == DateTime(2026, 12, 12, 10)
        @test roundtrip(m)[:communication_disabled_until] == "2026-12-12T10:00:00.000Z"

        r = Role(fixture("role"))
        @test r.colors.primary_color == 3447003
        @test r.colors.secondary_color === nothing
        # Role tags: a null value means true, a missing one false.
        tags = RoleTags(Dict{Symbol, Any}(:bot_id => "5", :premium_subscriber => nothing))
        @test tags.bot_id == 5
        @test tags.premium_subscriber
        @test !tags.available_for_purchase
        @test roundtrip(tags) == Dict(:bot_id => "5", :premium_subscriber => nothing)
    end

    @testset "Guilds and channels" begin
        g = Guild(merge(fixture("guild"), Dict{Symbol, Any}(:welcome_screen => fixture("welcome_screen"))))
        @test g.premium_tier isa Discord.PremiumTier
        @test length(g.welcome_screen.welcome_channels) == 5
        @test fixture("welcome_screen")[:welcome_channels][1][:emoji_name] == g.welcome_screen.welcome_channels[1].emoji_name

        ch = DiscordChannel(merge(fixture("channel_text"), Dict{Symbol, Any}(
            :type => 15,
            :available_tags => [Dict{Symbol, Any}(:id => "1", :name => "bug", :moderated => false, :emoji_id => nothing, :emoji_name => "🐛")],
            :default_reaction_emoji => Dict{Symbol, Any}(:emoji_id => nothing, :emoji_name => "👍"),
        )))
        @test ch.type === CT_GUILD_FORUM
        @test only(ch.available_tags).emoji_name == "🐛"
        @test ch.default_reaction_emoji.emoji_name == "👍"
        th = DiscordChannel(fixture("channel_thread"))
        @test th.type === CT_PUBLIC_THREAD
        @test th.thread_metadata isa ThreadMetadata

        @test Sticker(fixture("sticker")).format_type === SFT_LOTTIE
        @test Emoji(fixture("emoji_custom")).id isa Snowflake
        @test VoiceState(fixture("voice_state")) isa VoiceState
    end

    @testset "Invites and webhooks" begin
        i = Invite(fixture("invite"))
        @test i.type === INVT_GUILD
        @test i.inviter isa User
        # Vanity invites have no channel.
        i = Invite(Dict{Symbol, Any}(:code => "abc", :uses => 12))
        @test ismissing(i.channel)
        @test i.uses == 12

        w = Webhook(fixture("webhook_follower"))
        @test w.type == 2
        @test w.source_guild isa Guild
        @test w.source_channel[:name] isa String
        @test Webhook(fixture("webhook_incoming")).token isa String
    end

    @testset "Audit logs" begin
        # Numbers come as strings.
        o = AuditLogOptions(Dict{Symbol, Any}(
            :count => "5", :delete_member_days => "7", :channel_id => "10", :type => "1",
            :id => "11", :role_name => "x",
        ))
        @test o.count == 5
        @test o.delete_member_days == 7
        @test o.type === OT_MEMBER
        @test roundtrip(o) == Dict(
            :count => "5", :delete_member_days => "7", :channel_id => "10", :type => "1",
            :id => "11", :role_name => "x",
        )
        e = AuditLogEntry(Dict{Symbol, Any}(
            :id => "1", :user_id => nothing, :target_id => "2", :action_type => 143,
        ))
        @test e.action_type === AT_AUTO_MODERATION_BLOCK_MESSAGE
        @test e.user_id === nothing
        c = AuditLogChange(Dict{Symbol, Any}(:key => "name", :old_value => "a", :new_value => "b"))
        @test roundtrip(c) == Dict(:key => "name", :old_value => "a", :new_value => "b")
    end

    @testset "Activities" begin
        a = Activity(fixture("activity_rich"))
        # "end" is a keyword in Julia: the field is called stop.
        t = ActivityTimestamps(Dict{Symbol, Any}(:start => 1700000000000, :end => 1700000060000))
        @test t.stop - t.start == Minute(1)
        @test roundtrip(t) == Dict(:start => 1700000000000, :end => 1700000060000)
        @test a.timestamps isa ActivityTimestamps
    end
end
