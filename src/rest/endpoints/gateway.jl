export get_gateway,
    get_gateway_bot

"""
    get_gateway(c::Client) -> Dict{Symbol, Any}

Get the URL of the gateway.
"""
@endpoint(Dict{Symbol, Any}, GET, get_gateway(),
    "/gateway")

"""
    get_gateway_bot(c::Client) -> Dict{Symbol, Any}

Get the URL of the gateway, the recommended number of shards, and the session start
limit of the bot.
"""
@endpoint(Dict{Symbol, Any}, GET, get_gateway_bot(),
    "/gateway/bot")
