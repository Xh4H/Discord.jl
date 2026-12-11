@testset "Commands" begin
    delete_handler!(c, MessageCreate)

    # Adding handlers adds to MessageCreate.
    add_command!(c, :foo, (c, m) -> nothing)
    @test haskey(c.handlers[MessageCreate], :foo)

    # We can delete commands with a shortcut.
    delete_command!(c, :foo)
    @test !haskey(c.handlers[MessageCreate], :foo)

    @testset "Fallbacks" begin
        # Every fallback is kept, not only the parsers' one.
        fbs = Dict(r => (c, m) -> r for r in (:parsers, :allowed, :permissions, :cooldown))
        add_command!(
            c, :fb, (c, m) -> nothing;
            fallback_parsers=fbs[:parsers], fallback_allowed=fbs[:allowed],
            fallback_permissions=fbs[:permissions], fallback_cooldown=fbs[:cooldown],
        )
        cmd = c.handlers[MessageCreate][:fb]
        e = mock(MessageCreate)
        @test Discord.fallback(cmd, Discord.FB_PARSERS)(c, e) === :parsers
        @test Discord.fallback(cmd, Discord.FB_ALLOWED)(c, e) === :allowed
        @test Discord.fallback(cmd, Discord.FB_PERMISSIONS)(c, e) === :permissions
        @test Discord.fallback(cmd, Discord.FB_COOLDOWN)(c, e) === :cooldown
        delete_command!(c, :fb)
    end

    @testset "Prefixes" begin
        c = Client("token")
        set_prefix!(c, '!')
        set_prefix!(c, '?', 123)
        @test Discord.prefix(c) == "!"
        @test Discord.prefix(c, 123) == "?"
        @test Discord.prefix(c, 456) == "!"
    end

    @testset "Patterns" begin
        p = Discord.defaultpattern(:echo, 0, ' ')
        @test occursin(p, "echo")
        @test occursin(p, "echo hello")
        @test !occursin(p, "echoes")
        # Special characters in names and separators are literal.
        p = Discord.defaultpattern(Symbol("c++"), 2, '.')
        @test match(p, "c++ 1.2").captures == ["1", "2"]
        @test match(p, "cxx 1.2") === nothing
    end

    @testset "Running" begin
        c = Client("token"; intents=Discord.INTENTS_DEFAULT | Discord.INTENT_MESSAGE_CONTENT)
        set_prefix!(c, '!')
        ran = []
        fell = []
        add_command!(
            c, :hi, (c, m) -> push!(ran, m.content);
            cooldown=Hour(1), fallback_cooldown=(c, m) -> push!(fell, m.content),
        )
        add_command!(c, :once, (c, m) -> push!(ran, m.content); count=1)
        msg(content) = Dict{Symbol, Any}(
            :t => "MESSAGE_CREATE", :s => 1,
            :d => Dict{Symbol, Any}(
                :id => "1", :channel_id => "2", :content => content, :type => 0,
                :timestamp => "2026-12-11T10:00:00Z", :tts => false, :mention_everyone => false,
                :mentions => [], :mention_roles => [], :attachments => [], :embeds => [],
                :pinned => false, :author => Dict{Symbol, Any}(:id => "3", :username => "u", :discriminator => "0", :global_name => nothing, :avatar => nothing),
            ),
        )
        dispatch(c, msg("!hi"))
        dispatch(c, msg("!hi"))
        @test ran == ["!hi"]
        @test fell == ["!hi"]
        # A command with a count only counts the times it runs, not every message.
        dispatch(c, msg("hello"))
        dispatch(c, msg("!once"))
        dispatch(c, msg("!once"))
        @test ran == ["!hi", "!once"]
        @test !haskey(c.handlers[MessageCreate], :once)
    end
end
