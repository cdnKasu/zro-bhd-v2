-- Natives
local GetPlayerPed = GetPlayerPed
local SetEntityCoords = SetEntityCoords
local SetEntityHeading = SetEntityHeading

-- Variables
local _resourceName = GetCurrentResourceName()
local library = exports['library']:LoadModule({"DebugPrint", "Routing.Player.Set", "Routing.Player.Reset"}, false, function (errMsg)
    print("`library` encountered an issue: "..errMsg)
end)
local QBCore = exports['zro-core']:GetCoreObject()
local ox_inventory = exports.ox_inventory

-- Dynamic Variables
local activeApartments = {}
local apartmentHighestId = 0
local PlayerApartments = {}
local _apartmentsCached = false
local createdAptCooldowns = {}

-- Functions
local function ClearCooldowns(time)
    for k, v in pairs(createdAptCooldowns) do
        if v.active then
            if not v.time then
                table.remove(createdAptCooldowns, k)
            end

            if v.time and v.time - Config.AptCreateCooldown >= time then
                table.remove(createdAptCooldowns, k)
            end
        else
            table.remove(createdAptCooldowns, k)
        end
    end
end

local function CreateNewApartment(source, aptType, reason)
    -- Validate Source
    if not source then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1Source is invalid!")
        return false
    end

    if createdAptCooldowns[source] then
        if createdAptCooldowns[source].active and not createdAptCooldowns[source].time - Config.AptCreateCooldown >= os.time() then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^2CreateNewApartment^7] - ^1Already Created An Apartment Less Than ^5%s^2 Seconds Ago!"):format(tostring(Config.AptCreateCooldown)))
            return false, "Already Created An Apartment Recently"
        end
    end

    -- Get Player
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1GetPlayer Was Unsuccessful!")
        return false
    end

    -- Get Player Data
    local PlayerData = Player.PlayerData
    if not PlayerData then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1PlayerData Is Invalid!")
        return false
    end

    -- Set Default Type to Standard
    if not aptType or not Shared.ApartmentTypes[aptType] then
        aptType = "standard"
    end

    -- Set Default Reason to "NO_REASON"
    if not reason then
        reason = "NO_REASON"
    else
        print("creating apt for reason: "..reason)
    end

    local aptId = apartmentHighestId + 1

    -- Start Creating A New Apartment
    local newApt = {
        id = aptId,
        type = aptType,
        name = ("apt-%s-%s"):format(aptType, aptId),
        owner = PlayerData.citizenid,
    }

    apartmentHighestId = newApt.id

    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^4CreateNewApartment^7] - ^5Created New Apartment:\n^2ID: ^5%s\n^2Type: ^5%s\n^2Name: ^5%s\n^2Owner: ^5%s"):format(newApt.id, newApt.type, newApt.name, newApt.owner))
    end

    -- Update SQL
    MySQL.insert('INSERT INTO `apartments` (id, name, type, owner) VALUES (?, ?, ?, ?)', {
        newApt.id, newApt.name, newApt.type, newApt.owner
    }, function(id)
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^4CreateNewApartment^7] - ^Inserted Apartment (%s) Into SQL!"):format(newApt.id))
        end
    end)

    local curApartments = PlayerApartments[tostring(PlayerData.citizenid)]

    if curApartments then
        PlayerApartments[tostring(PlayerData.citizenid)][#PlayerApartments[tostring(PlayerData.citizenid)]+1] = newApt
    else
        PlayerApartments[tostring(PlayerData.citizenid)] = {}
        PlayerApartments[tostring(PlayerData.citizenid)][#PlayerApartments[tostring(PlayerData.citizenid)]+1] = newApt
    end

    createdAptCooldowns[source] = {active = true, time = os.time}

    CharacterSelected(source, PlayerData.citizenid)

    return true, newApt
end exports("CreateNewApartment", CreateNewApartment)


local function CacheApartments(forced)
    if not _apartmentsCached or forced then
        local allApartments = MySQL.query.await('SELECT * FROM `apartments`')
        if allApartments then
            print("Fetched All Apartments:")
            print(json.encode(allApartments))

            for k, apartment in pairs(allApartments) do
                -- local key = tostring(apartment.owner) or ("invalid_"..#PlayerApartments+1)
                if not PlayerApartments[tostring(apartment.owner)] then
                    PlayerApartments[tostring(apartment.owner)] = {}
                end

                local num = #PlayerApartments[tostring(apartment.owner)] + 1

                PlayerApartments[tostring(apartment.owner)][num] = apartment

                if Shared.Debug then
                    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
                        "^7[^4onResourceStart^7] - ^2Cached Apartment^7: (^2Id^7:^5 %s ^7 | ^2Owner^7:^5 %s ^7| ^2Name^7:^5 %s ^7| ^2Type^7:^5 %s^7)"):format(
                        apartment.id, apartment.owner, apartment.name, apartment.type
                    ))
                end
            end
        end

        _apartmentsCached = true
    end
end

-- Get All Apartments Player Owns, Return Them, If A Player doesn't own an apartment, create a new one.
function CharacterSelected(plySource, citizenId, isFirstSpawn)
    if not plySource or not citizenId then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^CharacterSelected^7] - ^2Syncing Data Failed:^7\n^2plySource: ^5%s\n^2Citizen Id: ^5%s"):format(plySource and plySource or "^2Invalid^7", citizenId and citizenId or "^2Invalid^7"))
        return
    end

    -- Fetch Player's Apartment(s)
    local aptQuery = PlayerApartments[tostring(citizenId)] or {}

    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^4onResourceStart^7] - ^5Fetched Apartment for SID ("..tostring(citizenId)..")!:\n", json.encode(aptQuery))
    end

    -- Get number of apartments and the main apartment.
    local numApartments = #aptQuery
    local plyApartment = aptQuery[1]

    print("0 - aptQuery\n"..json.encode(aptQuery))
    print("1 - plyApartment\n"..json.encode(plyApartment))

    -- If Player Doesn't Own An Apartment Then We Create One
    if not plyApartment then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^4onResourceStart^7] - ^5Player Doesn't Have Apartment, We Will Create One!")
        end

        -- Create the new apartment
        local success, newApt = CreateNewApartment(plySource, "standard", "BASE_APARTMENT")
        if not success then
            return
        end

        -- Set plyApartment and the numApartments to respective values
        numApartments = 1
        plyApartment = newApt
    end

    if numApartments > 1 then
        -- Loop through all apartments
        for _, apartment in pairs(aptQuery) do
            -- Set up stashes
            ox_inventory:RegisterStash(
                ("apt_%s_%s_%s"):format(apartment.type, citizenId, apartment.id),
                'Apartment Storage (%s)',
                Shared.ApartmentTypes[apartment.type].stash.slots,
                Shared.ApartmentTypes[apartment.type].stash.weight,
                citizenId
            )
        end
    else
        if plyApartment then
            -- Register Stash
            ox_inventory:RegisterStash(
                ("apt_%s_%s_%s"):format(plyApartment.type, citizenId, plyApartment.id),
                'Apartment Storage',
                Shared.ApartmentTypes[plyApartment.type].stash.slots,
                Shared.ApartmentTypes[plyApartment.type].stash.weight,
                citizenId
            )
        end
    end

    -- Print Our Data IF Shared.Debug
    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^4onResourceStart^7] - ^5Registered Apartment Stash%s For Player (%s)!"):format(numApartments > 1 and "es" or "", citizenId))
    end

    -- Send The Apartment(s) to the client
    TriggerClientEvent("zro-apt:client:setApartments", plySource, PlayerApartments[tostring(citizenId)])
    -- lets do a client callback and send some data to the client with the apartments they can use.
    return true, "SYNCED"
end

local function GetPlayerOwnedApartmentById(citizenId, aptId)
    if not PlayerApartments[tostring(citizenId)] then
        return false
    end

    local plyApartments = PlayerApartments[tostring(citizenId)]

    for k, apartment in pairs(plyApartments) do
        if apartment.id == aptId then
            return apartment
        end
    end

    return false, "NO_APT_WITH_ID"
end

local function SetRouting(plySource, routeNum)
    if not plySource then
        return false
    end

    local set, status = library["Routing.Player.Set"](plySource, routeNum, true, Shared.Debug)
    return set
end

local function ResetRouting(plySource)
    local set, status = library["Routing.Player.Reset"](plySource, Shared.Debug)
    return set
end

-- Callbacks
local ranSource = {}

lib.callback.register('zro-apt:server:requestSync', function(source)
    local plySource = source

    if ranSource[plySource] then
        return false
    end

    local player = QBCore.Functions.GetPlayer(plySource)
    if not player then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1GetPlayer Was Unsuccessful!")
        end
        return false
    end

    -- Get Player Data
    local PlayerData = player.PlayerData
    if not PlayerData then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1PlayerData Is Invalid!")
        end
        return false
    end

    ranSource[plySource] = true

    return CharacterSelected(plySource, PlayerData.citizenid)
end)

lib.callback.register('zro-apt:server:enterOwnedApartment', function(source, aptId, spawnedInside)
    local plySource = source

    local player = QBCore.Functions.GetPlayer(plySource)
    if not player then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1GetPlayer Was Unsuccessful!")
        end
        return false
    end

    -- Get Player Data
    local PlayerData = player.PlayerData
    if not PlayerData then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1PlayerData Is Invalid!")
        end
        return false
    end

    local citizenId = PlayerData.citizenid
    local plyApartments = PlayerApartments[tostring(citizenId)]

    if plyApartments then
        local numApartments = #PlayerApartments[tostring(citizenId)]
        if not (numApartments > 0) then
            -- You Don't Own An Apartment!
            return false, "DONT_OWN_APT"
        end

        -- Find Apartment Player Is Trying To Enter
        for k, apt in pairs(plyApartments) do
            if apt.id == aptId then
                -- Handle Entering Apartment
                local setRouting = SetRouting(plySource, aptId)
                if not setRouting then
                    return false, "FAILED_ROUTING"
                end

                local aptType = Shared.ApartmentTypes[apt.type] and Shared.ApartmentTypes[apt.type].spawns or false
                if not aptType then
                    return false, "APT_TYPE_INVALID"
                end

                local plyPed = GetPlayerPed(plySource)

                -- Teleport Player Inside Apartment --
                if not spawnedInside then
                    -- Spawn @ Door
                    SetEntityCoords(plyPed, aptType.enter.x, aptType.enter.y, aptType.enter.z + 0.25, 0.0, 0)
                    SetEntityHeading(plyPed, aptType.enter.w)
                else
                    -- Spawn @ Bed
                    SetEntityCoords(plyPed, aptType.bed.x, aptType.bed.y, aptType.bed.z + 0.30, 0.0, 0)
                    SetEntityHeading(plyPed, aptType.bed.w)
                end


                -- Set Player State --
                Player(plySource).state:set("inApartment", aptId, true)

                activeApartments[aptId] = {
                    active = true,
                    playersInside = {
                        [plySource] = {
                            inside = true,
                            isOwner = true,
                        },
                    },
                }

                return true, "ENTERED_APT", aptId, apt.type
            end
        end

        return false, "DONT_OWN_APT_BY_ID"
    end
end)

lib.callback.register('zro-apt:server:exitApartment', function(plySource)
    local plyState = Player(plySource).state

    if plyState.inApartment then
        -- Get Player
        local player = QBCore.Functions.GetPlayer(source)
        if not player then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1GetPlayer Was Unsuccessful!")
            return false
        end

        -- Get Player Data
        local PlayerData = player.PlayerData
        if not PlayerData then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1PlayerData Is Invalid!")
            return false
        end

        local aptPlyIn = GetPlayerOwnedApartmentById(PlayerData.citizenid, plyState.inApartment)
        if not aptPlyIn then
            return false, "CANNOT_GET_APT_DATA"
        end

        local aptType = Shared.ApartmentTypes[aptPlyIn.type] and Shared.ApartmentTypes[aptPlyIn.type] or false
        if not aptType then
            return false, "APT_TYPE_INVALID"
        end

        local plyPed = GetPlayerPed(plySource)

        local aptSpawns = aptType.spawns

        local routeSet = ResetRouting(plySource)

        -- Teleport Player Outside Apartment --
        SetEntityCoords(plyPed, aptSpawns.exit.x, aptSpawns.exit.y, aptSpawns.exit.z + 0.25, 0.0, 0)
        SetEntityHeading(plyPed, aptSpawns.exit.w)

        -- Set Player State --
        Player(plySource).state:set("inApartment", false, true)

        if activeApartments[aptId] then
            activeApartments[aptId] = nil
        end

        return true, "EXITED_APT", aptPlyIn.id
    else
        return false, "NOT_IN_APT"
    end
end)

lib.callback.register('zro-apt:server:openStash', function(plySource)
    local plyState = Player(plySource).state

    -- Check If In Apartment
    if plyState.inApartment then
        local ply = QBCore.Functions.GetPlayer(plySource)
        if not ply then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^apt.server.openStash^7] -  ^1Functions.GetPlayer(%s) Is Invalid!"):format(plySource))
            return false
        end

        local PlayerData = ply.PlayerData
        if not PlayerData then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("[^apt.server.openStash^7] -  ^1PlayerData For Ply ^7(^2%s^5)^1 Is Invalid!"):format(plySource))
            return false
        end
        local citizenId = PlayerData.citizenid

        local plyApartment = GetPlayerOwnedApartmentById(citizenId, plyState.inApartment)
        if not plyApartment then
            return false, "NOT_IN_APT"
        end

        return true, ("apt_%s_%s_%s"):format(plyApartment.type, citizenId, plyApartment.id), citizenId
    else
        return false
    end
end)

lib.callback.register('zro-apt:server:logout', function(source)
    local plyState = Player(source).state

    -- Check If In Apartment
    if plyState.inApartment then
        QBCore.Player.Logout(plySource)
        TriggerClientEvent('zro-multicharacter:client:logOut', plySource)
        TriggerClientEvent('zro-multicharacter:client:chooseChar', plySource)
        return true
    end

    return false
end)

-- Events
-- RegisterNetEvent("zro-core:server:characterselected", function (plySource, cData, isFirstSpawn)
--     CharacterSelected(plySource, cData.citizenid or nil, isFirstSpawn or nil)
-- end)

-- Resource Start
AddEventHandler("onResourceStart", function(resName)
    if resName == _resourceName then
        local aptMaxId = MySQL.query.await('SELECT MAX(`id`) AS max_id FROM `apartments`')
        local highestId = aptMaxId[1].max_id
        if not highestId then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^4onResourceStart^7] - ^1Apartment Max Id Invalid!")
            return
        end

        apartmentHighestId = highestId

        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^4onResourceStart^7] - ^5Shared.Debug Is Enabled!")
        end

        CacheApartments(true)

        CreateThread(function ()
            while true do
                Wait(60000 * 5)
                local curTime = os.time() or 0
                ClearCooldowns(curTime)
            end
        end)
    end
end)

if Shared.Debug then
    RegisterCommand("createapartment", function (source)
        CreateNewApartment(source, "standard", "TEST")
    end, false)

    RegisterCommand("fetchApartment", function (source)
        -- Get Player
        local player = QBCore.Functions.GetPlayer(source)
        if not player then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1GetPlayer Was Unsuccessful!")
            return false
        end

        -- Get Player Data
        local PlayerData = player.PlayerData
        if not PlayerData then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[^2CreateNewApartment^7] - ^1PlayerData Is Invalid!")
            return false
        end

        CharacterSelected(source, PlayerData.citizenid)
    end, false)

    RegisterCommand('resetRouting', function (source)
        ResetRouting(source)
    end, false)
end