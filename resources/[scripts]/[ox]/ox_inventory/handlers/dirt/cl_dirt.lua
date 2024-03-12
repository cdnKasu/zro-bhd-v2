local QBCore = exports['zro-core']:GetCoreObject()

RegisterNetEvent('zro-inventory:client:dirt:dig', function(itemInfo)
    TriggerEvent('ox_inventory:itemNotify', { itemInfo, 'ui_use', 1})
    local isRipe = GroundHashCheck()
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    if isRipe then
        QBCore.Functions.Progressbar('digdirt', 'Digging dirt..', 10000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            exports["zro-emotes"]:EmoteCommandStart("garden", textureVariation)
        }, {}, {}, function() -- Play When Done
            local dirtZone = ZoneCheck()
            TriggerServerEvent('zro-inventory:server:dirt:givedirt', "dirt", dirtZone)
            local trowel = GetClosestObjectOfType(pedCoords.x, pedCoords.y, pedCoords.z, 4.0, `prop_cs_trowel`, false, false, false)
            SetEntityAsMissionEntity(trowel, false, false)
            DeleteEntity(trowel)
        end, function() -- Play When Cancel
            local trowel = GetClosestObjectOfType(pedCoords.x, pedCoords.y, pedCoords.z, 4.0, `prop_cs_trowel`, false, false, false)
            SetEntityAsMissionEntity(trowel, false, false)
            DeleteEntity(trowel)
        end)
    else
        QBCore.Functions.Notify('You cannot dig here!', 'error', 7500)
    end
end)

function GroundHashCheck()
    local playerPosition = GetEntityCoords(PlayerPedId())
    local shapeTestHandle = StartShapeTestCapsule(
        playerPosition.x, playerPosition.y, playerPosition.z,
        playerPosition.x, playerPosition.y, playerPosition.z - 1.0,
        1.2,
        1,
        PlayerPedId(),
        7
    )
    local retval, hit, endCoords, surfaceNormal, materialHash, entityHit = GetShapeTestResultIncludingMaterial(shapeTestHandle)
    if hit then
        local cleanMaterialHash = materialHash & 0xFFFFFFFF
        local zoneInfo = ZoneCheck()

        if IsGroundRipeForDigging(cleanMaterialHash) then
            -- print("isgroundripefordigging: YES")
            -- print("Zone: " .. zoneInfo)
            return true
        else
            -- print("isgroundripefordigging: NO")
            -- print("Zone: " .. zoneInfo)
            return false
        end
    else
        -- print("No collision detected.")
        return false
    end
end

function IsGroundRipeForDigging(materialHash)
    local softGroundMaterials = SHDirt.GroundHashes
    return softGroundMaterials[materialHash] or false
end

function ZoneCheck()
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local zoneName = string.upper(GetNameOfZone(pedCoords.x, pedCoords.y, pedCoords.z))
    -- print("Checking Zone for Player: "..ped.." --> returned: "..zoneName.." or "..SHDirt.MapZones[zoneName].name)
    return SHDirt.MapZones[zoneName].name
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        Wait(500)
        exports.ox_inventory:displayMetadata({
            dirt_location = "Dirt From",
        })
    end
end)

AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
    if GetResourceState('ox_inventory'):match("start") then
        exports.ox_inventory:displayMetadata({
            dirt_location = "Dirt From",
        })
    end
end)

if LocalPlayer.state['isLoggedIn'] then
    exports.ox_inventory:displayMetadata({
        dirt_location = "Dirt From",
    })
end

exports('dirt_trowel_used', function(data, slot)
    TriggerEvent('zro-inventory:client:dirt:dig', data)
end)