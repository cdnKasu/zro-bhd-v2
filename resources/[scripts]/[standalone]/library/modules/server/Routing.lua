-- Natives
local SetPlayerRoutingBucket = SetPlayerRoutingBucket
local GetPlayerRoutingBucket = GetPlayerRoutingBucket

-- Dynamic Variables
local Routes = {}
local PlayersInRoutes = {}

-- Functions
local function RandomBucket()
    math.randomseed(os.time())
    return math.random()
end

Modules["Routing.Player.Set"] = function(plySource, bucketNum, duplicateOkay, debugPrint)
    if debugPrint then
        if type(plySource) == "table" then
            Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline,
                ("^7[^5Modules^7.^5Routing^7.^5Player^7:^2Set^7] - [^5Debug^7] - ^5Type (Source): %s | Source: (%s) | New Bucket Num: (%s)."):format(type(plySource), plySource, bucketNum)
            )
        end
    end

    if not bucketNum then
        bucketNum = RandomBucket()
    end

    if Routes[bucketNum] and not duplicateOkay then
        while Routes[bucketNum] do
            Wait(5)
            bucketNum = RandomBucket()
        end
    end

    if not Routes[bucketNum] then
        Routes[bucketNum] = {}
    end

    local curBucket = GetPlayerRoutingBucket(plySource)
    SetPlayerRoutingBucket(plySource, bucketNum)
    local newBucket = GetPlayerRoutingBucket(plySource)

    -- if curBucket == newBucket then
    --     Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, ("^7[^5Modules^7.^5Routing^7.^5Player^7.^2Set^7] - [^1Error^7] - ^5Set Player (%s) Routing Bucket (%s) From (%s)."):format(plySource, bucketNum, curBucket))
    --     if not newBucket == 0 then Routes[bucketNum] = nil end
    --     return false
    -- end

    if debugPrint then
        Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, ("^7[^5Modules^7.^5Routing^7.^5Player^7.^2Set^7] - Set Player (%s) Routing Bucket (%s) From (%s)."):format(plySource, bucketNum, curBucket))
    end

    Routes[bucketNum].sources = {}
    Routes[bucketNum].sources[plySource] = true

    PlayersInRoutes[plySource] = {
        id = bucketNum,
    }

    return true, bucketNum
end

Modules["Routing.Player.Reset"] = function(plySource, debugPrint)
    local isInBucket = PlayersInRoutes[plySource]

    if isInBucket then
        -- Remove From Bucket Table
        local bucketId = isInBucket.id
        if Routes[bucketId] then
            local playersInBucket = Routes[bucketId].sources
            if #playersInBucket == 1 then
                Routes[bucketId] = nil
            else
                for k, _ in pairs(Routes[bucketId].sources) do
                    if k == plySource then
                        Routes[bucketId].sources[k] = nil
                        break
                    end
                end
            end
        end
    end

    local curBucket = GetPlayerRoutingBucket(plySource)
    -- Reset Bucket to 0
    SetPlayerRoutingBucket(plySource, 0)

    if debugPrint then
        Modules["DebugPrint"](_resourceName, debug.getinfo(1, "l").currentline, ("^7[^5Modules^7.^5Routing^7.^5Player^7.^2Reset^7] - Set Player (%s) Routing Bucket (%s) From (%s)."):format(plySource, 0, curBucket))
    end

    return true, "REMOVED_FROM_BUCKET"
end

AddEventHandler("onPlayerDropped", function (source)
    PlayersInRoutes[source] = nil
end)