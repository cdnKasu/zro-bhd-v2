-- Declare Natives
local GetOffsetFromEntityInWorldCoords = GetOffsetFromEntityInWorldCoords
local CastRayPointToPoint = CastRayPointToPoint
local GetShapeTestResult = GetShapeTestResult

-- Create Module ` GetVehicleInDirection ` --
Modules["GetVehicleInDirection"] = function(coordFromOffset, coordToOffset)
    local coordFrom = GetOffsetFromEntityInWorldCoords(_playerPed, coordFromOffset.x, coordFromOffset.y, coordFromOffset.z)
    local coordTo = GetOffsetFromEntityInWorldCoords(_playerPed, coordToOffset.x, coordToOffset.y, coordToOffset.z)

    local rayHandle = CastRayPointToPoint(coordFrom.x, coordFrom.y, coordFrom.z, coordTo.x, coordTo.y, coordTo.z, 10, _playerPed, 0)
    local _, _, _, _, vehicle = GetShapeTestResult(rayHandle)
    return vehicle
end exports("GetVehicleInDirection", Modules["GetVehicleInDirection"])