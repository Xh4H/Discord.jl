export list_voice_regions

"""
    list_voice_regions(c::Client) -> Vector{VoiceRegion}

Get a list of the [`VoiceRegion`](@ref)s that can be used when creating [`Guild`](@ref)s.
"""
@endpoint Vector{VoiceRegion} GET list_voice_regions() "/voice/regions"
