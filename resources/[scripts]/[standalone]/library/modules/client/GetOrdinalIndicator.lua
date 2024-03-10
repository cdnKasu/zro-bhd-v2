Modules["GetOrdinalIndicator"] = function(num)
    local lastDigit = num % 10
    if lastDigit == 1 and num ~= 11 then
        return "st"
    elseif lastDigit == 2 and num ~= 12 then
        return "nd"
    elseif lastDigit == 3 and num ~= 13 then
        return "rd"
    else
        return "th"
    end
end