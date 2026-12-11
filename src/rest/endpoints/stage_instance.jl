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
@endpoint StageInstance POST create_stage_instance() "/stage-instances"

"""
    get_stage_instance(c::Client, channel::Integer) -> StageInstance

Get the [`StageInstance`](@ref) of a Stage channel.
"""
@endpoint StageInstance GET get_stage_instance(channel) "/stage-instances/$channel"

"""
    modify_stage_instance(c::Client, channel::Integer; kwargs...) -> StageInstance

Modify the `topic` or `privacy_level` of a [`StageInstance`](@ref).
"""
@endpoint StageInstance PATCH modify_stage_instance(channel) "/stage-instances/$channel"

"""
    delete_stage_instance(c::Client, channel::Integer; reason=nothing)

End a [`StageInstance`](@ref).
"""
@endpoint Nothing DELETE delete_stage_instance(channel) "/stage-instances/$channel"
