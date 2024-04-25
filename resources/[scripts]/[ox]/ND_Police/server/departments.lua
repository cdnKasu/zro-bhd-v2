QBCore = exports['zro-core']:GetCoreObject()

RegisterNetEvent('qb-police:server:CreateLocker', function(location)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local stash = {
        id = 'PoliceLocker_'..location..'_'..Player.PlayerData.citizenid,
        label = location.. ' Personal Locker',
        slots = 30,
        weight = 125000,
        owner = Player.PlayerData.citizenid
    }
    print("Attempting to create stash: "..location..'_'..json.encode(stash))
    exports.ox_inventory:RegisterStash(stash.id, stash.label, stash.slots, stash.weight, stash.owner)
end)

RegisterNetEvent('qb-police:server:CreateEvidenceLocker', function(lockerNumber)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local stash = {
        id = 'PoliceEvidenceLocker_'..lockerNumber,
        label = 'Evidence',
        slots = 30,
        weight = 125000,
    }
    print("Attempting to create stash: "..json.encode(stash))
    exports.ox_inventory:RegisterStash(stash.id, stash.label, stash.slots, stash.weight)
end)

RegisterNetEvent('qb-police:server:CreateLaboratoryLocker', function(lockerNumber)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local stash = {
        id = 'PoliceLaboratoryLocker_'..lockerNumber,
        label = 'Laboratory',
        slots = 30,
        weight = 125000,
    }
    print("Attempting to create stash: "..json.encode(stash))
    exports.ox_inventory:RegisterStash(stash.id, stash.label, stash.slots, stash.weight)
end)