Modules["ConvertToMPH"] = function(speedNum)
    local validType = type(speedNum) ~= "number" and false or true

    if not validType then
        return false, "NOT_A_NUMBER"
    end

    return math.floor(speedNum * 2.2369 + 0.5)
end