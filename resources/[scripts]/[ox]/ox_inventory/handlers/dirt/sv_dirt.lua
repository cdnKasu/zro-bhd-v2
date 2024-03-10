local QBCore = exports['zro-core']:GetCoreObject()

RegisterNetEvent('zro-inventory:server:dirt:givedirt', function(dirt_id, dirt_location)
    if dirt_id then
        local src = source
        local Player = QBCore.Functions.GetPlayer(src).PlayerData
        local plyCid = Player.citizenid
        
            -- Add Dirt Item --
            local info = {
                dirt_location = dirt_location
            }

            print("Player: "..plyCid.." has recieved some: "..dirt_id.." | from: "..dirt_location)
            exports.ox_inventory:AddItem(src, dirt_id, 1, info)
    end
end)