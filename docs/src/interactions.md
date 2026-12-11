```@meta
CurrentModule = Discord
```

# Interactions

Interactions are how users use a bot in modern Discord: slash commands, context menu
commands (right-clicking a user or a message), message components (buttons, select menus)
and modals (popup forms). Unlike text commands, they don't need the privileged
`MESSAGE_CONTENT` intent.

Each interaction arrives as an [`InteractionCreate`](@ref) event and must be answered
within 3 seconds, with [`respond`](@ref) (or [`reply`](@ref)), [`defer`](@ref) (and later
[`edit_response`](@ref)), [`update_message`](@ref), [`show_modal`](@ref) or
[`autocomplete`](@ref).

```julia
c = Client(token)

add_slash_command!(c, "roll", "Roll a die"; options=[
    ApplicationCommandOption(; type=OPT_INTEGER, name="sides", description="Sides", min_value=2),
]) do c, i
    reply(c, i, "You rolled $(rand(1:option(i, "sides", 6)))")
end

add_slash_command!(c, "vote", "Vote") do c, i
    respond(c, i; content="Do you like Julia?", components=[
        action_row(button(; label="Yes", custom_id="vote:yes"), button(; label="No", custom_id="vote:no")),
    ])
end
add_component_handler!(c, r"^vote:") do c, i
    reply(c, i, "Thanks for voting!"; ephemeral=true)
end

open(c)
sync_commands!(c)  # Send the commands to Discord.
```

Global commands can take a minute to show up; pass `guild=<guild ID>` to define commands in
one guild, where they're available immediately. See `examples/interactions.jl` for a
complete bot.

## Commands and handlers

```@docs
add_slash_command!
add_context_command!
add_component_handler!
add_modal_handler!
sync_commands!
```

## Responding

```@docs
respond
reply(::Client, ::Interaction, ::AbstractString)
defer
defer_update
update_message
show_modal
autocomplete
edit_response
delete_response
followup
```

## Reading interactions

```@docs
invoker
subcommand
command_options
option
focused_option
modal_values
```

## Components

Messages that use layout components ([`section`](@ref), [`container`](@ref),
[`media_gallery`](@ref)...) must be sent with `flags=Int(MF_IS_COMPONENTS_V2)`, and can't
have `content` or `embeds`.

```@docs
action_row
button
select_option
string_select
user_select
role_select
mentionable_select
channel_select
text_input
label
text_display
section
thumbnail
media_gallery
file_display
separator
container
file_upload
radio_group
checkbox_group
checkbox
```
