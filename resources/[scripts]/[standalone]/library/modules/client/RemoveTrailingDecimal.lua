Modules["TrimTrailingDecimal"] = function(num)
    return tonumber(string.gsub(tostring(num), "%.0+$", ""))
end