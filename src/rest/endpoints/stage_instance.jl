export create_stage_instance,
    get_stage_instance,
    modify_stage_instance,
    delete_stage_instance

"""
    create_stage_instance(c::Client; kwargs...) -> StageInstance

Start a [`StageInstance`](@ref), with `channel_id` and `topic`, and optionally `privacy_level`,
`send_start_notification` and `guild_scheduled_event_id`.
More details [here](https://discord.com/developers/docs/resources/stage-instance#create-stage-instance).
"""
function create_stage_instance(c::Client; kwargs...)
    return Response{StageInstance}(c, :POST, "/stage-instances"; body=kwargs)
end

"""
    get_stage_instance(c::Client, channel::Integer) -> StageInstance

Get the [`StageInstance`](@ref) of a Stage channel.
"""
function get_stage_instance(c::Client, channel::Integer)
    return Response{StageInstance}(c, :GET, "/stage-instances/$channel")
end

"""
    modify_stage_instance(c::Client, channel::Integer; kwargs...) -> StageInstance

Modify the `topic` or `privacy_level` of a [`StageInstance`](@ref).
"""
function modify_stage_instance(c::Client, channel::Integer; kwargs...)
    return Response{StageInstance}(c, :PATCH, "/stage-instances/$channel"; body=kwargs)
end

"""
    delete_stage_instance(c::Client, channel::Integer; reason=nothing)

End a [`StageInstance`](@ref).
"""
function delete_stage_instance(c::Client, channel::Integer; kwargs...)
    return Response(c, :DELETE, "/stage-instances/$channel"; kwargs...)
end
