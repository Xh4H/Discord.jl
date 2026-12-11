# A dictionary whose entries expire a fixed period after they were last set or touched.
# Expired entries are invisible to every read. They're purged when read, and all at once
# whenever the dictionary has doubled in size since the last purge, so that entries nobody
# reads again (most cached messages) don't pile up.
struct TTL{K, V} <: AbstractDict{K, V}
    dict::Dict{K, Tuple{V, DateTime}}
    ttl::Period
    purge_at::Base.RefValue{Int}  # Size at which to purge next.
end

const TTL_MIN_PURGE = 64

TTL{K, V}(ttl::Period) where {K, V} = TTL{K, V}(Dict{K, Tuple{V, DateTime}}(), ttl, Ref(TTL_MIN_PURGE))

expiry(t::TTL) = now(UTC) + t.ttl
islive(entry::Tuple, n::DateTime=now(UTC)) = entry[2] > n

# Remove every expired entry.
function purge!(t::TTL)
    n = now(UTC)
    filter!(p -> islive(p.second, n), t.dict)
    t.purge_at[] = max(TTL_MIN_PURGE, 2 * length(t.dict))
    return t
end

function Base.haskey(t::TTL, key)
    entry = get(t.dict, key, nothing)
    entry === nothing && return false
    islive(entry) && return true
    delete!(t.dict, key)
    return false
end

function Base.get(t::TTL, key, default)
    return haskey(t, key) ? t.dict[key][1] : default
end

function Base.get(f::Base.Callable, t::TTL, key)
    return haskey(t, key) ? t.dict[key][1] : f()
end

function Base.getindex(t::TTL, key)
    haskey(t, key) || throw(KeyError(key))
    return t.dict[key][1]
end

function Base.setindex!(t::TTL{K, V}, value, key) where {K, V}
    t.dict[key] = (convert(V, value), expiry(t))
    length(t.dict) >= t.purge_at[] && purge!(t)
    return t
end

function Base.get!(t::TTL, key, default)
    haskey(t, key) && return t[key]
    t[key] = default
    return t[key]
end

function Base.pop!(t::TTL, key)
    value = t[key]
    delete!(t.dict, key)
    return value
end

function Base.pop!(t::TTL, key, default)
    haskey(t, key) || return default
    return pop!(t, key)
end

Base.delete!(t::TTL, key) = (delete!(t.dict, key); t)
Base.empty!(t::TTL) = (empty!(t.dict); t)
Base.length(t::TTL) = length(purge!(t).dict)

# Reset the expiry time of an entry, if it is still live.
function Base.touch(t::TTL, key)
    haskey(t, key) && (t.dict[key] = (t.dict[key][1], expiry(t)))
    return t
end

# Iterate over a snapshot of the live entries.
function Base.iterate(t::TTL{K, V}) where {K, V}
    n = now(UTC)
    ps = Pair{K, V}[k => e[1] for (k, e) in t.dict if islive(e, n)]
    return iterate(t, (ps, 1))
end

function Base.iterate(::TTL, (ps, i)::Tuple{Vector, Int})
    return i > length(ps) ? nothing : (ps[i], (ps, i + 1))
end
