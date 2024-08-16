Modules["ConvertToMPH"] = function(speedNum)
    if type(speedNum) ~= "number" then
        return false, "NOT_A_NUMBER"
    end

    return math.floor(speedNum * 2.2369 + 0.5)
end exports("ConvertToMPH", Modules["ConvertToMPH"])