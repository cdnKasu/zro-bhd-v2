local QBCore = exports['zro-core']:GetCoreObject()
local spawnedPeds = {}
local Config = {}
Config.CityHallPeds = {
    [1] = {
        pedmodel = 'a_f_y_business_01',
        coords = vector4(-551.92, -203.2, 36.8, 351.37),
        scenario = 'PROP_HUMAN_SEAT_CHAIR_UPRIGHT', -- Siiting
        name = "Agatha",
        icon = 'fas fa-id-card',
        dialogData = {
            asker = "Agatha Monroe",
            question = "What can I do for you?",
            options = {
                [1] = "I need a license!",
                [2] = "I need a hunting permit!",
                [3] = "I want to take a look at the criminal records.",
                [4] = "Actually, nevermind.",
            }
        },
    }
}

local function RequestAndLoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(5)
    end
end

-- local dialogData = {
--     asker = "Michael McCormick",
--     question = "What option do you want?  What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want?",
--     options = {
--         [1] = "This is an option! (#1)  This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1)  This is an option! (#1)  This is an option! (#1)  This is an option! (#1)  This is an option! (#1) ",
--         [2] = "This is an option! (#2)",
--         [3] = "This is an option! (#3)",
--         [4] = "This is an option! (#4)",
--     }
-- }

-- local selectedOption = Citizen.Await(ShowDialog(dialogData))

-- if selectedOption == 'none' then
--     print("No option was selected")
--     return
-- else
--     print("Option "..selectedOption.." was selected! Penis")
-- end

local function SpawnCityHallPeds()
    if not Config.CityHallPeds or not next(Config.CityHallPeds) or PedsSpawned then return end
    for i = 1, #Config.CityHallPeds do
        local current = Config.CityHallPeds[i]
        current.pedmodel = type(current.pedmodel) == 'string' and joaat(current.pedmodel) or current.pedmodel
        RequestAndLoadModel(current.pedmodel)
        local ped = CreatePed(0, current.pedmodel, current.coords.x, current.coords.y, current.coords.z, current.coords[4], false, false)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        TaskStartScenarioInPlace(ped, current.scenario, true, true)
        exports['zro-target']:AddTargetEntity(ped, {
            options = {
                {
                    type = "client",
                    label = "Talk to "..current.name,
                    interactionLabel = current.name,
                    icon = current.icon or "fas fa-id-card",
                    action = function(entity)
                        -- print(GetEntityCoords(entity))
                        -- print("interaction!")
                        local speech = "Generic_Hi"
                        local chance = math.random(2)

                        if chance == 1 then
                            speech = "Generic_Hows_It_Going"
                        end

                        PlayPedAmbientSpeechNative(
                            entity --[[ Ped ]], 
                            speech --[[ string ]], 
                            "Speech_Params_Force" --[[ string ]]
                        )

                        if current.dialogData then

                            local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(current.dialogData, entity))

                            if selectedOption == 'none' then
                                print("No option was selected")
                                return
                            elseif option == 4 then
                                PlayPedAmbientSpeechNative(
                                    entity --[[ Ped ]], 
                                    "Apology_No_Trouble" --[[ string ]], 
                                    "Speech_Params_Force" --[[ string ]]
                                )
                                print("Option "..selectedOption.." was selected!")
                            end
                        end
                    end,
                },
            },
            distance = 2.0
        })

        spawnedPeds[#spawnedPeds+1] = ped
    end
    PedsSpawned = true
end

local function DeletePeds()
    for i = 1, #Config.CityHallPeds, 1 do
        DeleteEntity(Config.CityHallPeds[i])
    end
    PedsSpawned = false
end

CreateThread(function()
    if not LocalPlayer.state['isLoggedIn'] then
        AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
            SpawnCityHallPeds()
        end)
    else
        SpawnCityHallPeds()
    end

    AddEventHandler('onResourceStop', function(resource)
        if resource == GetCurrentResourceName() then
            for i = 1, #Config.CityHallPeds, 1 do
                DeleteEntity(Config.CityHallPeds[i])
            end
            PedsSpawned = false
        end
    end)
    
    AddEventHandler("QBCore:Client:OnPlayerUnload", function()
        DeletePeds()
    end)
end)



