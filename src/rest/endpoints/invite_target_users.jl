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
@endpoint(Vector{Snowflake}, GET, get_invite_target_users(invite::AbstractString),
    "/invites/$invite/target-users")

"""
    add_invite_target_user(c::Client, invite::AbstractString, user::Integer)

Allow a [`User`](@ref) to accept an [`Invite`](@ref).
"""
@endpoint(Nothing, PUT, add_invite_target_user(invite::AbstractString, user),
    "/invites/$invite/target-users/$user")

"""
    remove_invite_target_user(c::Client, invite::AbstractString, user::Integer)

Remove a [`User`](@ref) from the users allowed to accept an [`Invite`](@ref).
"""
@endpoint(Nothing, DELETE, remove_invite_target_user(invite::AbstractString, user),
    "/invites/$invite/target-users/$user")

"""
    bulk_add_invite_target_users(c::Client, invite::AbstractString; kwargs...)

Allow up to 1000 users (`user_ids`) to accept an [`Invite`](@ref).
"""
@endpoint(Nothing, POST, bulk_add_invite_target_users(invite::AbstractString),
    "/invites/$invite/target-users/bulk-add")

"""
    bulk_delete_invite_target_users(c::Client, invite::AbstractString; kwargs...)

Remove up to 1000 users (`user_ids`) from the users allowed to accept an [`Invite`](@ref).
"""
@endpoint(Nothing, POST, bulk_delete_invite_target_users(invite::AbstractString),
    "/invites/$invite/target-users/bulk-delete")

"""
    get_invite_target_users_job_status(c::Client, invite::AbstractString) -> Dict{Symbol, Any}

Get the status of the processing of the users of an [`Invite`](@ref), after
[`update_invite_target_users`](@ref).
"""
@endpoint(
    Dict{Symbol, Any}, GET, get_invite_target_users_job_status(invite::AbstractString),
    "/invites/$invite/target-users/job-status",
)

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
