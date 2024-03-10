local QBCore = exports['zro-core']:GetCoreObject()
local animDict = "missminuteman_1ig_2"
local anim = "handsup_base"
local handsup = false
local disableHandsupControls = {24, 25, 47, 58, 59, 63, 64, 71, 72, 75, 140, 141, 142, 143, 257, 263, 264}

RegisterCommand('hu', function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local PlayerData = QBCore.Functions.GetPlayerData()
    if not HasAnimDictLoaded(animDict) then
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(10)
        end
    end
    handsup = not handsup
    if exports['zro-police']:IsHandcuffed() or GetVehicleClass(vehicle) == 8 or GetVehicleClass(vehicle) == 13 or PlayerData.metadata["isdead"] or PlayerData.metadata["inlaststand"] then return end
    if handsup then
        TaskPlayAnim(ped, animDict, anim, 8.0, 8.0, -1, 50, 0, false, false, false)
        exports['zro-smallresources']:addDisableControls(disableHandsupControls)
    else
        ClearPedTasks(ped)
        exports['zro-smallresources']:removeDisableControls(disableHandsupControls)
    end
end, false)

exports['zro-keybinds']:InitKeybind('hu', 'Player | Hands Up', 'KEYBOARD', 'X')

exports('getHandsup', function() return handsup end)