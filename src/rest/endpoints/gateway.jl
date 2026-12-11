export get_gateway,
    get_gateway_bot

"""
    get_gateway(c::Client) -> Dict{Symbol, Any}

Get the URL of the gateway.
"""
function get_gateway(c::Client)
    return Response{Dict{Symbol, Any}}(c, :GET, "/gateway")
end

"""
    get_gateway_bot(c::Client) -> Dict{Symbol, Any}

Get the URL of the gateway, the recommended number of shards, and the session start
limit of the bot.
"""
function get_gateway_bot(c::Client)
    return Response{Dict{Symbol, Any}}(c, :GET, "/gateway/bot")
end
