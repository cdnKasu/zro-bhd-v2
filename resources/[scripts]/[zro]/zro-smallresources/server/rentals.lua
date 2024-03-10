local QBCore = exports['zro-core']:GetCoreObject()

-- License Checks
QBCore.Functions.CreateCallback('zro-rentals:server:getDriverLicenseStatus', function(source, cb, licenseType)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local licenseTable = Player.PlayerData.metadata["licences"]

    if licenseTable.driver then
        cb(true)
    else
        cb(false)
    end
end)

RegisterServerEvent('zro-rental:server:rentalpapers', function(model, plate)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local info = {}
    info.rentalpapers_citizenid = Player.PlayerData.citizenid
    info.rentalpapers_rentername = Player.PlayerData.charinfo.firstname.." "..Player.PlayerData.charinfo.lastname
    info.rentalpapers_plate = plate
    info.rentalpapers_model = model
    -- Add item using data.
    exports.ox_inventory:AddItem(src, "rental_papers", 1, info)
end)

exports('rentalpapers:givekeys', function (useless, item, inventory, slot, source)
    local plate = inventory.items[slot].metadata.rentalpapers_plate
    TriggerEvent("zro-keys:server:givekeys", string.lower(plate), source)
end)

QBCore.Functions.CreateCallback('zro-rental:server:CashCheck',function(source, cb, money)
    local src = source 
    local Player = QBCore.Functions.GetPlayer(src)
    if Player.PlayerData.money.cash >= money then
        cb(true)
        Player.Functions.RemoveMoney('cash', money)
    else
        cb(false)
    end
end)

-- Test Commands
QBCore.Commands.Add("revokelicense", "RemoveLicense", {{name = "id", help = "ID of Player"}, {name = "license", help = "License of Player"}}, true, function(source, args)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player.PlayerData.job.name == "police" then
        if args[2] == "driver" or args[2] == "weapon" then
            local SearchedPlayer = QBCore.Functions.GetPlayer(tonumber(args[1]))
            if not SearchedPlayer then return end
            local licenseTable = SearchedPlayer.PlayerData.metadata["licences"]
            if not licenseTable[args[2]] then
                TriggerClientEvent('QBCore:Notify', src, "Player doesnt have that license", "error")
                return
            end
            licenseTable[args[2]] = false
            SearchedPlayer.Functions.SetMetaData("licences", licenseTable)
            TriggerClientEvent('QBCore:Notify', SearchedPlayer.PlayerData.source, "License yoinked", "error")
            TriggerClientEvent('QBCore:Notify', src, "License yoinked", "success")
        else
            TriggerClientEvent('QBCore:Notify', src, "Player doesnt have that license", "error")
        end
    else
        TriggerClientEvent('QBCore:Notify', src, "You are not a high enough rank to grant a license", "error")
    end
end)

QBCore.Commands.Add("grantlicense", "SHIT", {{name = "id", help = "SHIT"}, {name = "license", help = "SHIT"}}, true, function(source, args)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player.PlayerData.job.name == "police" then
        if args[2] == "driver" or args[2] == "weapon" then
            local SearchedPlayer = QBCore.Functions.GetPlayer(tonumber(args[1]))
            if not SearchedPlayer then return end
            local licenseTable = SearchedPlayer.PlayerData.metadata["licences"]
            if licenseTable[args[2]] then
                TriggerClientEvent('QBCore:Notify', src, "ALREADY GOT ONE BRO", "error")
                return
            end
            licenseTable[args[2]] = true
            SearchedPlayer.Functions.SetMetaData("licences", licenseTable)
        end
    end
end)