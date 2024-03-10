local QBCore = exports['zro-core']:GetCoreObject()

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

QBCore.Commands.Add("-ForceDC", "", {}, false, function(source, args)
    local src = source
    local plyPed = GetPlayerPed(src)
    local plyCoords = tostring(GetEntityCoords(plyPed))
    local curTime = os.time()
    local cid = QBCore.Functions.GetPlayer(src).PlayerData.citizenid

    local result = MySQL.Sync.fetchAll('SELECT * FROM disconnects WHERE `cid` = ?', {cid})

    if result then
        MySQL.Async.execute('DELETE FROM disconnects WHERE `cid` = ?', {cid})
        Wait(500)
        MySQL.Async.execute('INSERT INTO `disconnects` (cid, disconnecttime, lastlocation, reason) VALUES (@cid, @disconnecttime, @lastlocation, @reason)', {
            ['@cid'] = cid, 
            ['@disconnecttime'] = curTime, 
            ['@lastlocation'] = plyCoords, 
            ['@reason'] = 'testing command'
        },   
            function(affectedRows)
                -- print("Player dropped, allowing respawn @ last location, for ten minutes...")
            end)
        -- MySQL.Async.execute('INSERT INTO disconnects (x, y, z, playerId) VALUES (@x, @y, @z, @id)',
        --     { ['x'] = pos.x, ['y'] = pos.y, ['z'] = pos.z, ['id'] = player.id },
        --     function(affectedRows)
        --         print(affectedRows)
        --     end
        -- )
    
    elseif cid and curTime and plyCoords then 
        MySQL.Async.execute('INSERT INTO `disconnects` (`cid`, `disconnecttime`, `lastlocation`) VALUES', {cid, curTime, plyCoords, disconnectReason}) -- INSERT INTO `fuel_stations` (`location`, `owned`, `owner`, `fuel`, `fuelprice`, `balance`) VALUES (1, 0, '0', 100000, 3, 0);
    end
end, "admin")


RegisterNetEvent('playerDropped', function(disconnectReason)
    local src = source
    local plyPed = GetPlayerPed(src)
    local plyCoords = tostring(GetEntityCoords(plyPed))
    local curTime = os.time()
    local cid = QBCore.Functions.GetPlayer(src).PlayerData.citizenid

    local result = MySQL.Sync.fetchAll('SELECT * FROM disconnects WHERE `cid` = ?', {cid})

    if result then
        MySQL.Async.execute('DELETE FROM disconnects WHERE `cid` = ?', {cid})
        Wait(500)
        MySQL.Async.execute('INSERT INTO `disconnects` (cid, disconnecttime, lastlocation, reason) VALUES (@cid, @disconnecttime, @lastlocation, @reason)', {
            ['@cid'] = cid, 
            ['@disconnecttime'] = curTime, 
            ['@lastlocation'] = plyCoords, 
            ['@reason'] = disconnectReason
        },   
            function(affectedRows)
                -- print("Player dropped, allowing respawn @ last location, for ten minutes...")
            end)
        -- MySQL.Async.execute('INSERT INTO disconnects (x, y, z, playerId) VALUES (@x, @y, @z, @id)',
        --     { ['x'] = pos.x, ['y'] = pos.y, ['z'] = pos.z, ['id'] = player.id },
        --     function(affectedRows)
        --         print(affectedRows)
        --     end
        -- )
    
    elseif cid and curTime and plyCoords then 
        MySQL.Async.execute('INSERT INTO `disconnects` (`cid`, `disconnecttime`, `lastlocation`) VALUES', {cid, curTime, plyCoords, disconnectReason}) -- INSERT INTO `fuel_stations` (`location`, `owned`, `owner`, `fuel`, `fuelprice`, `balance`) VALUES (1, 0, '0', 100000, 3, 0);
    end
end)

QBCore.Functions.CreateCallback('zro-spawn:spawnLastLocation', function(source, cb)
    local src = source
    local cid = QBCore.Functions.GetPlayer(src).PlayerData.citizenid

    local result = MySQL.Sync.fetchAll('SELECT * FROM disconnects WHERE `cid` = ?', {cid})

    if result then
        local data = result[1]
        if data == nil then return end
        local logOutTime = data.disconnecttime
        local lastlocation = data.lastlocation
        local currentTime = os.time()
        -- Lined out code is a 10 minute timer, if they disconected, within this 10 minutes they can reconnect, currently, its whenever.
        -- if currentTime - logOutTime > 600 then
        --     cb(false)
        -- else
            if not lastlocation then
                cb(false)
            else
                cb(lastlocation)
            end
        -- end
    else
        cb(false)
    end

end)