# Gateway events: parsing of the payloads described in the Discord API documentation, and the
# default handlers that keep the cache up to date.
@testset "Events" begin
    D(; kwargs...) = Dict{Symbol, Any}(kwargs...)
    fixture(name) = JSON.parse(
        read(joinpath(@__DIR__, "fixtures", "$name.json"), String);
        dicttype=Dict{Symbol, Any},
    )
    parse(T, d) = T(JSON.parse(JSON.json(d); dicttype=Dict{Symbol, Any}))

    @testset "All dispatch events" begin
        # Every dispatch event of the documentation (Hello, Reconnect and Invalid Session
        # are opcodes, handled by the gateway itself).
        documented = [
            "READY", "RESUMED", "APPLICATION_COMMAND_PERMISSIONS_UPDATE",
            "AUTO_MODERATION_RULE_CREATE", "AUTO_MODERATION_RULE_UPDATE",
            "AUTO_MODERATION_RULE_DELETE", "AUTO_MODERATION_ACTION_EXECUTION",
            "CHANNEL_CREATE", "CHANNEL_UPDATE", "CHANNEL_DELETE", "CHANNEL_INFO",
            "VOICE_CHANNEL_STATUS_UPDATE", "VOICE_CHANNEL_START_TIME_UPDATE",
            "THREAD_CREATE", "THREAD_UPDATE", "THREAD_DELETE", "THREAD_LIST_SYNC",
            "THREAD_MEMBER_UPDATE", "THREAD_MEMBERS_UPDATE", "CHANNEL_PINS_UPDATE",
            "ENTITLEMENT_CREATE", "ENTITLEMENT_UPDATE", "ENTITLEMENT_DELETE",
            "GUILD_CREATE", "GUILD_UPDATE", "GUILD_DELETE", "GUILD_AUDIT_LOG_ENTRY_CREATE",
            "GUILD_BAN_ADD", "GUILD_BAN_REMOVE", "GUILD_EMOJIS_UPDATE", "GUILD_STICKERS_UPDATE",
            "GUILD_INTEGRATIONS_UPDATE", "GUILD_MEMBER_ADD", "GUILD_MEMBER_REMOVE",
            "GUILD_MEMBER_UPDATE", "GUILD_MEMBERS_CHUNK", "GUILD_ROLE_CREATE",
            "GUILD_ROLE_UPDATE", "GUILD_ROLE_DELETE", "GUILD_SCHEDULED_EVENT_CREATE",
            "GUILD_SCHEDULED_EVENT_UPDATE", "GUILD_SCHEDULED_EVENT_DELETE",
            "GUILD_SCHEDULED_EVENT_USER_ADD", "GUILD_SCHEDULED_EVENT_USER_REMOVE",
            "GUILD_SOUNDBOARD_SOUND_CREATE", "GUILD_SOUNDBOARD_SOUND_UPDATE",
            "GUILD_SOUNDBOARD_SOUND_DELETE", "GUILD_SOUNDBOARD_SOUNDS_UPDATE",
            "SOUNDBOARD_SOUNDS", "INTEGRATION_CREATE", "INTEGRATION_UPDATE",
            "INTEGRATION_DELETE", "INVITE_CREATE", "INVITE_DELETE", "MESSAGE_CREATE",
            "MESSAGE_UPDATE", "MESSAGE_DELETE", "MESSAGE_DELETE_BULK", "MESSAGE_REACTION_ADD",
            "MESSAGE_REACTION_REMOVE", "MESSAGE_REACTION_REMOVE_ALL",
            "MESSAGE_REACTION_REMOVE_EMOJI", "PRESENCE_UPDATE", "TYPING_START", "USER_UPDATE",
            "VOICE_CHANNEL_EFFECT_SEND", "VOICE_STATE_UPDATE", "VOICE_SERVER_UPDATE",
            "WEBHOOKS_UPDATE", "INTERACTION_CREATE", "STAGE_INSTANCE_CREATE",
            "STAGE_INSTANCE_UPDATE", "STAGE_INSTANCE_DELETE", "SUBSCRIPTION_CREATE",
            "SUBSCRIPTION_UPDATE", "SUBSCRIPTION_DELETE", "MESSAGE_POLL_VOTE_ADD",
            "MESSAGE_POLL_VOTE_REMOVE", "RATE_LIMITED",
        ]
        @test sort(documented) == sort(collect(keys(Discord.EVENT_TYPES)))
        # Each event has its own type, and can be mocked.
        @test allunique(values(Discord.EVENT_TYPES))
        @test all(T -> mock(T) isa T, values(Discord.EVENT_TYPES))
    end

    @testset "Threads" begin
        th = fixture("channel_thread")
        e = parse(ThreadCreate, merge(th, D(; newly_created=true)))
        @test e.newly_created
        @test e.channel.type === CT_PUBLIC_THREAD
        @test ismissing(parse(ThreadCreate, th).newly_created)
        e = parse(ThreadDelete, D(; id="1", guild_id="2", parent_id="3", type=11))
        @test e.channel.parent_id == 3
        e = parse(ThreadMemberUpdate, D(;
            id="1", user_id="2", join_timestamp="2026-12-11T10:00:00Z", flags=0, guild_id="3",
        ))
        @test e.guild_id == 3
        @test e.member.user_id == 2
        e = parse(ThreadMembersUpdate, D(; id="1", guild_id="2", member_count=3, removed_member_ids=["4"]))
        @test e.removed_member_ids == [4]
        @test ismissing(e.added_members)
    end

    @testset "Moderation" begin
        e = parse(AutoModerationActionExecution, D(;
            guild_id="1", rule_id="2", user_id="3", channel_id="4",
            action=D(; type=3, metadata=D(; duration_seconds=60)),
            rule_trigger_type=1, content="", matched_keyword="bad", matched_content=nothing,
        ))
        @test e.action.type === AMAT_TIMEOUT
        @test e.action.metadata.duration_seconds == 60
        @test e.rule_trigger_type === AMTT_KEYWORD
        @test e.matched_content === nothing
        @test ismissing(e.message_id)

        rule = D(;
            id="1", guild_id="2", name="no slurs", creator_id="3", event_type=1,
            trigger_type=4, trigger_metadata=D(; presets=[1, 3], allow_list=[]),
            actions=[D(; type=1, metadata=D(; custom_message=nothing))],
            enabled=true, exempt_roles=[], exempt_channels=["5"],
        )
        e = parse(AutoModerationRuleCreate, rule)
        @test e.rule.trigger_metadata.presets == [AMKP_PROFANITY, AMKP_SLURS]
        @test e.rule.exempt_channels == [5]

        e = parse(GuildAuditLogEntryCreate, D(;
            guild_id="1", id="2", user_id="3", target_id="4", action_type=22,
            changes=[D(; key="nick", old_value="a", new_value="b")],
        ))
        @test e.guild_id == 1
        @test e.entry.action_type === AT_MEMBER_BAN_ADD
    end

    @testset "Guild objects" begin
        e = parse(GuildScheduledEventCreate, D(;
            id="1", guild_id="2", channel_id=nothing, creator_id="3", name="Party",
            scheduled_start_time="2026-12-24T20:00:00Z", scheduled_end_time="2026-12-25T02:00:00Z",
            privacy_level=2, status=1, entity_type=3, entity_id=nothing,
            entity_metadata=D(; location="Home"),
            recurrence_rule=D(;
                start="2026-12-24T20:00:00Z", var"end"=nothing, frequency=0, interval=1,
                by_weekday=nothing, by_n_weekday=nothing, by_month=[12], by_month_day=[24],
                by_year_day=nothing, count=nothing,
            ),
        ))
        @test e.event.entity_type === GSET_EXTERNAL
        @test e.event.entity_metadata.location == "Home"
        @test e.event.recurrence_rule.by_month == [12]
        @test e.event.recurrence_rule.stop === nothing

        e = parse(StageInstanceCreate, D(;
            id="1", guild_id="2", channel_id="3", topic="Q&A", privacy_level=2,
            discoverable_disabled=false, guild_scheduled_event_id=nothing,
        ))
        @test e.stage.privacy_level === PL_GUILD_ONLY

        sound = D(;
            name="quack", sound_id="1", volume=1.0, emoji_id=nothing, emoji_name="🦆",
            available=true,
        )
        @test parse(GuildSoundboardSoundCreate, sound).sound.emoji_name == "🦆"
        e = parse(SoundboardSounds, D(; soundboard_sounds=[sound], guild_id="2"))
        @test only(e.soundboard_sounds).volume == 1.0

        e = parse(IntegrationCreate, D(;
            guild_id="1", id="2", name="Bot", type="discord", enabled=true,
            account=D(; id="3", name="Bot"),
        ))
        @test e.guild_id == 1
        @test e.integration.name == "Bot"

        e = parse(InviteCreate, D(;
            channel_id="1", code="abc", created_at="2026-12-11T10:00:00.123456+00:00",
            guild_id="2", max_age=3600, max_uses=0, temporary=false, uses=0, expires_at=nothing,
        ))
        @test e.created_at == DateTime(2026, 12, 11, 10, 0, 0, 123)
        @test e.expires_at === nothing

        e = parse(GuildStickersUpdate, D(; guild_id="1", stickers=[fixture("sticker")]))
        @test only(e.stickers).format_type === SFT_LOTTIE
    end

    @testset "Messages and members" begin
        e = parse(MessageReactionAdd, D(;
            user_id="1", channel_id="2", message_id="3", guild_id="4",
            emoji=D(; id=nothing, name="🔥"), message_author_id="5", burst=true,
            burst_colors=["#ff0000"], type=1,
        ))
        @test e.type === RT_BURST
        @test e.burst_colors == ["#ff0000"]
        e = parse(MessageReactionRemoveEmoji, D(;
            channel_id="1", message_id="2", emoji=D(; id="3", name="julia"),
        ))
        @test e.emoji.id == 3
        e = parse(MessagePollVoteAdd, D(; user_id="1", channel_id="2", message_id="3", answer_id=2))
        @test e.answer_id == 2

        # Typing timestamps are in seconds.
        e = parse(TypingStart, D(; channel_id="1", user_id="2", timestamp=1700000000))
        @test e.timestamp == DateTime(2023, 11, 14, 22, 13, 20)

        e = parse(GuildMemberUpdate, D(;
            guild_id="1", roles=["2"], user=fixture("user"), avatar=nothing, joined_at=nothing,
            communication_disabled_until="2026-12-12T10:00:00Z", pending=false,
        ))
        @test e.communication_disabled_until == DateTime(2026, 12, 12, 10)
        @test e.joined_at === nothing
        e = parse(GuildMembersChunk, D(;
            guild_id="1", members=[], chunk_index=0, chunk_count=2, not_found=["5"], nonce="n",
        ))
        @test e.chunk_count == 2
        @test e.not_found == [5]
    end

    @testset "Voice and gateway" begin
        # A null endpoint means that the voice server is gone.
        e = parse(VoiceServerUpdate, D(; token="t", guild_id="1", endpoint=nothing))
        @test e.endpoint === nothing
        e = parse(VoiceChannelEffectSend, D(;
            channel_id="1", guild_id="2", user_id="3", sound_id=1, sound_volume=0.5,
            emoji=nothing, animation_type=1, animation_id=4,
        ))
        @test e.sound_id == 1
        @test e.animation_type === VCEAT_BASIC
        e = parse(ChannelInfo, D(; guild_id="1", channels=[
            D(; id="2", status="Gaming", voice_start_time=1700000000), D(; id="3"),
        ]))
        @test e.channels[1].status == "Gaming"
        @test ismissing(e.channels[2].voice_start_time)
        e = parse(VoiceChannelStatusUpdate, D(; id="1", guild_id="2", status=nothing))
        @test e.status === nothing
        e = parse(RateLimited, D(; opcode=8, retry_after=12.5, meta=D(; guild_id="1", nonce="n")))
        @test e.retry_after == 12.5
        @test e.meta[:nonce] == "n"
        e = parse(EntitlementCreate, D(;
            id="1", sku_id="2", application_id="3", user_id="4", type=8, deleted=false,
            starts_at=nothing, ends_at=nothing,
        ))
        @test e.entitlement.type === ET_APPLICATION_SUBSCRIPTION
        e = parse(ApplicationCommandPermissionsUpdate, D(;
            id="1", application_id="2", guild_id="3",
            permissions=[D(; id="4", type=1, permission=false)],
        ))
        @test only(e.permissions.permissions).type === ACPT_ROLE
    end

    @testset "Cache" begin
        c = Client("token")
        send(t, d) = dispatch(c, Dict{Symbol, Any}(:t => t, :d => JSON.parse(JSON.json(d); dicttype=Dict{Symbol, Any}), :s => 1))
        guild = merge(fixture("guild"), D(;
            channels=[fixture("channel_text")],
            threads=[merge(fixture("channel_thread"), D(; guild_id="197038439483310086"))],
        ))
        send("GUILD_CREATE", guild)
        gid = 197038439483310086
        th = fixture("channel_thread")
        tid = snowflake(th[:id])
        text = snowflake(fixture("channel_text")[:id])

        # Threads are cached with the channels, but not listed in the guild's channels.
        @test haskey(c.state.channels, tid)
        @test map(ch -> ch.id, get(c.state, Guild; guild=gid).channels) == [text]
        send("THREAD_UPDATE", merge(th, D(; guild_id=string(gid), name="renamed")))
        @test c.state.channels[tid].name == "renamed"
        send("THREAD_DELETE", D(; id=th[:id], guild_id=string(gid), parent_id=th[:parent_id], type=11))
        @test !haskey(c.state.channels, tid)
        send("THREAD_CREATE", merge(th, D(; guild_id=string(gid), newly_created=true)))
        @test haskey(c.state.channels, tid)
        # A sync for the thread's channel replaces its threads: this one isn't active anymore.
        send("THREAD_LIST_SYNC", D(; guild_id=string(gid), channel_ids=[th[:parent_id]], threads=[], members=[]))
        @test !haskey(c.state.channels, tid)

        # Deleting a channel removes it from its guild, and keeps the guild.
        send("CHANNEL_DELETE", merge(fixture("channel_text"), D(; guild_id=string(gid))))
        @test haskey(c.state.guilds, gid)
        @test !(text in c.state.guilds[gid].djl_channels)

        send("GUILD_STICKERS_UPDATE", D(; guild_id=string(gid), stickers=[fixture("sticker")]))
        @test only(c.state.guilds[gid].stickers).name == "Wave"

        # Member updates keep the fields they don't have.
        member = merge(fixture("member"), D(; user=fixture("user")))
        uid = snowflake(member[:user][:id])
        send("GUILD_MEMBER_ADD", merge(member, D(; guild_id=string(gid))))
        joined = c.state.members[gid][uid].joined_at
        send("GUILD_MEMBER_UPDATE", D(;
            guild_id=string(gid), roles=["1"], user=fixture("user"), nick="newnick",
            communication_disabled_until="2026-12-12T10:00:00Z",
        ))
        m = c.state.members[gid][uid]
        @test m.nick == "newnick"
        @test m.roles == [1]
        @test m.communication_disabled_until == DateTime(2026, 12, 12, 10)
        @test m.joined_at == joined

        # GUILD_UPDATE has no channels or members: the cached ones are kept.
        send("CHANNEL_CREATE", merge(fixture("channel_text"), D(; guild_id=string(gid))))
        update = filter(p -> !(p.first in (:channels, :threads, :members, :presences)), fixture("guild"))
        send("GUILD_UPDATE", merge(update, D(; name="Renamed")))
        g = get(c.state, Guild; guild=gid)
        @test g.name == "Renamed"
        @test map(ch -> ch.id, g.channels) == [text]
        @test uid in map(m -> m.user.id, g.members)

        # Reactions: custom emojis are matched by ID, not by name.
        msg = merge(fixture("message"), D(; reactions=[
            D(; count=2, me=false, emoji=D(; id="10", name="a")),
            D(; count=1, me=false, emoji=D(; id="11", name="a")),
            D(; count=1, me=false, emoji=D(; id=nothing, name="🔥")),
        ]))
        mid = snowflake(msg[:id])
        send("MESSAGE_CREATE", msg)
        # Before READY, the bot user isn't known: reactions are still counted.
        @test c.state.user === nothing
        react = D(; user_id="1", channel_id=msg[:channel_id], message_id=msg[:id], emoji=D(; id="10", name="a"))
        send("MESSAGE_REACTION_ADD", react)
        @test c.state.messages[mid].reactions[1].count == 3
        send("MESSAGE_REACTION_REMOVE", react)
        send("MESSAGE_REACTION_REMOVE", D(;
            user_id="1", channel_id=msg[:channel_id], message_id=msg[:id], emoji=D(; id="11", name="a"),
        ))
        rs = c.state.messages[mid].reactions
        @test map(r -> r.count, rs) == [2, 1]
        send("MESSAGE_REACTION_REMOVE_EMOJI", D(;
            channel_id=msg[:channel_id], message_id=msg[:id], emoji=D(; id=nothing, name="🔥"),
        ))
        @test only(c.state.messages[mid].reactions).emoji.id == 10
        # A reaction with no emoji ID at all (missing, not null) is a Unicode emoji too.
        @test Discord.sameemoji(Emoji(; name="x"), Emoji(; id=nothing, name="x"))
        @test !Discord.sameemoji(Emoji(; name="x"), Emoji(; id=1, name="x"))

        # Scheduled events, stage instances and soundboard sounds of a guild stay up to date.
        event = D(;
            id="50", guild_id=string(gid), channel_id=nothing, creator_id="3", name="Party",
            scheduled_start_time="2026-12-24T20:00:00Z", scheduled_end_time=nothing,
            privacy_level=2, status=1, entity_type=3, entity_id=nothing, entity_metadata=nothing,
        )
        send("GUILD_SCHEDULED_EVENT_CREATE", event)
        @test only(c.state.guilds[gid].guild_scheduled_events).name == "Party"
        send("GUILD_SCHEDULED_EVENT_UPDATE", merge(event, D(; name="Feast")))
        @test only(c.state.guilds[gid].guild_scheduled_events).name == "Feast"
        send("GUILD_SCHEDULED_EVENT_DELETE", event)
        @test isempty(c.state.guilds[gid].guild_scheduled_events)
        stage = D(;
            id="60", guild_id=string(gid), channel_id="3", topic="Q&A", privacy_level=2,
            guild_scheduled_event_id=nothing,
        )
        send("STAGE_INSTANCE_CREATE", stage)
        @test only(c.state.guilds[gid].stage_instances).topic == "Q&A"
        send("STAGE_INSTANCE_DELETE", stage)
        @test isempty(c.state.guilds[gid].stage_instances)
        sound = D(;
            name="quack", sound_id="70", volume=1.0, emoji_id=nothing, emoji_name="🦆",
            guild_id=string(gid), available=true,
        )
        send("GUILD_SOUNDBOARD_SOUND_CREATE", sound)
        send("GUILD_SOUNDBOARD_SOUNDS_UPDATE", D(; guild_id=string(gid), soundboard_sounds=[merge(sound, D(; volume=0.5))]))
        @test only(c.state.guilds[gid].soundboard_sounds).volume == 0.5
        send("GUILD_SOUNDBOARD_SOUND_DELETE", D(; sound_id="70", guild_id=string(gid)))
        @test isempty(c.state.guilds[gid].soundboard_sounds)

        # An outage keeps the guild, marked unavailable.
        send("GUILD_DELETE", D(; id=string(gid), unavailable=true))
        @test c.state.guilds[gid] isa Guild
        @test c.state.guilds[gid].unavailable === true
        # Leaving the guild forgets it, with its channels and threads.
        send("THREAD_CREATE", merge(th, D(; guild_id=string(gid), newly_created=true)))
        send("GUILD_DELETE", D(; id=string(gid)))
        @test !haskey(c.state.guilds, gid)
        @test !haskey(c.state.channels, tid)

        # Members of unavailable guilds can be removed.
        c.state.guilds[99] = UnavailableGuild(; id=99, unavailable=true)
        send("GUILD_MEMBER_ADD", merge(member, D(; guild_id="99")))
        @test haskey(c.state.members[99], uid)
        send("GUILD_MEMBER_REMOVE", D(; guild_id="99", user=fixture("user")))
        @test !haskey(c.state.members[99], uid)
        send("GUILD_BAN_ADD", D(; guild_id="99", user=fixture("user")))
        @test c.state.guilds[99] isa UnavailableGuild
    end
end
