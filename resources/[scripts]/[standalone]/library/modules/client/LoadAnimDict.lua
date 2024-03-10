Modules["LoadAnimDict"] = function (dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(5)
        if HasAnimDictLoaded(dict) then
            return true
        end
    end
end