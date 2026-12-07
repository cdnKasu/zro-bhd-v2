---@param event string
---@return fun(target: number)
function PackClientEvent(event, ...)
    local payload = msgpack.pack_args(...)
    local length = #payload

    return function(target)
        ---@diagnostic disable-next-line: param-type-mismatch
        TriggerClientEventInternal(event, target, payload, length)
    end
end

---@param event string
---@param sources number[]
function TriggerMultiClientEvent(event, sources, ...)
    if #sources == 0 then
        return
    end

    local triggerEvent = PackClientEvent(event, ...)

    for i = 1, #sources do
        triggerEvent(sources[i])
    end
end
