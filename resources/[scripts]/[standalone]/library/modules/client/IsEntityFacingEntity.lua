Modules["IsEntityFacingEntity"] = function(entity, entity2, angleThreshold)
    local pedHeading = GetEntityHeading(entity)
    local entityHeading = GetEntityHeading(entity2)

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