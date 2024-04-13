local QBCore = exports['zro-core']:GetCoreObject()
local Keys = {}
-- Load Required Modules:
local Modules = exports['library']:LoadModule({
    "LoadAnimDict", "DebugPrint", "GetVehicleInFrontOfPlayer"
})
print(json.encode(Modules), #Modules)
local ResourceName = GetCurrentResourceName()

-- Functions
local function HasKeys(plate, veh)
    return true
    -- local plate = type(plate) == "string" and string.lower(plate) or nil
    -- if not plate then
    --     if veh ~= 0 or veh ~= nil then
    --         plate = QBCore.Functions.GetPlate(veh)
    --         if not plate then
    --             return
    --         else
    --             plate = string.lower(plate)
    --         end
    --     end
    -- end
    -- return (Keys[plate] ~= nil and Keys[plate] == true) or false -- "If keys[plate] == true then return true, else return false."
end exports("HasKeys", HasKeys)

local function ToggleLocks()
    local veh = Modules.GetVehicleInFrontOfPlayer()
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

AddEventHandler("zro-items:client:lockpickused", function ()
    if not data or type(data) ~= "table" then
        return
    end

    -- If Inside of Vehicle
    local veh = GetVehiclePedIsIn(LocalPlayer.state.ped, false)

    if veh ~= 0 and DoesEntityExist(veh) then
        local success = math.random(1, 2) == 1 -- add minigame

        if success then
            TriggerServerEvent("zro-keys:server:setlockstate", NetworkGetNetworkIdFromEntity(veh), 1)
            TriggerServerEvent("zro-keys:server:givekeys", QBCore.Functions.GetPlate(veh))
            Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Lockpick] Successfully Lockpicked Inside. Granting Keys To Vehicle ("..veh..")")
        end
    else
        -- Near Vehicle?
        local veh = Modules.GetVehicleInFrontOfPlayer()
        if veh ~= 0 and DoesEntityExist(veh) then
            -- Lockpick Vehicle
            local success = math.random(1, 2) == 1 -- add minigame

            if success then
                TriggerServerEvent("zro-keys:server:setlockstate", NetworkGetNetworkIdFromEntity(veh), 1)
                Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Lockpick] Successfully Lockpicked Door")
            end
        else
            -- No Vehicle
            return
        end
    end
end)

RegisterNetEvent('zro-keys:client:requestsync', function()
    local NewKeyList = lib.callback.await('zro-keys:server:callback:requestsync')
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Callback] Synced New Key List: ", json.encode(NewKeyList))
    Keys = NewKeyList
end)

RegisterNetEvent('zro-keys:client:getkeys', function(id, plate)
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Keys] ID: "..id.." | Plate: "..plate)
    plate = string.lower(plate)
    lib.callback('zro-keys:server:callback:validateevent', false, function(validated)
        if validated then
            Keys[plate] = true
            QBCore.Functions.Notify("You've recieved keys.", 'success', 3500)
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