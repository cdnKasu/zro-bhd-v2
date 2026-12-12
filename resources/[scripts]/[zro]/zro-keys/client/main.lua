local QBCore = exports['zro-core']:GetCoreObject()
local Keys = {}
local UseLockpick -- defined in the NPC vehicles section below
-- Load Required Modules:
local Modules = exports['library']:LoadModule({
    "LoadAnimDict", "DebugPrint", "GetVehicleInFrontOfPlayer"
})
print(json.encode(Modules), #Modules)
local ResourceName = GetCurrentResourceName()

-- Functions
local function GetVehPlate(veh)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return nil end
    local plate = QBCore.Functions.GetPlate(veh)
    return plate and string.lower(plate) or nil
end

-- NPC (ambient / parked) vehicle, flagged by the server when it spawned.
local function IsNpcVehicle(veh)
    if not veh or veh == 0 or not DoesEntityExist(veh) or not NetworkGetEntityIsNetworked(veh) then return false end
    return Entity(veh).state.zroNpc == true
end

-- A carkey item (ox_inventory) with this plate in its metadata also counts as keys.
local function HasKeyItem(plate)
    if GetResourceState('ox_inventory') ~= 'started' then return false end
    local ok, count = pcall(function()
        return exports.ox_inventory:Search('count', Config.KeyItem, { plate = string.upper(plate) })
    end)
    return ok and (count or 0) > 0
end

-- Every vehicle: you only have keys while a carkey item with its plate is in your inventory
-- (bicycles excepted). Garages, job cars, rentals, /car etc. hand that item out via
-- vehiclekeys:client:SetOwner / zro-keys:server:givekeys.
local function HasKeys(plate, veh)
    if not veh or veh == 0 then
        local cur = cache.vehicle
        if cur and (type(plate) ~= "string" or GetVehPlate(cur) == string.lower(plate)) then
            veh = cur
        end
    end
    if type(plate) ~= "string" then plate = GetVehPlate(veh) end
    if veh and veh ~= 0 and DoesEntityExist(veh) and GetVehicleClass(veh) == 13 then return true end -- bicycles
    return plate ~= nil and HasKeyItem(plate)
end exports("HasKeys", HasKeys)

-- qb-vehiclekeys style hand-out other resources fire after spawning a car for the player.
RegisterNetEvent('vehiclekeys:client:SetOwner', function(plate)
    if type(plate) == 'string' and plate ~= '' then
        TriggerServerEvent('zro-keys:server:givekeys', plate)
    end
end)

local function ToggleLocks()
    local veh = Modules.GetVehicleInFrontOfPlayer()
    if not veh or veh == 0 then return end
    local hasKeys = HasKeys(QBCore.Functions.GetPlate(veh), veh)
    if not hasKeys then return end
    local ped = PlayerPedId()
    local dist = #(GetEntityCoords(veh) - GetEntityCoords(ped))
    if dist < 6.0 then
        if DoesEntityExist(veh) and veh ~= 0 then
            local vehLockState = GetVehicleDoorLockStatus(veh)
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "Door Lock State: "..tostring(vehLockState))
            vehLockState = vehLockState == 1 and 2 or 1 -- Inverse of the current lock state (Basically an if state = 1 then newState = 2 else newState = 1 end)

            while NetworkGetEntityOwner(veh) ~= 128 do
                NetworkRequestControlOfEntity(veh)
                Wait(0)
            end

            Modules.LoadAnimDict('anim@mp_player_intmenu@key_fob@')
            TaskPlayAnim(ped, 'anim@mp_player_intmenu@key_fob@', 'fob_click', 3.0, 3.0, -1, 49, 0, false, false, false)

            TriggerServerEvent("InteractSound_SV:PlayWithinDistance", 5, "lock", 0.3)

            TriggerServerEvent("zro-keys:server:setlockstate", NetworkGetNetworkIdFromEntity(veh), vehLockState)
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "Setting Door Lock State to: ^2"..tostring(vehLockState))

            SetVehicleLights(veh, 2)
            Wait(250)
            SetVehicleLights(veh, 1)
            Wait(200)
            SetVehicleLights(veh, 0)
            Wait(300)
            ClearPedTasks(ped)
        else
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "Vehicle Doesn't Exist!")
        end
    else
        -- Vehicle is too far.
        Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "Vehicle Dist ("..dist..") is too far!")
    end
end

AddEventHandler("zro-items:client:lockpickused", function(advanced)
    UseLockpick(advanced == true)
end)

RegisterNetEvent('zro-keys:client:requestsync', function()
    local NewKeyList = lib.callback.await('zro-keys:server:callback:requestsync')
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Callback] Synced New Key List: ", json.encode(NewKeyList))
    Keys = NewKeyList
end)

RegisterNetEvent('zro-keys:client:getkeys', function(id, plate, silent)
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Keys] ID: "..id.." | Plate: "..plate)
    plate = string.lower(plate)
    lib.callback('zro-keys:server:callback:validateevent', false, function(validated)
        if validated then
            Keys[plate] = true
            if not silent then
                QBCore.Functions.Notify("You've received keys.", 'success', 3500)
            end
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Callback] Successfully Validated Event | Add Keys for Plate: "..plate)
            return
        else
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Callback] Attempt to validate request was invalid.")
        end
    end, {id = id, plate = plate})
end)

RegisterNetEvent('zro-keys:client:removekeys', function(plate)
    Keys[plate] = false
end)

RegisterNetEvent('zro-keys:client:setlockstate', function(vehNet, newState)
    local veh = NetToVeh(vehNet)
    local newStateAsBool = newState == 2 and true or false

    if DoesEntityExist(veh) then
        SetVehicleDoorsLockedForPlayer(veh, PlayerPedId(), newStateAsBool)
        SetVehicleDoorsLockedForAllPlayers(veh, newStateAsBool)
        SetVehicleDoorsLocked(veh, newState)
        Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Server Triggered] Setting Vehicle (Entity: "..veh.." | Model: "..string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(veh)))..") Lock State to: "..tostring(newState).." | As Bool: "..tostring(newStateAsBool))
    else
        Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Attempt to Lock Vehicle Failed] | Vehicle Doesn't Exist!")
    end
end)

local engineCooldown = false

RegisterNetEvent('zro-keys:client:toggleengine', function(newState)
    if engineCooldown then
        return
    end

    local ped = PlayerPedId()
    local EngineOn = GetIsVehicleEngineRunning(GetVehiclePedIsIn(ped))
    local vehicle = GetVehiclePedIsIn(ped, true)
    local plate = QBCore.Functions.GetPlate(vehicle)
    local hasKeys = HasKeys(plate)

    engineCooldown = true

    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Vehicle] Attempting to Toggle Engine to New State: "..tostring(newState and "On" or "Off").." | Current State: "..(EngineOn and "On" or "Off"))

    if newState then
        if hasKeys then
            if not EngineOn then
                SetVehicleEngineOn(vehicle, true, false, true)
            end
        else
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Vehicle] Player Doesn't Have Keys to Vehicle: ".."( Entity: "..vehicle.." | Plate: "..plate.." )")
        end
    else
        if EngineOn then
            SetVehicleEngineOn(vehicle, false, false, true)
        end
    end

    Wait(1250)
    engineCooldown = false
end)

RegisterCommand('_engine_toggle_on', function()
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= PlayerPedId() or exports['zro-fuel']:GetFuel(vehicle) == 0 then return end
    if not HasKeys(nil, vehicle) then
        QBCore.Functions.Notify("You don't have keys to this vehicle.", 'error', 2500)
        return
    end
    SetVehicleEngineOn(vehicle, true, false, true)
end) exports['zro-keybinds']:InitKeybind('_engine_toggle_on', "Vehicle | Turn Engine On", 'MOUSE_WHEEL', 'IOM_WHEEL_UP')

RegisterCommand('_engine_toggle_off', function ()
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= PlayerPedId() then return end
    SetVehicleEngineOn(vehicle, false, false, true)
end) exports['zro-keybinds']:InitKeybind('_engine_toggle_off', "Vehicle | Turn Engine Off", 'MOUSE_WHEEL', 'IOM_WHEEL_DOWN')

RegisterCommand('grantkeys', function(source, args)
    local plate = args[1]
    local sv = args[2] == "yes" and true or false
    if plate then
        Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "Attempting to give keys for plate: "..plate)
        if sv then
            TriggerServerEvent("zro-keys:server:givekeys", string.lower(plate))
        else
            TriggerEvent('zro-keys:client:getkeys', source.."-non-secure", string.lower(plate))
        end
    end
end, false)

RegisterCommand('_togglelocks', function()
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), '[Client Triggered] | _togglelocks', 'Vehicle | Toggle Locks', 'keyboard', 'L')
    ToggleLocks()
end) exports['zro-keybinds']:InitKeybind('_togglelocks', 'Vehicle | Toggle Locks', 'keyboard', 'L')

-- Handles state right when the player selects their character and location.
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    TriggerEvent("zro-keys:client:requestsync")
end)

-- Resets state on logout, in case of character change.
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    Keys = {}
end)

---------------------------------------------------------------------------
-- NPC vehicles: locked by default (server rolls the state), keys only from
-- lockpick/cutter on the ignition, a car that's already running, or a holdup.
---------------------------------------------------------------------------
local function Notify(msg, kind, len)
    QBCore.Functions.Notify(msg, kind or 'primary', len or 3000)
end

local lastAlert = 0
local function MaybeAlertPolice(kind, veh)
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    local now = GetGameTimer()
    if now - lastAlert < Config.AlertCooldown then return end
    local hour = GetClockHours()
    local chance = (hour >= 1 and hour <= 6) and Config.PoliceNightAlertChance or Config.PoliceAlertChance
    if math.random() >= chance then return end
    lastAlert = now
    pcall(function()
        if kind == 'carjack' then
            exports['ps-dispatch']:CarJacking(veh)
        else
            exports['ps-dispatch']:VehicleTheft(veh)
        end
    end)
end

local VehicleClassNames = {
    [0] = 'Compact', 'Sedan', 'SUV', 'Coupe', 'Muscle', 'Sports Classic', 'Sports', 'Super', 'Motorcycle',
    'Off-road', 'Industrial', 'Utility', 'Van', 'Cycle', 'Boat', 'Helicopter', 'Plane', 'Service',
    'Emergency', 'Military', 'Commercial', 'Train', 'Open Wheel',
}

local function VehicleInfo(veh)
    local model = GetEntityModel(veh)
    local display = GetDisplayNameFromVehicleModel(model)
    local name = GetLabelText(display)
    if name == 'NULL' then name = display end
    local make = GetMakeNameFromVehicleModel(model)
    if make and make ~= '' and make ~= 'CARNOTFOUND' then
        local makeLabel = GetLabelText(make)
        if makeLabel ~= 'NULL' then name = makeLabel .. ' ' .. name end
    end
    return { label = name, class = VehicleClassNames[GetVehicleClass(veh)] or 'Unknown' }
end

-- NPC car keys always come as a carkey item (server adds it with plate / vehicle / class metadata).
local function GiveNpcKeys(veh, reason)
    TriggerServerEvent('zro-keys:server:npcKeys', VehToNet(veh), reason, VehicleInfo(veh))
end

-- Door tries: enforce the rolled lock locally and roll cars the server hasn't seen yet.
local tryEnterVeh, tryEnterRunning = nil, nil

local function OnTryEnter(veh)
    tryEnterVeh = veh
    tryEnterRunning = GetIsVehicleEngineRunning(veh)
    if not Config.NPCLock.Enabled or not NetworkGetEntityIsNetworked(veh) then return end

    local state = Entity(veh).state
    local locked = state.zroLocked
    if state.zroNpc == nil then
        locked = lib.callback.await('zro-keys:server:callback:npcLock', false, VehToNet(veh))
    elseif not state.zroNpc then
        return
    end
    if not locked or HasKeys(nil, veh) then return end

    if GetVehicleDoorLockStatus(veh) ~= Config.NPCLock.LockState then
        SetVehicleDoorsLocked(veh, Config.NPCLock.LockState)
        if Config.NPCLock.LockState == 2 and GetVehiclePedIsTryingToEnter(cache.ped) == veh then
            ClearPedTasks(cache.ped)
        end
    end
end

CreateThread(function()
    local lastTry = 0
    while true do
        local veh = GetVehiclePedIsTryingToEnter(cache.ped)
        if veh ~= 0 then
            if veh ~= lastTry then
                lastTry = veh
                OnTryEnter(veh)
            end
            Wait(100)
        else
            lastTry = 0
            Wait(250)
        end
    end
end)

-- In the driver seat of any car: re-check the key item every 500ms for as long as you drive.
-- No key (never had it, or dropped / gave it away mid-drive) -> engine off and no throttle.
local keyWatch = false
local function StartKeyWatch(veh)
    if keyWatch then return end
    keyWatch = true
    CreateThread(function()
        local nextKeyCheck, hasKeys = 0, true
        while keyWatch do
            local ped = cache.ped
            if GetVehiclePedIsIn(ped, false) ~= veh or GetPedInVehicleSeat(veh, -1) ~= ped then break end
            if GetGameTimer() > nextKeyCheck then
                nextKeyCheck = GetGameTimer() + 500
                hasKeys = HasKeys(nil, veh)
            end
            if hasKeys then
                Wait(250)
            else
                if GetIsVehicleEngineRunning(veh) then
                    SetVehicleEngineOn(veh, false, true, true)
                end
                DisableControlAction(0, 71, true) -- accelerate
                Wait(0)
            end
        end
        keyWatch = false
    end)
end

local function OnDriverSeat()
    local ped = cache.ped
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return end
    if GetVehicleClass(veh) == 13 then return end -- bicycles
    StartKeyWatch(veh)
    if HasKeys(nil, veh) then return end
    if not IsNpcVehicle(veh) then
        SetVehicleNeedsToBeHotwired(veh, false)
        Notify('No keys. Lockpick or cut the ignition to start it.', 'error', 3500)
        return
    end

    local running = (tryEnterVeh == veh) and tryEnterRunning or false
    tryEnterVeh, tryEnterRunning = nil, nil
    if Config.NPCLock.RunningCarGivesKeys and not Entity(veh).state.zroNoRunKeys
        and (running or GetIsVehicleEngineRunning(veh)) then
        GiveNpcKeys(veh, 'running')
        return
    end

    SetVehicleNeedsToBeHotwired(veh, false)
    Notify('No keys. Lockpick or cut the ignition to start it.', 'error', 3500)
end

lib.onCache('seat', function(seat)
    if seat ~= -1 then return end
    SetTimeout(0, OnDriverSeat) -- cache.vehicle / seat settle first
end)

-- Lockpick / advanced lockpick / cutter (ox_inventory client exports)
local busy = false
local lastHotwire = 0

local function PlayAnim(dict, name, flag)
    lib.requestAnimDict(dict)
    TaskPlayAnim(cache.ped, dict, name, 3.0, 3.0, -1, flag or 16, 0, false, false, false)
end

UseLockpick = function(advanced)
    if busy then return end
    local ped = cache.ped
    local veh = GetVehiclePedIsIn(ped, false)

    if veh ~= 0 then
        -- Ignition
        if GetPedInVehicleSeat(veh, -1) ~= ped then
            return Notify('You need to be in the driver seat.', 'error')
        end
        if HasKeys(nil, veh) then
            return Notify('You already have keys to this vehicle.', 'error')
        end
        busy = true
        MaybeAlertPolice('theft', veh)
        PlayAnim('veh@std@ds@base', 'hotwire', 49)
        Config.LockPickDoorEvent(function(success)
            busy = false
            ClearPedTasks(ped)
            if success == nil then return end -- cancelled
            if success then
                GiveNpcKeys(veh, 'lockpick')
            else
                Notify('You failed to pick the ignition.', 'error')
                TriggerServerEvent('zro-keys:server:lockpickFail', advanced)
            end
        end)
        return
    end

    -- Door
    local coords = GetEntityCoords(ped)
    local target = lib.getClosestVehicle(coords, Config.LockpickDoorDistance, false)
    if not target then
        return Notify('No vehicle nearby.', 'error')
    end
    if GetVehicleDoorLockStatus(target) < 2 then
        return Notify('This vehicle is not locked.', 'error')
    end
    busy = true
    TaskTurnPedToFaceEntity(ped, target, 800)
    Wait(800)
    -- Standing "working the lock" loop. Flag 17 = loop + upper body only, so the legs stay planted
    -- (the break-in anim walked you in circles; the clubhouse one crouched).
    PlayAnim('missheistfbisetup1', 'unlock_loop_janitor', 17)
    Config.LockPickDoorEvent(function(success)
        busy = false
        ClearPedTasks(ped)
        if success == nil then return end -- cancelled
        if success then
            TriggerServerEvent('zro-keys:server:lockpickDoor', VehToNet(target))
            Notify('You picked the lock.', 'success')
            if math.random() < 0.5 then
                SetVehicleAlarm(target, true)
                StartVehicleAlarm(target)
            end
        else
            Notify('You failed to pick the lock.', 'error')
            TriggerServerEvent('zro-keys:server:lockpickFail', advanced)
        end
    end)
end

exports('lockpick', function() UseLockpick(false) end)
exports('advancedlockpick', function() UseLockpick(true) end)

exports('hotwire', function()
    if busy then return end
    local ped = cache.ped
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then
        return Notify('You need to be in the driver seat.', 'error')
    end
    if HasKeys(nil, veh) then
        return Notify('You already have keys to this vehicle.', 'error')
    end
    if GetGameTimer() - lastHotwire < Config.TimeBetweenHotwires then
        return Notify('Give it a second...', 'error')
    end
    busy = true
    lastHotwire = GetGameTimer()
    MaybeAlertPolice('theft', veh)
    -- Steering (59/60) isn't covered by the progressbar's car-movement disable and interrupts
    -- the in-car anim: block it and re-play the anim if anything knocks it off.
    CreateThread(function()
        lib.requestAnimDict('veh@std@ds@base')
        while busy do
            DisableControlAction(0, 59, true) -- steer left/right
            DisableControlAction(0, 60, true) -- lean
            DisableControlAction(0, 63, true)
            DisableControlAction(0, 64, true)
            if not IsEntityPlayingAnim(ped, 'veh@std@ds@base', 'hotwire', 3) then
                TaskPlayAnim(ped, 'veh@std@ds@base', 'hotwire', 8.0, 8.0, -1, 17, 0, false, false, false)
            end
            Wait(0)
        end
    end)
    QBCore.Functions.Progressbar('zro_hotwire', 'Hotwiring the ignition...', math.random(Config.minHotwireTime, Config.maxHotwireTime), false, true, {
        disableMovement = true, disableCarMovement = true, disableMouse = false, disableCombat = true,
    }, { animDict = 'veh@std@ds@base', anim = 'hotwire', flags = 17 }, {}, {}, function()
        busy = false
        StopAnimTask(ped, 'veh@std@ds@base', 'hotwire', 1.0)
        lastHotwire = GetGameTimer()
        if math.random() < Config.HotwireChance then
            GiveNpcKeys(veh, 'hotwire')
        else
            Notify('You failed to hotwire it.', 'error')
        end
    end, function()
        busy = false
        StopAnimTask(ped, 'veh@std@ds@base', 'hotwire', 1.0)
    end)
end)

-- Holdup: aim a gun at an NPC driver. They brake, get out, put their hands up and beg.
-- Keep aiming at them and they throw the keys on the ground; look away too long and they run.
local ImmuneModels, NoCarjackWeapons = {}, {}
for _, model in ipairs(Config.ImmuneVehicles or {}) do ImmuneModels[joaat(model)] = true end
for _, weapon in ipairs(Config.NoCarjackWeapons or {}) do NoCarjackWeapons[joaat(string.upper(weapon))] = true end


-- Ambient speech contexts (each ped voice has its own lines for these).
local Speech = {
    panic = { 'GENERIC_SHOCKED_HIGH', 'GENERIC_FRIGHTENED_HIGH' },
    beg = { 'GUN_BEG', 'GENERIC_FRIGHTENED_MED', 'GUN_BEG' },
    comply = { 'GUN_BEG', 'GENERIC_FRIGHTENED_HIGH' },
    flee = { 'GENERIC_FRIGHTENED_HIGH', 'GENERIC_SHOCKED_HIGH' },
    curse = { 'GENERIC_CURSE_HIGH', 'GENERIC_INSULT_HIGH' },
    scream = { 'SCREAM_PANIC', 'SCREAM_TERROR', 'SCREAM_SHOCKED' },
}

local function Say(ped, kind)
    if not DoesEntityExist(ped) then return end
    local list = Speech[kind]
    PlayPedAmbientSpeechNative(ped, list[math.random(#list)], 'SPEECH_PARAMS_FORCE_SHOUTED')
end

local function Scream(ped)
    if not DoesEntityExist(ped) then return end
    local voice = IsPedMale(ped) and 'WAVELOAD_PAIN_MALE' or 'WAVELOAD_PAIN_FEMALE'
    PlayPedAmbientSpeechWithVoiceNative(ped, Speech.scream[math.random(#Speech.scream)], voice, 'SPEECH_PARAMS_FORCE_SHOUTED', false)
end

local function CarjackChance(weapon)
    local group = GetWeapontypeGroup(weapon)
    local unsigned = math.tointeger(group % 4294967296)
    local signed = unsigned >= 2147483648 and unsigned - 4294967296 or unsigned
    return Config.CarjackChance[tostring(unsigned)] or Config.CarjackChance[tostring(signed)] or 0.5
end

local function RequestControl(ent)
    local timeout = GetGameTimer() + 1000
    while not NetworkHasControlOfEntity(ent) and GetGameTimer() < timeout do
        NetworkRequestControlOfEntity(ent)
        Wait(0)
    end
end

-- Ambient peds/cars get culled by GTA's population cleanup as soon as a script touches them.
-- Keep them as mission entities while the holdup plays out, then hand them back so they clean up off-screen later.
local function Keep(ent)
    if not DoesEntityExist(ent) then return end
    RequestControl(ent)
    SetEntityAsMissionEntity(ent, true, true)
end

local function ReleaseLater(ent, ms)
    SetTimeout(ms, function()
        if DoesEntityExist(ent) and NetworkHasControlOfEntity(ent) then
            if IsEntityAPed(ent) then SetBlockingOfNonTemporaryEvents(ent, false) end
            SetEntityAsNoLongerNeeded(ent)
        end
    end)
end


local function KeyModel()
    local model = joaat(Config.KeyProp)
    if not IsModelValid(model) then model = joaat('prop_cuff_keys_01') end
    lib.requestModel(model)
    return model
end

local function Flee(ped, veh, scream)
    if not DoesEntityExist(ped) or IsPedDeadOrDying(ped, true) then return end
    RequestControl(ped)
    ClearPedTasks(ped)
    if scream then Scream(ped) else Say(ped, 'flee') end
    if DoesEntityExist(veh) and GetPedInVehicleSeat(veh, -1) == ped then
        SetBlockingOfNonTemporaryEvents(ped, false)
        RequestControl(veh)
        SetVehicleEngineOn(veh, true, true, false)
        TaskVehicleDriveWander(ped, veh, 60.0, 786468)
        SetTimeout(1200, function() Say(ped, 'curse') end)
        ReleaseLater(veh, 20000)
    else
        -- On foot: no vehicles (otherwise GTA's flee AI runs them back to the car and drives off),
        -- and keep ambient events blocked so they stick to running away.
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedFleeAttributes(ped, 0, false)
        SetPedCombatAttributes(ped, 17, true) -- always flee
        TaskSmartFleePed(ped, cache.ped, 200.0, -1, false, false)
        SetTimeout(1500, function() Say(ped, 'flee') end)
    end
    SetPedKeepTask(ped, true)
    ReleaseLater(ped, 20000)
end

-- Thrown key props: the robbing client throws a local prop; once it lands the server
-- registers a drop and every client spawns a static prop + pickup target there.
local KeyDrops = {} -- [id] = { obj = entity, zone = id }
local thrownProp = nil

local function RemoveDrop(id)
    local drop = KeyDrops[id]
    if not drop then return end
    if drop.zone then exports.ox_target:removeZone(drop.zone) end
    if DoesEntityExist(drop.obj) then DeleteEntity(drop.obj) end
    KeyDrops[id] = nil
end

local function SpawnDrop(id, coords)
    if KeyDrops[id] then return end
    if thrownProp and DoesEntityExist(thrownProp) and #(GetEntityCoords(thrownProp) - coords) < 1.0 then
        DeleteEntity(thrownProp)
        thrownProp = nil
    end
    local model = KeyModel()
    local obj = CreateObjectNoOffset(model, coords.x, coords.y, coords.z, false, false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityHeading(obj, math.random(0, 359) + 0.0)
    FreezeEntityPosition(obj, true)
    SetEntityCollision(obj, false, false)

    local zone = exports.ox_target:addSphereZone({
        coords = coords,
        radius = 0.6,
        debug = false,
        options = {
            {
                name = 'zro_keys_pickup_' .. id,
                icon = 'fas fa-key',
                label = 'Pick up keys',
                distance = 2.0,
                onSelect = function()
                    local ped = cache.ped
                    lib.requestAnimDict('pickup_object')
                    TaskPlayAnim(ped, 'pickup_object', 'pickup_low', 8.0, -8.0, 1000, 48, 0, false, false, false)
                    Wait(700)
                    TriggerServerEvent('zro-keys:server:pickupKeys', id)
                end,
            },
        },
    })
    KeyDrops[id] = { obj = obj, zone = zone }
end

RegisterNetEvent('zro-keys:client:addKeyDrop', function(id, coords)
    SpawnDrop(id, coords)
end)

RegisterNetEvent('zro-keys:client:removeKeyDrop', function(id)
    RemoveDrop(id)
end)

local function SyncDrops()
    local list = lib.callback.await('zro-keys:server:callback:keyDrops', false) or {}
    for id, coords in pairs(list) do SpawnDrop(id, coords) end
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', SyncDrops)
CreateThread(function()
    Wait(2000)
    SyncDrops()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= ResourceName then return end
    for id in pairs(KeyDrops) do RemoveDrop(id) end
    if thrownProp and DoesEntityExist(thrownProp) then DeleteEntity(thrownProp) end
end)

local function ThrowKeys(driver, veh, netId)
    local ped = cache.ped
    local info = VehicleInfo(veh)
    RequestControl(driver)
    ClearPedTasks(driver)
    TaskTurnPedToFaceEntity(driver, ped, 700)
    Say(driver, 'comply')
    Wait(700)

    lib.requestAnimDict('anim@heists@narcotics@trash')
    TaskPlayAnim(driver, 'anim@heists@narcotics@trash', 'throw_b', 8.0, -8.0, 1400, 48, 0, false, false, false)
    Wait(550)

    local model = KeyModel()
    -- Spawn just in front of their hand and ignore collisions with them and their car,
    -- so the fob doesn't knock into the ped / door on the way out.
    local hand = GetPedBoneCoords(driver, 57005, 0.0, 0.0, 0.0) + GetEntityForwardVector(driver) * 0.35
    local obj = CreateObject(model, hand.x, hand.y, hand.z, false, false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityNoCollisionEntity(obj, driver, false)
    SetEntityNoCollisionEntity(driver, obj, false)
    if DoesEntityExist(veh) then
        SetEntityNoCollisionEntity(obj, veh, false)
        SetEntityNoCollisionEntity(veh, obj, false)
    end
    ActivatePhysics(obj)
    local toPlayer = GetEntityCoords(ped) - hand
    local dist = #toPlayer
    local dir = dist > 0.01 and (toPlayer / dist) or GetEntityForwardVector(driver)
    local speed = math.min(dist * 0.55, 4.5) + 1.0
    SetEntityVelocity(obj, dir.x * speed, dir.y * speed, 2.5)
    thrownProp = obj

    Wait(400)
    local timeout = GetGameTimer() + 3000
    while GetGameTimer() < timeout and #GetEntityVelocity(obj) > 0.05 do Wait(100) end
    local landed = GetEntityCoords(obj)
    TriggerServerEvent('zro-keys:server:keysThrown', netId, landed, info)
    Notify('They threw the keys on the ground.', 'success')
    SetTimeout(5000, function()
        if thrownProp == obj and DoesEntityExist(obj) then DeleteEntity(obj) end
    end)

    Wait(500)
    if DoesEntityExist(driver) and not IsPedDeadOrDying(driver, true) then
        TaskHandsUp(driver, 2500, ped, -1, true)
        Say(driver, 'beg')
        Wait(2000)
        Flee(driver, veh, false)
    end
end

local holdupActive = false
local function Holdup(driver, veh)
    holdupActive = true
    local ped = cache.ped
    local playerId = cache.playerId
    local netId = VehToNet(veh)
    local function finish()
        SetTimeout(Config.DelayBetweenCarjackings, function() holdupActive = false end)
    end

    Keep(driver)
    Keep(veh)
    ReleaseLater(veh, Config.KeyDropLifetime) -- car stays put until the keys expire
    TriggerServerEvent('zro-keys:server:holdupBegin', netId)
    Say(driver, 'panic')
    MaybeAlertPolice('carjack', veh)

    -- Passengers bail out and run screaming.
    for seat = 0, GetVehicleMaxNumberOfPassengers(veh) - 1 do
        local occ = GetPedInVehicleSeat(veh, seat)
        if occ ~= 0 and not IsPedAPlayer(occ) then
            Keep(occ)
            TaskLeaveVehicle(occ, veh, 256)
            CreateThread(function()
                local untilTime = GetGameTimer() + 6000
                while DoesEntityExist(occ) and IsPedInVehicle(occ, veh, false) and GetGameTimer() < untilTime do Wait(200) end
                Wait(300)
                Flee(occ, veh, true)
            end)
        end
    end

    if math.random() >= CarjackChance(GetSelectedPedWeapon(ped)) then
        Flee(driver, veh, true)
        Notify('They panicked and took off!', 'error')
        return finish()
    end

    SetBlockingOfNonTemporaryEvents(driver, true)
    SetPedFleeAttributes(driver, 0, false)
    TaskVehicleTempAction(driver, veh, 6, 3000)
    local timeout = GetGameTimer() + 3000
    while GetEntitySpeed(veh) > 1.0 and GetGameTimer() < timeout do Wait(100) end

    -- They shut it off and take the keys with them: no jumping in while it's still running.
    RequestControl(veh)
    SetVehicleEngineOn(veh, false, true, true)
    TaskLeaveVehicle(driver, veh, 256)
    timeout = GetGameTimer() + 4000
    while IsPedInVehicle(driver, veh, false) and GetGameTimer() < timeout do Wait(100) end
    if not DoesEntityExist(driver) or IsPedInVehicle(driver, veh, false) then
        Flee(driver, veh, true)
        return finish()
    end

    -- Driver left it in park with the door open: engine off, doors unlocked, keys still in their hand.
    RequestControl(veh)
    SetVehicleEngineOn(veh, false, true, true)
    TriggerServerEvent('zro-keys:server:holdupStarted', netId)

    TaskHandsUp(driver, -1, ped, -1, true)
    Scream(driver)
    SetTimeout(900, function() Say(driver, 'beg') end)
    Notify('Keep your gun on them.', 'primary', 2500)

    local aimed, now = 0, GetGameTimer()
    local last, lastAim, lastLine = now, now, now
    while true do
        Wait(100)
        now = GetGameTimer()
        local dt = now - last
        last = now
        if not DoesEntityExist(driver) or IsPedDeadOrDying(driver, true) then return finish() end
        if #(GetEntityCoords(cache.ped) - GetEntityCoords(driver)) > Config.HoldupBreakDistance then
            Flee(driver, veh, true)
            Notify('They ran off.', 'error')
            return finish()
        end
        if IsPlayerFreeAimingAtEntity(playerId, driver) then
            aimed = aimed + dt
            lastAim = now
            if now - lastLine > 2500 then
                Say(driver, 'beg')
                lastLine = now
            end
            if aimed >= Config.CarjackingTime then
                ThrowKeys(driver, veh, netId)
                return finish()
            end
        elseif now - lastAim > Config.HoldupAimGrace then
            Flee(driver, veh, true)
            Notify('They ran off scared.', 'error')
            return finish()
        end
    end
end

CreateThread(function()
    while true do
        local sleep = 1000
        if Config.CarJackEnable and not holdupActive and cache.weapon and not cache.vehicle then
            sleep = 250
            local playerId = cache.playerId
            if IsPlayerFreeAiming(playerId) and not NoCarjackWeapons[GetSelectedPedWeapon(cache.ped)] then
                local aiming, target = GetEntityPlayerIsFreeAimingAt(playerId)
                if aiming and target ~= 0 and IsEntityAPed(target) and not IsPedAPlayer(target)
                    and not IsEntityDead(target) and IsPedInAnyVehicle(target, false) then
                    local veh = GetVehiclePedIsIn(target, false)
                    if GetPedInVehicleSeat(veh, -1) == target and not ImmuneModels[GetEntityModel(veh)]
                        and IsNpcVehicle(veh) and not HasKeys(nil, veh)
                        and #(GetEntityCoords(cache.ped) - GetEntityCoords(veh)) <= Config.CarjackDistance then
                        Holdup(target, veh)
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

-- carkey item: use it near the car to lock / unlock.
exports('carkey', function(_, slot)
    local plate = slot and slot.metadata and slot.metadata.plate
    if not plate then return Notify('These keys are blank.', 'error') end
    local veh = lib.getClosestVehicle(GetEntityCoords(cache.ped), 10.0, true)
    if not veh or GetVehPlate(veh) ~= string.lower(plate) then
        return Notify(('No car with plate %s nearby.'):format(plate), 'error')
    end
    ToggleLocks()
end)

-- Engines only start from the engine keybind / command / radial, never from pressing W.
-- Ped config flag 429 = PED_FLAG_DISABLE_STARTING_VEH_ENGINE (SetVehicleEngineOn from scripts still works).
local function BlockAutoStart(ped)
    if ped and ped ~= 0 then SetPedConfigFlag(ped, 429, true) end
end

BlockAutoStart(cache.ped)
lib.onCache('ped', BlockAutoStart)
lib.onCache('vehicle', function(veh)
    if veh then BlockAutoStart(cache.ped) end -- re-apply on entry in case something reset it
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == ResourceName then SetPedConfigFlag(cache.ped, 429, false) end
end)
