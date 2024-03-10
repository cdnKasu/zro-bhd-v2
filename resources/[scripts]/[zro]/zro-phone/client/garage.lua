local QBCore = exports['zro-core']:GetCoreObject()

-- Functions

local function findVehFromPlateAndLocate(plate)
    local gameVehicles = QBCore.Functions.GetVehicles()
    for i = 1, #gameVehicles do
        local vehicle = gameVehicles[i]
        if DoesEntityExist(vehicle) then
            if QBCore.Functions.GetPlate(vehicle) == plate then
                local vehCoords = GetEntityCoords(vehicle)
                -- SetNewWaypoint(vehCoords.x, vehCoords.y)
                TriggerEvent('zro-garages:client:trackVehicle', plate)
                return true
            end
        end
    end
end

-- NUI Callback

RegisterNUICallback('SetupGarageVehicles', function(_, cb)
    QBCore.Functions.TriggerCallback('zro-phone:server:GetGarageVehicles', function(vehicles)
        cb(vehicles)
    end)
end)

RegisterNUICallback('gps-vehicle-garage', function(data, cb)
    local veh = data.veh local plate = veh.plate
    -- print(json.encode(veh))
    TriggerEvent('zro-garages:client:trackVehicle', plate)
    exports['zro-phone']:PhoneNotification("GARAGE APP", 'Tracking: '..veh.fullname..'.', 'fas fa-car', '#b3e0f2', 3500)
    cb("ok")
end)

RegisterNUICallback('sellVehicle', function(data, cb)
    TriggerServerEvent('zro-phone:server:sendVehicleRequest', data)
    cb("ok")
end)

-- Events

RegisterNetEvent('zro-phone:client:sendVehicleRequest', function(data, seller)
    local success = exports['zro-phone']:PhoneNotification("VEHICLE SALE", 'Purchase '..data.plate..' for $'..data.price, 'fas fa-map-pin', '#b3e0f2', "NONE", 'fas fa-check-circle', 'fas fa-times-circle')
    if success then
        TriggerServerEvent("zro-phone:server:sellVehicle", data, seller, 'accepted')
    else
        TriggerServerEvent("zro-phone:server:sellVehicle", data, seller, 'denied')
    end
end)

RegisterNetEvent('zro-phone:client:updateGarages', function()
    SendNUIMessage({
        action = "UpdateGarages",
    })
end)