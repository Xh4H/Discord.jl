@testset "Permissions" begin
    @testset "Flags" begin
        # Permissions don't fit in Int32, and have room to grow past 64 bits.
        @test Permissions(PERM_BYPASS_SLOWMODE) == UInt128(1) << 52
        @test Permissions(PERM_MANAGE_GUILD_EXPRESSIONS) == UInt128(1) << 30
        @test has_permission(PERM_ALL, PERM_PIN_MESSAGES)
        @test PERM_NONE == 0

        # Administrator implies everything.
        @test has_permission(0x0008, PERM_MANAGE_ROLES)
        @test has_permission(Permissions(1) << 52, PERM_BYPASS_SLOWMODE)
        @test !has_permission(Permissions(1) << 51, PERM_BYPASS_SLOWMODE)
    end

    @testset "Serialization" begin
        # Permissions are sent and received as strings.
        r = Role(Dict{Symbol, Any}(:id => "1", :name => "r", :permissions => "4503599627370496"))
        @test r.permissions == Permissions(PERM_BYPASS_SLOWMODE)
        @test JSON.parse(JSON.json(r))["permissions"] == "4503599627370496"

        o = Overwrite(Dict{Symbol, Any}(:id => "1", :type => 1, :allow => "1024", :deny => "0"))
        @test o.type === OT_MEMBER
        @test o.allow == Permissions(PERM_VIEW_CHANNEL)
        @test o.deny == PERM_NONE
        d = JSON.parse(JSON.json(o))
        @test d["type"] == 1
        @test d["allow"] == "1024"
        @test d["deny"] == "0"

        # Flags and enums nested in plain Dicts are serialized as Discord expects.
        d = JSON.parse(JSON.json(Dict(
            "p" => PERM_VIEW_CHANNEL, "a" => AT_COMPETING, "c" => CT_GUILD_VOICE,
            "s" => PS_IDLE, "o" => OT_ROLE, "i" => [INTENT_GUILDS],
        )))
        @test d == Dict("p" => "1024", "a" => 5, "c" => 2, "s" => "idle", "o" => 0, "i" => [1])
    end

    @testset "permissions_in" begin
        perm(ps...) = |(Permissions.(ps)...)
        guild_id, mod_role, other_role, user_id, owner_id = 0x1, 0x2, 0x3, 0x10, 0x20
        everyone = Role(; id=guild_id, name="@everyone",
            permissions=perm(PERM_VIEW_CHANNEL, PERM_SEND_MESSAGES))
        mod = Role(; id=mod_role, name="mod", permissions=perm(PERM_KICK_MEMBERS))
        other = Role(; id=other_role, name="other", permissions=perm(PERM_ADD_REACTIONS))
        g = Guild(; id=guild_id, name="g", icon=nothing, owner_id=owner_id,
            roles=[everyone, mod, other])
        member(roles) = Member(; user=User(; id=user_id), roles=roles,
            joined_at=now(), deaf=false, mute=false)
        channel(os) = DiscordChannel(; id=0x100, type=CT_GUILD_TEXT, permission_overwrites=os)

        m = member([mod_role])
        # Base permissions: @everyone plus the member's roles.
        @test permissions_in(m, g, channel(Overwrite[])) ==
            perm(PERM_VIEW_CHANNEL, PERM_SEND_MESSAGES, PERM_KICK_MEMBERS)

        # The owner gets everything.
        owner = Member(; user=User(; id=owner_id), roles=Snowflake[],
            joined_at=now(), deaf=false, mute=false)
        @test permissions_in(owner, g, channel(Overwrite[])) == PERM_ALL

        # Overwrites: @everyone first, then roles together, then the member.
        ch = channel([
            Overwrite(guild_id, OT_ROLE, PERM_NONE, perm(PERM_SEND_MESSAGES)),
            Overwrite(mod_role, OT_ROLE, perm(PERM_SEND_MESSAGES), PERM_NONE),
        ])
        @test has_permission(permissions_in(m, g, ch), PERM_SEND_MESSAGES)
        @test !has_permission(permissions_in(member(Snowflake[]), g, ch), PERM_SEND_MESSAGES)

        # Role allows win over role denies.
        ch = channel([
            Overwrite(other_role, OT_ROLE, PERM_NONE, perm(PERM_VIEW_CHANNEL)),
            Overwrite(mod_role, OT_ROLE, perm(PERM_VIEW_CHANNEL), PERM_NONE),
        ])
        @test has_permission(permissions_in(member([mod_role, other_role]), g, ch), PERM_VIEW_CHANNEL)

        # Member overwrites come last.
        ch = channel([
            Overwrite(mod_role, OT_ROLE, perm(PERM_ATTACH_FILES), PERM_NONE),
            Overwrite(user_id, OT_MEMBER, PERM_NONE, perm(PERM_ATTACH_FILES)),
        ])
        @test !has_permission(permissions_in(m, g, ch), PERM_ATTACH_FILES)

        # Administrator bypasses overwrites.
        admin = Role(; id=0x4, name="admin", permissions=perm(PERM_ADMINISTRATOR))
        g2 = Guild(; id=guild_id, name="g", icon=nothing, owner_id=owner_id,
            roles=[everyone, admin])
        ch = channel([Overwrite(user_id, OT_MEMBER, PERM_NONE, perm(PERM_VIEW_CHANNEL))])
        @test permissions_in(member([0x4]), g2, ch) == PERM_ALL

        # Implicit permissions: no viewing means nothing at all.
        ch = channel([Overwrite(user_id, OT_MEMBER, PERM_NONE, perm(PERM_VIEW_CHANNEL))])
        @test permissions_in(m, g, ch) == PERM_NONE
        # No sending means no attaching (or embedding, mentioning everyone, TTS).
        ch = channel([Overwrite(user_id, OT_MEMBER, perm(PERM_ATTACH_FILES), perm(PERM_SEND_MESSAGES))])
        @test !has_permission(permissions_in(m, g, ch), PERM_ATTACH_FILES)
        # A timed out member can only read; an expired timeout changes nothing.
        timeout(until) = Member(; user=User(; id=user_id), roles=[mod_role], joined_at=now(),
            deaf=false, mute=false, communication_disabled_until=until)
        @test permissions_in(timeout(now(UTC) + Hour(1)), g, channel(Overwrite[])) ==
            perm(PERM_VIEW_CHANNEL)
        @test permissions_in(timeout(now(UTC) - Hour(1)), g, channel(Overwrite[])) ==
            permissions_in(m, g, channel(Overwrite[]))
        @test permissions_in(timeout(nothing), g, channel(Overwrite[])) ==
            permissions_in(m, g, channel(Overwrite[]))
    end
end
