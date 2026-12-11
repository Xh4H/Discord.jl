# Slash commands, context menu commands, buttons, select menus, modals and autocomplete.
#
#   DISCORD_TOKEN=... DISCORD_GUILD=... julia --project examples/interactions.jl
#
# With DISCORD_GUILD (a guild ID), the commands are created in that guild and are available
# immediately. Without it, they're global. Either way, they replace the bot's other commands
# in the same place.

module Interactions

using Discord

const FRUITS = ["apple", "apricot", "banana", "blueberry", "cherry", "grape", "lemon", "mango"]

function main()
    c = Client(ENV["DISCORD_TOKEN"])
    guild = haskey(ENV, "DISCORD_GUILD") ? parse(Snowflake, ENV["DISCORD_GUILD"]) : nothing

    # /roll [sides]: options, and an ephemeral reply.
    add_slash_command!(c, "roll", "Roll a die"; guild=guild, options=[
        ApplicationCommandOption(;
            type=OPT_INTEGER, name="sides", description="Number of sides", min_value=2, max_value=100,
        ),
    ]) do c, i
        sides = option(i, "sides", 6)
        reply(c, i, "🎲 $(invoker(i)) rolled $(rand(1:sides)) (d$sides)"; ephemeral=true)
    end

    # /fruit name: autocomplete.
    add_slash_command!(c, "fruit", "Pick a fruit"; guild=guild, options=[
        ApplicationCommandOption(;
            type=OPT_STRING, name="name", description="A fruit", required=true, autocomplete=true,
        ),
    ], autocomplete=(c, i) -> begin
        typed = lowercase(string(focused_option(i).value))
        filter(f -> startswith(f, typed), FRUITS)
    end) do c, i
        reply(c, i, "You picked $(option(i, "name")) 🍽️")
    end

    # /poll: buttons and a select menu; clicks edit the message.
    votes = Dict{String, Int}("yes" => 0, "no" => 0)
    poll_message() = (
        content="Do you like Julia? Yes: $(votes["yes"]), No: $(votes["no"])",
        components=[
            action_row(
                button(; label="Yes", custom_id="poll:yes", style=BS_SUCCESS, emoji="👍"),
                button(; label="No", custom_id="poll:no", style=BS_DANGER),
                button(; label="Julia", url="https://julialang.org"),
            ),
            action_row(string_select("poll:color", ["Red" => "red", "Green" => "green", "Purple" => "purple"];
                placeholder="Favourite Julia dot colour")),
        ],
    )
    add_slash_command!(c, "poll", "Start a poll"; guild=guild) do c, i
        respond(c, i; poll_message()...)
    end
    add_component_handler!(c, r"^poll:(yes|no)$") do c, i
        votes[split(i.data.custom_id, ':')[2]] += 1
        update_message(c, i; poll_message()...)
    end
    add_component_handler!(c, "poll:color") do c, i
        reply(c, i, "$(invoker(i)) likes $(only(i.data.values))"; ephemeral=true)
    end

    # /feedback: a modal.
    add_slash_command!(c, "feedback", "Send feedback"; guild=guild) do c, i
        show_modal(c, i; custom_id="feedback", title="Feedback", components=[
            label("Subject", text_input("subject"; max_length=100)),
            label("Details", text_input("details"; style=TIS_PARAGRAPH, required=false)),
            label("Rating", radio_group("rating", ["Good" => "good", "Bad" => "bad"])),
        ])
    end
    add_modal_handler!(c, "feedback") do c, i
        vals = modal_values(i)
        reply(c, i, "Thanks! Subject: $(vals["subject"]), rating: $(vals["rating"])"; ephemeral=true)
    end

    # Right-click a user > Apps > Avatar: a user context menu command, and a slow response.
    add_context_command!(c, ACT_USER, "Avatar"; guild=guild) do c, i
        defer(c, i)
        user = i.data.resolved.users[i.data.target_id]
        sleep(1)  # Pretend that this takes a while.
        edit_response(c, i; content="$(user.username)'s avatar hash: $(coalesce(user.avatar, "none"))")
    end

    open(c)
    for (guild, r) in sync_commands!(c)
        r.ok || @error "Creating commands failed" guild exception=r.exception
    end
    return c
end

end

if abspath(PROGRAM_FILE) == @__FILE__
    c = Interactions.main()
    wait(c)
end
