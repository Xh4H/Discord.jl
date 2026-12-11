# An easy-to-construct AbstractEvent.
struct TestEvent <: AbstractEvent
    x
end
Discord.mock(::Type{TestEvent}) = TestEvent(rand())

# A module with event handlers.
module Handlers

export a, b

using Discord

a(::Client, ::AbstractEvent) = nothing
a(::Client, ::TypingStart) = nothing
b(::Client, ::WebhooksUpdate) = nothing
c(::Client, ::WebhooksUpdate) = nothing

end

@testset "Handlers" begin
    c = Client("token")
    f(c, e) = nothing
    g(c, e) = nothing
    badh(c, e::String) = nothing

    @testset "Basics" begin
        empty!(c.handlers)

        # Adding handlers without a tag means we can have duplicates.
        add_handler!(c, MessageCreate, f)
        add_handler!(c, MessageCreate, f)
        @test length(get(c.handlers, MessageCreate, Dict())) == 2

        # Deleting handlers without a tag clears all handlers for that type.
        delete_handler!(c, MessageCreate)
        @test !haskey(c.handlers, MessageCreate)

        # Using tags prevents duplicates.
        add_handler!(c, MessageCreate, f; tag=:f)
        add_handler!(c, MessageCreate, f; tag=:f)
        @test length(get(c.handlers, MessageCreate, Dict())) == 1
        @test haskey(c.handlers[MessageCreate], :f)

        # With tags, we can delete specific handlers.
        add_handler!(c, MessageCreate, g; tag=:g)
        @test length(get(c.handlers, MessageCreate, Dict())) == 2
        delete_handler!(c, MessageCreate, :g)
        @test length(get(c.handlers, MessageCreate, Dict())) == 1
        @test handler(c.handlers[MessageCreate][:f]) == f

        # We can also use do syntax.
        add_handler!(c, TypingStart) do c, e
            f(c, e)
        end
        @test length(get(c.handlers, TypingStart, Dict())) == 1
    end

    @testset "Adding from module" begin
        empty!(c.handlers)

        # We can add handlers from a module.
        add_handler!(c, Handlers)
        @test length(get(c.handlers, AbstractEvent, Dict())) == 1
        @test length(get(c.handlers, TypingStart, Dict())) == 1
        # Only exported functions are considered.
        @test length(get(c.handlers, WebhooksUpdate, Dict())) == 1
        @test handler(first(values(c.handlers[WebhooksUpdate]))) == Handlers.b

        # Adding a module handler with keywords propagates to all handlers.
        empty!(c.handlers)
        add_handler!(c, Handlers; tag=:h)
        @test all(hs -> all(p -> p.first === :h, hs), values(c.handlers))
    end

    @testset "Invalid handlers" begin
        # We can't add a handler without a valid method.
        @test_throws ArgumentError add_handler!(c, MessageCreate, badh)

        # We can't add a handler that's already expired.
        @test_throws ArgumentError add_handler!(c, Ready, f; count=0)
        @test_throws ArgumentError add_handler!(c, Ready, f; timeout=Day(-1))
    end

    @testset "Deprecated compile keyword" begin
        # Handlers are no longer run on mock events.
        ran = Ref(false)
        @test_deprecated add_handler!(c, TestEvent, (c, e) -> ran[] = true; compile=true, tag=:dep)
        @test_deprecated add_command!(c, :dep, (c, m) -> ran[] = true; compile=true, content="!dep")
        @test !ran[]
        @test haskey(c.handlers[TestEvent], :dep)
        delete_handler!(c, TestEvent, :dep)
        delete_command!(c, :dep)
    end

    @testset "Predicate functions" begin
        empty!(c.handlers)

        # By default, the predicate always returns true.
        add_handler!(c, TestEvent, f; tag=:f)
        @test predicate(c.handlers[TestEvent][:f]) == alwaystrue
        @test predicate(c.handlers[TestEvent][:f])(c, TestEvent(1))

        # But we can also specify our own.
        add_handler!(c, TestEvent, g; tag=:g, predicate=(c, e) -> e.x == 1)
        @test predicate(c.handlers[TestEvent][:g])(c, TestEvent(1))
        @test !predicate(c.handlers[TestEvent][:g])(c, TestEvent(2))
    end

    @testset "Fallback functions" begin
        empty!(c.handlers)
        ran = []
        ev = Dict{Symbol, Any}(:op => 0, :t => "TEST", :d => Dict{Symbol, Any}(), :s => nothing)
        # The fallback runs when the predicate fails, instead of the handler.
        add_handler!(
            c, UnknownEvent, (c, e) -> push!(ran, :handler);
            predicate=(c, e) -> false, fallback=(c, e) -> push!(ran, :fallback),
        )
        dispatch(c, ev)
        @test ran == [:fallback]
        # A predicate that throws runs neither.
        empty!(c.handlers)
        add_handler!(
            c, UnknownEvent, (c, e) -> push!(ran, :handler);
            predicate=(c, e) -> error("boom"), fallback=(c, e) -> push!(ran, :fallback),
        )
        @test_logs (:warn, r"Predicate") match_mode=:any dispatch(c, ev)
        @test ran == [:fallback]
        empty!(c.handlers)
    end

    @testset "Expiries" begin
        empty!(c.handlers)

        # We can pass a number for a counting expiry.
        add_handler!(c, TestEvent, f; tag=:f, count=1)
        @test !isexpired(c.handlers[TestEvent][:f])
        dec!(c.handlers[TestEvent][:f])
        @test isexpired(c.handlers[TestEvent][:f])

        # Or we can use a timed expiry.
        add_handler!(c, TestEvent, g; tag=:g, timeout=Millisecond(100))
        @test !isexpired(c.handlers[TestEvent][:g])
        sleep(Millisecond(101))
        @test isexpired(c.handlers[TestEvent][:g])
    end

    # Wait until a handler is registered by a task, however long compilation takes.
    function waithandler(c, T, tag; timeout=30)
        t = time()
        while !(haskey(c.handlers, T) && haskey(c.handlers[T], tag)) && time() - t < timeout
            sleep(0.001)
        end
        return c.handlers[T][tag]
    end

    @testset "World age" begin
        # Handlers defined after the dispatching task started must still be called,
        # e.g. a handler added in the REPL after open(c).
        empty!(c.handlers)
        seen = Channel{Any}(1)
        payloads = Channel{Dict{Symbol, Any}}(1)
        loop = @async for data in payloads  # A long-lived task, like the read loop.
            dispatch(c, data)
        end
        sleep(0.05)
        h = @eval (c, e) -> put!($seen, e)  # Defined after the task started.
        add_handler!(c, UnknownEvent, h)
        put!(payloads, Dict{Symbol, Any}(:op => 0, :t => "TEST", :d => Dict{Symbol, Any}(), :s => nothing))
        t = time()
        while !isready(seen) && time() - t < 10
            sleep(0.01)
        end
        @test isready(seen) && take!(seen) isa UnknownEvent
        close(payloads)
        empty!(c.handlers)
    end

    @testset "Waiting" begin
        empty!(c.handlers)
        # Waiting needs a connected client: pretend to be connected.
        c.conn.io = IOBuffer()
        c.ready = true

        # Blocking handler with count should return when the count reaches 0.
        t = @async add_handler!(c, TestEvent, f; tag=:f, count=5, wait=true)
        h = waithandler(c, TestEvent, :f)
        @test iscollecting(h)
        push!(h.results, 1)
        put!(h, results(h))
        h.remaining = 0
        sleep(Millisecond(150))
        @test istaskdone(t)
        @test fetch(t) == Any[1]

        # Blocking handler with timeout should return when the timeout elapses.
        t = @async add_handler!(c, TestEvent, f; tag=:g, timeout=Second(1), wait=true)
        h = waithandler(c, TestEvent, :g)
        @test iscollecting(h)
        push!(h.results, 2)
        put!(h, results(h))
        sleep(1.1)
        @test istaskdone(t)
        @test fetch(t) == Any[2]

        # Blocking handler with both expiries should return when either is done.
        t = @async add_handler!(
            c, TestEvent, f;
            tag=:i, count=1, timeout=Day(1), wait=true,
        )
        h = waithandler(c, TestEvent, :i)
        @test iscollecting(h)
        push!(h.results, 3)
        push!(h.results, 4)
        put!(h, results(h))
        h.remaining = -1
        sleep(Millisecond(150))
        @test istaskdone(t)
        @test fetch(t) == Any[3, 4]

        c.ready = false
        c.conn.io = nothing
    end

    @testset "Expired handlers are removed" begin
        empty!(c.handlers)
        n = Ref(0)
        ev = Dict{Symbol, Any}(:op => 0, :t => "TEST", :d => Dict{Symbol, Any}(), :s => nothing)
        add_handler!(c, UnknownEvent, (c, e) -> n[] += 1; tag=:once, count=1, priority=2)
        # The count is the number of runs: events that fail the predicate don't count.
        add_handler!(c, UnknownEvent, (c, e) -> n[] += 10; tag=:pred, count=1, priority=1, predicate=(c, e) -> n[] >= 1)
        dispatch(c, ev)
        @test n[] == 11
        @test !haskey(c.handlers[UnknownEvent], :once)
        @test !haskey(c.handlers[UnknownEvent], :pred)
        dispatch(c, ev)
        @test n[] == 11

        # Timed out handlers are removed when their event comes.
        add_handler!(c, UnknownEvent, (c, e) -> n[] += 1; tag=:timed, timeout=Millisecond(1))
        sleep(0.01)
        dispatch(c, ev)
        @test n[] == 11
        @test !haskey(c.handlers[UnknownEvent], :timed)

        # Deleting a handler by tag only removes the handler that has the tag now.
        h = Handler{UnknownEvent}(alwaystrue, (c, e) -> nothing, Discord.donothing, 0, 0, nothing, nothing, false)
        add_handler!(c, UnknownEvent, (c, e) -> nothing; tag=:t)
        Discord.retire!(c, :t, h)
        @test haskey(c.handlers[UnknownEvent], :t)
    end

    @testset "Union types" begin
        empty!(c.handlers)
        u(results) = false
        hu(c::Client, e::Union{ChannelCreate, ChannelDelete, ChannelUpdate}) = nothing
        # Every keyword applies to every type of the union.
        add_handler!(c, Union{ChannelCreate, ChannelDelete}, hu; tag=:u, until=u, count=3)
        for T in (ChannelCreate, ChannelDelete)
            @test Discord.stopcond(c.handlers[T][:u]) === u
            @test c.handlers[T][:u].remaining == 3
        end
        # Unions of more than two types, from the handler's signature.
        add_handler!(c, hu; tag=:v, until=u)
        for T in (ChannelCreate, ChannelDelete, ChannelUpdate)
            @test Discord.stopcond(c.handlers[T][:v]) === u
        end
        empty!(c.handlers)
    end

    @testset "Handler collection" begin
        delete_handler!(c, Ready)
        add_handler!(c, Ready, f)
        add_handler!(c, Ready, f)
        add_handler!(c, AbstractEvent, f)
        add_handler!(c, FallbackEvent, f)
        @test length(handlers(c, Ready)) == 2

        # No handlers means no handlers.
        empty!(c.handlers)
        @test isempty(allhandlers(c, MessageCreate))
        @test isempty(allhandlers(c, AbstractEvent))
        @test isempty(allhandlers(c, FallbackEvent))

        # Both the specific and catch-all handler should match.
        add_handler!(c, Ready, f)
        add_handler!(c, AbstractEvent, f)
        @test allhandlers(c, Ready) == [
            collect(c.handlers[AbstractEvent]);
            collect(c.handlers[Ready]);
        ]

        # The fallback handler should only match if there are non-default handlers.
        add_handler!(c, FallbackEvent, f)
        @test allhandlers(c, Ready) == [
            collect(c.handlers[AbstractEvent]);
            collect(c.handlers[Ready]);
        ]
        delete_handler!(c, Ready)
        @test allhandlers(c, Ready) == collect(c.handlers[AbstractEvent])
        add_handler!(c, Ready, f)
        delete_handler!(c, AbstractEvent)
        @test allhandlers(c, Ready) == collect(c.handlers[Ready])
        delete_handler!(c, Ready)
        add_handler!(c, Ready, f; tag=DEFAULT_HANDLER_TAG)
        @test allhandlers(c, Ready) == [
            collect(c.handlers[Ready]);
            collect(c.handlers[FallbackEvent]);
        ]
        delete_handler!(c, Ready)
        @test allhandlers(c, Ready) == collect(c.handlers[FallbackEvent])
    end

    @testset "Default handler lookup" begin
        c = Client("token")
        @test hasdefault(c, MessageCreate)
        delete_handler!(c, MessageCreate, DEFAULT_HANDLER_TAG)
        @test !hasdefault(c, MessageCreate)
        add_handler!(c, MessageCreate, f; tag=DEFAULT_HANDLER_TAG)
        @test hasdefault(c, MessageCreate)
    end

    # TODO: Finish the tests.
end
