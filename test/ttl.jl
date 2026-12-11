@testset "TTL" begin
    # Functional behaviour, with a TTL long enough that nothing expires.
    t = TTL{Snowflake, Int}(Minute(1))
    @test isempty(t)
    @test !haskey(t, 0x1)
    @test get(t, 0x1, :default) === :default
    @test_throws KeyError t[0x1]

    t[0x1] = 10
    t[0x2] = 20
    @test haskey(t, 0x1)
    @test t[0x1] == 10
    @test length(t) == 2
    @test Dict(t) == Dict(0x1 => 10, 0x2 => 20)
    @test sort(collect(keys(t))) == [0x1, 0x2]
    @test get(() -> 0, t, 0x2) == 20
    @test get!(t, 0x3, 30) == 30
    @test get!(t, 0x3, 99) == 30

    @test pop!(t, 0x3) == 30
    @test !haskey(t, 0x3)
    @test pop!(t, 0x3, :gone) === :gone
    delete!(t, 0x2)
    @test !haskey(t, 0x2)

    # Entries expire, but touching one resets its clock.
    # All methods used here have been called above, so compilation won't eat the margins.
    t = TTL{Snowflake, Int}(Millisecond(600))
    t[0x1] = 10
    t[0x2] = 20
    sleep(0.4)
    touch(t, 0x1)
    sleep(0.4)
    @test haskey(t, 0x1)
    @test !haskey(t, 0x2)
    @test get(t, 0x2, nothing) === nothing
    @test collect(keys(t)) == [0x1]
    sleep(0.8)
    @test isempty(t)
    @test length(t) == 0

    # Touching a missing or expired key does nothing.
    touch(t, 0x9)
    @test !haskey(t, 0x9)

    empty!(t)
    t[0x1] = 1
    @test length(empty!(t)) == 0

    # Values are converted to the value type.
    # Expired entries that are never read again are purged as the dictionary grows.
    v = TTL{Snowflake, Int}(Millisecond(1))
    for round in 1:20
        foreach(i -> v[1000round + i] = i, 1:1000)
        sleep(0.005)
    end
    @test length(v.dict) < 5000  # Not 20000.

    u = TTL{Snowflake, Nothing}(Minute(1))
    u[0x1] = nothing
    @test haskey(u, 0x1) && u[0x1] === nothing
end
