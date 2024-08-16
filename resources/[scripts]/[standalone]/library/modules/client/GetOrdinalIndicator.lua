Modules["GetOrdinalIndicator"] = function(num)
    if num % 100 == 11 or num % 100 == 12 or num % 100 == 13 then
        return "th"
    else
        local lastDigit = num % 10
        if lastDigit == 1 then
            return "st"
        elseif lastDigit == 2 then
            return "nd"
        elseif lastDigit == 3 then
            return "rd"
        else
            return "th"
        end
    end
end exports("GetOrdinalIndicator", Modules["GetOrdinalIndicator"])