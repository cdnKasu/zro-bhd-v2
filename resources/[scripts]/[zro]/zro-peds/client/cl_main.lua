-- Natives --
local GetEntityCoords = GetEntityCoords
local CreatePed = CreatePed
local DeletePed = DeletePed
local FreezeEntityPosition = FreezeEntityPosition
local SetEntityInvincible = SetEntityInvincible
local SetEntityAsMissionEntity = SetEntityAsMissionEntity
local TaskSetBlockingOfNonTemporaryEvents = TaskSetBlockingOfNonTemporaryEvents
local SetBlockingOfNonTemporaryEvents = SetBlockingOfNonTemporaryEvents
local SetPedCanRagdoll = SetPedCanRagdoll
local SetPedDefaultComponentVariation = SetPedDefaultComponentVariation
local SetPedCombatAttributes = SetPedCombatAttributes
local SetPedFleeAttributes = SetPedFleeAttributes
local SetPedSeeingRange = SetPedSeeingRange
local SetModelAsNoLongerNeeded = SetModelAsNoLongerNeeded
local TaskPlayAnim = TaskPlayAnim
local ClearPedTasks = ClearPedTasks
local TaskStartScenarioInPlace = TaskStartScenarioInPlace

-- Variables --
local _resourceName = GetCurrentResourceName()
---@diagnostic disable-next-line 
local _playerPed = PlayerPedId() -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global.
lib.onCache("ped", function(key)
    _playerPed = key ---@diagnostic disable-line
end)
local library = exports['library']:LoadModule({
    "DebugPrint", "LoadModel", "LoadAnimDict",
}, false, function (errMsg)
    print("library encountered an error:") print(errMsg or "Message was nil.")
end)

local InteractionPeds = {}


-- Functions --
local function CreateInteractionPed(pedId, pedModel, coords, distance, target, animations)
    -- If no pedId is provided, let's return. We could add an automatic pedId, but it would be confusing to reference later I think, so we should just provide it no matter what.
    if not pedId then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "No {pedId} (Argument 1) Was Provided for CreateInteractionPed")
        return false
    end

    local pedIdType = type(pedId)

    -- If it's not a string, let's make it one.
    if pedIdType ~= "string" then
        if pedIdType == "table" then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[CreateInteractionPed] - {pedId} (Argument 1) Was Invalid, As It Was A Table Instead Of A String.")
            return false
        end

        -- Make it a string.
        pedId = tostring(pedId)

        -- If it's still not a string, then we return false.
        if type(pedId) ~= "string" then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "[CreateInteractionPed] - {pedId} (Argument 1) Was Invalid, And It Couldn't Be Changed To A String.")
            return false
        end
    end

    -- See if the pedId is already in use.
    if InteractionPeds[pedId] then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - pedId (%s) is already in use!.", pedId))
        return false, "Already in use!"
    end

    -- Load model, if not then return.
    if not pedModel or not library.LoadModel(pedModel or "nil") then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Invalid Model (%s) Provided for Function."), pedModel and pedModel or "nil")
        return false, "Unable to Load Model"
    end

    -- See if coords are valid.
    if not coords then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Invalid Coords (%s) Provided for Function."), coords and coords or "nil")
        return false
    end

    -- Check if distance is there, if not, we set to a default distance.
    if not distance then
        distance = 25.0
    end

    -- Get Validated Data Ready
    local IntPed = {
        identifer = pedId,
        model = pedModel,
        distance = distance,
        coords = coords,
    }

    if not func and type(func) == "function" and not event then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Neither A Function or Event Was Provided | Identifier: (%s).", pedId))
        return false
    end

    -- Handle Target
    if target and target.options then
        -- Validate Target Data
        if not target.distance then
            target.distance = 3.0
        end

        -- Add Target Data
        IntPed.target = target
    end

    if animations then
        IntPed.animations = animations
    end

    InteractionPeds[pedId] = IntPed

    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Successfully Created Ped With Identifier: (%s).", pedId))

    return true
end

exports("CreateInteractionPed", CreateInteractionPed)


local function DeleteInteractionPed(pedId)
    if not InteractionPeds[pedId] then return false end

    local ped = InteractionPeds[pedId]
    if ped.entityCreated then
        DeletePed(ped.entityCreated)
    end

    InteractionPeds[pedId] = nil
    return true
end

exports("DeleteInteractionPed", DeleteInteractionPed)

-- CreateInteractionPed("bobcat_ped")

CreateThread(function ()
    while true do
        Wait(5000)
        -- Loop through all InteractionPeds and create the ones that are close.

        local plyCoords = GetEntityCoords(_playerPed)

        for pedId, ped in pairs(InteractionPeds) do
            local pedCoords = ped.coords
            local plyDistFromPed = #(vec3(plyCoords.x, plyCoords.y, plyCoords.z) - vec3(pedCoords.x, pedCoords.y, pedCoords.z))

            print(("Distance From Ped (%s) Is (%s), Required Distance: (%s)"):format(pedId, plyDistFromPed, ped.distance))

            if plyDistFromPed <= ped.distance then
                if not InteractionPeds[pedId].entityCreated then
                    library.LoadModel(ped.model, 500)

                    local createdPed = CreatePed(1, ped.model, pedCoords.x, pedCoords.y, pedCoords.z, pedCoords.w, 0, 0)
                    -- Handle Freezing The Ped and Scenarios etc.
                    FreezeEntityPosition(createdPed, true)
                    SetEntityInvincible(createdPed, true)
                    SetEntityAsMissionEntity(createdPed, true, true)
                    FreezeEntityPosition(createdPed, true)
                    TaskSetBlockingOfNonTemporaryEvents(createdPed, 1)
                    SetBlockingOfNonTemporaryEvents(createdPed, 1)
                    SetPedCanRagdoll(createdPed, false)
                    SetPedDefaultComponentVariation(createdPed)
                    SetPedCombatAttributes(createdPed, 17, 1)
                    SetPedFleeAttributes(createdPed, 0, 0)
                    SetPedSeeingRange(createdPed, 0)
                    SetModelAsNoLongerNeeded(ped.model)

                    -- Handle Animations
                    if ped.animations then
                        -- If it's a scenario.
                        if ped.animations.scenario then
                            ClearPedTasks(createdPed)
                            TaskStartScenarioInPlace(createdPed, ped.animations.scenario, 0, true)
                            print("Attempting to start scenario: "..ped.animations.scenario)
                        elseif ped.animations.animDict and ped.animations.anim then
                            -- If it's animations instead, scenario always takes priority over animations.
                            local animations = ped.animations
                            local loadedDict = library.LoadAnimDict(animations.animDict, 250)

                            if loadedDict then
                                ClearPedTasks(createdPed)
                                TaskPlayAnim(createdPed, animations.animDict, animations.anim, animations.blendIn or 6.0, animations.blendOut or 6.0, animations.duration or -1, animations.flag or 1, animations.playback or 0, animations.lockX or 0, animations.lockY or 0, animations.lockZ or 0)
                            end
                        end
                    end

                    InteractionPeds[pedId].entityCreated = createdPed

                    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Successfully Created Ped With Model: (%s), Entity Id: (%s).", ped.model, InteractionPeds[pedId].entityCreated))

                    if InteractionPeds[pedId].target then
                        exports['zro-target']:AddTargetEntity(InteractionPeds[pedId].entityCreated, InteractionPeds[pedId].target)
                        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[CreateInteractionPed] - Successfully Added Target To Ped (%s).", pedId))
                    end
                end
            else
                if InteractionPeds[pedId].entityCreated then
                    if DoesEntityExist(InteractionPeds[pedId].entityCreated) then
                        DeletePed(InteractionPeds[pedId].entityCreated)
                    end

                    if InteractionPeds[pedId].target and InteractionPeds[pedId].targetCreated then
                        exports['zro-target']:RemoveTargetEntity(InteractionPeds[pedId].entityCreated)
                        InteractionPeds[pedId].targetCreated = nil
                    end

                    InteractionPeds[pedId].entityCreated = nil
                end
            end
        end

    end
end)

AddEventHandler("onResourceStop", function (stoppedResource)
    if stoppedResource == _resourceName then
        for pedId, ped in pairs(InteractionPeds) do
            if ped.entityCreated then
                DeletePed(ped.entityCreated)
                library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[onResourceStop] - Ped Deleted With Identifier: (%s).", pedId))
            end
        end
    end
end)

RegisterCommand("testPedCreation", function (source, args)
    local createdPed = CreateInteractionPed("example_ped", `s_m_y_cop_01`, vector4(443.09, -984.26, 31.03 -1.0, 263.24), 25.0, 
    {
        options = {
            {
                num = 1,
                type = "client",
                action = function(entity)
                    TriggerEvent("zro-crimes:client:annikaDialogue", entity)
                end,
                icon = "fa-solid fa-clipboard-list",
                label = "Speak with Feds",
                interactType = "talk",
            },
        },
        distance = 3.1,
        interactType = "talk",
    },
    {
        scenario = "WORLD_HUMAN_SMOKING",
        animations = {
            animDict = "",
            anim = "",
        }
    })

    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, string.format("[Commands - testPedCreation] - Successfully Executed Create Ped With Identifier: (%s).", "example_ped"))
end, false)