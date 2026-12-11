export create_interaction_response,
    get_original_interaction_response,
    edit_original_interaction_response,
    delete_original_interaction_response,
    create_followup_message,
    get_followup_message,
    edit_followup_message,
    delete_followup_message

"""
    create_interaction_response(
        c::Client,
        interaction::Integer,
        token::AbstractString;
        type::InteractionCallbackType,
        data=missing,
        with_response::Bool=false,
        files=nothing,
    ) -> Nothing (or Dict{Symbol, Any} with `with_response=true`)

Respond to an [`Interaction`](@ref), within 3 seconds of receiving it. `data` depends on
`type`: message fields for messages, `choices` for autocomplete, or `custom_id`, `title` and
`components` for modals. Files are uploaded with `files` (in `data` or as a keyword), as with
[`create_message`](@ref). The helpers [`respond`](@ref), [`defer`](@ref),
[`update_message`](@ref), [`show_modal`](@ref) and [`autocomplete`](@ref) are easier to use.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#create-interaction-response).
"""
function create_interaction_response(
    c::Client,
    interaction::Integer,
    token::AbstractString;
    type::InteractionCallbackType,
    data=missing,
    with_response::Bool=false,
    files=nothing,
)
    body = Dict{Symbol, Any}(:type => type)
    if !ismissing(data)
        # Files are uploaded with the response, and listed in its data.
        data = Dict{Symbol, Any}(pairs(data))
        files = something(pop!(data, :files, nothing), Some(files))
        body[:data] = data
    end
    files === nothing || (body[:files] = files)
    endpoint = "/interactions/$interaction/$token/callback"
    return if with_response
        Response{Dict{Symbol, Any}}(c, :POST, endpoint; body=body, with_response=true)
    else
        Response(c, :POST, endpoint; body=body)
    end
end

"""
    get_original_interaction_response(c::Client, token::AbstractString) -> Message

Get the response to an [`Interaction`](@ref).
"""
function get_original_interaction_response(c::Client, token::AbstractString)
    return Response{Message}(c, :GET, "/webhooks/$(application_id(c))/$token/messages/@original")
end

"""
    edit_original_interaction_response(c::Client, token::AbstractString; kwargs...) -> Message

Edit the response to an [`Interaction`](@ref), e.g. to fill in a deferred response.
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#edit-original-interaction-response).
"""
function edit_original_interaction_response(c::Client, token::AbstractString; kwargs...)
    return Response{Message}(c, :PATCH, "/webhooks/$(application_id(c))/$token/messages/@original"; body=kwargs)
end

"""
    delete_original_interaction_response(c::Client, token::AbstractString)

Delete the response to an [`Interaction`](@ref).
"""
function delete_original_interaction_response(c::Client, token::AbstractString)
    return Response(c, :DELETE, "/webhooks/$(application_id(c))/$token/messages/@original")
end

"""
    create_followup_message(c::Client, token::AbstractString; kwargs...) -> Message

Send another message about an [`Interaction`](@ref), up to 15 minutes after it was received.
The keywords are those of a message (`content`, `embeds`, `components`, `flags`...).
More details [here](https://discord.com/developers/docs/interactions/receiving-and-responding#create-followup-message).
"""
function create_followup_message(c::Client, token::AbstractString; kwargs...)
    return Response{Message}(c, :POST, "/webhooks/$(application_id(c))/$token"; body=kwargs)
end

"""
    get_followup_message(c::Client, token::AbstractString, message::Integer) -> Message

Get a followup message of an [`Interaction`](@ref).
"""
function get_followup_message(c::Client, token::AbstractString, message::Integer)
    return Response{Message}(c, :GET, "/webhooks/$(application_id(c))/$token/messages/$message")
end

"""
    edit_followup_message(c::Client, token::AbstractString, message::Integer; kwargs...) -> Message

Edit a followup message of an [`Interaction`](@ref).
"""
function edit_followup_message(c::Client, token::AbstractString, message::Integer; kwargs...)
    return Response{Message}(c, :PATCH, "/webhooks/$(application_id(c))/$token/messages/$message"; body=kwargs)
end

"""
    delete_followup_message(c::Client, token::AbstractString, message::Integer)

Delete a followup message of an [`Interaction`](@ref).
"""
function delete_followup_message(c::Client, token::AbstractString, message::Integer)
    return Response(c, :DELETE, "/webhooks/$(application_id(c))/$token/messages/$message")
end
