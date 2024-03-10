local QBCore = exports['zro-core']:GetCoreObject()
local rope
local revving = false
local yoink = 0
local ATMModels = {
    "prop_atm_01",
    "prop_atm_02",
    "prop_atm_03",
    "prop_fleeca_atm"
}

function ClosestATM(coords)
    local atm = nil
    for i = 1, #ATMModels do
        local currentATM = ATMModels[i]
        atm = GetClosestObjectOfType(coords.x, coords.y, coords.z, 3.0, GetHashKey(currentATM), true, true, true)
        if atm ~= 0 then break end
    end
    return GetEntityCoords(atm), atm
end

function ClosestVehicle()
    local vehicle = QBCore.Functions.GetClosestVehicle()
    return vehicle
end

function AttachRope()
    print("AttachRope function called")
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local atmCoords, atm = ClosestATM(coords)
    print("AttachRope ATM ".. atm)
    local vehicle = ClosestVehicle()
    RopeLoadTextures()
    while not RopeAreTexturesLoaded() do
        Wait(0)
        RopeLoadTextures()
    end
    while not atm do
        Wait(0)
    end
    rope = AddRope(atmCoords.x, atmCoords.y, atmCoords.z, 0, 0, 0, 2.0, 2, 7.0, 0.0, 1.0, false, false, false, 1.0, true)
    print("AttachRope ATM Coords ".. atmCoords.x, atmCoords.y, atmCoords.z)
    while not rope do
        Wait(0)
    end
    local vehicleCoords = GetEntityCoords(vehicle)
    local boot = GetEntityBoneIndexByName(vehicle, "boot")
    local bootBone = GetWorldPositionOfEntityBone(vehicle, boot)
    local weiner = AttachEntitiesToRope(rope, atm, vehicle, atmCoords.x, atmCoords.y, atmCoords.z+0.98, bootBone.x, bootBone.y, bootBone.z, 7.0, false, false, nil, nil)
    CreateThread(function()
        revving = true
        while true do
            Wait(100)
            local length = GetRopeLength(rope)
            if length >= 7 and GetVehicleCurrentRpm(vehicle) > 0.21 then
                yoink = yoink + 1
                print(yoink)
            elseif yoink >= 1 and GetVehicleCurrentRpm(vehicle) < 0.21 then
                yoink = yoink - 1
                if yoink == 0 then break end
                print(yoink)
            end
            if yoink == 0 then revving = false end
        end
    end)
    print(rope, atm, vehicle, atmCoords.x, atmCoords.y, atmCoords.z, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
    print("AttachRope Rope and Vehicle ".. rope, vehicle)
end


RegisterCommand('cock', function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local atmCoords, atm = ClosestATM(playerCoords)
    local vehicle = ClosestVehicle()
    print(atmCoords, atm, vehicle)
    AttachRope()
end, false)
