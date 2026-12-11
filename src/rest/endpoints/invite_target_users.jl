export get_invite_target_users,
    add_invite_target_user,
    remove_invite_target_user,
    bulk_add_invite_target_users,
    bulk_delete_invite_target_users,
    get_invite_target_users_job_status,
    update_invite_target_users

"""
    get_invite_target_users(c::Client, invite::AbstractString) -> Vector{Snowflake}

Get the IDs of the users allowed to accept an [`Invite`](@ref).
"""
function get_invite_target_users(c::Client, invite::AbstractString)
    return Response{Vector{Snowflake}}(c, :GET, "/invites/$invite/target-users")
end

"""
    add_invite_target_user(c::Client, invite::AbstractString, user::Integer)

Allow a [`User`](@ref) to accept an [`Invite`](@ref).
"""
function add_invite_target_user(c::Client, invite::AbstractString, user::Integer)
    return Response(c, :PUT, "/invites/$invite/target-users/$user")
end

"""
    remove_invite_target_user(c::Client, invite::AbstractString, user::Integer)

Remove a [`User`](@ref) from the users allowed to accept an [`Invite`](@ref).
"""
function remove_invite_target_user(c::Client, invite::AbstractString, user::Integer)
    return Response(c, :DELETE, "/invites/$invite/target-users/$user")
end

"""
    bulk_add_invite_target_users(c::Client, invite::AbstractString; kwargs...)

Allow up to 1000 users (`user_ids`) to accept an [`Invite`](@ref).
"""
function bulk_add_invite_target_users(c::Client, invite::AbstractString; kwargs...)
    return Response(c, :POST, "/invites/$invite/target-users/bulk-add"; body=kwargs)
end

"""
    bulk_delete_invite_target_users(c::Client, invite::AbstractString; kwargs...)

Remove up to 1000 users (`user_ids`) from the users allowed to accept an [`Invite`](@ref).
"""
function bulk_delete_invite_target_users(c::Client, invite::AbstractString; kwargs...)
    return Response(c, :POST, "/invites/$invite/target-users/bulk-delete"; body=kwargs)
end

"""
    get_invite_target_users_job_status(c::Client, invite::AbstractString) -> Dict{Symbol, Any}

Get the status of the processing of the users of an [`Invite`](@ref), after
[`update_invite_target_users`](@ref).
"""
function get_invite_target_users_job_status(c::Client, invite::AbstractString)
    return Response{Dict{Symbol, Any}}(c, :GET, "/invites/$invite/target-users/job-status")
end

"""
    update_invite_target_users(c::Client, invite::AbstractString, users::AbstractVector{<:Integer})

Replace the users allowed to accept an [`Invite`](@ref). They are processed in the
background: see [`get_invite_target_users_job_status`](@ref).
"""
function update_invite_target_users(c::Client, invite::AbstractString, users::AbstractVector{<:Integer})
    csv = "user_id\n" * join(string.(users), "\n") * "\n"
    file = HTTP.Multipart("target_users.csv", IOBuffer(csv), "text/csv")
    form = HTTP.Form(Pair{String, Any}["target_users_file" => file])
    headers = Dict("Content-Type" => HTTP.content_type(form))
    endpoint = "/invites/$invite/target-users"
    return Response(c, :PUT, endpoint; headers=headers, body=read(form))
end
