QBCore = exports['zro-core']:GetCoreObject()

--- Loads the animation dictionary passed through.
---@param dict string "The animation dict."
function LoadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

--- Loads the model passed through.
---@param model any "Model to Load"
function LoadModel(model)
    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(5)        
    end
end


---comment
---@param ped any "Ped to check"
---@param entity any "Entity to check."
---@param angleThreshold integer "The Angle Spread of the headings. Example: https://i.imgur.com/99Xyq70.png"
---@return boolean

function IsPedFacingEntity(ped, entity, angleThreshold)
    local pedHeading = GetEntityHeading(ped)
    local entityHeading = GetEntityHeading(entity)

    -- Convert the headings to radians
    local pedHeadingRad = math.rad(pedHeading)
    local entityHeadingRad = math.rad(entityHeading - 180)

    -- Calculate the forward vectors of the ped and the entity
    local pedForwardVector = vector2(math.cos(pedHeadingRad), math.sin(pedHeadingRad))
    local entityForwardVector = vector2(math.cos(entityHeadingRad), math.sin(entityHeadingRad))

    -- Calculate the dot product manually
    local dotProduct = pedForwardVector.x * entityForwardVector.x + pedForwardVector.y * entityForwardVector.y

    -- Calculate the angle difference
    local angleDifference = math.deg(math.acos(dotProduct))

    return angleDifference <= angleThreshold
end

RegisterNUICallback('resetnuifocus', function ()
    SetNuiFocus(false, false)
end)