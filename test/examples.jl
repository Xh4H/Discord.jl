# The examples load, so that they follow the API (they're run by hand, with a bot token).
# sharding.jl isn't loaded, since it starts a worker process.
@testset "Examples" begin
    dir = joinpath(dirname(@__DIR__), "examples")
    for file in filter(f -> endswith(f, ".jl") && f != "sharding.jl", readdir(dir))
        m = Module()
        @test (Base.include(m, joinpath(dir, file)); true)
    end

    # The tutorial's bot defines its commands.
    m = Module()
    Base.include(m, joinpath(dir, "wager.jl"))
    c = Client("token")
    m.Wager.define_commands!(c; guild=7)
    defs = c.app_commands[Snowflake(7)]
    @test sort([name for (name, _) in keys(defs)]) == ["give", "leaderboard", "tokens", "wager"]
    @test haskey(c.handlers, InteractionCreate)
end
