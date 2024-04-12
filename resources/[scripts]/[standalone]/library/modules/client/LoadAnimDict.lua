local HasAnimDictLoaded = HasAnimDictLoaded
local RequestAnimDict = RequestAnimDict

local colorCodes = {
    ["red"] = "^1",
    ["green"] = "^2",
    ["yellow_orange"] = "^3",
    ["light_blue"] = "^5",
}

local loadingAnimations = {}

Modules["LoadAnimDict"] = function (dict, maxTime, shouldPrint)
    if not dict then
        Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, "^7[^5Modules^7.^2LoadAnimDict^7] - No Model Provided.")
        return false
    end

    local loadTime = 0

    -- If not maxTime then set max load time to 250ms.
    if not maxTime then
        maxTime = 250
    end

    if maxTime < 5 then
        maxTime = 5
    end

    local loadingId = #loadingAnimations + 1

    loadingAnimations[loadingId] = true

    -- Load The Dictionary
    while loadingAnimations[loadingId] do
        RequestAnimDict(dict)
        Wait(1)

        -- Add Up Current Load Time (IF WE ARE PRINTING)
        loadTime = loadTime + 1

        -- Check if it's loaded
        if HasAnimDictLoaded(dict) then
            -- If we want a print, then let's print it.
            if shouldPrint then
                local colorCode = colorCodes["green"]

                if (loadTime / 2) > maxTime then
                    -- This means it took over half of the maxTime to load the model, so we are going to assign a yellow tag to the loadTime.
                    colorCode = colorCodes["yellow_orange"]
                elseif (loadTime / 1.5) > maxTime then
                    -- This means is took 75% of the max time, so we are going to assign a red tag to the loadTime.
                    colorCode = colorCodes["red"]
                end

                Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, string.format("^7[^5Modules^7.^2LoadAnimDict^7] - ^2Loaded Animation Dictionary ^5(%s) in ^2%s%sms ^7/ ^5%sms", dict, colorCode, loadTime, maxTime))
            end

            loadingAnimations[loadingId] = nil
            return true, loadTime
        end

        -- If it's not loaded, and has taken longer than required, let's print that and return false.
        if loadTime >= maxTime then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, string.format("^7[^5Modules^7.^2LoadAnimDict^7] - ^1Failed to Load Animation Dictionary ^2(%s) ^1in %sms!", dict, maxTime))

            loadingAnimations[loadingId] = nil
            -- Then return false.
            return false, loadTime
        end
    end
end