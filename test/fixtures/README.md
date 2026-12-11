# Test fixtures

The JSON files in this directory are example objects copied from the official Discord API
documentation (<https://github.com/discord/discord-api-docs>, commit `b7cd95f`, 2026-12-10),
with trailing commas removed so that they are valid JSON.

They are licensed under the
[Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/),
like the documentation they come from. The rest of this repository is under its own license.

The interaction, component and command examples (`interaction_*.json`, `message_container.json`,
`command_slash.json`, `response_modal.json`) come from the pages under `developers/interactions/`
and `developers/components/`; their `//` comments and `...additionalInteractionFields`
placeholders were removed as well.
