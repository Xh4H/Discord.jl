export action_row,
    button,
    select_option,
    string_select,
    user_select,
    role_select,
    mentionable_select,
    channel_select,
    text_input,
    label,
    text_display,
    section,
    thumbnail,
    media_gallery,
    file_display,
    separator,
    container,
    file_upload,
    radio_group,
    checkbox_group,
    checkbox,
    respond,
    defer,
    defer_update,
    update_message,
    show_modal,
    autocomplete,
    edit_response,
    delete_response,
    followup,
    invoker,
    subcommand,
    command_options,
    option,
    focused_option,
    modal_values,
    add_slash_command!,
    add_context_command!,
    add_component_handler!,
    add_modal_handler!,
    sync_commands!

# ---------- Components ----------

components(xs) = Component[Component(x) for x in xs]
options_of(xs) = SelectOption[x isa Pair ? select_option(string(first(x)), string(last(x))) : x for x in xs]

"""
    action_row(components::Component...) -> Component

A row of up to 5 buttons, or one select menu.
"""
action_row(cs::Component...; kwargs...) = Component(; type=COMP_ACTION_ROW, components=components(cs), kwargs...)

"""
    button(; style::ButtonStyle=BS_PRIMARY, label, custom_id, url, emoji, disabled, sku_id) -> Component

A button. Give a `custom_id` to receive an [`Interaction`](@ref) when it's clicked (see
[`add_component_handler!`](@ref)), or a `url` for a link button (the style is then
`BS_LINK`). `emoji` can be an [`Emoji`](@ref) or a string such as `"🔥"`.
"""
function button(; style=nothing, kwargs...)
    style = something(style, haskey(kwargs, :url) ? BS_LINK : BS_PRIMARY)
    return Component(; type=COMP_BUTTON, style=style, kwargs...)
end

"""
    select_option(label::AbstractString, value::AbstractString; description, emoji, default) -> SelectOption

An option of a [`string_select`](@ref), [`radio_group`](@ref) or [`checkbox_group`](@ref).
"""
select_option(label::AbstractString, value::AbstractString; kwargs...) = SelectOption(; label=label, value=value, kwargs...)

"""
    string_select(custom_id::AbstractString, options; placeholder, min_values, max_values, disabled, required) -> Component

A select menu of predefined options: [`SelectOption`](@ref)s or `label => value` pairs.
The chosen values arrive in the interaction's `data.values`.
"""
string_select

# Components with a custom ID and keywords, and components that also have options.
for (f, type) in (
    :user_select => COMP_USER_SELECT,
    :role_select => COMP_ROLE_SELECT,
    :mentionable_select => COMP_MENTIONABLE_SELECT,
    :channel_select => COMP_CHANNEL_SELECT,
    :file_upload => COMP_FILE_UPLOAD,
    :checkbox => COMP_CHECKBOX,
)
    @eval function $f(custom_id::AbstractString; kwargs...)
        return Component(; type=$type, custom_id=custom_id, kwargs...)
    end
end
for (f, type) in (
    :string_select => COMP_STRING_SELECT,
    :radio_group => COMP_RADIO_GROUP,
    :checkbox_group => COMP_CHECKBOX_GROUP,
)
    @eval function $f(custom_id::AbstractString, opts; kwargs...)
        return Component(; type=$type, custom_id=custom_id, options=options_of(opts), kwargs...)
    end
end

"""
    user_select(custom_id::AbstractString; placeholder, min_values, max_values, default_values, disabled) -> Component

A select menu of users. The chosen IDs arrive in `data.values`, the users in `data.resolved`.
"""
user_select

"""
    role_select(custom_id::AbstractString; kwargs...) -> Component

A select menu of roles. See [`user_select`](@ref).
"""
role_select

"""
    mentionable_select(custom_id::AbstractString; kwargs...) -> Component

A select menu of users and roles. See [`user_select`](@ref).
"""
mentionable_select

"""
    channel_select(custom_id::AbstractString; channel_types::Vector{ChannelType}, kwargs...) -> Component

A select menu of channels, optionally only of some types. See [`user_select`](@ref).
"""
channel_select

"""
    text_input(custom_id::AbstractString; style::TextInputStyle=TIS_SHORT, min_length, max_length, required, value, placeholder) -> Component

A text field in a modal. Put it in a [`label`](@ref).
"""
function text_input(custom_id::AbstractString; style::TextInputStyle=TIS_SHORT, kwargs...)
    return Component(; type=COMP_TEXT_INPUT, custom_id=custom_id, style=style, kwargs...)
end

"""
    label(text::AbstractString, component::Component; description) -> Component

A labelled input in a modal: a [`text_input`](@ref), a select menu, a
[`file_upload`](@ref), a [`radio_group`](@ref), a [`checkbox_group`](@ref) or a
[`checkbox`](@ref).
"""
label(text::AbstractString, c::Component; kwargs...) = Component(; type=COMP_LABEL, label=text, component=c, kwargs...)

"""
    text_display(content::AbstractString) -> Component

Markdown text, in a message (with `MF_IS_COMPONENTS_V2`) or a modal.
"""
text_display(content::AbstractString; kwargs...) = Component(; type=COMP_TEXT_DISPLAY, content=content, kwargs...)

"""
    section(texts::Component...; accessory::Component) -> Component

One to three [`text_display`](@ref)s next to a [`thumbnail`](@ref) or a [`button`](@ref).
Needs `MF_IS_COMPONENTS_V2`.
"""
section(cs::Component...; accessory::Component, kwargs...) = Component(; type=COMP_SECTION, components=components(cs), accessory=accessory, kwargs...)

"""
    thumbnail(url::AbstractString; description, spoiler) -> Component

A small image, as the accessory of a [`section`](@ref). The URL can be
`attachment://<filename>`.
"""
thumbnail(url::AbstractString; kwargs...) = Component(; type=COMP_THUMBNAIL, media=UnfurledMediaItem(url), kwargs...)

"""
    media_gallery(items...) -> Component

A gallery of 1 to 10 images or videos: URLs or [`MediaGalleryItem`](@ref)s.
Needs `MF_IS_COMPONENTS_V2`.
"""
function media_gallery(items...; kwargs...)
    xs = MediaGalleryItem[x isa AbstractString ? MediaGalleryItem(; media=UnfurledMediaItem(x)) : x for x in items]
    return Component(; type=COMP_MEDIA_GALLERY, items=xs, kwargs...)
end

"""
    file_display(url::AbstractString; spoiler) -> Component

An attached file, as `attachment://<filename>`. Needs `MF_IS_COMPONENTS_V2`.
"""
file_display(url::AbstractString; kwargs...) = Component(; type=COMP_FILE, file=UnfurledMediaItem(url), kwargs...)

"""
    separator(; divider::Bool=true, spacing::Int=1) -> Component

Vertical space (`spacing` 1 is small, 2 is large) between components, with or without a
line. Needs `MF_IS_COMPONENTS_V2`.
"""
separator(; kwargs...) = Component(; type=COMP_SEPARATOR, kwargs...)

"""
    container(components::Component...; accent_color, spoiler) -> Component

A box around components, like an embed. Needs `MF_IS_COMPONENTS_V2`.
"""
container(cs::Component...; kwargs...) = Component(; type=COMP_CONTAINER, components=components(cs), kwargs...)

"""
    file_upload(custom_id::AbstractString; min_values, max_values, required) -> Component

A file picker in a modal. Put it in a [`label`](@ref).
"""
file_upload

"""
    radio_group(custom_id::AbstractString, options; required) -> Component

A choice of one option in a modal. Put it in a [`label`](@ref).
"""
radio_group

"""
    checkbox_group(custom_id::AbstractString, options; min_values, max_values, required) -> Component

A choice of several options in a modal. Put it in a [`label`](@ref).
"""
checkbox_group

"""
    checkbox(custom_id::AbstractString; default::Bool=false) -> Component

A yes/no checkbox in a modal. Put it in a [`label`](@ref).
"""
checkbox

# ---------- Responding ----------

# Message data for a response, with `ephemeral` turned into a flag.
function message_data(ephemeral::Bool, kwargs)
    data = Dict{Symbol, Any}(kwargs)
    if ephemeral
        data[:flags] = Int(get(data, :flags, 0)) | Int(MF_EPHEMERAL)
    end
    haskey(data, :embed) && (data[:embeds] = [pop!(data, :embed)])
    return data
end

"""
    respond(c::Client, i::Interaction; ephemeral::Bool=false, kwargs...)

Respond to an [`Interaction`](@ref) with a message. The keywords are those of a message:
`content`, `embeds` (or one `embed`), `components`, `allowed_mentions`, `flags`...
An `ephemeral` message is only shown to the user who triggered the interaction.
"""
function respond(c::Client, i::Interaction; ephemeral::Bool=false, kwargs...)
    data = message_data(ephemeral, kwargs)
    return create_interaction_response(c, i.id, i.token; type=IRT_CHANNEL_MESSAGE_WITH_SOURCE, data=data)
end

"""
    reply(c::Client, i::Interaction, content::AbstractString; ephemeral::Bool=false, kwargs...)
    reply(c::Client, i::Interaction, embed::Embed; ephemeral::Bool=false, kwargs...)

Respond to an [`Interaction`](@ref) with some text or an embed.
"""
function reply(c::Client, i::Interaction, content::AbstractString; kwargs...)
    return respond(c, i; content=content, kwargs...)
end
function reply(c::Client, i::Interaction, embed::Union{AbstractDict, NamedTuple, Embed}; kwargs...)
    return respond(c, i; embeds=[embed], kwargs...)
end

"""
    defer(c::Client, i::Interaction; ephemeral::Bool=false)

Acknowledge an [`Interaction`](@ref) now and respond later (within 15 minutes) with
[`edit_response`](@ref). The user sees "thinking..." in the meantime. Use this when the
response takes more than 3 seconds to make.
"""
function defer(c::Client, i::Interaction; ephemeral::Bool=false)
    data = ephemeral ? Dict(:flags => Int(MF_EPHEMERAL)) : missing
    return create_interaction_response(c, i.id, i.token; type=IRT_DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE, data=data)
end

"""
    defer_update(c::Client, i::Interaction)

Acknowledge a component [`Interaction`](@ref) without showing anything, maybe editing its
message later with [`edit_response`](@ref).
"""
function defer_update(c::Client, i::Interaction)
    return create_interaction_response(c, i.id, i.token; type=IRT_DEFERRED_UPDATE_MESSAGE)
end

"""
    update_message(c::Client, i::Interaction; kwargs...)

Respond to a component [`Interaction`](@ref) by editing the message that has the component.
The keywords are those of [`respond`](@ref).
"""
function update_message(c::Client, i::Interaction; kwargs...)
    data = message_data(false, kwargs)
    return create_interaction_response(c, i.id, i.token; type=IRT_UPDATE_MESSAGE, data=data)
end

"""
    show_modal(c::Client, i::Interaction; custom_id::AbstractString, title::AbstractString, components)

Respond to an [`Interaction`](@ref) with a popup form of up to 5 components, usually
[`label`](@ref)s and [`text_display`](@ref)s. Its submission is another interaction (see
[`add_modal_handler!`](@ref) and [`modal_values`](@ref)). A modal can't be the response
to a modal submission.
"""
function show_modal(c::Client, i::Interaction; custom_id::AbstractString, title::AbstractString, components)
    data = Dict(:custom_id => custom_id, :title => title, :components => collect(components))
    return create_interaction_response(c, i.id, i.token; type=IRT_MODAL, data=data)
end

"""
    autocomplete(c::Client, i::Interaction, choices)

Suggest up to 25 choices for the option the user is typing. Choices are
[`ApplicationCommandOptionChoice`](@ref)s, `name => value` pairs or plain values.
"""
function autocomplete(c::Client, i::Interaction, choices)
    cs = map(choices) do x
        x isa ApplicationCommandOptionChoice && return x
        x isa Pair && return ApplicationCommandOptionChoice(x)
        return ApplicationCommandOptionChoice(; name=string(x), value=x)
    end
    data = Dict(:choices => collect(cs))
    return create_interaction_response(c, i.id, i.token; type=IRT_APPLICATION_COMMAND_AUTOCOMPLETE_RESULT, data=data)
end

"""
    edit_response(c::Client, i::Interaction; kwargs...) -> Message

Edit the response to an [`Interaction`](@ref), e.g. after [`defer`](@ref). The keywords are
those of [`respond`](@ref), except `ephemeral`.
"""
function edit_response(c::Client, i::Interaction; kwargs...)
    return edit_original_interaction_response(c, i.token; pairs(message_data(false, kwargs))...)
end

"""
    delete_response(c::Client, i::Interaction)

Delete the response to an [`Interaction`](@ref).
"""
delete_response(c::Client, i::Interaction) = delete_original_interaction_response(c, i.token)

"""
    followup(c::Client, i::Interaction; ephemeral::Bool=false, kwargs...) -> Message

Send another message about an [`Interaction`](@ref), after responding to it.
"""
function followup(c::Client, i::Interaction; ephemeral::Bool=false, kwargs...)
    return create_followup_message(c, i.token; pairs(message_data(ephemeral, kwargs))...)
end

# ---------- Reading interactions ----------

"""
    invoker(i::Interaction) -> User

Get the user who triggered an [`Interaction`](@ref).
"""
invoker(i::Interaction) = ismissing(i.user) ? i.member.user : i.user

# The invoked subcommand group and subcommand (if any), and the options given to it (or to the
# command itself).
function walk_options(i::Interaction)
    path = String[]
    ismissing(i.data) && return path, InteractionDataOption[]
    opts = coalesce(i.data.options, InteractionDataOption[])
    while length(opts) == 1 && opts[1].type in (OPT_SUB_COMMAND, OPT_SUB_COMMAND_GROUP)
        push!(path, opts[1].name)
        opts = coalesce(opts[1].options, InteractionDataOption[])
    end
    return path, opts
end
leaf_options(i::Interaction) = last(walk_options(i))

"""
    subcommand(i::Interaction) -> Vector{String}

Get the invoked subcommand group and subcommand (if any) of a slash command: `["config",
"set"]` for `/settings config set`, `[]` for a command without subcommands.
"""
subcommand(i::Interaction) = first(walk_options(i))

"""
    command_options(i::Interaction) -> Dict{String, OptionValue}

Get the options given to a slash command (or to its subcommand), by name. Users, channels,
roles and attachments are given by ID; look them up in `i.data.resolved`.
"""
function command_options(i::Interaction)
    return Dict{String, OptionValue}(o.name => o.value for o in leaf_options(i) if !ismissing(o.value))
end

"""
    option(i::Interaction, name::AbstractString, default=nothing)

Get one option given to a slash command (or to its subcommand), or `default`.
"""
option(i::Interaction, name::AbstractString, default=nothing) = get(command_options(i), name, default)

"""
    focused_option(i::Interaction) -> Nullable{InteractionDataOption}

Get the option the user is typing, in an autocomplete [`Interaction`](@ref).
"""
function focused_option(i::Interaction)
    opts = leaf_options(i)
    idx = findfirst(o -> coalesce(o.focused, false), opts)
    return idx === nothing ? nothing : opts[idx]
end

"""
    modal_values(i::Interaction) -> Dict{String, Any}

Get the values submitted in a modal, by `custom_id`: a `String` for text inputs and radio
groups, a `Bool` for checkboxes, and a `Vector{String}` for select menus, checkbox groups and
file uploads (IDs; see `i.data.resolved`).
"""
function modal_values(i::Interaction)
    vals = Dict{String, Any}()
    ismissing(i.data) && return vals
    todo = collect(coalesce(i.data.components, Component[]))
    while !isempty(todo)
        x = popfirst!(todo)
        if !ismissing(x.custom_id)
            if !ismissing(x.value)
                vals[x.custom_id] = x.value
            elseif !ismissing(x.values)
                vals[x.custom_id] = x.values
            end
        end
        ismissing(x.component) || push!(todo, x.component)
        ismissing(x.components) || append!(todo, x.components)
    end
    return vals
end

# ---------- Registering commands and handlers ----------

command_type(i::Interaction) = ismissing(i.data) ? nothing : coalesce(i.data.type, ACT_CHAT_INPUT)
command_guild(i::Interaction) = ismissing(i.data) ? nothing : coalesce(i.data.guild_id, nothing)

# The function that handles an interaction, if any. Components and modals are matched by
# custom ID first, then by the first Regex (in the order they were added) that matches it.
function route(r::InteractionRoutes, i::Interaction)
    ismissing(i.data) && return nothing
    if i.type === IT_APPLICATION_COMMAND || i.type === IT_APPLICATION_COMMAND_AUTOCOMPLETE
        key = (command_type(i), coalesce(i.data.name, ""), command_guild(i))
        fs = i.type === IT_APPLICATION_COMMAND ? r.commands : r.autocompletes
        return get(fs, key, nothing)
    elseif i.type === IT_MESSAGE_COMPONENT || i.type === IT_MODAL_SUBMIT
        id = coalesce(i.data.custom_id, nothing)
        id === nothing && return nothing
        exact, patterns = if i.type === IT_MESSAGE_COMPONENT
            r.components, r.component_patterns
        else
            r.modals, r.modal_patterns
        end
        f = get(exact, id, nothing)
        f === nothing || return f
        idx = findfirst(p -> occursin(first(p), id), patterns)
        return idx === nothing ? nothing : last(patterns[idx])
    end
    return nothing
end

# The one InteractionCreate handler that runs the handler of each interaction.
const INTERACTIONS_TAG = :DJL_INTERACTIONS
function handle_interaction(c::Client, e::InteractionCreate)
    f = route(c.interactions, e.interaction)
    f === nothing && return @debug "Unhandled interaction" logkws(c; type=e.interaction.type)...
    return f(c, e.interaction)
end
function add_interaction_router!(c::Client)
    haskey(get(c.handlers, InteractionCreate, Dict()), INTERACTIONS_TAG) && return
    add_handler!(c, InteractionCreate, handle_interaction; tag=INTERACTIONS_TAG)
end

function add_application_command!(
    c::Client,
    type::ApplicationCommandType,
    name::AbstractString,
    handler::Function;
    guild::Nullable{Integer}=nothing,
    autocomplete::Nullable{Function}=nothing,
    definition...,
)
    guild = guild === nothing ? nothing : Snowflake(guild)
    def = Dict{Symbol, Any}(:name => name, :type => type, definition...)
    get!(Dict{Tuple{String, ApplicationCommandType}, Any}, c.app_commands, guild)[(name, type)] = def

    key = (type, String(name), guild)
    c.interactions.commands[key] = handler
    if autocomplete === nothing
        delete!(c.interactions.autocompletes, key)
    else
        c.interactions.autocompletes[key] = function (c, i)
            choices = autocomplete(c, i)
            choices === nothing || Discord.autocomplete(c, i, choices)
        end
    end
    add_interaction_router!(c)
    return def
end

"""
    add_slash_command!(
        c::Client,
        name::AbstractString,
        description::AbstractString,
        handler::Function;
        options::Vector{ApplicationCommandOption}=[],
        guild::Integer=nothing,
        autocomplete::Function=nothing,
        kwargs...,
    )

Define a slash command and the function that handles it, `handler(c::Client, i::Interaction)`.
The handler must respond to the interaction within 3 seconds, e.g. with [`respond`](@ref)
or [`defer`](@ref). Read options with [`option`](@ref) and [`command_options`](@ref).

Commands are sent to Discord by [`sync_commands!`](@ref), globally or in one `guild` (guild
commands update immediately, so they're handy for testing). Defining a command again
replaces it.

`autocomplete(c, i)` is called while the user types an option that has
`autocomplete=true`; it returns the choices to suggest (see [`autocomplete`](@ref)), or
`nothing` to respond itself. Other keywords (`default_member_permissions`, `contexts`,
`nsfw`, localizations...) are sent with the command.

Slash commands don't need the `MESSAGE_CONTENT` intent.

# Examples
```julia
add_slash_command!(c, "roll", "Roll a die"; options=[
    ApplicationCommandOption(; type=OPT_INTEGER, name="sides", description="Sides", min_value=2),
]) do c, i
    reply(c, i, "You rolled \$(rand(1:option(i, "sides", 6)))")
end
sync_commands!(c)
```
"""
function add_slash_command!(
    c::Client,
    name::AbstractString,
    description::AbstractString,
    handler::Function;
    options::AbstractVector=ApplicationCommandOption[],
    kwargs...
)
    return add_application_command!(
        c, ACT_CHAT_INPUT, name, handler;
        description=description, options=collect(options), kwargs...,
    )
end
function add_slash_command!(handler::Function, c::Client, name::AbstractString, description::AbstractString; kwargs...)
    return add_slash_command!(c, name, description, handler; kwargs...)
end

"""
    add_context_command!(c::Client, type::ApplicationCommandType, name::AbstractString, handler::Function; guild::Integer=nothing, kwargs...)

Define a command shown when right-clicking a user (`ACT_USER`) or a message
(`ACT_MESSAGE`), and the function that handles it, `handler(c::Client, i::Interaction)`.
The target's ID is `i.data.target_id`; the target itself is in `i.data.resolved`.
See [`add_slash_command!`](@ref).
"""
function add_context_command!(c::Client, type::ApplicationCommandType, name::AbstractString, handler::Function; kwargs...)
    type in (ACT_USER, ACT_MESSAGE) || throw(ArgumentError("Context menu commands are ACT_USER or ACT_MESSAGE"))
    return add_application_command!(c, type, name, handler; kwargs...)
end
function add_context_command!(handler::Function, c::Client, type::ApplicationCommandType, name::AbstractString; kwargs...)
    return add_context_command!(c, type, name, handler; kwargs...)
end

# Set the handler of a custom ID, or of the custom IDs that match a Regex.
set_route!(exact::Dict, ::Vector, id::AbstractString, f::Function) = (exact[String(id)] = f)
function set_route!(::Dict, patterns::Vector, re::Regex, f::Function)
    idx = findfirst(p -> first(p) == re, patterns)
    idx === nothing ? push!(patterns, re => f) : (patterns[idx] = re => f)
end

"""
    add_component_handler!(c::Client, custom_id::Union{AbstractString, Regex}, handler::Function)

Handle the use of message components (buttons, select menus) with a `custom_id`, or with
any `custom_id` that matches a `Regex`, with `handler(c::Client, i::Interaction)`. The
handler must respond within 3 seconds, e.g. with [`update_message`](@ref),
[`respond`](@ref) or [`defer_update`](@ref).

One handler runs per interaction: the one of its exact `custom_id` if there is one, else the
first added `Regex` that matches. Adding a handler for the same `custom_id` (or the same
`Regex`) again replaces it.
"""
function add_component_handler!(c::Client, custom_id::Union{AbstractString, Regex}, handler::Function)
    set_route!(c.interactions.components, c.interactions.component_patterns, custom_id, handler)
    add_interaction_router!(c)
end
add_component_handler!(handler::Function, c::Client, custom_id) = add_component_handler!(c, custom_id, handler)

"""
    add_modal_handler!(c::Client, custom_id::Union{AbstractString, Regex}, handler::Function)

Handle the submission of modals with a `custom_id`, or with any `custom_id` that matches a
`Regex` (see [`show_modal`](@ref)), with `handler(c::Client, i::Interaction)`. Read the
submitted values with [`modal_values`](@ref). Handlers are chosen as with
[`add_component_handler!`](@ref).
"""
function add_modal_handler!(c::Client, custom_id::Union{AbstractString, Regex}, handler::Function)
    set_route!(c.interactions.modals, c.interactions.modal_patterns, custom_id, handler)
    add_interaction_router!(c)
end
add_modal_handler!(handler::Function, c::Client, custom_id) = add_modal_handler!(c, custom_id, handler)

"""
    sync_commands!(c::Client) -> Dict{Nullable{Snowflake}, Response{Vector{ApplicationCommand}}}

Send the commands defined with [`add_slash_command!`](@ref) and
[`add_context_command!`](@ref) to Discord, replacing the bot's other commands in the same
scope: the global commands if any global command is defined, and the commands of each guild
that has commands defined. Returns the responses by guild (`nothing` for global commands).
"""
function sync_commands!(c::Client)
    futures = map(collect(c.app_commands)) do (guild, defs)
        cmds = collect(values(defs))
        f = if guild === nothing
            bulk_overwrite_global_application_commands(c, cmds)
        else
            bulk_overwrite_guild_application_commands(c, guild, cmds)
        end
        guild => f
    end
    return Dict{Nullable{Snowflake}, Response{Vector{ApplicationCommand}}}(g => fetch(f) for (g, f) in futures)
end
