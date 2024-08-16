Modules["JSON.Parse"] = function(data, debugPrint)
    if not data then
        if debugPrint then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline,
                ("^7[^JSON^7:^2Parse^7] - [^5Debug^7] - ^1 ERROR: (%s)."):format("NO_DATA_PROVIDED")
            )
        end

        return false, "NO_DATA_PROVIDED"
    end

    local typ = type(data)
    if typ ~= "string" then
        if debugPrint then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline,
                ("^7[^JSON^7:^2Parse^7] - [^5Debug^7] - ^1 ERROR: (%s)."):format("INVALID_TYPE", typ)
            )
        end
        return false, "INVALID_TYPE"
    end

    local result

    for key, value in ipairs(data) do
        -- prepare json key-value pairs and save them in separate table
        table.insert(result, string.format("\"%s\":%s", key, value))
    end

    return true, result
end

Modules["JSON.SQL.Convert"] = function (string, debug)
    if not string then
        if debug then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline,
                ("^7[^JSON.SQL^7:^2Convert^7] - [^5Debug^7] - ^1 ERROR: (%s)."):format("NO_DATA_PROVIDED", typ)
            )
        end
        return false, "NO_DATA_PROVIDED"
    end

    if type(string) ~= "string" then
        if debug then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline,
                ("^7[^JSON.SQL^7:^2Convert^7] - [^5Debug^7] - ^1 ERROR: (%s)."):format("NOT_A_STRING", typ)
            )
        end
        return false, "NOT_A_STRING"
    end

    local _return = string:gsub("\\(.)", "%1")

    return (_return and _return) or false
end