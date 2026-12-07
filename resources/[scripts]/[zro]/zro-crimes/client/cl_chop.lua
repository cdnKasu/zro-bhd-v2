QBCore = exports['zro-core']:GetCoreObject()

local ChopPedsSpawned = false

local function GetRandomChopQuestion()
    local questions = {
        "I got some cars I need you to bring to me. You interested or just wasting my time?",
        "There's some vehicles I need. You in or out?",
        "I have a list of cars that need to disappear. Care to help?",
        "I have a job for you, if you can handle it. Interested?",
        "I've got a car list that needs filling. Up for it or not?",
        "I need some vehicles, and I think you're the right person for the job. What do you say?"
    }
    return questions[math.random(#questions)]
end

function SpawnChopPed()
    if not Config.Chop.jobped or not next(Config.Chop.jobped) or ChopPedsSpawned then return end
    local current = Config.Chop.jobped
    local pedModel = current.pedmodel
    local pedCoords = current.pedcoords

    -- Create Ped with zro-peds export
    local success = exports['zro-peds']:CreateInteractionPed("mysterious_man", pedModel, vector4(pedCoords.x, pedCoords.y, pedCoords.z, pedCoords.h), 50.0, {
        options = {
            {
                label = "Talk with the Mysterious Man",
                icon = "fas fa-person",
                interactionLabel = "Mysterious Man",
                action = function(entity)
                    local dialogData = {
                        asker = "Mysterious Man",
                        question = GetRandomChopQuestion(),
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
                end,
            }
        },
        distance = 2.0
    }, {
        animDict = "misscarstealfinalecar_5_ig_1",
        anim = "waitloop_lamar",
        flag = 3
    })

    if success then
        ChopPedsSpawned = true
    else
        print("Failed to create the Mysterious Man ped.")
    end
end

function DeleteChopPed()
    local success = exports['zro-peds']:DeleteInteractionPed("mysterious_man")
    if success then
        ChopPedsSpawned = false
        print("Deleted the Mysterious Man ped.")
    else
        print("Failed to delete the Mysterious Man ped.")
    end
end

function StartChopJob()
    -- Placeholder for the chop job starting logic
end

-- Ensure ped is deleted when the resource stops
AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        DeleteChopPed()
    end
end)