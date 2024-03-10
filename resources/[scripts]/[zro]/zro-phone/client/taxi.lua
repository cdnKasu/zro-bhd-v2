local QBCore = exports['zro-core']:GetCoreObject()

RegisterNUICallback('GetAvailableTaxiDrivers', function(_, cb)
    QBCore.Functions.TriggerCallback('zro-phone:server:GetAvailableTaxiDrivers', function(drivers)
        cb(drivers)
    end)
end)