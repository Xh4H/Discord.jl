# Interactions: types (parsed from examples in the Discord API documentation, see
# fixtures/README.md), component builders, response bodies, and routing to handlers.
@testset "Interactions" begin
    fixture(name) = JSON.parse(
        read(joinpath(@__DIR__, "fixtures", "$name.json"), String);
        dicttype=Dict{Symbol, Any},
    )
    # Lower a value to JSON and parse it back, as Discord would receive it.
    roundtrip(x) = JSON.parse(JSON.json(x); dicttype=Dict{Symbol, Any})

    # This example lacks the (required) application ID.
    slash() = merge(fixture("interaction_slash"), Dict{Symbol, Any}(:application_id => "7"))

    @testset "Parsing" begin
        i = Interaction(slash())
        @test i.type === IT_APPLICATION_COMMAND
        @test i.data.name == "cardsearch"
        @test i.data.type === ACT_CHAT_INPUT
        @test invoker(i).username == "Mason"
        @test i.member.permissions isa Permissions
        @test command_options(i) == Dict("cardname" => "The Gitrog Monster")
        @test option(i, "cardname") == "The Gitrog Monster"
        @test option(i, "missing", 1) == 1
        @test isempty(subcommand(i))

        i = Interaction(fixture("interaction_user_command"))
        @test i.data.type === ACT_USER
        target = i.data.target_id
        @test i.data.resolved.users[target].username == "VoltyDemo"
        # Resolved members are partial: no user, deaf or mute.
        @test ismissing(i.data.resolved.members[target].deaf)

        i = Interaction(fixture("interaction_message_command"))
        @test i.data.type === ACT_MESSAGE
        @test i.data.resolved.messages[i.data.target_id] isa Message

        d = InteractionData(fixture("interaction_button")[:data])
        @test d.component_type === COMP_BUTTON
        @test d.custom_id == "click_me"

        d = InteractionData(fixture("interaction_string_select")[:data])
        @test d.component_type === COMP_STRING_SELECT
        @test !isempty(d.values)

        # Modal submissions: inputs in labels, with string, boolean and multiple values.
        modal(name) = Interaction(;
            id=1, application_id=2, token="t", version=1,
            fixture(name)...,
        )
        @test modal_values(modal("interaction_modal_text_input")) ==
            Dict("game_feedback" => "The recent changes to acceleration feel much better, but shadows still need help")
        @test modal_values(modal("interaction_modal_radio_group")) == Dict("class_radio" => "warrior")
        @test modal_values(modal("interaction_modal_checkbox_group")) ==
            Dict("event_checkbox" => ["march-5", "march-10", "march-4"])
        @test modal_values(modal("interaction_modal_checkbox")) == Dict("like_checkbox" => true)

        # A message with layout components.
        m = fixture("message_container")
        cs = Component.(m[:components])
        @test cs[1].type === COMP_CONTAINER
        @test cs[1].accent_color == 703487
        @test cs[1].components[2].items[1].media.url == "https://websitewithopensourceimages/coyote.webp"
        @test cs[1].components[4].components[3].style == Int(BS_DANGER)
        @test roundtrip(cs[1]) == m[:components][1]

        # A modal response, and a command definition.
        r = fixture("response_modal")
        @test roundtrip(Component.(r[:data][:components])) == r[:data][:components]
        cmd = fixture("command_slash")
        opts = ApplicationCommandOption.(cmd[:options])
        @test opts[1].choices[2].value == "animal_cat"
        @test roundtrip(opts) == cmd[:options]

        # Subcommands and focused options.
        i = Interaction(;
            id=1, application_id=2, token="t", version=1, type=IT_APPLICATION_COMMAND_AUTOCOMPLETE,
            data=Dict{Symbol, Any}(:name => "settings", :options => [Dict{Symbol, Any}(
                :name => "config", :type => 2, :options => [Dict{Symbol, Any}(
                    :name => "set", :type => 1, :options => [
                        Dict{Symbol, Any}(:name => "key", :type => 3, :value => "colour", :focused => true),
                        Dict{Symbol, Any}(:name => "count", :type => 4, :value => 3),
                    ],
                )],
            )]),
        )
        @test subcommand(i) == ["config", "set"]
        @test command_options(i) == Dict("key" => "colour", "count" => 3)
        @test focused_option(i).name == "key"
    end

    @testset "Building components" begin
        row = roundtrip(action_row(
            button(; label="Yes", custom_id="yes", emoji="🔥"),
            button(; label="Docs", url="https://discord.com"),
        ))
        @test row[:type] == 1
        @test row[:components][1] == Dict(
            :type => 2, :style => 1, :label => "Yes", :custom_id => "yes",
            :emoji => Dict(:id => nothing, :name => "🔥"),
        )
        # A button with a URL is a link button.
        @test row[:components][2][:style] == Int(BS_LINK)

        sel = roundtrip(string_select("pick", ["One" => "1", select_option("Two", "2"; default=true)]; max_values=2))
        @test sel[:options] == [
            Dict(:label => "One", :value => "1"),
            Dict(:label => "Two", :value => "2", :default => true),
        ]
        @test sel[:max_values] == 2

        l = roundtrip(label("Name", text_input("name"; style=TIS_PARAGRAPH); description="Yours"))
        @test l == Dict(
            :type => 18, :label => "Name", :description => "Yours",
            :component => Dict(:type => 4, :custom_id => "name", :style => 2),
        )

        box = roundtrip(container(
            section(text_display("Hi"); accessory=thumbnail("attachment://a.png")),
            separator(; divider=false, spacing=2),
            media_gallery("https://example.com/a.png");
            accent_color=0xff0000,
        ))
        @test box[:components][1][:accessory][:media][:url] == "attachment://a.png"
        @test box[:components][2] == Dict(:type => 14, :divider => false, :spacing => 2)
        @test box[:components][3][:items] == [Dict(:media => Dict(:url => "https://example.com/a.png"))]

        @test roundtrip(channel_select("ch"; channel_types=[CT_GUILD_TEXT]))[:channel_types] == [0]
        @test roundtrip(checkbox("ok"; default=true)) == Dict(:type => 23, :custom_id => "ok", :default => true)

        opt = roundtrip(ApplicationCommandOption(;
            type=OPT_INTEGER, name="sides", description="Sides", min_value=2, choices=["six" => 6],
        ))
        @test opt == Dict(
            :type => 4, :name => "sides", :description => "Sides", :min_value => 2,
            :choices => [Dict(:name => "six", :value => 6)],
        )

        @test MF_EPHEMERAL | MF_SUPPRESS_EMBEDS == 68
    end

    @testset "Response data" begin
        message_data = Discord.message_data
        @test message_data(false, pairs((; content="hi"))) == Dict(:content => "hi")
        @test message_data(true, pairs((; content="hi"))) == Dict(:content => "hi", :flags => 64)
        @test message_data(true, pairs((; flags=4)))[:flags] == 68
        e = Embed(; title="t")
        @test message_data(false, pairs((; embed=e))) == Dict(:embeds => [e])
    end

    @testset "Routing" begin
        c = Client("token")
        seen = Channel{Any}(10)
        interaction_event(d) = Dict{Symbol, Any}(:op => 0, :t => "INTERACTION_CREATE", :d => d, :s => nothing)
        function next_seen(; timeout=10)
            t = time()
            while !isready(seen) && time() - t < timeout
                sleep(0.01)
            end
            return isready(seen) ? take!(seen) : nothing
        end

        add_slash_command!(c, "cardsearch", "Search cards"; options=[
            ApplicationCommandOption(; type=OPT_STRING, name="cardname", description="Name", autocomplete=true),
        ], autocomplete=(c, i) -> nothing) do c, i
            put!(seen, (:slash, option(i, "cardname")))
        end
        add_slash_command!((c, i) -> put!(seen, :other), c, "other", "Not invoked")
        add_context_command!(c, ACT_USER, "context-menu-user-2", (c, i) -> put!(seen, (:user, i.data.target_id)))
        add_component_handler!(c, r"^click_") do c, i
            put!(seen, (:button, i.data.custom_id))
        end
        add_modal_handler!(c, "game_feedback_modal", (c, i) -> put!(seen, (:modal, modal_values(i))))

        # The definitions to send to Discord.
        global_defs = c.app_commands[nothing]
        @test sort(collect(keys(global_defs))) ==
            sort([("cardsearch", ACT_CHAT_INPUT), ("other", ACT_CHAT_INPUT), ("context-menu-user-2", ACT_USER)])
        def = roundtrip(global_defs[("cardsearch", ACT_CHAT_INPUT)])
        @test def[:type] == 1 && def[:description] == "Search cards"
        @test def[:options][1][:autocomplete] === true
        @test !haskey(roundtrip(global_defs[("context-menu-user-2", ACT_USER)]), :description)
        add_slash_command!(c, "guildonly", "Guild command", (c, i) -> nothing; guild=123)
        @test haskey(c.app_commands[Snowflake(123)], ("guildonly", ACT_CHAT_INPUT))

        dispatch(c, interaction_event(slash()))
        @test next_seen() == (:slash, "The Gitrog Monster")

        d = fixture("interaction_user_command")
        dispatch(c, interaction_event(d))
        @test next_seen() == (:user, Discord.snowflake(d[:data][:target_id]))

        base = Dict{Symbol, Any}(:id => "1", :application_id => "2", :token => "t", :version => 1)
        dispatch(c, interaction_event(merge(base, fixture("interaction_button"))))
        @test next_seen() == (:button, "click_me")

        dispatch(c, interaction_event(merge(base, fixture("interaction_modal_text_input"))))
        @test next_seen()[1] === :modal

        # Interactions that nothing handles are ignored: a guild command with the same name
        # as a global one, and a component with another custom ID.
        d = slash()
        d[:data][:guild_id] = "999"
        dispatch(c, interaction_event(d))
        d = merge(base, fixture("interaction_string_select"))
        dispatch(c, interaction_event(d))
        @test next_seen(; timeout=1) === nothing

        # One handler runs per interaction: an exact custom ID wins over a Regex, and adding
        # a handler again replaces it.
        add_component_handler!(c, r"^click") do c, i
            put!(seen, :other_regex)
        end
        add_component_handler!(c, "click_me", (c, i) -> put!(seen, :old))
        add_component_handler!(c, "click_me", (c, i) -> put!(seen, :exact))
        dispatch(c, interaction_event(merge(base, fixture("interaction_button"))))
        @test next_seen() === :exact
        @test next_seen(; timeout=0.5) === nothing
        delete!(c.interactions.components, "click_me")
        dispatch(c, interaction_event(merge(base, fixture("interaction_button"))))
        @test next_seen() == (:button, "click_me")  # The first Regex added.
        @test next_seen(; timeout=0.5) === nothing
        # Every interaction goes through one handler.
        @test collect(keys(c.handlers[InteractionCreate])) == [Discord.INTERACTIONS_TAG]
    end

    @testset "Rate limit queues" begin
        old = Discord.QUEUE_IDLE[]
        Discord.QUEUE_IDLE[] = 0.3
        try
            l = Limiter()
            done = Channel{Int}(10)
            enqueue!(() -> (put!(done, 1); nothing), l, :POST, "/interactions/1/abc/callback")
            @test take!(done) == 1
            @test haskey(l.queues, "POST /interactions/{id}/abc/callback")
            # Interaction responses don't count towards the global limit.
            @test isempty(l.sent)

            # Idle queues (and their tasks) are removed.
            t = time()
            while !isempty(l.queues) && time() - t < 10
                sleep(0.05)
            end
            @test isempty(l.queues)

            # The route works again afterwards.
            enqueue!(() -> (put!(done, 2); nothing), l, :POST, "/interactions/1/abc/callback")
            @test take!(done) == 2

            # A queue in use isn't removed.
            enqueue!(() -> (put!(done, 3); nothing), l, :GET, "/foo")
            @test take!(done) == 3
            for _ in 1:6
                sleep(0.1)
                enqueue!(() -> nothing, l, :GET, "/foo")
            end
            @test haskey(l.queues, "GET /foo")
        finally
            Discord.QUEUE_IDLE[] = old
        end
    end
end
