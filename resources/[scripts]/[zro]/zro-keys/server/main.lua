local QBCore = exports['zro-core']:GetCoreObject()
local VehicleList = {}
local EventTransactions = {}
local GiveKeyItem -- defined below; the carkey item is the only thing that counts as keys
local VehicleCreatedAt = {} -- [entity] = GetGameTimer() when it was created (for "you just spawned this" checks)

local function Trim(text)
    return (tostring(text or ''):gsub('^%s*(.-)%s*$', '%1'))
end

local function FindVehicleByPlate(plate, nearCoords, maxDist)
    plate = string.upper(Trim(plate))
    for _, veh in ipairs(GetAllVehicles()) do
        if DoesEntityExist(veh) and string.upper(Trim(GetVehicleNumberPlateText(veh))) == plate then
            if not nearCoords or #(GetEntityCoords(veh) - nearCoords) <= maxDist then
                return veh
            end
        end
    end
end

-- Label / class for the key item from zro-core's shared vehicle list (server can't read game labels).
local ModelInfo
local function VehicleLabel(ent)
    if not ent or not DoesEntityExist(ent) then return nil, nil end
    if not ModelInfo then
        ModelInfo = {}
        for _, v in pairs(QBCore.Shared.Vehicles or {}) do
            if v.hash then ModelInfo[v.hash % 4294967296] = v end
        end
    end
    local info = ModelInfo[GetEntityModel(ent) % 4294967296]
    if not info then return nil, nil end
    local label = (info.brand and info.brand ~= '') and (info.brand .. ' ' .. info.name) or info.name
    return label, info.categoryLabel or info.category
end

-- Callbacks:
lib.callback.register('zro-keys:server:callback:requestsync', function(source)
    local KeyList = VehicleList[source]
    return KeyList or {}
end)

lib.callback.register('zro-keys:server:callback:validateevent', function(source, data)
    if data then
        local vehPlate = string.lower(data.plate)
        local id = data.id
        if EventTransactions[source] then
            if EventTransactions[source].id == id then
                if EventTransactions[source].plate == vehPlate then
                    EventTransactions[source] = nil
                    return true
                else
                    EventTransactions[source] = nil
                    return false
                end
            else
                EventTransactions[source] = nil
                return false
            end
        else
            return false
        end
    else
        return false
    end

    return false
end)

RegisterCommand("quit", function (source, args)
    print(json.encode(args))
end, false)

RegisterCommand("analBlake", function (source, args)
    print(json.encode(args))
end, false)

AddEventHandler("playerDropped", function (disconnectReason)
    print("playerDropped for: ")
    print(disconnectReason)
end)

-- Keys = a carkey item with the plate in its metadata. Label/class come from the car if it exists.
local function GiveKeys(source, plate, silent)
    source = tonumber(source)
    if not source or source <= 0 or type(plate) ~= 'string' then return false end
    plate = Trim(plate)
    local label, class = VehicleLabel(FindVehicleByPlate(plate))
    local ok = GiveKeyItem(source, plate, label, class)
    if ok and not silent then
        TriggerClientEvent('QBCore:Notify', source, ('You got the keys to the %s.'):format(label or 'vehicle'), 'success')
    end
    return ok
end
exports('GiveKeys', GiveKeys)

local function OwnsVehicle(source, plate)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    local row = MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE UPPER(TRIM(plate)) = ? AND citizenid = ? LIMIT 1',
        { string.upper(plate), Player.PlayerData.citizenid })
    return row ~= nil
end

-- Keys hand-out used by other resources:
--   server side: TriggerEvent('zro-keys:server:givekeys', plate, playerId)   (rentals) -> trusted
--   client side: vehiclekeys:client:SetOwner(plate) -> this net event         (garages, job cars, /car,
--                ps-mdt impound, lb-phone valet, zro-medical) -> only for a non-NPC car with that plate
--                next to the player that they own in the DB or just spawned themselves.
RegisterNetEvent('zro-keys:server:givekeys', function(plate, srcOverride)
    local src = tonumber(source)
    if type(plate) ~= 'string' then return end
    if not src or src <= 0 then
        if srcOverride then GiveKeys(srcOverride, plate) end
        return
    end

    CreateThread(function()
        plate = Trim(plate)
        for _ = 1, 15 do -- a freshly spawned car can take a moment to reach the server
            local ped = GetPlayerPed(src)
            if not ped or ped == 0 then return end
            local ent = FindVehicleByPlate(plate, GetEntityCoords(ped), 15.0)
            if ent then
                if Entity(ent).state.zroNpc then return end
                local created = VehicleCreatedAt[ent]
                local firstOwner = NetworkGetFirstEntityOwner(ent)
                local justSpawned = created and GetGameTimer() - created < 20000
                    and (firstOwner == src or firstOwner == nil or firstOwner <= 0)
                if justSpawned or OwnsVehicle(src, plate) then
                    GiveKeys(src, plate)
                end
                return
            end
            Wait(200)
        end
    end)
end)

RegisterNetEvent('zro-keys:server:removekeys', function(source, plate)
    plate = string.lower(plate)
    if VehicleList[source][plate] then
        VehicleList[source][plate] = nil
    end
end)

RegisterNetEvent('zro-keys:server:setlockstate', function(vehNet, newState)
    local ent = NetworkGetEntityFromNetworkId(vehNet)
    if ent == 0 or not DoesEntityExist(ent) then return end
    SetVehicleDoorsLocked(ent, newState)
    if Entity(ent).state.zroNpc then
        Entity(ent).state:set('zroLocked', newState ~= 1, true)
    end
    TriggerClientEvent("zro-keys:client:setlockstate", -1, vehNet, newState)
end)

---------------------------------------------------------------------------
-- NPC vehicles: locked by default, rolled once per vehicle.
-- State bags (replicated): zroNpc = true for ambient/parked cars, zroLocked = rolled lock state.
---------------------------------------------------------------------------
local NpcPopTypes = {
    [2] = true, -- random parked
    [3] = true, -- random patrol
    [4] = true, -- random scenario
    [5] = true, -- random ambient (NPC traffic)
}

local NoLockModels = {}
for _, model in ipairs(Config.NoLockVehicles or {}) do NoLockModels[joaat(model)] = true end

-- Returns locked (bool) for NPC vehicles, nil for anything that isn't an NPC vehicle.
local function RollNpcLock(ent)
    if not Config.NPCLock.Enabled then return nil end
    if not ent or ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return nil end

    local state = Entity(ent).state
    if state.zroNpc ~= nil then
        if not state.zroNpc then return nil end
        return state.zroLocked == true
    end

    if not NpcPopTypes[GetEntityPopulationType(ent)] then return nil end

    local locked = false
    if not NoLockModels[GetEntityModel(ent)] then
        local driver = GetPedInVehicleSeat(ent, -1)
        local driven = driver ~= 0 and not IsPedAPlayer(driver)
        local chance = driven and Config.NPCLock.DrivenLockedChance or Config.NPCLock.ParkedLockedChance
        locked = math.random() < chance
    end

    state:set('zroNpc', true, true)
    state:set('zroLocked', locked, true)
    SetVehicleDoorsLocked(ent, locked and Config.NPCLock.LockState or 1)
    return locked
end

AddEventHandler('entityRemoved', function(ent)
    VehicleCreatedAt[ent] = nil
end)

AddEventHandler('entityCreated', function(ent)
    if not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return end
    VehicleCreatedAt[ent] = GetGameTimer()
    if not Config.NPCLock.Enabled then return end
    -- Short delay so the NPC driver (created right after the car) is seated before we roll parked vs driven.
    SetTimeout(1000, function()
        RollNpcLock(ent)
    end)
end)

-- Client fallback when a player tries a door on a car the server never rolled (e.g. existed before a restart).
lib.callback.register('zro-keys:server:callback:npcLock', function(source, netId)
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    return RollNpcLock(ent)
end)

local function NearPlayer(source, ent, maxDist)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - GetEntityCoords(ent)) <= maxDist
end

local function UnlockNpc(ent)
    local netId = NetworkGetNetworkIdFromEntity(ent)
    Entity(ent).state:set('zroLocked', false, true)
    SetVehicleDoorsLocked(ent, 1)
    TriggerClientEvent("zro-keys:client:setlockstate", -1, netId, 1)
end

-- The carkey item IS the key for NPC cars: give one (once per plate) with plate / vehicle / class metadata.
local function KeyText(text, maxLen, fallback)
    if type(text) ~= 'string' then return fallback end
    text = text:gsub('[^%w%s%-%.\']', ''):sub(1, maxLen)
    return text ~= '' and text or fallback
end

GiveKeyItem = function(source, plate, label, class)
    plate = string.upper(plate)
    if (exports.ox_inventory:Search(source, 'count', Config.KeyItem, { plate = plate }) or 0) > 0 then
        return true -- already holding these keys
    end
    if not exports.ox_inventory:CanCarryItem(source, Config.KeyItem, 1) then
        TriggerClientEvent('QBCore:Notify', source, "You can't carry the keys.", 'error')
        return false
    end
    label = KeyText(label, 40, 'Vehicle')
    class = KeyText(class, 30, 'Unknown')
    return exports.ox_inventory:AddItem(source, Config.KeyItem, 1, {
        label = ('%s Keys'):format(label),
        description = ('Plate: %s  \nVehicle: %s  \nClass: %s'):format(plate, label, class),
        plate = plate,
        vehicle = label,
        class = class,
    }) and true or false
end
exports('GiveKeyItem', GiveKeyItem)

-- Lockpicking skill (zro-progression): XP for picking cars, fewer snapped picks at higher levels.
-- Each car pays once per player every 30 minutes, so picking the same door over and over gives nothing.
local PickXP = { door = 12, ignition = 20, fail = 2 }
local PickSeen = {} -- [source] = { [key] = expires }
local function progressionOn() return GetResourceState('zro-progression') == 'started' end

local function pickXP(src, kind, key)
    if not progressionOn() then return end
    local now = os.time()
    local seen = PickSeen[src] or {}
    PickSeen[src] = seen
    key = kind .. ':' .. tostring(key)
    if seen[key] and seen[key] > now then return end
    seen[key] = now + (kind == 'fail' and 20 or 1800)
    exports['zro-progression']:AddXP(src, 'lockpicking', PickXP[kind] or 0, kind == 'fail' and 'Lockpicking' or 'Picked a car')
end

local function breakChance(src, base)
    if not progressionOn() then return base end
    return exports['zro-progression']:PickBreakChance(src, base)
end

AddEventHandler('playerDropped', function() PickSeen[source] = nil end)

-- Keys for an NPC vehicle: reason = 'running' | 'lockpick' | 'hotwire' | 'carjack'
local KeyReasons = { running = 6.0, lockpick = 6.0, hotwire = 6.0, carjack = Config.CarjackDistance + 6.0 }
RegisterNetEvent('zro-keys:server:npcKeys', function(netId, reason, info)
    local source = source
    local maxDist = KeyReasons[reason]
    if not maxDist then return end
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    if ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return end
    if Entity(ent).state.zroNpc == nil then RollNpcLock(ent) end
    -- Lockpicking / cutting the ignition works on any car (that's how you steal one);
    -- "already running" and holdup keys only come from NPC cars.
    if (reason == 'running' or reason == 'carjack') and not Entity(ent).state.zroNpc then return end
    if not NearPlayer(source, ent, maxDist) then return end
    if reason == 'running' and (not Config.NPCLock.RunningCarGivesKeys or not GetIsVehicleEngineRunning(ent)
        or Entity(ent).state.zroNoRunKeys) then return end

    info = type(info) == 'table' and info or {}
    local plate = GetVehicleNumberPlateText(ent):gsub('^%s*(.-)%s*$', '%1')
    if GiveKeyItem(source, plate, info.label, info.class) then
        UnlockNpc(ent)
        TriggerClientEvent('QBCore:Notify', source, ('You got the keys to the %s.'):format(KeyText(info.label, 40, 'vehicle')), 'success')
        if reason == 'lockpick' then pickXP(source, 'ignition', plate) end
    end
end)

-- Door lockpicked (no keys, just unlocks the doors).
RegisterNetEvent('zro-keys:server:lockpickDoor', function(netId)
    local source = source
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    if ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return end
    if not NearPlayer(source, ent, Config.LockpickDoorDistance + 4.0) then return end
    UnlockNpc(ent)
    pickXP(source, 'door', GetVehicleNumberPlateText(ent))
end)

-- Failed lockpick: chance to break it (lower with the Lockpicking skill).
RegisterNetEvent('zro-keys:server:lockpickFail', function(advanced)
    local source = source
    local item = advanced and 'advancedlockpick' or 'lockpick'
    local chance = breakChance(source, advanced and Config.RemoveLockpickAdvanced or Config.RemoveLockpickNormal)
    pickXP(source, 'fail', 'any')
    if math.random() < chance then
        if exports.ox_inventory:RemoveItem(source, item, 1) then
            TriggerClientEvent('QBCore:Notify', source, advanced and 'Your advanced lockpick broke.' or 'Your lockpick broke.', 'error')
        end
    end
end)

---------------------------------------------------------------------------
-- Holdups: NPC driver gets out, throws the keys on the ground, player picks them up.
---------------------------------------------------------------------------
local Holdups = {} -- [source] = { netId = n, time = ms }
local KeyDrops = {} -- [id] = { plate, coords, label, class, netId, model }
local NextDropId = 0

local function CleanText(text, maxLen)
    if type(text) ~= 'string' then return nil end
    text = text:gsub('[^%w%s%-%.\']', ''):sub(1, maxLen)
    return text ~= '' and text or nil
end

-- Holdup begins: this car can never hand out "already running" keys (the NPC still has them).
RegisterNetEvent('zro-keys:server:holdupBegin', function(netId)
    local source = source
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    if ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return end
    if Entity(ent).state.zroNpc == nil then RollNpcLock(ent) end
    if not Entity(ent).state.zroNpc then return end
    if not NearPlayer(source, ent, Config.HoldupBreakDistance + 10.0) then return end
    Entity(ent).state:set('zroNoRunKeys', true, true)
end)

-- Driver is out with hands up: unlock the car (door is open) so it can be taken once you have the keys.
RegisterNetEvent('zro-keys:server:holdupStarted', function(netId)
    local source = source
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    if ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 2 then return end
    if Entity(ent).state.zroNpc == nil then RollNpcLock(ent) end
    if not Entity(ent).state.zroNpc then return end
    if not NearPlayer(source, ent, Config.HoldupBreakDistance + 10.0) then return end
    Holdups[source] = { netId = netId, time = GetGameTimer() }
    UnlockNpc(ent)
end)

RegisterNetEvent('zro-keys:server:keysThrown', function(netId, coords, info)
    local source = source
    local holdup = Holdups[source]
    if not holdup or holdup.netId ~= netId or GetGameTimer() - holdup.time > 120000 then return end
    Holdups[source] = nil
    local ent = NetworkGetEntityFromNetworkId(netId or 0)
    if ent == 0 or not DoesEntityExist(ent) or not Entity(ent).state.zroNpc then return end
    if type(coords) ~= 'vector3' then return end
    local ped = GetPlayerPed(source)
    if #(GetEntityCoords(ped) - coords) > Config.HoldupBreakDistance + 10.0 then return end

    info = type(info) == 'table' and info or {}
    NextDropId = NextDropId + 1
    local id = NextDropId
    KeyDrops[id] = {
        plate = (GetVehicleNumberPlateText(ent):gsub('^%s*(.-)%s*$', '%1')),
        coords = coords,
        label = CleanText(info.label, 40) or 'Vehicle',
        class = CleanText(info.class, 30) or 'Unknown',
        netId = netId,
    }
    TriggerClientEvent('zro-keys:client:addKeyDrop', -1, id, coords)
    SetTimeout(Config.KeyDropLifetime, function()
        if KeyDrops[id] then
            KeyDrops[id] = nil
            TriggerClientEvent('zro-keys:client:removeKeyDrop', -1, id)
        end
    end)
end)

lib.callback.register('zro-keys:server:callback:keyDrops', function()
    local list = {}
    for id, drop in pairs(KeyDrops) do list[id] = drop.coords end
    return list
end)

RegisterNetEvent('zro-keys:server:pickupKeys', function(id)
    local source = source
    local drop = KeyDrops[id]
    if not drop then return end
    local ped = GetPlayerPed(source)
    if #(GetEntityCoords(ped) - drop.coords) > 3.0 then return end
    if not GiveKeyItem(source, drop.plate, drop.label, drop.class) then return end

    KeyDrops[id] = nil
    TriggerClientEvent('zro-keys:client:removeKeyDrop', -1, id)
    TriggerClientEvent('QBCore:Notify', source, ('You picked up the keys to the %s.'):format(drop.label), 'success')

    local ent = NetworkGetEntityFromNetworkId(drop.netId or 0)
    if ent ~= 0 and DoesEntityExist(ent) then UnlockNpc(ent) end
end)

AddEventHandler('playerDropped', function()
    Holdups[source] = nil
end)
