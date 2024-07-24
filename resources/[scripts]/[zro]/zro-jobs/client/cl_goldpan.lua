-- local QBCore = exports['zro-core']:GetCoreObject()

-- RegisterCommand("testpan", function()
--     GroundHashCheck()
--     ZoneCheck()
-- end)

-- function IsPedInWater(playerPed)
--     local playerPos = GetEntityCoords(playerPed)
--     local waterHeight = GetWaterHeight(playerPos.x, playerPos.y, playerPos.z)
--     if type(waterHeight) == 'number' and waterHeight ~= -100000.0 then
--         -- Adjust this threshold based on your preference
--         local waterThreshold = 1.0
--         if playerPos.z < waterHeight + waterThreshold then
--             return true
--         end
--     end
--     return false
-- end

-- function GroundHashCheck()
--     local playerPed = PlayerPedId()
--     local playerPosition = GetEntityCoords(playerPed)
--     local shapeTestHandle = StartShapeTestCapsule(
--         playerPosition.x, playerPosition.y, playerPosition.z,
--         playerPosition.x, playerPosition.y, playerPosition.z - 1.0, -- Adjust the Z value to your desired height
--         1.2, -- Adjust the capsule radius as needed
--         1, -- The collision flag (10 = Solid & Missiles)
--         playerPed, -- Ignore the player's ped
--         7 -- Ignore vegetation and prop
--     )
--     local retval, hit, endCoords, surfaceNormal, materialHash, entityHit = GetShapeTestResultIncludingMaterial(shapeTestHandle)
--     if hit then
--         local cleanMaterialHash = materialHash & 0xFFFFFFFF  -- Convert to unsigned integer
--         if IsGroundMaterialGoldPanWorthy(cleanMaterialHash) and IsEntityInWater(playerPed) and not IsPedSwimming(playerPed) then
--             print("YES")
--         elseif IsEntityInWater(playerPed) and playerPosition.z <= 3.0 and not IsPedSwimming(playerPed) then
--             print("YES")
--         else
--             print("NO. AND PLAYER Z COORD IS: ".. playerPosition.z)
--         end
--     else
--         print("No collision detected.")
--     end
-- end

-- function IsGroundMaterialGoldPanWorthy(materialHash)
--     local softGroundMaterials = Config.GroundHashes

--     return softGroundMaterials[materialHash] or false
-- end

-- function ZoneCheck()
--     local ped = PlayerPedId()
--     local pedCoords = GetEntityCoords(ped)
--     local zoneName = (GetNameOfZone(pedCoords))
--     print("Checking Zone for Player: "..ped.." --> returned: "..zoneName.." or "..Config.MapZones[zoneName].name)
--     return zoneName
-- end