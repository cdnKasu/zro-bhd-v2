local QBCore = exports['zro-core']:GetCoreObject()
local DisconnectedPlayers = {}
local _resourceName = GetCurrentResourceName()
local library = exports['library']:LoadModule({"DebugPrint"})

QBCore.Functions.CreateCallback('zro-spawn:server:getOwnedHouses', function(_, cb, cid)
    if cid ~= nil then
        local houses = MySQL.query.await('SELECT * FROM player_houses WHERE citizenid = ?', {cid})
        if houses[1] ~= nil then
            cb(houses)
        else
            cb(nil)
        end
    else
        cb(nil)
    end
end)


RegisterNetEvent('playerDropped', function(disconnectReason)
    local src = source
    local plyPed = GetPlayerPed(src)
    local plyCoords = GetEntityCoords(plyPed)
    local player = QBCore.Functions.GetPlayer(src)
    local cid = player?.PlayerData?.citizenid

    if not cid then
        return
    end

    DisconnectedPlayers[cid] = {
        coords = plyCoords,
        time = os.time(),
        reason = disconnectReason,
    }
end)

QBCore.Functions.CreateCallback('zro-spawn:spawnLastLocation', function(source, cb)
    local src = source
    local cid = QBCore.Functions.GetPlayer(src).PlayerData.citizenid

    if DisconnectedPlayers[cid] then
        if os.time() - DisconnectedPlayers[cid].time >= 600 then
            if Shared.Debug then
                library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "^7[^2Last Location^7] - ^1It's been over 10 minutes so player's last location is invalid!")
            end
            DisconnectedPlayers[cid] = nil
            cb(false)
            return false    
        end

        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "^7[^2Last Location^7] - ^2Player Can Spawn At Last Location!")
        end

        cb(DisconnectedPlayers[cid].coords)
        return true
    else
        cb(false)
        return false
    end
end)