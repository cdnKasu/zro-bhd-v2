Modules["DebugPrint"] = function(resourceName, line, toLog)
    -- print("~g["..resourceName.."]^0 - ^3["..Types[type] or type.."]^0 - "..toLog)
    local line = line and line or "Couldn't Fetch Line"
    print("^7[^5"..resourceName.."^7] [^5"..line.."^7] | ^4"..toLog)
end exports("DebugPrint", Modules["DebugPrint"])