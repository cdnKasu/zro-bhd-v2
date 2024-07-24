-- local PedsSpawned = false
-- local SpawnedPeds = {};
-- local JobInfo = {};
-- local VehicleSpawned = false;

-- function SpawnTaxiPeds()
--     if not Config.Taxi.Locations or not next(Config.Taxi.Locations) or PedsSpawned then return end
--     for i = 1, #Config.Taxi.Locations do
--         local current = Config.Taxi.Locations[i]
--         current.pedmodel = type(current.pedmodel) == 'string' and joaat(current.pedmodel) or current.pedmodel
--         RequestModel(current.pedmodel)
--         while not HasModelLoaded(current.pedmodel) do
--             Wait(0)
--         end
--         local ped = CreatePed(0, current.pedmodel, current.pedcoords[1], current.pedcoords[2], current.pedcoords[3], current.pedcoords[4], false, false)
--         FreezeEntityPosition(ped, true)
--         SetEntityInvincible(ped, true)
--         SetBlockingOfNonTemporaryEvents(ped, true)
--         exports['zro-target']:AddTargetEntity(ped, {
--             options =  {
--                 {
--                     type = "client",
--                     label = "Talk to Manager",
--                     interactionLabel = "Cab Company Manager",
--                     icon = "fas fa-person",
--                     action = function(entity)
--                         TriggerEvent("zro-jobs:client:taxi:dialog", entity, i)
--                     end,
--                 },
--             },
--             distance = 2.0
--         })
--         SpawnedPeds[#SpawnedPeds+1] = ped
--     end
--     PedsSpawned = true
-- end

-- function DeleteTaxiPeds()
--     for i = 1, #SpawnedPeds, 1 do
--         DeletePed(SpawnedPeds[i])
--     end
-- end

-- RegisterNetEvent('zro-jobs:client:taxi:dialog', function(entity, location)
--     local dialogData = {
--         asker = "Richard Cabot",
--         question = "What can I do for you?",
--         options = {
--             [1] = "I want to get out there and pick up some passengers!",
--             [2] = "Actually, nevermind.",
--         },
--     }

--     StopCurrentPlayingAmbientSpeech(entity --[[ Ped ]])

--     local speech = "Generic_Hi"
--     local chance = math.random(2)

--     if chance == 1 then
--         speech = "Generic_Hows_It_Going"
--     end

--     PlayPedAmbientSpeechNative(
--         entity --[[ Ped ]], 
--         speech --[[ string ]], 
--         "Speech_Params_Force" --[[ string ]]
--     )

--     local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(dialogData, entity))

--     if selectedOption == 1 then
--         print("I need to get a job!")
--         TriggerEvent("zro-jobs:client:taxi:getjob", location)
--     elseif selectedOption == 2 or selectedOption == "none" then
--         StopCurrentPlayingAmbientSpeech(entity --[[ Ped ]])

--         PlayPedAmbientSpeechNative(
--             entity --[[ Ped ]], 
--             "Generic_Bye" --[[ string ]], 
--             "Speech_Params_Force" --[[ string ]]
--         )
--     end
-- end)


-- RegisterNetEvent('zro-jobs:client:taxi:getjob', function(i)
--     local CurrentLocation = Config.Taxi.Locations[i]

--     if IsAnyVehicleNearPoint(CurrentLocation.car.coords.x, CurrentLocation.car.coords.y, CurrentLocation.car.coords.z, 5.0) then
--         QBCore.Functions.Notify("There is something in the way!", "error", 4500)
--         return
--     end

--     if VehicleSpawned then
--         QBCore.Functions.Notify('You already have a vehicle out!', 'error', 7500)
--         return
--     end

--     local player = PlayerPedId()
--     QBCore.Functions.SpawnVehicle('taxi', function(vehicle)
--         SetEntityHeading(vehicle, CurrentLocation.car.coords.w)
--         -- TaskWarpPedIntoVehicle(player, vehicle, -1)
--         SetVehicleEngineOn(vehicle, true, true)
--         SetVehicleDirtLevel(vehicle, 0.0)
--         exports['zro-fuel']:SetFuel(vehicle, 100)
--         VehicleSpawned = true
--         local vehicleLabel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
--         vehicleLabel = GetLabelText(vehicleLabel)
--         local plate = GetVehicleNumberPlateText(vehicle)
--         local make = GetMakeNameFromVehicleModel(
--             GetEntityModel(vehicle) --[[ Hash ]]
--         )
--         make = GetLabelText(make)
--         TriggerServerEvent('zro-rental:server:rentalpapers', make.." "..vehicleLabel, plate)
--     end, CurrentLocation.car.coords, true)
-- end)

-- RegisterCommand('taxiLight', function ()
--     local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
--     print(IsTaxiLightOn(vehicle))
--     SetTaxiLights(
-- 	    vehicle --[[ Vehicle ]], 
--         not IsTaxiLightOn(vehicle) --[[ boolean ]]
--     )
--     print("New Taxi Light Status: "..IsTaxiLightOn(vehicle))
-- end, false)