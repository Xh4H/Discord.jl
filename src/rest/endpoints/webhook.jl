export create_webhook,
    get_channel_webhooks,
    get_guild_webhooks,
    get_webhook,
    get_webhook_with_token,
    modify_webhook,
    modify_webhook_with_token,
    delete_webhook,
    delete_webhook_with_token,
    execute_webhook,
    execute_slack_compatible_webhook,
    execute_github_compatible_webhook

"""
    create_webhook(c::Client, channel::Integer; kwargs...) -> Webhook

Create a [`Webhook`](@ref) in a [`DiscordChannel`](@ref).
More details [here](https://discord.com/developers/docs/resources/webhook#create-webhook).
"""
@endpoint Webhook POST create_webhook(channel) "/channels/$channel/webhooks"

"""
    get_channel_webhooks(c::Client, channel::Integer) -> Vector{Webhook}

Get a list of [`Webhook`](@ref)s in a [`DiscordChannel`](@ref).
"""
@endpoint Vector{Webhook} GET get_channel_webhooks(channel) "/channels/$channel/webhooks"

"""
    get_guild_webhooks(c::Client, guild::Integer) -> Vector{Webhook}

Get a list of [`Webhook`](@ref)s in a [`Guild`](@ref).
"""
@endpoint Vector{Webhook} GET get_guild_webhooks(guild) "/guilds/$guild/webhooks"

"""
    get_webhook(c::Client, webhook::Integer) -> Webhook

Get a [`Webhook`](@ref).
"""
@endpoint Webhook GET get_webhook(webhook) "/webhooks/$webhook"

"""
    get_webhook_with_token(c::Client, webhook::Integer, token::AbstractString) -> Webhook

Get a [`Webhook`](@ref) with a token.
"""
@endpoint(Webhook, GET, get_webhook_with_token(webhook, token::AbstractString),
    "/webhooks/$webhook/$token")

"""
    modify_webhook(c::Client, webhook::Integer; kwargs...) -> Webhook

Modify a [`Webhook`](@ref).
More details [here](https://discord.com/developers/docs/resources/webhook#modify-webhook).
"""
@endpoint Webhook PATCH modify_webhook(webhook) "/webhooks/$webhook"

"""
    modify_webhook_with_token(
        c::Client,
        webhook::Integer,
        token::AbstractString;
        kwargs...,
    ) -> Webhook

Modify a [`Webhook`](@ref) with a token.
More details [here](https://discord.com/developers/docs/resources/webhook#modify-webhook).
"""
@endpoint(Webhook, PATCH, modify_webhook_with_token(webhook, token::AbstractString),
    "/webhooks/$webhook/$token")

"""
    delete_webhook(c::Client, webhook::Integer)

Delete a [`Webhook`](@ref).
"""
@endpoint Nothing DELETE delete_webhook(webhook) "/webhooks/$webhook"

"""
    delete_webhook_with_token(c::Client, webhook::Integer, token::AbstractString)

Delete a [`Webhook`](@ref) with a token.
"""
@endpoint(Nothing, DELETE, delete_webhook_with_token(webhook, token::AbstractString),
    "/webhooks/$webhook/$token")

"""
    execute_webhook(
        c::Client,
        webhook::Integer,
        token::AbstractString;
        wait::Bool=false,
        kwargs...,
    ) -> Message

Execute a [`Webhook`](@ref). If `wait` is not set, no [`Message`](@ref) is returned.
More details [here](https://discord.com/developers/docs/resources/webhook#execute-webhook).
"""
execute_webhook(
    c::Client,
    webhook::Integer,
    token::AbstractString;
    wait::Bool=false,
    kwargs...,
) = Response{Message}(c, :POST, "/webhooks/$webhook/$token"; body = kwargs, wait = wait)

"""
    execute_slack_compatible_webhook(
        c::Client,
        webhook::Integer,
        token::AbstractString;
        wait::Bool=true,
        kwargs...,
    )

Execute a Slack [`Webhook`](@ref).
More details [here](https://discord.com/developers/docs/resources/webhook#execute-slackcompatible-webhook).
"""
execute_slack_compatible_webhook(
    c::Client,
    webhook::Integer,
    token::AbstractString;
    wait::Bool=true,
    kwargs...,
) = Response{Message}(
        c,
        :POST,
        "/webhooks/$webhook/$token/slack";
        body = kwargs,
        wait = wait,
    )

"""
    execute_github_compatible_webhook(
        c::Client,
        webhook::Integer,
        token::AbstractString;
        wait::Bool=true,
        kwargs...,
    )

Execute a Github [`Webhook`](@ref).
More details [here](https://discord.com/developers/docs/resources/webhook#execute-githubcompatible-webhook).
"""
execute_github_compatible_webhook(
    c::Client,
    webhook::Integer,
    token::AbstractString;
    wait::Bool=true,
    kwargs...,
) = Response{Message}(
        c,
        :POST,
        "/webhooks/$webhook/$token/github";
        body = kwargs,
        wait = wait,
    )
