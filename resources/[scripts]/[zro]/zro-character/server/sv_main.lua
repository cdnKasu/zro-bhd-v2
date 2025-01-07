local QBCore = exports['zro-core']:GetCoreObject()
_resourceName = GetCurrentResourceName()

local Queries = {
    getAllCharacters = "SELECT * FROM `players`",
    getPedCustomizationByStateId = "SELECT * FROM `playerskins` WHERE `citizenid` = ?",
    getCharsByLicense = "SELECT * FROM `players` WHERE `license` = ?",
    get = "SELECT * FROM `players` WHERE `license` = ?",
}

local CHARACTER_CACHE = {
    -- [tostring(char.citizenid)] = char
}

local PLAYERS_CACHE = {
    -- [tostring(src)] = { #1 tostring(char.citizenid), #2 tostring(char.citizenid), ...}
}

local hasDonePreloading = {}

local function giveStarterItems(source)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    for _, v in pairs(QBCore.Shared.StarterItems) do
        local info = {}
        if v.item == "id_card" then
            info.citizenid = Player.PlayerData.citizenid
            info.firstname = Player.PlayerData.charinfo.firstname
            info.lastname = Player.PlayerData.charinfo.lastname
            info.birthdate = Player.PlayerData.charinfo.birthdate
            -- info.bodyType = Player.PlayerData.charinfo.bodyType
            info.pronouns = Player.PlayerData.charinfo.pronouns
            info.nationality = Player.PlayerData.charinfo.nationality
        elseif v.item == "driver_license" then
            info.firstname = Player.PlayerData.charinfo.firstname
            info.lastname = Player.PlayerData.charinfo.lastname
            info.birthdate = Player.PlayerData.charinfo.birthdate
            info.pronouns = Player.PlayerData.charinfo.pronouns
            info.type = "Class C Driver License"
        end
        Player.Functions.AddItem(v.item, v.amount, false, info)
    end
end

local function getCharacterByStateId(stateId)
    if not source then
        return false, "NO_SRC"
    end

    if not stateId then
        return false, "NO_STATE_ID"
    end

    local key = tostring(source)
    stateId = tostring(stateId)

    if not CHARACTER_CACHE[stateId] then
        return false, "COULDNT_FIND_CHAR"
    end

    return CHARACTER_CACHE[stateId]
end exports("getCharacterByStateId", getCharacterByStateId)

local function getCharactersByLicense(source)
    local src = source
    local license = GetPlayerIdentifierByType(src, 'license')
    if not license then
        print("no license")
        return false, "NO_LICENSE"
    end

    print(Queries.getCharsByLicense, license)

    local id = tostring(src)
    local characters = MySQL.query.await(Queries.getCharsByLicense, {
        license
    })

    Wait(250)

    print("fetched by license 9")

    if characters then
        PLAYERS_CACHE[id] = {}

        local returnChars = {}

        local index = 0
        for k, character in pairs(characters) do

            -- print(json.encode(character))

            print(k)

            local deleted = character?.deleted and character.deleted ~= 0 and true or false
            print("is deleted? ".. (deleted and "yes" or "no"))

            if deleted then
                print(("Character #%s (%s) is deleted - skipping."):format(k, character.citizenid))
                table.remove(characters, k)
                goto skip
            end

            index = index + 1

            local ped = MySQL.query.await(Queries.getPedCustomizationByStateId, {
                character.citizenid
            })

            -- print(json.encode(ped))
            -- print(json.encode(character))

            -- Remove Useless Data --
            character.inventory = nil
            character.metadata = nil
            character.license = nil
            character.gang = nil
            character.name = nil
            -- Load Ped --
            character.ped = ped[1]
            local citizenId = tostring(character.citizenid)
            CHARACTER_CACHE[citizenId] = character
            PLAYERS_CACHE[id][index] = tostring(citizenId)
            returnChars[citizenId] = character

            :: skip ::
        end

        print("all player characters:")
        print(json.encode(returnChars))

        return returnChars
    end

    return {}
end exports("getCharactersByLicense", getCharactersByLicense)

local function getPlayerCharactersBySource(source)
    if not source then
        print("Couldn't Fetch Characters, source is not valid.")
        return false, "NO_SRC"
    end

    local key = tostring(source)

    print("player cache key")
    -- print(json.encode(PLAYERS_CACHE[key]))

    if not PLAYERS_CACHE[key] then
        print("Player Isn't Cached.")
        return getCharactersByLicense(source)
    end

    local characterIds = PLAYERS_CACHE[key]
    local characters = {}

    for _, v in pairs(characterIds) do
        print(v)
        if CHARACTER_CACHE[v] then
            print("adding character ", 
            -- json.encode(CHARACTER_CACHE[v])
            v
            , ("from id %s"):format(v))
            table.insert(characters, CHARACTER_CACHE[v])
        end
    end

    return characters
end exports("getPlayerCharactersBySource", getPlayerCharactersBySource)

local function getNumPlayerCharactersBySource(source)
    if not source then
        print("Couldn't Fetch Characters, source is not valid.")
        return false, "NO_SRC"
    end

    local key = tostring(source)
    if not PLAYERS_CACHE[key] then
        print("Player Isn't Cached.")
        return false
    end

    return #PLAYERS_CACHE[key]
end

lib.callback.register('zro-character:server:getAllCharacters', function(source)
    if source then
        print(("Getting Characters For Player (%s)"):format(source))
        return getPlayerCharactersBySource(source)
    end
    return {}
end)

local function checkPlayerOwnsCharacter(source, citizenId)
    local key = tostring(source)
    local cached = PLAYERS_CACHE[key]
    local _citizenId = tostring(citizenId)
    local ownsChar = false

    for _, v in pairs(cached) do
        print(("Checking If %s == %s"):format(v, _citizenId))
        if v == _citizenId then
            ownsChar = true
            break
        end
    end
    return ownsChar
end

local function loadHouseData(src)
    -- Terrible Code, I'll Redo This Later @kylend
    local HouseGarages = {}
    local Houses = {}
    local result = MySQL.query.await('SELECT * FROM houselocations', {})
    if result[1] ~= nil then
        for _, v in pairs(result) do
            local owned = false
            if tonumber(v.owned) == 1 then
                owned = true
            end
            local garage = v.garage ~= nil and json.decode(v.garage) or {}
            Houses[v.name] = {
                coords = json.decode(v.coords),
                owned = owned,
                price = v.price,
                locked = true,
                adress = v.label,
                tier = v.tier,
                garage = garage,
                decorations = {},
            }
            HouseGarages[v.name] = {
                label = v.label,
                takeVehicle = garage,
            }
        end
    end
    TriggerClientEvent("zro-garages:client:houseGarageConfig", src, HouseGarages)
    TriggerClientEvent("qb-houses:client:setHouseConfig", src, Houses)
end

lib.callback.register('zro-character:server:createdCharacter', function(source, charData)
    local numPlayerCharacters = getNumPlayerCharactersBySource(source)
    local newData = {}
    newData.cid = numPlayerCharacters + 1 or 1
    newData.charinfo = charData
    
    if QBCore.Player.Login(source, false, newData) then
        repeat
            Wait(10)
        until hasDonePreloading[source]

        SetPlayerRoutingBucket(source, GetPlayerPed(source) .. math.random(1,999))
        QBCore.Commands.Refresh(source)
        loadHouseData(source)
        -- TriggerClientEvent("zro-multicharacter:client:closeNUI", src)
        -- TriggerClientEvent('apartments:client:setupSpawnUI', source, newData)
        giveStarterItems(source)

        -- data.cid

        -- local p = promise:new()

        -- local getApartment = p:resolve(exports['zro-apt']:CreateNewApartment(source, "standard", "STARTER_APT"))

        -- Citizen.Await(p)

        TriggerClientEvent('qb-clothes:client:CreateFirstCharacter', source, newData)
    end

end)

lib.callback.register('zro-character:server:selectCharacter', function(source, _citizenId)
    if source and _citizenId then
        local citizenId = tostring(_citizenId)
        local ownsChar = checkPlayerOwnsCharacter(source, citizenId)
        if not ownsChar then
            return false, "DOESNT_OWN_CHAR"
        end
        if QBCore.Player.Login(source, citizenId) then
            repeat
                Wait(10)
            until hasDonePreloading[source]
            local selectedCharacter = CHARACTER_CACHE[tostring(citizenId)]
            print('^2[zro-core]^7 '..GetPlayerName(source)..' (Citizen ID: '..citizenId..') has succesfully loaded!')
            QBCore.Commands.Refresh(source)
            loadHouseData(source)
            -- Selected Character:
            -- TriggerEvent("zro-core:server:characterselected", source, character)
            Wait(500)
            -- Allow For Now:
            -- TriggerClientEvent('zro-spawn:client:setupSpawns', source, character, false, nil)
            TriggerClientEvent('zro-spawn:client:openUI', source, true)
            TriggerEvent("qb-log:server:CreateLog", "joinleave", "Loaded", "green", "**".. GetPlayerName(source) .. "** ("..(QBCore.Functions.GetIdentifier(source, 'discord') or 'undefined') .." |  ||"  ..(QBCore.Functions.GetIdentifier(source, 'ip') or 'undefined') ..  "|| | " ..(QBCore.Functions.GetIdentifier(source, 'license') or 'undefined') .." | " ..citizenId.." | "..source..") loaded..")
            return true
        end
    end
    return false, "NO_SRC_OR_CID"
end)

local function playerDropped()
    local src = source
    local key = tostring(src)

    if PLAYERS_CACHE[key] then
        local playerCharacterIds = PLAYERS_CACHE[key]
        for _, v in pairs(playerCharacterIds) do
            if CHARACTER_CACHE[v] then
                CHARACTER_CACHE[v] = nil
            end
        end
    end

    print(
        ("Removing Player (%s)"):format(key)
    )

    PLAYERS_CACHE[key] = nil
end

local function playerConnecting(_source)
    local src = _source and _source or source
    local characters = getCharactersByLicense(src)
    local id = tostring(src)

    print(("Player Added, Caching Characters for ID (%s)"):format(src))

    if not characters then
        return
    end

    PLAYERS_CACHE[id] = {}

    for _, char in pairs(characters) do
        local ped = MySQL.query.await(Queries.getPedCustomizationByStateId, {
            char.citizenid
        })

        char.inventory = {}
        char.metadata = {}
        -- Load Ped --
        char.ped = ped[1]
        char.source = source
        CHARACTER_CACHE[tostring(char.citizenid)] = char
        PLAYERS_CACHE[id][#PLAYERS_CACHE[id]+1] = tostring(char.citizenid)
    end

    return PLAYERS_CACHE[id]
end

local refreshCacheForSource = function (src)
    return playerConnecting(src)
end

AddEventHandler('QBCore:Server:PlayerLoaded', function(Player)
    Wait(1000) -- 1 second should be enough to do the preloading in other resources
    hasDonePreloading[Player.PlayerData.source] = true
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
    hasDonePreloading[src] = false
end)

AddEventHandler('playerDropped', playerDropped)

AddEventHandler("playerConnecting", playerConnecting)

AddEventHandler('onResourceStart', function(resource)
    if resource == _resourceName then
        MySQL.update(
            [[
                CREATE TABLE IF NOT EXISTS `players` (
                    `id` int(11) NOT NULL AUTO_INCREMENT,
                    `citizenid` varchar(50) NOT NULL,
                    `cid` int(11) DEFAULT NULL,
                    `license` varchar(255) NOT NULL,
                    `name` varchar(255) NOT NULL,
                    `money` text NOT NULL,
                    `charinfo` text DEFAULT NULL,
                    `job` text NOT NULL,
                    `gang` text DEFAULT NULL,
                    `position` text NOT NULL,
                    `metadata` text NOT NULL,
                    `inventory` longtext DEFAULT NULL,
                    `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
                    `deleted` int(11) DEFAULT 0,
                    PRIMARY KEY (`citizenid`),
                    KEY `id` (`id`),
                    KEY `last_updated` (`last_updated`),
                    KEY `license` (`license`)
                  ) ENGINE=InnoDB AUTO_INCREMENT=2461 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
            ]], {}, function(success)
            if success then
                print("[TRACE] ^2`players` TABLE INITIALIZED!")
            else
                print("[TRACE] ^3Unable To Find/Create Table `players`^7")
            end
        end)

        -- Wait(500)

        PLAYERS_CACHE = {}
        CHARACTER_CACHE = {}

        Wait(1000)

        -- for _, playerId in ipairs(GetPlayers()) do
        --     playerConnecting(playerId)
        --     print(("Refreshing Cache For Player (%s)"):format(playerId))
        -- end
   end
end)