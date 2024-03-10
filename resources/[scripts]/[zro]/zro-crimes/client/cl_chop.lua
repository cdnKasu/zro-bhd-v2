QBCore = exports['zro-core']:GetCoreObject()

function SpawnChopPed()
    if not Config.Chop.jobped or not next(Config.Chop.jobped) or ChopPedsSpawned then return end
    local current = Config.Chop.jobped
    current.pedmodel = type(current.pedmodel) == 'string' and joaat(current.pedmodel) or current.pedmodel
    RequestModel(current.pedmodel)
    while not HasModelLoaded(current.pedmodel) do
        Wait(0)
    end
    local ped = CreatePed(0, current.pedmodel, current.pedcoords.x, current.pedcoords.y, current.pedcoords.z, current.pedcoords.h, false, false)
    SetPedComponentVariation(ped, 0, 0, 0, 0)
    SetPedComponentVariation(ped, 1, 0, 0, 0)
    SetPedComponentVariation(ped, 2, 0, 0, 0)
    SetPedComponentVariation(ped, 3, 0, 0, 0)
    SetPedComponentVariation(ped, 4, 0, 0, 0)
    SetPedComponentVariation(ped, 5, 0, 0, 0)
    SetPedComponentVariation(ped, 6, 0, 0, 0)
    SetPedComponentVariation(ped, 7,  0, 0, 0)
    SetPedComponentVariation(ped, 8 , 0, 0, 0)
    SetPedComponentVariation(ped, 9, 0, 0, 0)
    SetPedComponentVariation(ped, 10, 0, 0, 0)
    SetPedComponentVariation(ped, 11, 0, 0, 0)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    LoadAnimDict('misscarstealfinalecar_5_ig_1')
    TaskPlayAnim(ped, "misscarstealfinalecar_5_ig_1", "waitloop_lamar", 2.0, 2.0, -1, 3, 1.0, 0, 0, 0)
    exports['zro-target']:AddTargetEntity(ped, {
        options = {
            {
                label = "Talk",
                icon = "fas fa-person",
                interactionLabel = "Mysterious Man",
                action = function(entity)
                StopAnimTask(ped, "misscarstealfinalecar_5_ig_1", "waitloop_lamar", 1.0)
                    local dialogData = {
                        asker = "Mysterious Man",
                        question = "I got some cars I need you to bring to me. You interested or just wasting my time?",
                        options = {
                            [1] = "Yeah, just tell me what car you want and I'll get it done.",
                            [2] = "No, I'm not interested.",
                        },
                    }
                    local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(dialogData, entity))
                    if selectedOption == 1 then
                        print("SIGN IN")
                    else
                        print("FACK OFF")
                    end
                    TaskPlayAnim(ped, "misscarstealfinalecar_5_ig_1", "waitloop_lamar", 2.0, 2.0, -1, 3, 1.0, 0, 0, 0)
                end,
            }
        },
        distance = 2.0
    })
    ChopPedsSpawned = true
end

function StartChopJob()

end