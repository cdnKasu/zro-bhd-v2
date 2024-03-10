RegisterNetEvent('zro-radial:server:RemoveStretcher', function(pos, stretcherObject)
    TriggerClientEvent('zro-radial:client:RemoveStretcherFromArea', -1, pos, stretcherObject)
end)

RegisterNetEvent('zro-radial:Stretcher:BusyCheck', function(id, type)
    TriggerClientEvent('zro-radial:Stretcher:client:BusyCheck', id, source, type)
end)

RegisterNetEvent('zro-radial:server:BusyResult', function(isBusy, otherId, type)
    TriggerClientEvent('zro-radial:client:Result', otherId, isBusy, type)
end)