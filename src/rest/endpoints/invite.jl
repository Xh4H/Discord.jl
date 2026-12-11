export get_invite,
    delete_invite

"""
    get_invite(c::Client, invite::AbstractString; kwargs...} -> Invite

Get an [`Invite`](@ref) to a [`Guild`](@ref).
More details [here](https://discord.com/developers/docs/resources/invite#get-invite).
"""
@endpoint Invite GET get_invite(invite::AbstractString) "/invites/$invite"

"""
    delete_invite(c::Client, invite::AbstractString) -> Invite

Delete an [`Invite`](@ref) to a [`Guild`](@ref).
"""
@endpoint Invite DELETE delete_invite(invite::AbstractString) "/invites/$invite"
