export get_current_application,
    edit_current_application,
    get_application_activity_instance,
    get_application_role_connection_metadata_records,
    update_application_role_connection_metadata_records

"""
    get_current_application(c::Client) -> Dict{Symbol, Any}

Get the application of the [`Client`](@ref).
"""
function get_current_application(c::Client)
    return Response{Dict{Symbol, Any}}(c, :GET, "/applications/@me")
end

"""
    edit_current_application(c::Client; kwargs...) -> Dict{Symbol, Any}

Edit the application of the [`Client`](@ref), e.g. its `description`, `icon` or
`interactions_endpoint_url`.
More details [here](https://discord.com/developers/docs/resources/application#edit-current-application).
"""
function edit_current_application(c::Client; kwargs...)
    return Response{Dict{Symbol, Any}}(c, :PATCH, "/applications/@me"; body=kwargs)
end

"""
    get_application_activity_instance(c::Client, instance::AbstractString) -> Dict{Symbol, Any}

Get a running instance of an activity of the application.
"""
function get_application_activity_instance(c::Client, instance::AbstractString)
    endpoint = "/applications/$(application_id(c))/activity-instances/$instance"
    return Response{Dict{Symbol, Any}}(c, :GET, endpoint)
end

"""
    get_application_role_connection_metadata_records(c::Client) -> Vector{Dict{Symbol, Any}}

Get the role connection metadata records of the application.
"""
function get_application_role_connection_metadata_records(c::Client)
    endpoint = "/applications/$(application_id(c))/role-connections/metadata"
    return Response{Vector{Dict{Symbol, Any}}}(c, :GET, endpoint)
end

"""
    update_application_role_connection_metadata_records(
        c::Client,
        records::AbstractVector,
    ) -> Vector{Dict{Symbol, Any}}

Replace the role connection metadata records of the application (up to 5).
More details [here](https://discord.com/developers/docs/resources/application-role-connection-metadata#update-application-role-connection-metadata-records).
"""
function update_application_role_connection_metadata_records(c::Client, records::AbstractVector)
    endpoint = "/applications/$(application_id(c))/role-connections/metadata"
    return Response{Vector{Dict{Symbol, Any}}}(c, :PUT, endpoint; body=records)
end
