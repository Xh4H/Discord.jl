@testset "Rate limiting" begin
    @testset "Queues" begin
        results = Nothing[]
        f() = (push!(results, nothing); nothing)
        l = Limiter()

        # We start with no queues.
        @test isempty(l.queues)
        # But when we need one, it gets created for us.
        enqueue!(f, l, :GET, "/foo")
        sleep(Millisecond(50))
        @test collect(keys(l.queues)) == ["GET /foo"]
        @test length(results) == 1

        n = now(UTC)
        q = l.queues["GET /foo"]
        q.remaining = 1
        q.reset = n + Millisecond(300)

        # If remaining > 0, we don't wait.
        enqueue!(f, l, :GET, "/foo")
        # But if remaining == 0, we do.
        sleep(Millisecond(50))
        q.remaining = 0
        enqueue!(f, l, :GET, "/foo")
        sleep(Millisecond(50))

        @test length(results) == 2
        sleep(Millisecond(350))
        @test length(results) == 3

        # A job that throws doesn't stop the queue.
        enqueue!(() -> error("boom"), l, :GET, "/foo")
        enqueue!(f, l, :GET, "/foo")
        sleep(Millisecond(50))
        @test length(results) == 4

        # Neither do rate limit headers it can't read. (A queue's task logs with the logger
        # of the task that created it.)
        bad() = HTTP.Response(200, ["X-RateLimit-Remaining" => "lots"])
        logger = Test.TestLogger()
        Base.CoreLogging.with_logger(() -> enqueue!(bad, l, :GET, "/bar"), logger)
        enqueue!(f, l, :GET, "/bar")
        sleep(Millisecond(50))
        @test length(results) == 5
        @test any(r -> occursin("rate limit headers", r.message), logger.logs)
    end

    @testset "Retrying after 429" begin
        # Wait for a condition, without depending on how long compilation takes.
        function waitfor(cond; timeout=10)
            t = time()
            while !cond() && time() - t < timeout
                sleep(0.01)
            end
            return cond()
        end

        l = Limiter()
        statuses = [429, 200]
        calls = Tuple{Int, Float64}[]
        function job()
            status = popfirst!(statuses)
            push!(calls, (status, time()))
            body = status == 429 ? """{"retry_after": 0.2, "global": false}""" : "{}"
            return HTTP.Response(status, ["Content-Type" => "application/json"], body)
        end
        enqueue!(job, l, :POST, "/channels/1/messages")
        # The rate limited job is retried once the limit resets.
        @test waitfor(() -> length(calls) == 2)
        @test first.(calls) == [429, 200]
        @test 0.2 <= calls[2][2] - calls[1][2] < 0.9
        @test l.reset === nothing

        # A global 429 sets the global limit instead.
        statuses = [429, 200]
        empty!(calls)
        function global_job()
            status = popfirst!(statuses)
            push!(calls, (status, time()))
            body = status == 429 ? """{"retry_after": 0.2, "global": true}""" : "{}"
            headers = ["Content-Type" => "application/json", "X-RateLimit-Scope" => "global"]
            return HTTP.Response(status, headers, body)
        end
        enqueue!(global_job, l, :GET, "/users/@me")
        @test waitfor(() -> length(calls) == 2)
        @test first.(calls) == [429, 200]
        @test 0.2 <= calls[2][2] - calls[1][2] < 0.9
        @test l.reset !== nothing
        # The route's own bucket isn't marked as exhausted by a global limit.
        @test l.queues["GET /users/@me"].remaining === nothing
    end

    @testset "Headers" begin
        n = now(UTC)
        # The relative reset time is preferred.
        r = HTTP.Response(200, [
            "X-RateLimit-Reset" => "1470173023.123",
            "X-RateLimit-Reset-After" => "1.5",
        ])
        @test reset_time(r, n) == n + Millisecond(1500)
        # Fractional absolute reset times are parsed.
        r = HTTP.Response(200, ["X-RateLimit-Reset" => "1470173023.123"])
        @test reset_time(r, n) == unix2datetime(1470173023.123)
        @test reset_time(HTTP.Response(200), n) === nothing

        l = Limiter()
        q = JobQueue("GET /test", l)
        r = HTTP.Response(200, [
            "X-RateLimit-Remaining" => "3",
            "X-RateLimit-Reset-After" => "2",
            "X-RateLimit-Bucket" => "abcd1234",
        ])
        update_limits!(q, l, r)
        @test q.remaining == 3
        @test q.bucket == "abcd1234"
        @test q.reset > now(UTC)
    end

    @testset "parse_endpoint" begin
        # IDs are replaced, except for the major parameter.
        @test parse_endpoint("/users/1", :GET) == "GET /users/{id}"
        @test parse_endpoint("/channels/1", :GET) == "GET /channels/1"
        @test parse_endpoint("/guilds/1", :PATCH) == "PATCH /guilds/1"
        @test parse_endpoint("/webhooks/1", :GET) == "GET /webhooks/1"
        @test parse_endpoint("/users/@me/channels", :GET) == "GET /users/@me/channels"
        @test parse_endpoint("/guilds/1/members/2", :GET) == "GET /guilds/1/members/{id}"
        @test parse_endpoint("/guilds/1/members/2/roles/3", :PUT) ==
            "PUT /guilds/1/members/{id}/roles/{id}"

        # Different major parameters get different routes.
        @test parse_endpoint("/channels/1/messages", :GET) !=
            parse_endpoint("/channels/2/messages", :GET)

        # The method is part of the route, so deleting messages has its own limit.
        @test parse_endpoint("/channels/1/messages/1", :DELETE) ==
            "DELETE /channels/1/messages/{id}"
        @test parse_endpoint("/channels/1/messages/1", :GET) ==
            "GET /channels/1/messages/{id}"

        # Reactions share a route regardless of the emoji.
        @test parse_endpoint("/channels/1/messages/2/reactions/%F0%9F%91%8D/@me", :PUT) ==
            "PUT /channels/1/messages/{id}/reactions/{emoji}/@me"
        @test parse_endpoint("/channels/1/messages/2/reactions/name:3/4", :DELETE) ==
            "DELETE /channels/1/messages/{id}/reactions/{emoji}/{id}"

        # A webhook's token is part of its major parameter.
        @test parse_endpoint("/webhooks/1/abc", :POST) == "POST /webhooks/1/abc"
        @test parse_endpoint("/webhooks/1/abc/messages/2", :PATCH) ==
            "PATCH /webhooks/1/abc/messages/{id}"

        # Invites are identified by a non-numeric code.
        @test parse_endpoint("/invites/abcdef", :GET) == "GET /invites/{code}"

        # Query strings are ignored.
        @test parse_endpoint("/channels/1/messages?limit=5", :GET) == "GET /channels/1/messages"
    end
end
