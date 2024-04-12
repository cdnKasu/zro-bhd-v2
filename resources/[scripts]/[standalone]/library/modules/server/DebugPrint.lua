---@diagnostic disable-next-line: duplicate-set-field
Modules["DebugPrint"] = function(resourceName, line, toLog)
    -- print("~g["..resourceName.."]^0 - ^3["..Types[type] or type.."]^0 - "..toLog)
    print("^2["..resourceName.."]^7 | ^2["..line.."] ^7| ^4"..toLog)
end