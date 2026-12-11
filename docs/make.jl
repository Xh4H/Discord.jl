using Documenter
using Discord

makedocs(;
    modules=[Discord],
    checkdocs=:exports,
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", nothing) == "true",
        # The REST API page documents every endpoint.
        size_threshold=500 * 2^10,
        size_threshold_warn=300 * 2^10,
    ),
    pages=[
        "Home"     => "index.md",
        "Client"   => "client.md",
        "Events"   => "events.md",
        "Interactions" => "interactions.md",
        "REST API" => "rest.md",
        "Helpers"  => "helpers.md",
        "Types"    => "types.md",
        "Tutorial" => "tutorial.md",
    ],
    repo=Remotes.GitHub("Xh4H", "Discord.jl"),
    sitename="Discord.jl",
    authors="Xh4H <sindur.esl@gmail.com>",
)

deploydocs(;
    repo="github.com/Xh4H/Discord.jl",
)
