Modules["TrimTrailingDecimal"] = function(num)
    local str = tostring(num)
    local trimmedStr = string.gsub(str, "%.0+$", "")
    return tonumber(trimmedStr)
end