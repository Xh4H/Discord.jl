# Building REST requests (audit log reasons, uploads, query strings) and parsing responses,
# without a connection.
@testset "Requests" begin
    c = Client("token")
    args(method, endpoint; kwargs...) = Discord.request_args(c, method, endpoint; kwargs...)
    # Split a multipart body into its parts: name => (headers, content).
    function parts(headers, body)
        boundary = match(r"boundary=(.+)$", headers["Content-Type"]).captures[1]
        out = Dict{String, Tuple{String, String}}()
        for chunk in split(String(copy(body)), "--$boundary")[2:end-1]
            head, content = split(strip(chunk, ['\r', '\n']), r"\r?\n\r?\n"; limit=2)
            name = match(r"name=\"([^\"]+)\"", head).captures[1]
            out[name] = (head, content)
        end
        return out
    end
    jsonof(s) = JSON.parse(s; dicttype=Dict{Symbol, Any})

    @testset "Audit log reasons" begin
        # From the keywords of a request without a body, or from its body.
        a = args(:DELETE, "/channels/1"; reason="spam & ü")
        @test a[2] == "https://discord.com/api/v10/channels/1"
        @test a[3]["X-Audit-Log-Reason"] == "spam%20%26%20%C3%BC"
        a = args(:PATCH, "/channels/1"; body=Dict(:name => "x", :reason => "rename"))
        @test a[3]["X-Audit-Log-Reason"] == "rename"
        @test jsonof(a[4]) == Dict(:name => "x")
        @test !haskey(args(:DELETE, "/channels/1")[3], "X-Audit-Log-Reason")
        # Requests with a body but no parameters send an empty JSON object; others send none.
        @test args(:PUT, "/channels/1/pins/2")[4] == "{}"
        @test args(:PUT, "/channels/1/pins/2"; body=(; reason="r"))[4] == "{}"
        @test length(args(:GET, "/channels/1")) == 3
    end

    @testset "Query strings and dates" begin
        a = args(:GET, "/x"; sku_ids=[1, 2], before=DateTime(2026, 1, 2), limit=5, after=nothing)
        q = HTTP.queryparams(HTTP.URI(a[2]))
        @test q == Dict("sku_ids" => "1,2", "before" => "2026-01-02T00:00:00.000Z", "limit" => "5")
        # Dates in bodies are sent in UTC, in nested values too.
        a = args(:POST, "/x"; body=Dict(:start => DateTime(2026, 1, 2, 3), :rule => Dict(:end => DateTime(2026, 2, 1))))
        @test jsonof(a[4]) == Dict(:start => "2026-01-02T03:00:00.000Z", :rule => Dict(:end => "2026-02-01T00:00:00.000Z"))
    end

    @testset "Uploads" begin
        path = tempname() * ".png"
        write(path, UInt8[0x89, 0x50, 0x4e, 0x47])
        a = args(:POST, "/channels/1/messages"; body=(
            content="hi", files=[path, "notes.txt" => "some text"],
            attachments=[Dict(:id => 1, :description => "Notes")],
        ))
        @test startswith(a[3]["Content-Type"], "multipart/form-data; boundary=")
        @test a[4] isa Vector{UInt8}
        p = parts(a[3], a[4])
        @test sort(collect(keys(p))) == ["files[0]", "files[1]", "payload_json"]
        payload = jsonof(p["payload_json"][2])
        @test payload[:content] == "hi"
        @test !haskey(payload, :files)
        # Each file has an attachment; the given description is kept.
        @test payload[:attachments] == [
            Dict(:id => 1, :description => "Notes", :filename => "notes.txt"),
            Dict(:id => 0, :filename => basename(path)),
        ]
        @test occursin("filename=\"$(basename(path))\"", p["files[0]"][1])
        @test occursin("Content-Type: image/png", p["files[0]"][1])
        @test p["files[1]"][2] == "some text"

        # Interaction responses list attachments in their data, forum posts in their message.
        a = args(:POST, "/interactions/1/t/callback"; body=Dict(
            :type => 4, :data => Dict(:content => "x"), :files => "a.txt" => "a",
        ))
        payload = jsonof(parts(a[3], a[4])["payload_json"][2])
        @test payload[:data][:attachments] == [Dict(:id => 0, :filename => "a.txt")]
        @test !haskey(payload, :attachments)
        a = args(:POST, "/channels/1/threads"; body=Dict(
            :name => "post", :message => Dict(:content => "x"), :files => ["a.txt" => UInt8[0x61]],
        ))
        payload = jsonof(parts(a[3], a[4])["payload_json"][2])
        @test payload[:message][:attachments] == [Dict(:id => 0, :filename => "a.txt")]

        # The old way, with an open file, still works.
        a = open(path) do io
            args(:POST, "/channels/1/messages"; body=Dict(:file => io))
        end
        @test haskey(parts(a[3], a[4]), "files[0]")
        @test_throws ArgumentError args(:POST, "/x"; body=Dict(:files => "/does/not/exist.png"))

        @test data_uri(path) == "data:image/png;base64,iVBORw=="
        @test data_uri(IOBuffer("ab"), "audio/ogg") == "data:audio/ogg;base64,YWI="
        rm(path)
    end

    @testset "Responses" begin
        resp(body; type="application/json") = HTTP.Response(200, ["Content-Type" => type]; body=body)
        r = Response{Vector{User}}(c, resp("""{"users": [{"id": "1", "username": "a", "discriminator": "0"}]}"""); unwrap=:users)
        @test r.ok
        @test only(r.val).id == 1
        r = Response{Permissions}(c, resp("""{"permissions": "2048"}"""); unwrap=:permissions)
        @test r.val == 2048
        r = Response{Dict{Snowflake, Int}}(c, resp("""{"613425648685547541": 1337}"""))
        @test r.val == Dict(613425648685547541 => 1337)
        r = Response{Vector{Snowflake}}(c, resp("user_id\n1\n2\n"; type="text/csv"))
        @test r.val == [1, 2]
        r = Response{ThreadList}(c, resp("""{"threads": [], "members": [], "has_more": false}"""))
        @test r.val.has_more === false
        r = Response{PinnedMessages}(c, resp("""{"items": [{"pinned_at": "2026-01-02T00:00:00+00:00", "message": {"id": "1", "channel_id": "2"}}], "has_more": true}"""))
        @test only(r.val.items).message.id == 1
        @test only(r.val.items).pinned_at == DateTime(2026, 1, 2)
    end

    @testset "Replies" begin
        m = Message(Dict{Symbol, Any}(:id => "5", :channel_id => "6"))
        @test Discord.replyto(m, true) == (; message_reference=Dict(
            :message_id => "5", :fail_if_not_exists => false,
        ))
        @test Discord.replyto(m, false) == (;)
    end

    @testset "Emojis in URLs" begin
        @test encode_emoji("🔥") == "%F0%9F%94%A5"
        @test encode_emoji(Emoji(; id=nothing, name="🔥")) == "%F0%9F%94%A5"
        @test encode_emoji(Emoji(; id=123, name="julia")) == "julia%3A123"
    end
end
