local Queries = {
    getAllCharacters = "SELECT * FROM `characters`",
    getPedCustomizationByStateId = "SELECT * FROM `playerskins` WHERE `citizenid` = ?",
    getCharsByLicense = "SELECT * FROM `characters` WHERE `license` = ?",
    get = "SELECT * FROM `characters` WHERE `license` = ?",
}

local CHARACTER_CACHE = {
    -- [tostring(source)] = {
    --     ["stateId"] = {
    --         -- character 1 info,
    --     },
    --     ["stateId_2"] = {
    --         -- character 2 info,
    --     },
    --     ["stateId_3"] = {
    --         -- character 2 info,
    --     },
    -- }
}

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
end

exports("getCharacterByStateId", getCharacterByStateId)

local function getPlayerCharactersBySource(source)
    if not source then
        return false, "NO_SRC"
    end

    local key = tostring(source)

    if not PLAYERS_CACHE[key] then
        return {}
    end

    local characterIds = PLAYERS_CACHE[key]

    local characters = {}

    for _, v in pairs(characterIds) do
        if CHARACTER_CACHE[v] then
            table.insert(characters, CHARACTER_CACHE[v])
        end
    end

    return characters
end

exports("getPlayerCharactersBySource", getPlayerCharactersBySource)

local function getCharactersByLicense(source)
    local src = source
    local license = GetPlayerIdentifierByType(src, 'license')
    if not license then
        return false, "NO_LICENSE"
    end

    local characters = MySQL.query.await(Queries.getCharsByLicense, {
        license
    })

    if characters then
        for i = 1, #characters do
            local ped = MySQL.query.await(Queries.getPedCustomizationByStateId, {
                characters[i].citizenid
            })

            print(json.encode(ped))

            print(json.encode(characters[i]))
            -- Remove Useless Data --
            characters[i].inventory = {}
            characters[i].metadata = {}
            -- Load Ped --
            characters[i].ped = ped
        end

        return characters
    end

    return {}
end

exports("getCharactersByLicense", getCharactersByLicense)

lib.callback.register('zro-character:server:getAllCharacters', function(source)
    if source then
        return getPlayerCharactersBySource(source)
    end
    return {}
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

    PLAYERS_CACHE[key] = nil
end

local function playerConnecting()
    local src = source
    local characters = getCharactersByLicense(src)
    local id = tostring(src)

    if not characters then
        return
    end

    if not PLAYERS_CACHE[id] or PLAYERS_CACHE[id] then
        PLAYERS_CACHE[id] = {}
    end

    for _, char in pairs(characters) do
        local ped = MySQL.query.await(Queries.getPedCustomizationByStateId, {
            char.citizenid
        })

        char.inventory = {}
        char.metadata = {}
        -- Load Ped --
        char.ped = ped
        char.source = source
        CHARACTER_CACHE[tostring(char.citizenid)] = char
        table.insert(PLAYERS_CACHE[id], tostring(char.citizenid))
    end
end

AddEventHandler('playerDropped', playerDropped)

AddEventHandler("playerConnecting", playerConnecting)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        MySQL.update(
            [[
                CREATE TABLE IF NOT EXISTS `characters` (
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
                    PRIMARY KEY (`citizenid`),
                    KEY `id` (`id`),
                    KEY `last_updated` (`last_updated`),
                    KEY `license` (`license`)
                ) ENGINE=InnoDB AUTO_INCREMENT=2239 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
            ]], {}, function(success)
            if success then
                print("[TRACE] ^2`characters` TABLE INITIALIZED!")
            else
                print("[TRACE] ^3Unable To Find/Create Table `characters`^7")
            end
        end)
   end
end)