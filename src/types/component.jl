export Component,
    ComponentType,
    ButtonStyle,
    TextInputStyle,
    SelectOption,
    SelectDefaultValue,
    UnfurledMediaItem,
    MediaGalleryItem

"""
A [`Component`](@ref)'s type.
More details [here](https://discord.com/developers/docs/components/reference#component-object-component-types).
"""
@enum ComponentType begin
    COMP_ACTION_ROW=1
    COMP_BUTTON=2
    COMP_STRING_SELECT=3
    COMP_TEXT_INPUT=4
    COMP_USER_SELECT=5
    COMP_ROLE_SELECT=6
    COMP_MENTIONABLE_SELECT=7
    COMP_CHANNEL_SELECT=8
    COMP_SECTION=9
    COMP_TEXT_DISPLAY=10
    COMP_THUMBNAIL=11
    COMP_MEDIA_GALLERY=12
    COMP_FILE=13
    COMP_SEPARATOR=14
    COMP_CONTAINER=17
    COMP_LABEL=18
    COMP_FILE_UPLOAD=19
    COMP_RADIO_GROUP=21
    COMP_CHECKBOX_GROUP=22
    COMP_CHECKBOX=23
end
@boilerplate ComponentType :export :lower

"""
A button's style.
More details [here](https://discord.com/developers/docs/components/reference#button-button-styles).
"""
@enum ButtonStyle BS_PRIMARY=1 BS_SECONDARY=2 BS_SUCCESS=3 BS_DANGER=4 BS_LINK=5 BS_PREMIUM=6
@boilerplate ButtonStyle :export :lower

"""
A text input's style.
More details [here](https://discord.com/developers/docs/components/reference#text-input-text-input-styles).
"""
@enum TextInputStyle TIS_SHORT=1 TIS_PARAGRAPH=2
@boilerplate TextInputStyle :export :lower

"""
A piece of media in a component: an image, a video or an `attachment://<filename>` file.
More details [here](https://discord.com/developers/docs/components/reference#unfurled-media-item).
"""
struct UnfurledMediaItem
    url::String
    proxy_url::Optional{String}
    height::OptionalNullable{Int}
    width::OptionalNullable{Int}
    content_type::Optional{String}
    attachment_id::Optional{Snowflake}
end
@boilerplate UnfurledMediaItem :constructors :docs :lower :merge :mock
UnfurledMediaItem(url::AbstractString) = UnfurledMediaItem(; url=url)

"""
An item of a media gallery [`Component`](@ref).
More details [here](https://discord.com/developers/docs/components/reference#media-gallery-media-gallery-item-structure).
"""
struct MediaGalleryItem
    media::UnfurledMediaItem
    description::OptionalNullable{String}
    spoiler::Optional{Bool}
end
@boilerplate MediaGalleryItem :constructors :docs :lower :merge :mock

"""
An option of a string select, radio group or checkbox group [`Component`](@ref).
More details [here](https://discord.com/developers/docs/components/reference#string-select-select-option-structure).
"""
struct SelectOption
    label::String
    value::String
    description::OptionalNullable{String}
    emoji::Optional{Emoji}
    default::Optional{Bool}
end
@boilerplate SelectOption :constructors :docs :lower :merge :mock

"""
A value selected by default in a user, role, mentionable or channel select.
`type` is `"user"`, `"role"` or `"channel"`.
More details [here](https://discord.com/developers/docs/components/reference#user-select-select-default-value-structure).
"""
struct SelectDefaultValue
    id::Snowflake
    type::String
end
@boilerplate SelectDefaultValue :constructors :docs :lower :merge :mock

"""
A message or modal component: a layout (action row, section, container, label...), some
content (text display, thumbnail, media gallery...) or an interactive element (button,
select menu, text input...). Which fields apply depends on `type`; the rest are `missing`.

Build components with the helper functions ([`action_row`](@ref), [`button`](@ref),
[`string_select`](@ref), [`text_input`](@ref), [`label`](@ref), [`text_display`](@ref),
[`container`](@ref)...) or with keywords: `Component(; type=COMP_BUTTON, ...)`.

When a modal is submitted, its components come back in [`InteractionData`](@ref) with the
user's input in `value` (or `values`). Use [`modal_values`](@ref) to collect them.

More details [here](https://discord.com/developers/docs/components/reference).
"""
struct Component
    type::ComponentType
    id::Optional{Int}
    custom_id::Optional{String}
    # Layout.
    components::Optional{Vector{Component}}
    accessory::Optional{Component}
    component::Optional{Component}
    # Buttons and text inputs (a ButtonStyle or a TextInputStyle).
    style::Optional{Int}
    label::Optional{String}
    emoji::Optional{Emoji}
    sku_id::Optional{Snowflake}
    url::Optional{String}
    disabled::Optional{Bool}
    # Select menus and other inputs.
    options::Optional{Vector{SelectOption}}
    placeholder::Optional{String}
    min_values::Optional{Int}
    max_values::Optional{Int}
    default_values::Optional{Vector{SelectDefaultValue}}
    channel_types::Optional{Vector{ChannelType}}
    min_length::Optional{Int}
    max_length::Optional{Int}
    required::Optional{Bool}
    default::Optional{Bool}
    file_types::Optional{Vector{String}}
    # A text input's (pre-filled or submitted) text, a checkbox's state, or a radio group's
    # selected option.
    value::Optional{Union{String, Bool}}
    # Values submitted from select menus, checkbox groups and file uploads.
    values::Optional{Vector{String}}
    # Content.
    content::Optional{String}
    description::OptionalNullable{String}
    media::Optional{UnfurledMediaItem}
    items::Optional{Vector{MediaGalleryItem}}
    file::Optional{UnfurledMediaItem}
    name::Optional{String}
    size::Optional{Int}
    spoiler::Optional{Bool}
    divider::Optional{Bool}
    spacing::Optional{Int}
    accent_color::OptionalNullable{Int}
end
field(k::QuoteNode, ::Type{Union{String, Bool}}) = :(kwargs[$k] isa Bool ? kwargs[$k] : string(kwargs[$k]))
@boilerplate Component :constructors :docs :lower :merge
# A component can contain components, so it can't be mocked field by field.
function mock(::Type{Component}; kwargs...)
    return Component(;
        type=COMP_ACTION_ROW,
        components=[Component(; type=COMP_BUTTON, style=Int(BS_PRIMARY), label=randstring(), custom_id=randstring())],
    )
end
