local QBCore = exports['zro-core']:GetCoreObject()
Config = lib.load("data.config")
local activeLoop = false

AddEventHandler("ox_inventory:currentWeapon", function(weaponData)
    local ammo = weaponData?.ammo
    
    if not ammo or activeLoop then
        activeLoop = false
        return
    end
    
    activeLoop = true

    while ammo and activeLoop do
        Wait(0)

        if IsPedShooting(cache.ped) then
            TriggerEvent("ND_Police:playerJustShot", weaponData)
        end
    end
end)

AddEventHandler("ND_Police:playerUnloaded", function()
    LocalPlayer.state:set('isCuffed', false, true)
    LocalPlayer.state:set('isEscorted', false, true)
end)

exports.ox_target:addGlobalVehicle({
    {
        icon = "fa-solid fa-car-side",
        label = "Impound vehicle",
        groups = Config.policeGroups,
	    distance = 1.5,
        onSelect = function(data)
            local input = lib.inputDialog("Impound vehicle", {
                {
                    type = "number",
                    label = "Impound reclaim price",
                    description = "How much does the owner have to pay to reclaim the vehicle from the impound?",
                    icon = "dollar-sign",
                    min = Config.minImpoundPrice,
                    max = Config.maxImpoundPrice,
                    default = Config.defaultImpoundPrice
                }
            })
            
            local impoundReclaimPrice = input and input[1]
            if not impoundReclaimPrice then return end

            local alert = lib.alertDialog({
                header = "Impound vehicle",
                content = ("Vehicle will be deleted and if it's owned by a player, they will be able to pick it up at the impound for $%s."):format(impoundReclaimPrice),
                centered = true,
                cancel = true
            })
 
            if alert ~= "confirm" then return end
            TriggerServerEvent("ND_Police:impoundVehicle", VehToNet(data.entity), impoundReclaimPrice)
        end
    }
})

RegisterNetEvent("qb-police:client:openStash", function()
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    print(PlayerJob.name)
    if PlayerJob.name ~= 'police' then
        QBCore.Functions.Notify('You do not have a locker here!', 'error', 7500)
        return
    end
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "LockerOpen", 0.4)
    Wait(50)
    print(json.encode(PlayerData))
    TriggerServerEvent('qb-police:server:CreateLocker', LOCATION, CID)
    local stashid = 'PoliceLocker_'..PlayerData.citizenid
    print(stashid)
    exports.ox_inventory:openInventory('stash', {id=stashid, owner=PlayerData.citizenid})
end)

CreateThread(function()
    -- Toggle Duty
    -- for k, v in pairs(Config.Locations["duty"]) do
    --     exports['zro-target']:AddBoxZone("PoliceDuty_"..k, vector3(v.x, v.y, v.z), 1, 1, {
    --         name = "PoliceDuty_"..k,
    --         heading = 11,
    --         debugPoly = false,
    --         minZ = v.z - 1,
    --         maxZ = v.z + 1,
    --     }, {
    --         options = {
    --             {
    --                 type = "client",
    --                 event = "zro-police:ToggleDuty",
    --                 icon = "fas fa-sign-in-alt",
    --                 label = "Sign In",
    --                 job = "police",
    --             },
    --         },
    --         distance = 1.5
    --     })
    -- end

    -- Personal Stash
    for k, v in pairs(Shared.Locations["stash"]) do
        exports['zro-target']:AddBoxZone("PoliceStash_"..k, vector3(v.x, v.y, v.z), 1.5, 1.5, {
            name = "PoliceStash_"..k,
            heading = 11,
            debugPoly = false,
            minZ = v.z - 1,
            maxZ = v.z + 1,
        }, {
            options = {
                {
                    type = "client",
                    event = "qb-police:client:openStash",
                    icon = "fas fa-dungeon",
                    label = "Open Personal Locker",
                    job = "police",
                },
            },
            distance = 1.5
        })
    end

    -- Police Trash
    -- for k, v in pairs(Config.Locations["trash"]) do
    --     exports['zro-target']:AddBoxZone("PoliceTrash_"..k, vector3(v.x, v.y, v.z), 1, 1.75, {
    --         name = "PoliceTrash_"..k,
    --         heading = 11,
    --         debugPoly = false,
    --         minZ = v.z - 1,
    --         maxZ = v.z + 1,
    --     }, {
    --         options = {
    --             {
    --                 type = "client",
    --                 event = "qb-police:client:openTrash",
    --                 icon = "fas fa-trash",
    --                 label = "Open Trash",
    --                 job = "police",
    --             },
    --         },
    --         distance = 1.5
    --     })
    -- end

    -- -- Fingerprint
    -- for k, v in pairs(Config.Locations["fingerprint"]) do
    --     exports['zro-target']:AddBoxZone("PoliceFingerprint_"..k, vector3(v.x, v.y, v.z), 2, 1, {
    --         name = "PoliceFingerprint_"..k,
    --         heading = 11,
    --         debugPoly = false,
    --         minZ = v.z - 1,
    --         maxZ = v.z + 1,
    --     }, {
    --         options = {
    --             {
    --                 type = "client",
    --                 event = "qb-police:client:scanFingerPrint",
    --                 icon = "fas fa-fingerprint",
    --                 label = "Open Fingerprint",
    --                 job = "police",
    --             },
    --         },
    --         distance = 1.5
    --     })
    -- end

    -- -- Armoury
    -- for k, v in pairs(Config.Locations["armory"]) do
    --     exports['zro-target']:AddBoxZone("PoliceArmory_"..k, vector3(v.x, v.y, v.z), 5, 1, {
    --         name = "PoliceArmory_"..k,
    --         heading = 11,
    --         debugPoly = false,
    --         minZ = v.z - 1,
    --         maxZ = v.z + 1,
    --     }, {
    --         options = {
    --             {
    --                 type = "client",
    --                 event = "qb-police:client:openArmoury",
    --                 icon = "fas fa-swords",
    --                 label = "Open Armory",
    --                 job = "police",
    --             },
    --         },
    --         distance = 1.5
    --     })
    -- end

end)