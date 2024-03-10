QBCore = exports['zro-core']:GetCoreObject()

local ActiveMinigame = {}

if Config.Debug then
    RegisterCommand("testMinigame", function(source, args)
        local data = {
            time = 15,
            difficulty = 1.5
        }

        local isSuccess = StartMinigame("fishing", data)

        if isSuccess then
            print("Successfully completed minigame.")
        else
            print("Incorrectly did fishing minigame.")
        end
    end)
end

function EnableFreelookCamera()
    FreelookCameraDisabled = false
end

function DisableFreelookCamera() 
    FreelookCameraDisabled = true
    CreateThread(function()
        while FreelookCameraDisabled do
            Wait(0)
            if FreelookCameraDisabled then
                DisableControlAction(0, 1, true) -- Look Left/Right
                DisableControlAction(0, 2, true) -- Look Up/Down
            else
                break
            end
        end
    end)
end

function StartMinigame(name, data)
    ActiveMinigame = nil
    ActiveMinigame = {}

    if name == "fishing" then
        ActiveMinigame.name = name
        ActiveMinigame.failed = false
        ActiveMinigame.success = false

        local time, difficulty

        if not data.time then
            time = 15
        end

        if not data.difficulty then
            difficulty = 1.1
        end

        SendNUIMessage({minigame = name, time = time, difficulty = difficulty})
        SetNuiFocus(true, false)
        DisableAllControlActions(0)
        DisableFreelookCamera()
        ActiveMinigame.started = true
    end


    if ActiveMinigame ~= nil then
        print(#ActiveMinigame, "> 1")
        while not ActiveMinigame.failed or ActiveMinigame.success do
            Wait(500)

            print("Player hasn't completed game yet.")

            if ActiveMinigame.failed then
                DebugPrint("Minigame ("..ActiveMinigame.name.."): Failed!")
                if ActiveMinigame.name == "fishing" then
                    EnableAllControlActions(0)
                    EnableAllControlActions(2)
                    EnableFreelookCamera()
                end

                return false
            end

            if ActiveMinigame.success then
                DebugPrint("Minigame ("..ActiveMinigame.name.."): Success!")
                if ActiveMinigame.name == "fishing" then
                    EnableAllControlActions(0)
                    EnableAllControlActions(2)
                    EnableFreelookCamera()
                end

                return true
            end
        end
    else
        print("Active Minigame Not Valid!")
    end
end

function LoadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

function LoadAndPlayAnimation(dict, anim, flag, ped)
    if dict and anim then
        LoadAnimDict(dict)
        TaskPlayAnim(ped, dict, anim, 1.0, 1.0, 5.0, flag or 17, 1.0)
    end
end

function DoesPlayerHaveItem(item, amount)
    return exports.ox_inventory:GetItemCount(item) >= amount
end


-- NUI Callbacks --

-- Minigames --
RegisterNUICallback('jobs:minigame_success', function(data)
    print("success, nui cb()")
    if ActiveMinigame then
        SetNuiFocus(false, false)
        
        if data then
            print(json.encode(data))
            if data.delay then
                Wait(data.delay)
            end
        end

        print("success")
        ActiveMinigame.failed = false
        ActiveMinigame.success = true
        print(json.encode(ActiveMinigame))
        Wait(5000)
        ActiveMinigame = nil
    end
end)

RegisterNUICallback('jobs:minigame_failed', function(data)
    print("failed, nui cb()")
    if ActiveMinigame then
        SetNuiFocus(false, false)
                
        if data then
            print(json.encode(data))
            if data.delay then
                Wait(data.delay)
            end
        end

        print("success")
        ActiveMinigame.success = false
        ActiveMinigame.failed = true
        Wait(5000)
        ActiveMinigame = nil
    end
end)
-- End Minigames --