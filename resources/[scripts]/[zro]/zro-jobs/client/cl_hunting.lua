local QBCore = exports['zro-core']:GetCoreObject()
local baitCount = 0
local deerCount = 0
local peds = {
}

local HuntingData = {
    animalSpawned = {
        spawned = true,
        type = "deer",
    },
    bait = {
        baitType = "corn",
        baitCount = 0,
    }
}

LoadAnimDict = function(dict)
    while (not HasAnimDictLoaded("random@domestic")) do
        RequestAnimDict("random@domestic")
        Wait(10)
    end
end

--Functions
local function RemoveBait()
    DeleteEntity(bait)
    DeleteObject(bait)
    baitCount = baitCount - 1
end

local function pickupBait()
    local ped = PlayerPedId()
    TaskTurnPedToFaceCoord(ped, GetEntityCoords(bait), 1000)
    Wait(1000)
    TaskPlayAnim(ped, "random@domestic", "pickup_low", 3.0, 3.0, 1200, 0, 0, false, false, false)
    Wait(600)
    RemoveBait()
end

local function spawnDeer()
    print("Spawning Deer.")
    local coords = GetEntityCoords(bait)
    local radius = 150.0
    local x = coords.x + math.random(-radius,radius)
    local y = coords.y + math.random(-radius,radius)
    local outPosition
    repeat
        local worked, groundZ, normal = GetGroundZAndNormalFor_3dCoord(x, y, 1023.9)
        outPosition = vector3(x,y,groundZ)
        Wait(200)
        print("Coords: ", x, y, coords.z, outPosition)
    until outPosition.x > 1 or outPosition.x < -1
    local dist
    repeat
        local x = coords.x + math.random(-radius,radius)
        local y = coords.y + math.random(-radius,radius)
        local worked, groundZ, normal = GetGroundZAndNormalFor_3dCoord(x, y, 1023.9)
        outPosition = vector3(x, y, groundZ)
        dist = #(coords - outPosition)
        Wait(200)
        print("Distance:", dist)
    until dist > 50 and dist <= 150

    print(coords)
    print(outPosition)
    print(dist)
    animal = "a_c_deer"
    local hash = GetHashKey(animal)
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        Wait(10)
    end
    while not HasModelLoaded(hash) do
        Wait(10)
    end
    if outPosition.x > 1 or outPosition.x < -1 then
        Wait(math.random(5000,30000))
        repeat
            if dist > 50 and baitCount == 1 then
                baitAnimal = CreatePed(28, hash, outPosition.x, outPosition.y, outPosition.z, 0, true, false)
                -- SetEntityCoords(PlayerPedId(), outPosition.x, outPosition.y, outPosition.z, 0, 0, 0, false)
                deerCount = deerCount + 1
                print("Deer Successfully Spawned")
            else
                print("Bait was picked up before spawn")
            end
            if DoesEntityExist(baitAnimal) then
                local baitCoords = GetEntityCoords(bait)
                print("Entity Data: Exists | Coords", DoesEntityExist(baitAnimal), coords)
                TaskGoToCoordAnyMeans(baitAnimal,baitCoords,2.0,0,786603,0)
                SetEntityOnlyDamagedByPlayer(baitAnimal, true)
            end
            Wait(60000)
            local wherethebait = GetEntityCoords(bait)
            local datbitchthereornah = #(wherethebait - GetEntityCoords(baitAnimal))
            print("is dat bithc there? ", datbitchthereornah)
            if datbitchthereornah < 5 then
            repeat
                x = coords.x + math.random(-radius,radius)
                y = coords.y + math.random(-radius,radius)
                local worked, groundZ, normal = GetGroundZAndNormalFor_3dCoord(x, y, 1023.9)
                outPosition = vector3(x,y,groundZ)
                Wait(200)
            until outPosition.x > 1 or outPosition.x < -1
            end
        until datbitchthereornah < 5
        end
end


local function PlaceBait(baitType)
    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local baitModel = 'prop_bucket_02a'
    local offset = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.6, 0.6)

    print("using bait with type: "..baitType)

    if baitCount == 0 then
        LoadAnimDict("random@domestic")
        TaskPlayAnim(ped, "random@domestic", "pickup_low", 3.0, 3.0, 1200, 0, 0, false, false, false)
        Wait(600)
        bait = CreateObject(baitModel, offset.x, offset.y, offset.z, true, true, true)
        baitCount = baitCount + 1
        FreezeEntityPosition(bait, true)
        PlaceObjectOnGroundProperly(bait)
        exports['zro-target']:AddTargetEntity(bait, {
            options = {
                {
                    num = 1,
                    type = "client",
                    event = "zro-hunting:client:pickupbait",
                    icon = "fas fa-jar-wheat",
                    label = "Pick Up Bait",
                    interactionLabel = "Deer Bait",
                    canInteract = function()
                        if not IsPedInAnyVehicle(PlayerPedId()) then
                            return true
                        end
                    end
                },
            },
            distance = 1.5
        })
        if baitCount == 1 then
            Wait(200)
            spawnDeer()
        end
        CreateThread(function()
            while baitCount == 1 do
                Wait(5000)
                local pedCoords = GetEntityCoords(ped)
                local baitCoords = GetEntityCoords(bait)
                if GetDistanceBetweenCoords(pedCoords, baitCoords) > 100 and baitCount == 1 then
                    RemoveBait()
                    QBCore.Functions.Notify('You have gone too far from the bait, and an animal stole it!', 'error', 7500)
                    break
                end
            end
        end)
    else
        QBCore.Functions.Notify('You already have bait on the ground!', 'error', 7500)
    end
end

-- Commands to test
RegisterNetEvent('zro-hunting:client:pickupbait', function(data)
    if deerCount == 0 then
        pickupBait()
    else
        QBCore.Functions.Notify('There is already a deer on the way!', 'error', 7500)
    end
end)

RegisterCommand('PlaceBait', function ()
    PlaceBait()
end, false)

RegisterCommand('RemoveBait', function()
    RemoveBait()
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        DeleteEntity(bait)
    end
end)

exports("hunting_use_deer_corn_bait", function(data, slot)
    print(json.encode(data), slot)
    print("hunting_use_deer_corn_bait triggered")
    PlaceBait("deer_bait_bag")
end)