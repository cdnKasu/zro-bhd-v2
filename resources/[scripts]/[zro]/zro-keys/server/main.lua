local QBCore = exports['zro-core']:GetCoreObject()
local VehicleList = {}
local EventTransactions = {}

-- Callbacks:
lib.callback.register('zro-keys:server:callback:requestsync', function(source)
    local KeyList = VehicleList[source]
    return KeyList or {}
end)

lib.callback.register('zro-keys:server:callback:validateevent', function(source, data)
    if data then
        local vehPlate = string.lower(data.plate)
        local id = data.id
        if EventTransactions[source] then
            if EventTransactions[source].id == id then
                if EventTransactions[source].plate == vehPlate then
                    EventTransactions[source] = nil
                    return true
                else
                    EventTransactions[source] = nil
                    return false
                end
            else
                EventTransactions[source] = nil
                return false
            end
        else
            return false
        end
    else
        return false
    end

    return false
end)

RegisterCommand("quit", function (source, args)
    print(json.encode(args))
end, false)

RegisterCommand("analBlake", function (source, args)
    print(json.encode(args))
end, false)

AddEventHandler("playerDropped", function (disconnectReason)
    print("playerDropped for: ")
    print(disconnectReason)
end)

RegisterNetEvent('zro-keys:server:givekeys', function(plate, srcOverride)
    local source = source
    if srcOverride then source = srcOverride end
    if not VehicleList[source] then VehicleList[source] = {} end
    plate = string.lower(plate)
    if not VehicleList[source][plate] then
        VehicleList[source][plate] = true
        local id = os.time().."-"..source
        EventTransactions[source] = {id = id, plate = plate}
        print("Added event transation: "..json.encode(EventTransactions[source]))
        print("Triggering Client Event: "..'zro-keys:client:getkeys', source, id, plate)
        TriggerClientEvent('zro-keys:client:getkeys', source, id, plate)
        Wait(10000)
        -- Clear Transaction After 10 Seconds
        EventTransactions[source] = nil
    end
end)

RegisterNetEvent('zro-keys:server:removekeys', function(source, plate)
    plate = string.lower(plate)
    if VehicleList[source][plate] then
        VehicleList[source][plate] = nil
    end
end)

RegisterNetEvent('zro-keys:server:setlockstate', function(vehNet, newState)
    print("[zro-keys] | Setting Door Lock State for Net: "..vehNet.." to: "..tostring(newState))
    SetVehicleDoorsLocked(NetworkGetEntityFromNetworkId(vehNet), newState)
    TriggerClientEvent("zro-keys:client:setlockstate", -1, vehNet, newState)
end)

