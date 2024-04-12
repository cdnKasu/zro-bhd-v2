local RequestModel = RequestModel
local HasModelLoaded = HasModelLoaded

local colorCodes = {
    ["red"] = "^1",
    ["green"] = "^2",
    ["yellow_orange"] = "^3",
    ["light_blue"] = "^5",
}

local loadingModels = {}

Modules["LoadModel"] = function (model, maxTime, shouldPrint)
    if not model then
        Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, "^7[^5Modules^7.^2LoadModel^7] - No Model Provided.")
        return false
    end

    local loadTime = 0

    -- If not maxTime then set max load time to 250ms.
    if not maxTime then
        maxTime = 250
    end

    -- If the maxTime < 5 then set it to 5 
    if maxTime < 5 then
        maxTime = 5
    end

    if shouldPrint then
        Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, string.format("^7[^5Modules^7.^2LoadModel^7] - Starting Loop To Load Model. Data:\n%s\n%s", "^3Model: ^4"..model, "^3maxTime: ^4"..maxTime))
    end

    -- Load The Model
    local loadingId = #loadingModels + 1

    loadingModels[loadingId] = true

    while loadingModels[loadingId] do
        RequestModel(model)
        Wait(1)

        -- Add Up Current Load Time (IF WE ARE PRINTING)
        loadTime = loadTime + 1

        -- Check if it's loaded
        if HasModelLoaded(model) then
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

                Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, string.format("^7[^5Modules^7.^2LoadModel^7] - ^2Loaded Model ^5(%s) in ^2%s%sms ^7/ ^5%sms", model, colorCode, loadTime, maxTime))
            end

            loadingModels[loadingId] = nil
            return true, loadTime
        end

        -- If it's not loaded, and has taken longer than required, let's print that and return false.
        if loadTime >= maxTime then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, string.format("^7[^5Modules^7.^2LoadModel^7] - ^1Failed to Load Model ^2(%s) ^1in %sms!", model, maxTime))

            -- Then return false.
            loadingModels[loadingId] = nil
            return false, loadTime
        end
    end
end