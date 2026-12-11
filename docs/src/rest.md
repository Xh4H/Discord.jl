```@meta
CurrentModule = Discord
```

# REST API

## Response

```@docs
Response
ResponseFuture
DiscordError
fetchval
data_uri
encode_emoji
```

## CRUD API

On top of functions for accessing individual endpoints such as [`get_channel_messages`](@ref), Discord.jl also offers a unified API with just four functions.
Named after [the **CRUD** model](https://en.wikipedia.org/wiki/Create,_read,_update_and_delete), they cover most of the Discord REST API and allow you to write concise, expressive code, and forget about the subtleties of endpoint naming.
The argument ordering convention is roughly as follows:

1. A [`Client`](@ref), always.
2. For cases when we don't yet have the entity to be manipulated (usually [`create`](@ref) and [`retrieve`](@ref)), the entity's type.
   If we do have the entity ([`update`](@ref) and [`delete`](@ref)), the entity itself.
4. The remaining positional arguments supply whatever context is needed to specify the entity.
   For example, sending a message requires a [`DiscordChannel`](@ref) parameter.
5. Keyword arguments follow (usually for [`create`](@ref) and [`update`](@ref)).

```@docs
create
retrieve
update
delete
```

The full list of types available to be manipulated is:

* [`AuditLog`](@ref)
* [`AutoModerationRule`](@ref)
* [`Ban`](@ref)
* [`DiscordChannel`](@ref)
* [`Emoji`](@ref)
* [`GuildWidgetSettings`](@ref)
* [`Guild`](@ref)
* [`GuildScheduledEvent`](@ref)
* [`GuildTemplate`](@ref)
* [`Integration`](@ref)
* [`Invite`](@ref)
* [`Member`](@ref)
* [`Message`](@ref)
* [`Overwrite`](@ref)
* [`Reaction`](@ref)
* [`Role`](@ref)
* [`SoundboardSound`](@ref)
* [`StageInstance`](@ref)
* [`Sticker`](@ref)
* [`User`](@ref)
* [`VoiceRegion`](@ref)
* [`Webhook`](@ref)

## Endpoints

Functions which wrap REST API endpoints are named and sorted according to the [Discord API documentation](https://discord.com/developers/docs/reference).
When a function accepts keyword arguments, the docstring will include a link to the Discord documentation which indicates the expected keys and values.
Remember that the return types annotated below are not the actual return types, but the types of [`Response`](@ref) that the returned [`ResponseFuture`](@ref)s will yield.

All endpoints share a few conventions:

* `reason`: endpoints that change something accept an audit log reason, sent in the `X-Audit-Log-Reason` header, e.g. `delete_message(c, channel, message; reason="Spam")`.
* `files`: endpoints that send a JSON body upload files given with `files`, as described in [`create_message`](@ref).
* `DateTime`s are sent as ISO 8601 timestamps in UTC, in bodies and in query strings, e.g. for pagination with `before`.
* Lists in query strings, e.g. `sku_ids` of [`list_entitlements`](@ref), are sent separated with commas.
* Images and sounds in JSON bodies are data URIs: see [`data_uri`](@ref).

## Audit Log

```@docs
get_guild_audit_log
```

## Auto Moderation

```@docs
list_auto_moderation_rules
get_auto_moderation_rule
create_auto_moderation_rule
modify_auto_moderation_rule
delete_auto_moderation_rule
```

## Channel

```@docs
get_channel
modify_channel
delete_channel
get_channel_messages
get_channel_message
create_message
create_reaction
delete_own_reaction
delete_user_reaction
get_reactions
delete_all_reactions
edit_message
delete_message
bulk_delete_messages
edit_channel_permissions
get_channel_invites
create_channel_invite
delete_channel_permission
trigger_typing_indicator
get_pinned_messages
add_pinned_channel_message
delete_pinned_channel_message
get_channel_pins
pin_message
unpin_message
crosspost_message
delete_all_reactions_for_emoji
follow_announcement_channel
group_dm_add_recipient
group_dm_remove_recipient
set_voice_channel_status
get_channel_member_permissions
get_channel_role_permissions
start_thread_from_message
start_thread_without_message
start_thread_in_forum_or_media_channel
join_thread
add_thread_member
leave_thread
remove_thread_member
get_thread_member
list_thread_members
list_public_archived_threads
list_private_archived_threads
list_joined_private_archived_threads
get_answer_voters
end_poll
```

## Emoji

```@docs
list_guild_emojis
get_guild_emoji
create_guild_emoji
modify_guild_emoji
delete_guild_emoji
list_application_emojis
get_application_emoji
create_application_emoji
modify_application_emoji
delete_application_emoji
```

## Guild

```@docs
get_guild
modify_guild
get_guild_channels
create_guild_channel
modify_guild_channel_positions
get_guild_member
list_guild_members
add_guild_member
modify_guild_member
modify_current_user_nick
add_guild_member_role
remove_guild_member_role
remove_guild_member
get_guild_bans
get_guild_ban
create_guild_ban
remove_guild_ban
get_guild_roles
create_guild_role
modify_guild_role_positions
modify_guild_role
delete_guild_role
get_guild_prune_count
begin_guild_prune
get_guild_voice_regions
get_guild_invites
get_guild_integrations
delete_guild_integration
get_guild_widget_settings
modify_guild_widget
get_vanity_url
get_guild_widget_image
get_guild_widget
get_guild_preview
list_active_guild_threads
search_guild_members
modify_current_member
bulk_guild_ban
get_guild_role
get_guild_role_member_counts
get_guild_member_permissions
get_guild_role_permissions
get_guild_welcome_screen
modify_guild_welcome_screen
get_guild_onboarding
modify_guild_onboarding
modify_guild_incident_actions
search_guild_messages
```

## Guild Scheduled Event

```@docs
list_scheduled_events_for_guild
create_guild_scheduled_event
get_guild_scheduled_event
modify_guild_scheduled_event
delete_guild_scheduled_event
get_guild_scheduled_event_users
```

## Guild Template

```@docs
get_guild_template
get_guild_templates
create_guild_template
sync_guild_template
modify_guild_template
delete_guild_template
```

## Invite

```@docs
get_invite
delete_invite
get_invite_target_users
add_invite_target_user
remove_invite_target_user
bulk_add_invite_target_users
bulk_delete_invite_target_users
get_invite_target_users_job_status
update_invite_target_users
```

## Stage Instance

```@docs
create_stage_instance
get_stage_instance
modify_stage_instance
delete_stage_instance
```

## Sticker

```@docs
get_sticker
create_guild_sticker
list_sticker_packs
get_sticker_pack
list_guild_stickers
get_guild_sticker
modify_guild_sticker
delete_guild_sticker
```

## Soundboard

```@docs
send_soundboard_sound
list_default_soundboard_sounds
list_guild_soundboard_sounds
get_guild_soundboard_sound
create_guild_soundboard_sound
modify_guild_soundboard_sound
delete_guild_soundboard_sound
```

## User

```@docs
get_current_user
get_user
modify_current_user
get_current_user_guilds
leave_guild
create_dm
```

## Voice

```@docs
list_voice_regions
get_current_user_voice_state
get_user_voice_state
modify_current_user_voice_state
modify_user_voice_state
```

## Webhook

```@docs
create_webhook
get_channel_webhooks
get_guild_webhooks
get_webhook
get_webhook_with_token
modify_webhook
modify_webhook_with_token
delete_webhook
delete_webhook_with_token
execute_webhook
execute_slack_compatible_webhook
execute_github_compatible_webhook
```

## Application

```@docs
get_current_application
edit_current_application
get_application_activity_instance
get_application_role_connection_metadata_records
update_application_role_connection_metadata_records
```

## Application Commands

```@docs
application_id
get_global_application_commands
create_global_application_command
get_global_application_command
edit_global_application_command
delete_global_application_command
bulk_overwrite_global_application_commands
get_guild_application_commands
create_guild_application_command
get_guild_application_command
edit_guild_application_command
delete_guild_application_command
bulk_overwrite_guild_application_commands
get_guild_application_command_permissions
get_application_command_permissions
edit_application_command_permissions
```

## Interactions

```@docs
create_interaction_response
get_original_interaction_response
edit_original_interaction_response
delete_original_interaction_response
create_followup_message
get_followup_message
edit_followup_message
delete_followup_message
```

## Monetization

```@docs
list_skus
list_entitlements
get_entitlement
consume_entitlement
create_test_entitlement
delete_test_entitlement
list_sku_subscriptions
get_sku_subscription
```

## Gateway

```@docs
get_gateway
get_gateway_bot
```
