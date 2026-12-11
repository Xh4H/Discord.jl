# REST rate limiting. See https://discord.com/developers/docs/topics/rate-limits.
#
# Each route (method + path, keeping the "major" parameter: channel, guild or webhook ID)
# gets a queue whose jobs run one at a time, waiting whenever the route's bucket or the
# global limit is exhausted. A job is a function that makes one HTTP request and returns
# the response (or nothing if the request itself failed).

# Major parameters: limits are computed per channel, guild or webhook (and webhook token).
const MAJOR_PARAM_REGEX = r"^/(channels|guilds|webhooks)/(\d+)(/[^/]+)?"
const ID_SEGMENT_REGEX = r"/\d+(?=/|$)"
const REACTION_REGEX = r"/reactions/[^/]+"

# Discord allows 50 requests per second; stay slightly below that.
const GLOBAL_LIMIT = 45
const GLOBAL_WINDOW = 1.0

# Seconds a queue may sit idle before it's removed. Some routes are used once (e.g. each
# interaction has its own token), so idle queues and their tasks must not pile up.
const QUEUE_IDLE = Ref(60.0)

# Interaction responses don't count towards the global limit.
exempt_from_global(route::AbstractString) = startswith(route, "POST /interactions/")

# A rate limited job queue for one route.
mutable struct JobQueue
    remaining::Nullable{Int}
    reset::Nullable{DateTime}  # UTC.
    bucket::Nullable{String}   # Discord's bucket ID, for debugging.
    jobs::Channel{Function}    # These functions must return an HTTP response, or nothing.
    last_used::Float64         # When the last job finished, from time().
    check_pending::Bool        # Whether an idle check is scheduled (at most one is).

    function JobQueue(route::AbstractString, limiter)
        q = new(nothing, nothing, nothing, Channel{Function}(Inf), time(), false)
        errormonitor(@async run_jobs(q, route, limiter))
        return q
    end
end

# A rate limiter for all routes.
mutable struct Limiter
    reset::Nullable{DateTime}  # Global limit from a 429, in UTC.
    sent::Vector{Float64}      # Times of recent requests, for the global limit.
    glock::ReentrantLock       # Guards sent.
    queues::Dict{String, JobQueue}
    lock::ReentrantLock        # Guards queues.

    Limiter() = new(nothing, Float64[], ReentrantLock(), Dict(), ReentrantLock())
end

# Schedule a job.
function enqueue!(f::Function, l::Limiter, method::Symbol, endpoint::AbstractString)
    route = parse_endpoint(endpoint, method)
    # Put the job while holding the lock, so that the queue can't retire in between.
    lock(l.lock) do
        q = get!(() -> JobQueue(route, l), l.queues, route)
        put!(q.jobs, f)
    end
end

# A job that only checks whether its queue has been idle long enough to be removed.
idle_check() = nothing

# Schedule an idle check, unless one is already scheduled.
function schedule_idle_check(q::JobQueue, delay::Real=QUEUE_IDLE[])
    q.check_pending && return
    q.check_pending = true
    Timer(delay) do _
        try
            put!(q.jobs, idle_check)
        catch
            # The queue was already removed.
        end
    end
    return
end

# Remove a queue if it has no jobs, hasn't been used for a while and its bucket has reset.
# Returns whether it was removed.
function retire!(q::JobQueue, route::AbstractString, l::Limiter)
    return lock(l.lock) do
        isready(q.jobs) && return false
        time() - q.last_used < QUEUE_IDLE[] && return false
        q.reset !== nothing && now(UTC) < q.reset && return false
        get(l.queues, route, nothing) === q && delete!(l.queues, route)
        close(q.jobs)
        return true
    end
end

# Run the jobs of a queue, one at a time and in order, until it's idle for long enough.
function run_jobs(q::JobQueue, route::AbstractString, l::Limiter)
    schedule_idle_check(q)
    for f in q.jobs
        if f === idle_check
            q.check_pending = false
            retire!(q, route, l) && return
            # Busy, recently used or still limited: check again later.
            schedule_idle_check(q, max(1.0, QUEUE_IDLE[] - (time() - q.last_used)))
            continue
        end
        while true
            wait_limits(q, route, l)
            r = try
                # The queue's task may be older than the job's function.
                Base.invokelatest(f)
            catch e
                @error "Rate limited job threw an exception" route exception=(e, catch_backtrace())
                nothing
            end
            r === nothing && break  # The request itself failed: nothing to update.
            try
                update_limits!(q, l, r)
            catch e
                # Odd headers must not stop the queue: its later jobs would never run.
                @error "Reading rate limit headers failed" route exception=(e, catch_backtrace())
                if r.status == 429
                    # Rate limited for an unknown time: try again in a second.
                    q.remaining = 0
                    q.reset = now(UTC) + Second(1)
                end
            end
            r.status == 429 || break
            # Rate limited: run the same job again once the limit resets.
            @debug "Rate limited" route bucket=q.bucket reset=q.reset global_reset=l.reset
        end
        q.last_used = time()
        schedule_idle_check(q)
    end
end

# Wait for the global limit and the queue's bucket, if they're exhausted.
function wait_limits(q::JobQueue, route::AbstractString, l::Limiter)
    n = now(UTC)
    if l.reset !== nothing && n < l.reset
        delay = l.reset - n
        @debug "Waiting for global rate limit" route sleep=delay
        sleep(delay)
    end

    n = now(UTC)
    if q.remaining == 0 && q.reset !== nothing && n < q.reset
        delay = q.reset - n
        @debug "Waiting for rate limit" route bucket=q.bucket sleep=delay
        sleep(delay)
    end

    # Proactive global limit.
    exempt_from_global(route) && return
    lock(l.glock) do
        t = time()
        filter!(s -> t - s < GLOBAL_WINDOW, l.sent)
        if length(l.sent) >= GLOBAL_LIMIT
            sleep(GLOBAL_WINDOW - (t - first(l.sent)))
            popfirst!(l.sent)
        end
        push!(l.sent, time())
    end
end

# Update the limits of a queue (and maybe the global limit) from a response.
function update_limits!(q::JobQueue, l::Limiter, r)
    n = now(UTC)

    bucket = HTTP.header(r, "X-RateLimit-Bucket")
    isempty(bucket) || (q.bucket = bucket)
    rem = HTTP.header(r, "X-RateLimit-Remaining")
    isempty(rem) || (q.remaining = parse(Int, rem))
    reset = reset_time(r, n)
    reset === nothing || (q.reset = reset)

    r.status == 429 || return

    body = try
        JSON.parse(bodytext(r))
    catch
        Dict()
    end
    retry_after = get(body, "retry_after", nothing)
    if retry_after === nothing
        header = HTTP.header(r, "Retry-After")
        retry_after = isempty(header) ? 1.0 : parse(Float64, header)
    end
    until = n + Millisecond(ceil(Int, 1000 * retry_after))

    is_global = get(body, "global", false) === true ||
        lowercase(HTTP.header(r, "X-RateLimit-Global")) == "true" ||
        HTTP.header(r, "X-RateLimit-Scope") == "global"
    if is_global
        l.reset = until
    else
        q.remaining = 0
        q.reset = until
    end
end

# Compute when a bucket resets from the response headers, if they say.
function reset_time(r, n::DateTime=now(UTC))
    # Prefer the relative value: it doesn't depend on our clock being correct.
    after = HTTP.header(r, "X-RateLimit-Reset-After")
    isempty(after) || return n + Millisecond(ceil(Int, 1000 * parse(Float64, after)))
    reset = HTTP.header(r, "X-RateLimit-Reset")
    isempty(reset) || return unix2datetime(parse(Float64, reset))
    return nothing
end

"""
    parse_endpoint(endpoint::AbstractString, method::Symbol) -> String

Get the rate limit route of a request: the method and path, with IDs other than the major
parameter (channel, guild or webhook ID, plus webhook token) replaced by placeholders.
"""
function parse_endpoint(endpoint::AbstractString, method::Symbol)
    path = first(split(endpoint, '?'))
    m = match(MAJOR_PARAM_REGEX, path)
    major, rest = if m === nothing
        "", path
    else
        # Keep a webhook's token, which is part of its major parameter.
        keep = m.captures[1] == "webhooks" && m.captures[3] !== nothing &&
            !occursin(r"^/\d+$", m.captures[3])
        n = keep ? length(m.match) : length("/$(m.captures[1])/$(m.captures[2])")
        path[1:n], path[n+1:end]
    end
    rest = replace(rest, REACTION_REGEX => "/reactions/{emoji}")
    rest = replace(rest, ID_SEGMENT_REGEX => "/{id}")
    if startswith(rest, "/invites/")
        rest = "/invites/{code}"
    end
    return "$method $major$rest"
end
