local QBCore = exports['zro-core']:GetCoreObject()
local hasCarRented = false
local vehicleRented = nil
local peds = {
}

local comma_value = function(n) -- credit http://richard.warburton.it
    local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
    return left..(num:reverse():gsub('(%d%d%d)','%1,'):reverse())..right
end

-- Ped Thread
CreateThread( function()
    for i = 1, #Config.RentalPeds, 1 do
        local model = GetHashKey(Config.RentalPeds[i].pedmodel)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end

        peds[i] = {}
        local coords = Config.RentalPeds[i].pedcoords
        peds[i].ped = CreatePed(0, model, coords.x, coords.y, coords.z, coords.h, false, false)
        FreezeEntityPosition(peds[i].ped, true)
        SetEntityInvincible(peds[i].ped, true)
        SetBlockingOfNonTemporaryEvents(peds[i].ped, true)
        SetPedCanBeTargetted(peds[i].ped, false)
        TaskStartScenarioInPlace(peds[i].ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)

        exports['zro-target']:AddTargetEntity(peds[i].ped, {
            options = {
                {
                    num = 1,
                    type = "client",
                    action = function()
                        if Config.RentalPeds[i].licensetype == "pilot" or Config.RentalPeds[i].licensetype == "driver" then
                            TriggerEvent("zro-rental:client:LicenseCheck", Config.RentalPeds[i].licensetype, i)
                        else
                            TriggerEvent("zro-rental:client:openMenu", Config.RentalPeds[i].menutype, i)
                        end
                    end,
                    icon = "fa-solid fa-clipboard-list",
                    label = "Rent a vehicle",
                    interactionLabel = Config.RentalPeds[i].interactionlabel,
                    LicenseType = Config.RentalPeds[i].licensetype,
                    MenuType = Config.RentalPeds[i].menutype,
                },
            },
            distance = 3.1,
        })
    end
end)

RegisterNetEvent('zro-rental:client:LicenseCheck', function(license, i)
    if license == "driver" then
        QBCore.Functions.TriggerCallback("zro-rentals:server:getDriverLicenseStatus", function(hasLicense)
            if hasLicense  then
                TriggerEvent('zro-rental:client:openMenu', "vehicle", i)
                MenuType = "vehicle"
            else
                QBCore.Functions.Notify('You need a drivers license to rent a car!', 'error', 7500)
            end
        end)
    end
end)

RegisterNetEvent('zro-rental:client:openMenu', function(menu, i)
    local vehMenu = {
        [1] = {
            header = "Rental Vehicles",
            isMenuHeader = true,
        },

        [2] = {
            id = 1,
            header = "Return Vehicle ",
            txt = "Return Vehicle",
            params = {
                event = "zro-rental:client:return",
            },
            hidden = not hasCarRented
        }
    }

    if menu == "vehicle" then
        for k=1, #Config.Vehicles.land do
            local veh = QBCore.Shared.Vehicles[Config.Vehicles.land[k].model]
            local name = veh and ('%s %s'):format(veh.brand, veh.name) or Config.Vehicles.land[k].model:sub(1,1):upper()..Config.Vehicles.land[k].model:sub(2)
            vehMenu[#vehMenu+1] = {
                id = k+1,
                header = name,
                txt = ("$%s"):format(comma_value(Config.Vehicles.land[k].money)),
                params = {
                    event = "zro-rental:client:spawncar",
                    args = {
                        i = i,
                        menu = menu,
                        model = Config.Vehicles.land[k].model,
                        money = Config.Vehicles.land[k].money,
                    }
                }
            }
        end
    elseif menu == "boat" then
        for k=1, #Config.Vehicles.sea do
            local veh = QBCore.Shared.Vehicles[Config.Vehicles.sea[k].model]
            local name = veh and ('%s %s'):format(veh.brand, veh.name) or Config.Vehicles.sea[k].model:sub(1,1):upper()..Config.Vehicles.sea[k].model:sub(2)
            vehMenu[#vehMenu+1] = {
                id = k+1,
                header = name,
                txt = ("$%s"):format(comma_value(Config.Vehicles.sea[k].money)),
                params = {
                    event = "zro-rental:client:spawncar",
                    args = {
                        i = i,
                        menu = menu,
                        model = Config.Vehicles.sea[k].model,
                        money = Config.Vehicles.sea[k].money,
                    }
                }
            }
        end
    end
    exports['zro-menus']:openMenu(vehMenu)
end)

RegisterNetEvent('zro-rental:client:spawncar', function(data)
    local player = PlayerPedId()
    local money = data.money
    local model = data.model
    local i = data.i
    local menu = data.menu
    local label = "There is something in the way!"

    if IsEntityInWater(player)then
        QBCore.Functions.Notify('How are you supposed to sign papers in the water?', 'error', 7500)
        return
    end

    if menu == "vehicle" then
        if IsAnyVehicleNearPoint(Config.RentalPeds[i].spawnpoint.x, Config.RentalPeds[i].spawnpoint.y, Config.RentalPeds[i].spawnpoint.z, 2.0) then
            QBCore.Functions.Notify(label, "error", 4500)
            return
        end
    elseif menu == "boat" then
        if IsAnyVehicleNearPoint(Config.RentalPeds[i].spawnpoint.x, Config.RentalPeds[i].spawnpoint.y, Config.RentalPeds[i].spawnpoint.z, 10.0) then
            QBCore.Functions.Notify(label, "error", 4500)
            return
        end
    end

    QBCore.Functions.Progressbar('vehiclerental', 'Signing rental papers..', 10000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, {
        exports["zro-emotes"]:EmoteCommandStart("clipboard", textureVariation),
        animDict = 'anim@gangops@facility@servers@',
        anim = 'hotwire',
        flags = 16,
    }, {}, {}, function() -- Play When Done
        exports["zro-emotes"]:EmoteCancel()
        QBCore.Functions.TriggerCallback("zro-rental:server:CashCheck",function(money)
            if money then
                if menu == "vehicle" then
                    QBCore.Functions.SpawnVehicle(model, function(vehicle)
                        vehicleRented = vehicle
                        SetEntityHeading(vehicle, Config.RentalPeds[i].spawnpoint.w)
                        SetVehicleDirtLevel(vehicle, 0.0)
                        TriggerServerEvent('zro-keys:server:setlockstate', NetworkGetNetworkIdFromEntity(vehicle), 2)
                        SetVehicleDoorsLockedForPlayer(vehicle, PlayerPedId(), false)
                        SetVehicleDoorsLockedForAllPlayers(vehicle, true)
                        exports['zro-fuel']:SetFuel(vehicle, 100)
                        SpawnVehicle = true
                        hasCarRented = true
                        local vehicleLabel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
                        vehicleLabel = GetLabelText(vehicleLabel)
                        local plate = GetVehicleNumberPlateText(vehicle)
                        local make = GetMakeNameFromVehicleModel(
                            GetEntityModel(vehicle) --[[ Hash ]]
                        )
                        make =  GetLabelText(make)
                        TriggerServerEvent('zro-rental:server:rentalpapers', make.." "..vehicleLabel, plate)
                        QBCore.Functions.Notify('Make sure to use your rental papers to get keys!', 'info', 7500)

                        CreateThread(function()
                            while true do
                                Wait(1000)
                                local carCoords = GetEntityCoords(vehicleRented)
                                local carHeight = GetEntityHeight(vehicleRented, carCoords.x, carCoords.y, carCoords.z, true, true)
                                if not DoesEntityExist(vehicleRented) or GetVehicleEngineHealth(vehicleRented) < 1 or carHeight < 0 then
                                    hasCarRented = false
                                    vehicleRented = nil
                                    break
                                end
                            end
                        end)

                    end, Config.RentalPeds[i].spawnpoint, true)
                elseif menu == "boat" then
                    QBCore.Functions.SpawnVehicle(model, function(vehicle)
                        vehicleRented = vehicle
                        SetEntityHeading(vehicle, Config.RentalPeds[i].spawnpoint.w)
                        SetVehicleDirtLevel(vehicle, 0.0)
                        TriggerServerEvent('zro-keys:server:setlockstate', NetworkGetNetworkIdFromEntity(vehicle), 2)
                        exports['zro-fuel']:SetFuel(vehicle, 100)
                        SpawnVehicle = true
                        hasCarRented = true
                        local vehicleLabel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
                        vehicleLabel = GetLabelText(vehicleLabel)
                        local plate = GetVehicleNumberPlateText(vehicle)
                        local make = GetMakeNameFromVehicleModel(
                            GetEntityModel(vehicle) --[[ Hash ]]
                        )
                        make =  GetLabelText(make)
                        TriggerServerEvent('zro-rental:server:rentalpapers', make.." "..vehicleLabel, plate)

                        CreateThread(function()
                            while true do
                                Wait(1000)
                                local carCoords = GetEntityCoords(vehicleRented)
                                local carHeight = GetEntityHeight(vehicleRented, carCoords.x, carCoords.y, carCoords.z, true, true)
                                if not DoesEntityExist(vehicleRented) or GetVehicleEngineHealth(vehicleRented) < 1 or carHeight < 0 then
                                    hasCarRented = false
                                    vehicleRented = nil
                                    break
                                end
                            end
                        end)

                    end, Config.RentalPeds[i].spawnpoint, true)
                end
            else
                QBCore.Functions.Notify("You don't have enough money!", "error", 4500)
            end
        end, money)
    end, function() -- Play When Cancel
        exports["zro-emotes"]:EmoteCancel(forceCancel)
    end)
end)

RegisterNetEvent('zro-rental:client:return', function()
    if SpawnVehicle then
        local Player = QBCore.Functions.GetPlayerData()
        local ped = PlayerPedId()
        local car = GetVehiclePedIsIn(ped, true)
        local playerCoords = GetEntityCoords(ped)
        local carCoords = GetEntityCoords(vehicleRented)
        local distance = #(playerCoords - carCoords)

        QBCore.Functions.Progressbar('vehReturn', 'Returning the vehicle..', 5000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'mp_common',
            anim = 'givetake1_b',
            flags = 49,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            if distance <= 10.0 then -- Adjust the proximity threshold as desired
                if IsPedInAnyVehicle(ped, true) then
                    TaskLeaveVehicle(ped, car, 1)
                    Wait(2500)
                end
                QBCore.Functions.Notify("Vehicle returned!", 'success')
                QBCore.Functions.DeleteVehicle(vehicleRented)
                SpawnVehicle = false
                hasCarRented = false
                vehicleRented = nil
            else
                QBCore.Functions.Notify("You are too far away from the vehicle to return it.", "error")
            end
        end, function() -- Play When Cancel
            --Stuff goes here
        end)

    else
        QBCore.Functions.Notify("There is no vehicle to return..", "error")
    end
end)

CreateThread(function()
    if LocalPlayer.state['isLoggedIn'] then
        exports.ox_inventory:displayMetadata({
            rentalpapers_citizenid = "State ID",
            rentalpapers_rentername = "Name",
            rentalpapers_plate = "Plate",
            rentalpapers_model = "Vehicle"
        })
    end
end)

AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
    if GetResourceState('ox_inventory'):match("start") then
        exports.ox_inventory:displayMetadata({
            rentalpapers_citizenid = "State ID",
            rentalpapers_rentername = "Name",
            rentalpapers_plate = "Plate",
            rentalpapers_model = "Vehicle"
        })
    end
end)


AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for i = 1, #peds do
            if DoesEntityExist(peds[i].ped) then
                DeleteEntity(peds[i].ped)
                peds[i].ped = nil
            end
        end
    end
end)