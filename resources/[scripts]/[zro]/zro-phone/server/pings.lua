local QBCore = exports['zro-core']:GetCoreObject()

RegisterNetEvent("zro-phone:server:sendPing", function(id)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local Shitter = tonumber(id)
    local Other = QBCore.Functions.GetPlayer(Shitter)
    local HasVPN = Player.Functions.GetItemByName(Config.VPNItem)
    local name = HasVPN and 'Anonymous' or Player.PlayerData.charinfo.firstname

    if not Other then return TriggerClientEvent('zro-phone:client:CustomNotification', src, "PING", 'A person with the paypal ('..Shitter..') doesn\'t exist!', 'fas fa-map-pin', '#b3e0f2', 7500)    end

    local info = { type = 'ping', Other = Shitter, Player = src, Name = name, OtherName = Other.PlayerData.charinfo.firstname }
    if Player.PlayerData.citizenid ~= Other.PlayerData.citizenid then
        TriggerClientEvent("zro-phone:client:sendNotificationPing", Shitter, info)
        TriggerClientEvent('zro-phone:client:CustomNotification', src, "PING", 'Ping sent to: '..OtherName..'!', 'fas fa-map-pin', '#b3e0f2', 7500)
    else
        TriggerClientEvent('zro-phone:client:CustomNotification', src, "PING", "You cannot ping yourself.", 'fas fa-map-pin', '#b3e0f2', 7500)

    end
end)

RegisterNetEvent("zro-phone:server:sendingPing", function(Other, Player, Name, OtherName)
    TriggerClientEvent('zro-phone:client:CustomNotification', Player, "PING", OtherName..' Accepted Your Ping! Their location is marked.', 'fas fa-map-pin', '#b3e0f2', 7500)
    TriggerClientEvent("zro-phone:client:sendPing", Other, Name, GetEntityCoords(GetPlayerPed(Player)))
end)