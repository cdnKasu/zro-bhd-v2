QBCore = exports['zro-core']:GetCoreObject()
local peds = {
}

---IPL
local function ToggleEntitySet(interior, entitySet, toggle)
    if toggle then
        ActivateInteriorEntitySet(interior, entitySet)
    else
        DeactivateInteriorEntitySet(interior, entitySet)
    end
end

local function CustomContractOffice(interiorid)
    -- Decorations ans statues inside the office
    ToggleEntitySet(interiorid, "Entity_Set_Art_1", false)
    ToggleEntitySet(interiorid, "Entity_Set_Art_2", false)
    ToggleEntitySet(interiorid, "Entity_Set_Art_3", true)

    -- Walls style
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_1", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_2", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_3", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_4", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_5", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_6", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_7", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_8", false)
    ToggleEntitySet(interiorid, "Entity_Set_Wpaper_9", true)

    -- Access to bedroom
    ToggleEntitySet(interiorid, "Entity_Set_Blocker", false)

    -- First room on the left upstairs
    ToggleEntitySet(interiorid, "Entity_Set_Standard_Office", false)
    ToggleEntitySet(interiorid, "Entity_Set_Armoury", true)

    -- Cardboards in the MP player office
    ToggleEntitySet(interiorid, "Entity_Set_Moving", false)

    -- Block the access downstairs behind the statue
    ToggleEntitySet(interiorid, "Entity_Set_Tint_AG", true)

    -- Add one chair upstair next to one of the desktop
    ToggleEntitySet(interiorid, "Entity_Set_Spare_Seats", true)

    -- Two chairs in front of the desktop in the mp player office
    ToggleEntitySet(interiorid, "Entity_Set_Player_Seats", false)

    -- Two file on mp player desk
    ToggleEntitySet(interiorid, "Entity_Set_Player_Desk", true)

    -- Golden disks on the mp player desk walls
    ToggleEntitySet(interiorid, "Entity_set_disc_01", true)
    ToggleEntitySet(interiorid, "Entity_set_disc_02", true)
    ToggleEntitySet(interiorid, "Entity_set_disc_03", true)
    ToggleEntitySet(interiorid, "Entity_set_disc_04", true)
    ToggleEntitySet(interiorid, "Entity_set_disc_05", true)
    ToggleEntitySet(interiorid, "Entity_set_disc_06", true)

    -- Golf bag in a corner of the mp office
    ToggleEntitySet(interiorid, "Entity_Set_M_Golf_Intro", false)

    -- ???
    ToggleEntitySet(interiorid, "Entity_Set_M_Setup", false)
    ToggleEntitySet(interiorid, "Entity_Set_M_Nightclub", false)
    ToggleEntitySet(interiorid, "Entity_Set_M_Yacht", false)
    ToggleEntitySet(interiorid, "Entity_Set_M_Promoter", false)
    ToggleEntitySet(interiorid, "Entity_Set_M_Limo_Photo", false)

    -- Add a wallet on the mp player desk
    ToggleEntitySet(interiorid, "Entity_Set_M_Limo_Wallet", true)
    -- Add keys next to the wallet
    ToggleEntitySet(interiorid, "Entity_Set_M_The_Way", true)

    -- ???
    ToggleEntitySet(interiorid, "Entity_Set_M_Billionaire", false)

    -- Green toy on the mp player desk
    ToggleEntitySet(interiorid, "Entity_Set_M_Families", false)
    -- Purple toy on the mp player desk
    ToggleEntitySet(interiorid, "Entity_Set_M_Ballas", false)

    -- ???
    ToggleEntitySet(interiorid, "Entity_Set_M_Hood", false)

    -- Wood stick on the desk
    ToggleEntitySet(interiorid, "Entity_Set_M_Fire_Booth", true)

    -- Trophy on the desk
    ToggleEntitySet(interiorid, "Entity_Set_M_50", true)

    -- Brand logo on the shelf behind the desk
    ToggleEntitySet(interiorid, "Entity_Set_M_Vehicles", true)
    -- Taxi on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Taxi", true)
    -- Annis Euros on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Tuner", true)
    -- Golf ball on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Gone_Golfing", true)
    -- Laptop with impact on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Hit_List", true)
    -- Stickybomb on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Motel", true)
    -- Cap on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Attack", true)
    -- Construction hat on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Construction", true)
    -- Weed neon on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Trip_01", true)
    -- Weed plant on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Trip_02", true)
    -- rumpo4 on the shelf
    ToggleEntitySet(interiorid, "Entity_Set_M_Trip_03", true)
end

-- CRIME
RequestIpl("sf_fixeroffice_kt1_08")
EnableExteriorCullModelThisFrame("hei_kt1_08_buildingtop_a")
EnableExteriorCullModelThisFrame("hei_kt1_08_kt1_emissive_ema")
local interiorid = GetInteriorAtCoords(-73.73, -817.64, 171.89)
CustomContractOffice(interiorid)
RefreshInterior(interiorid)

-- Garage
-- -1070.0 -70.0 -100.0
RequestIpl("sf_int_placement_sec_interior_2_dlc_garage_sec_milo_")
local interiorid = GetInteriorAtCoords(-1070.0, -70.0, -100.0)
-- Decorations on walls
ToggleEntitySet(interiorid, "Entity_Set_Art_1", false)
ToggleEntitySet(interiorid, "Entity_Set_Art_2", false)
ToggleEntitySet(interiorid, "Entity_Set_Art_3", true)

-- Walls style
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_01", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_02", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_03", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_04", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_05", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_06", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_07", true)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_08", false)
ToggleEntitySet(interiorid, "Entity_Set_Wallpaper_09", false)

-- Add a wall to block the workshop
ToggleEntitySet(interiorid, "Entity_Set_Workshop_Wall", false)
-- Decoration on the wall blocking the workshop
ToggleEntitySet(interiorid, "Entity_Set_Art_1_NoMod", false)
ToggleEntitySet(interiorid, "Entity_Set_Art_2_NoMod", false)
ToggleEntitySet(interiorid, "Entity_Set_Art_3_NoMod", false)

-- ???
ToggleEntitySet(interiorid, "Entity_Set_Tints", false)
-- Light in the workshop area
ToggleEntitySet(interiorid, "Entity_Set_Workshop_Lights", true)
RefreshInterior(interiorid)

---PEDS
CreateThread( function()
    for i = 1, #Config.HideoutGuards, 1 do
        local model = GetHashKey(Config.HideoutGuards[i].pedmodel)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end

        peds[i] = {}
        local coords = Config.HideoutGuards[i].pedcoords
        peds[i].ped = CreatePed(0, model, coords.x, coords.y, coords.z, coords.h, false, false)
        GiveWeaponToPed(peds[i].ped, Config.HideoutGuards[i].weapon, 0, false, true)
        SetPedCurrentWeaponVisible(peds[i].ped, true, false, false, false)
        FreezeEntityPosition(peds[i].ped, true)
        SetEntityInvincible(peds[i].ped, true)
        SetBlockingOfNonTemporaryEvents(peds[i].ped, true)
        if Config.HideoutGuards[i].isProtected == true then
            SetPedCanBeTargetted(peds[i].ped, false)
        end
        
        if Config.Debug == true then
            print(i)
            print(peds[i].ped)
        end
    end
    ---------------------------------------ANNIKA
    local chair = CreateObject(`vw_prop_vw_offchair_02`, -80.79, -805.4, 169.95 - 1.0, false, false)
    while not DoesEntityExist(chair) do
        Wait(50)
    end
    SetEntityHeading(chair, 0)
    FreezeEntityPosition(chair, true)
    local model = "U_F_Y_SpyActress"
    RequestModel(model)
    while not HasModelLoaded(model) do
    Wait(0)
    end
    local ped = CreatePed(0, model, vector3(-80.8, -805.54, 168.44), 170.67, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    TaskStartScenarioInPlace(ped, 'PROP_HUMAN_SEAT_CHAIR_UPRIGHT', true, true)
    exports['zro-target']:AddTargetEntity(ped, {
        options = {
            {
            num = 1,
            type = "client",
            action = function(entity)
                TriggerEvent("zro-crimes:client:annikaDialogue", entity)
            end,
            icon = "fa-solid fa-clipboard-list",
            label = "Speak with Annika",
            },
        },
        distance = 3.1,
        })

        -- PlayFacialAnim(ped, "mic_chatter", "mp_facial")

    ---------------------------------------MARCIANO
    local chair1 = CreateObject(`v_corp_offchair`, -77.02, -826.45, 170.00 - 1.0, false, false)
    while not DoesEntityExist(chair1) do
        Wait(50)
    end
    SetEntityHeading(chair1, -99.98)
    FreezeEntityPosition(chair1, true)
    local model1 = "CSB_VagSpeak"
    RequestModel(model1)
    while not HasModelLoaded(model1) do
        Wait(0)
    end
    local ped1 = CreatePed(0, model1, vector3(-76.98, -826.46, 168.47), 76.28, false, false)
    FreezeEntityPosition(ped1, true)
    SetEntityInvincible(ped1, true)
    SetBlockingOfNonTemporaryEvents(ped1, true)
    TaskStartScenarioInPlace(ped1, 'PROP_HUMAN_SEAT_CHAIR_UPRIGHT', true, true)
    exports['zro-target']:AddTargetEntity(ped1, {
        options = {
        {
            num = 1,
            type = "client",
            action = function(entity)
                TriggerEvent("zro-crimes:client:marcianoDialogue", entity)
            end,
            icon = "fa-solid fa-clipboard-list",
            label = "Speak with Marciano",
        },
        },
        distance = 3.1,
    })

        -- PlayFacialAnim(ped, "mic_chatter", "mp_facial")

    ---------------------------------------HUANG
    local model2 = "CSB_Huang"
    RequestModel(model2)
    while not HasModelLoaded(model2) do
    Wait(0)
    end
    local ped2 = CreatePed(0, model2, vector3(-72.84, -809.49, 173.69), 259.84, false, false)
    FreezeEntityPosition(ped2, true)
    SetEntityInvincible(ped2, true)
    SetBlockingOfNonTemporaryEvents(ped2, true)
    TaskStartScenarioInPlace(ped2, 'WORLD_HUMAN_SMOKING', true, true)
    exports['zro-target']:AddTargetEntity(ped2, {
    options = {
        {
        num = 1,
        type = "client",
        event = "huangdialog",
        icon = "fa-solid fa-clipboard-list",
        label = "Speak with Huang",
        },
    },
    distance = 3.1,
    })
    while not HasModelLoaded(model2) do
        Wait(50)
    end
    local akmodel = `w_ar_assaultrifle`
    RequestModel(akmodel)
    while not HasModelLoaded(akmodel) do
        Wait(0)
        end
    local ak = CreateObject(akmodel, 1.0, 1.0, 1.0, false, false, false)
    while not DoesEntityExist(ak) do
        Wait(50)
    end
    local bone = GetPedBoneIndex(ped2, 24818)
    AttachEntityToEntity(ak, ped2, bone, 0, -0.17, -0.09, 0.0, -180.0, 180.0, 0, 1, 0, 1, 0, 1)
    SetEntityCompletelyDisableCollision(ak, false, true)

        -- PlayFacialAnim(ped, "mic_chatter", "mp_facial")
end)

-- ELEVATORS

local currentApartment

function TriggerKeypad()
    SendNUIMessage({
        action = "openKeypad",
    })
    SetNuiFocus(true, true)
end

function DisableAllControlActions1()
    local ped = PlayerPedId()
    local playerVeh = GetVehiclePedIsIn(ped, false)
    DisableControlAction(0, 30, true)
    DisableControlAction(0, 32, true)
    DisableControlAction(0, 31, true)
    DisableControlAction(0, 36, true)
    DisableControlAction(0, 21, true)
    DisableControlAction(0, 75, true)
    DisableControlAction(27, 75, true)
    DisableControlAction(0, 334, true)
    DisableControlAction(0, 335, true)
    DisableControlAction(0, 336, true)
    DisableControlAction(0, 59, true)
    DisableControlAction(0, 63, true)
    DisableControlAction(0, 64, true)
    DisableControlAction(0, 71, true)
    DisableControlAction(0, 72, true)
    SetVehicleEngineOn(playerVeh, false, true, true)
end

--- Nui for Safe ---

RegisterNUICallback('PadLockSuccess', function(_, cb)
    if currentSafe ~= 0 then
        if not Config.Safes[currentSafe].robbed then
            SendNUIMessage({
                action = "kekw",
            })
        end
    else
        SendNUIMessage({
            action = "kekw",
        })
    end
    cb('ok')
end)

RegisterNUICallback('PadLockClose', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback("CombinationFail", function(_, cb)
    cb("ok")
end)

RegisterNUICallback('fail', function(_ ,cb)
    cb('ok')
end)

RegisterNUICallback('exit', function(_, cb)
    cb('ok')
end)

RegisterNUICallback('TryCombination', function(data, cb)
    QBCore.Functions.TriggerCallback('elevators:isCombinationRight', function(combination)
        print("Current Apartment: "..currentApartment)
        if tonumber(data.combination) ~= nil then
            if tonumber(data.combination) == combination then
                TeleportPlayer(currentApartment)
                SetNuiFocus(false, false)
                SendNUIMessage({
                    action = "closeKeypad",
                    error = false,
                })
                currentApartment = nil
            else
                QBCore.Functions.Notify('Wrong Code!', 'error', 7500)
                SetNuiFocus(false, false)
                SendNUIMessage({
                    action = "closeKeypad",
                    error = true,
                })
                currentApartment = nil
            end
        end
        cb("ok")
    end, currentApartment)
end)

-------------------------------------

local function WaitForElevator()
    CreateThread(function()
        while WaitingForElevator do
            DisableAllControlActions1()
            Wait(0)
        end
    end)
end

function TeleportPlayer(teleportname)
    local ped = PlayerPedId()
    if teleportname == "GarageToMain" then
        TaskTurnPedToFaceCoord(ped, -84.0, -828.87, -13.57, 1200)
        Wait(1200)
        FreezeEntityPosition(ped, true)
        WaitingForElevator = true
        WaitForElevator()
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)
        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 2000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'gestures@f@standing@casual',
            anim = 'gesture_point',
            flags = 48,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(ped, -76.74, -801.21, 165.09)
            SetEntityHeading(ped, 162.5)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end)
    elseif teleportname == "MainToGarage1" then
        TaskTurnPedToFaceCoord(ped, -78.47, -802.65, 165.9, 1200)
        Wait(1200)
        FreezeEntityPosition(ped, true)
        WaitingForElevator = true
        WaitForElevator()
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)

        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 2000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'gestures@f@standing@casual',
            anim = 'gesture_point',
            flags = 48,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(ped, -86.07, -829.07, -5.77)
            SetEntityHeading(ped, 318.62)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end)
    elseif teleportname == "MainToGarage2" then
        TaskTurnPedToFaceCoord(ped, -78.47, -802.65, 165.9, 1200)
        Wait(1200)
        FreezeEntityPosition(ped, true)
        WaitingForElevator = true
        WaitForElevator()
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)

        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 2000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'gestures@f@standing@casual',
            anim = 'gesture_point',
            flags = 48,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(ped, -86.03, -829.03, -10.17)
            SetEntityHeading(ped, 323.37)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end)
    elseif teleportname == "MainToGarage3" then
        TaskTurnPedToFaceCoord(ped, -78.47, -802.65, 165.9, 1200)
        Wait(1200)
        FreezeEntityPosition(ped, true)
        WaitingForElevator = true
        WaitForElevator()
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)

        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 2000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'gestures@f@standing@casual',
            anim = 'gesture_point',
            flags = 48,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(ped, -85.88, -828.97, -14.57)
            SetEntityHeading(ped, 320.48)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end)
    elseif teleportname == "GarageToExit" then
        TaskTurnPedToFaceCoord(ped, -75.56, -804.29, -14.74, 1200)
        Wait(1200)
        FreezeEntityPosition(ped, true)
        WaitingForElevator = true
        WaitForElevator()
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)

        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 2000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = 'gestures@f@standing@casual',
            anim = 'gesture_point',
            flags = 48,
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(ped, -79.09, -817.34, 35.05)
            SetEntityHeading(ped, 343.95)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            FreezeEntityPosition(ped, false)
            WaitingForElevator = false
        end)
    end
end

RegisterNetEvent('cdn:elevators:GarageToMain', function()
    TeleportPlayer("GarageToMain")
end) 
RegisterNetEvent('cdn:elevators:MainToGarage1', function()
    TeleportPlayer("MainToGarage1")
end) 
RegisterNetEvent('cdn:elevators:MainToGarage2', function()
    TeleportPlayer("MainToGarage2")
end) 
RegisterNetEvent('cdn:elevators:MainToGarage3', function()
    TeleportPlayer("MainToGarage3")
end) 
RegisterNetEvent('cdn:elevators:GarageToExit', function()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, true) then
        TeleportPlayer("GarageToExit")
    end
end) 

CreateThread(function()
    Wait(1000)
    exports['zro-target']:AddBoxZone("GaragetoMain1", vector3(-84.0, -828.87, -13.57), 0.3, 0.3, {
        name="bottomfloor1",
        heading=321,
        debugpoly=false,
        minZ=-13.52,
        maxZ=-13.22
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToMain",
                icon = "fas fa-elevator",
                label = "Go To Main Floor",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("GaragetoMain2", vector3(-84.0, -828.87, -13.57), 0.3, 0.3, {
        name="bottomfloor2",
        heading=321,
        debugpoly=true,
        minZ=-9.1,
        maxZ=-8.82
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToMain",
                icon = "fas fa-elevator",
                label = "Go To Main Floor",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("GaragetoMain3", vector3(-84.0, -828.87, -13.57), 0.3, 0.3, {
        name="bottomfloor3",
        heading=321,
        debugpoly=false,
        minZ=-4.7,
        maxZ=-4.4
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToMain",
                icon = "fas fa-elevator",
                label = "Go To Main Floor",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("GarageToExit1", vector3(-75.57, -804.32, -13.57), 0.1, 0.3, {
        name="exit1",
        heading=321,
        --debugPoly=true,
        minZ=-13.52,
        maxZ=-13.17
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToExit",
                icon = "fas fa-elevator",
                label = "Exit Building",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("GarageToExit2", vector3(-75.57, -804.32, -13.57), 0.1, 0.3, {
        name="exit2",
        heading=321,
        --debugPoly=true,
        minZ=-9.1,
        maxZ=-8.82
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToExit",
                icon = "fas fa-elevator",
                label = "Exit Building",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("GarageToExit3", vector3(-75.57, -804.32, -13.57), 0.1, 0.3, {
        name="exit3",
        heading=321,
        --debugPoly=true,
        minZ=-4.7,
        maxZ=-4.4
    }, {
        options = {
            {
                event = "cdn:elevators:GarageToExit",
                icon = "fas fa-elevator",
                label = "Exit Building",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })

    exports['zro-target']:AddBoxZone("MainToGarage", vector3(-78.47, -802.65, 165.9), 0.20, 0.2, { -- vector4(-270.88, -959.27, 31.01, 297.17)
        name = "MainToGarage",
        heading = 346.33,
        debugPoly = false,
        minZ = 166.2,
        maxZ = 166.5,
    }, {
        options = {
            {
                event = "cdn:elevators:MainToGarage1",
                icon = "fas fa-elevator",
                label = "Go To Garage Floor -1",
                interactionLabel = "Elevator Button",
            },
            {
                event = "cdn:elevators:MainToGarage2",
                icon = "fas fa-elevator",
                label = "Go To Garage Floor -2",
                interactionLabel = "Elevator Button",
            },
            {
                event = "cdn:elevators:MainToGarage3",
                icon = "fas fa-elevator",
                label = "Go To Garage Floor -3",
                interactionLabel = "Elevator Button",
            },
        },
        distance = 2.5
    })
end)

local carSpots = {
    -- FLOOR 1
    -- Left
    [1] = vector4(-70.96, -814.46, -14.57, 140.38),
    [2] = vector4(-76.23, -820.27, -14.57, 141.61),
    [3] = vector4(-81.03, -824.27, -14.57, 51.24),
    --Right
    [4] = vector4(-82.41, -806.14, -14.57, 231.59),
    [5] = vector4(-87.06, -810.58, -14.57, 140.81),
    [6] = vector4(-92.35, -817.04, -14.57, 139.74),

    -- FLOOR 2
    -- Left
    [7] = vector4(-70.96, -814.46, -10.17, 140.38),
    [8] = vector4(-76.23, -820.27, -10.15, 141.61),
    [9] = vector4(-81.03, -824.27, -10.15, 51.24),
    --Right
    [10] = vector4(-82.41, -806.14, -10.15, 231.59),
    [11] = vector4(-87.06, -810.58, -10.15, 140.81),
    [12] = vector4(-92.35, -817.04, -10.15, 139.74),

    -- FLOOR 3
    --Right
    [13] = vector4(-82.41, -806.14, -5.77, 231.59),
    [14] = vector4(-87.06, -810.58, -5.77, 140.81),
    [15] = vector4(-92.35, -817.04, -5.77, 139.74),
}

function IsVehicleBig(playerVeh)
    local minBounds, maxBounds = GetModelDimensions(GetEntityModel(playerVeh))
    local vehicleSize = maxBounds - minBounds
    print(vehicleSize)

    -- Adjust the threshold as per your definition of a "big" vehicle
    local threshold = vector3(3.2, 6.84, 2.6)

    return (vehicleSize.x >= threshold.x or vehicleSize.y >= threshold.y or vehicleSize.z >= threshold.z)
end

function ValetTimer()
    local ped = PlayerPedId()
    local playerVeh = GetVehiclePedIsIn(ped, false)

    local firstCoords = GetEntityCoords(playerVeh)
    Wait(1800000)
    local secondCoords = GetEntityCoords(playerVeh)

    if Vdist2(firstCoords, secondCoords) < 5 then
        print("Car hasnt moved")

        --CHANGE THIS TO IMPOUND THE CAR WHEN THAT IS DONE
        DeleteVehicle(playerVeh)
    else
        print("car has moved")
    end
end

AddEventHandler('Garage:Up', function(position)
    local carExists = false
    local radius = 3.0
    local ped = PlayerPedId()
    local playerVeh = GetVehiclePedIsIn(ped, false)
    if IsPedInAnyVehicle(ped, true) then
        if IsVehicleBig(playerVeh) then
            QBCore.Functions.Notify('Your vehicle is too large for the garage. Park it around the corner and enter on foot.', 'error', 7500)
            return
        end
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)
        WaitingForElevator = true
        WaitForElevator()
        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 8000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
        }, {
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            for i = 1, #carSpots do
                if carExists then break end
                local spot = carSpots[i]
                print(IsAnyVehicleNearPoint(spot.x, spot.y, spot.z, radius))
                if not IsAnyVehicleNearPoint(spot.x, spot.y, spot.z, radius) then
                    -- No car found in the spot, use it
                    carExists = true
                    -- Perform your actions for using the parking spot here
                    DoScreenFadeOut(2500)
                    TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
                    SetVehicleEngineOn(playerVeh, false, false, true)
                    Wait(4700)
                    TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
                    Wait(6500)
                    SetEntityCoords(playerVeh, spot.x, spot.y, spot.z)
                    SetEntityHeading(playerVeh, spot.w)
                    SetVehicleOnGroundProperly(playerVeh)
                    FreezeEntityPosition(playerVeh, true)
                    TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
                    Wait(3200)
                    DoScreenFadeIn(2500)
                    WaitingForElevator = false
                    ValetTimer()
                    break
                end
            end
            
            if not carExists then
                -- All spots are occupied, handle this situation
                -- For example, display a message to the player
                QBCore.Functions.Notify('There are no available parking spaces. You may enter on foot.', 'error', 7500)
            end
        end, function() -- Play When Cancel
            --Stuff goes here
            WaitingForElevator = false
        end)
    else
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "buttonpress", 0.03)
        WaitingForElevator = true
        WaitForElevator()
        QBCore.Functions.Progressbar('elevator', 'Waiting For Elevator...', 8000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
        }, {
        }, {}, {}, function() -- Play When Done
            --Stuff goes here
            DoScreenFadeOut(2500)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
            Wait(4700)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
            Wait(6500)
            SetEntityCoords(PlayerPedId(), -72.11, -808.11, -14.57)
            SetEntityHeading(PlayerPedId(), 145.31)
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
            Wait(3200)
            DoScreenFadeIn(2500)
            WaitingForElevator = false
        end, function() -- Play When Cancel
            --Stuff goes here
            WaitingForElevator = false
        end)
    end
end)

AddEventHandler('Garage:Down', function()
    WaitingForElevator = true
    WaitForElevator()
    QBCore.Functions.Progressbar('garagexit', 'Waiting for Elevator', 8000, false, true, { -- Name | Label | Time | useWhileDead | canCancel
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, {
        animDict = 'gestures@f@standing@casual',
        anim = 'gesture_point',
        flags = 48,
    }, {}, {}, function() -- Play When Done
        --Stuff goes here
        local ped = PlayerPedId()
        local playerVeh = GetVehiclePedIsIn(ped, false)
        DoScreenFadeOut(2500)
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
        SetVehicleEngineOn(playerVeh, false, false, true)
        Wait(4700)
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
        Wait(6500)
        SetEntityCoords(playerVeh, -89.48, -837.41, 35.02)
        SetEntityHeading(playerVeh, 269.76)
        SetVehicleOnGroundProperly(playerVeh)
        FreezeEntityPosition(playerVeh, false)
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
        Wait(3200)
        DoScreenFadeIn(2500)
        WaitingForElevator = false
    end, function() -- Play When Cancel
        --Stuff goes here
        WaitingForElevator = false
    end)



end)

if Config.Debug == true then -- Command to fix fading in and out if it gets stuck
    RegisterCommand('resetFade', function()
    DoScreenFadeIn(2500)
    end, false)
end

CreateThread(function()
    local zone1 = {
        vector2(-86.76, -824.72),
        vector2(-82.82, -825.41),
        vector2(-81.6, -818.13),
        vector2(-85.48, -817.48),
    }
    GarageEnterance = PolyZone:Create(zone1, {
        name = "GarageEnterance",
        minZ = 33.0,
        maxZ = 40.0,
        debugPoly = false
    })
    GarageEnterance:onPlayerInOut(function(isPointInside)
        local ped = PlayerPedId()
        local playerVeh = GetVehiclePedIsIn(ped, false)
        local driverPed = GetPedInVehicleSeat(playerVeh, -1)
        local isInVehicle = IsPedInAnyVehicle(ped, true)
        local plate = QBCore.Functions.GetPlate(playerVeh)
        if isPointInside and exports['zro-keys']:HasKeys(plate) and driverPed == ped or isPointInside and not isInVehicle then
            exports['zro-radial']:AddOption({
                id = 'GarageEnterance',
                title = 'Enter Garage',
                icon = 'car',
                type = 'client',
                event = 'Garage:Up',
                shouldClose = true,
            }, 18)
        else
            exports['zro-radial']:RemoveOption(18)
        end
    end)

    local zone2 = {
        vector2(-83.71, -832.32),
        vector2(-66.7, -812.21),
        vector2(-79.88, -796.25),
        vector2(-96.74, -818.31),
    }
    GarageExit = PolyZone:Create(zone2, {
        name = "GarageExit",
        minZ = -15.0,
        maxZ = 0.0,
        debugPoly = false
    })
    GarageExit:onPlayerInOut(function(isPointInside)
        local ped = PlayerPedId()
        local playerVeh = GetVehiclePedIsIn(ped, false)
        local driverPed = GetPedInVehicleSeat(playerVeh, -1)
        local plate = QBCore.Functions.GetPlate(playerVeh)
        if isPointInside and driverPed == ped and exports['zro-keys']:HasKeys(plate) then
            exports['zro-radial']:AddOption({
                id = 'GarageExit',
                title = 'Exit Garage',
                icon = 'car',
                type = 'client',
                event = 'Garage:Down',
                shouldClose = true,
            }, 19)
        else
            exports['zro-radial']:RemoveOption(19)
        end
    end)
end)

RegisterNetEvent('zro-crimes:client:passengerElevator', function(data)
    local ped = PlayerPedId()
    local playerVeh = GetVehiclePedIsIn(ped, false)
    WaitingForElevator = true
    WaitForElevator()
    DoScreenFadeOut(2500)
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatorclose", 0.4)
    SetVehicleEngineOn(playerVeh, false, false, true)
    Wait(4700)
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "emusic", 0.3)
    Wait(6500)
    SetEntityCoords(playerVeh, -89.48, -837.41, 35.02)
    SetEntityHeading(playerVeh, 269.76)
    SetVehicleOnGroundProperly(playerVeh)
    FreezeEntityPosition(playerVeh, false)
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "elevatoropen", 0.4)
    Wait(3200)
    DoScreenFadeIn(2500)
    WaitingForElevator = false
end)

-- Dialogue
RegisterNetEvent('zro-crimes:client:annikaDialogue', function(entity)
    local possibleIntroSpeeches = {
        "Well, look who's seeking an audience with the Queen of Chaos. State your business, and make it quick.",
        "Hey there, sunshine. You need a job from me to make your life more interesting, huh?",
        "Look who's brave enough to step into the lioness's den. What's the deal, darling? Need a bit of my wicked charm?",
        "Well, aren't you a sight for sore eyes? Spill it, sweetheart. What can I do for you today?",
        "Well, well, well, the legend returns. What's the buzz, sugar? You need a touch of my devilish flair?",
        "Ah, the lost soul seeking guidance from the dark side. Speak up, and make it quick. I have a reputation to maintain.",
        "You've got my attention, darling. Don't waste it. What's your purpose?",
        "Well, aren't you a brave one? Speak up and let me know why you're here.",
        "Well, well, well. What mischief do you want to get yourself involved in?",
        "Welcome to the lion's den, my friend. What brings you here to face the wild side?",
    }
    local introSpeech = possibleIntroSpeeches[math.random(#possibleIntroSpeeches)]

    local dialogData = {
        asker = "Annika",
        question = introSpeech,
        options = {
            [1] = "Do you have any tasks you can give me?",
            [2] = "Can you tell me what my current reputation is?",
            [3] = "Actually, nevermind.",
        },
    }

    local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(dialogData, entity))

    if selectedOption == 1 then
        print("I need to get a job!")
    elseif selectedOption == 2 then
        print("You go no rep hoe")
    elseif selectedOption == 3 or selectedOption == "none" then

    end
end)

RegisterNetEvent('zro-crimes:client:marcianoDialogue', function(entity)
    local PlayerData = QBCore.Functions.GetPlayerData()
    local possibleIntroSpeeches
    local possibleresponses

    local lowRepIntro = {
        "Hold up, compadre. I don't know you, and 'round here, trust ain't handed out like candy.",
        "Easy there, rookie. You think you can just stroll in here without earnin' your stripes first? Get lost.",
        "Before we waste any more time, you better show me you got more than hot air. Right now, you're just a question mark.",
        "Hold up, hold up. I don't do business with any random fucker off the street. What makes you so goddamn special?",
        "You ain't even a blip on my radar yet, amigo. Show me you're more than just another face in the crowd.",
        "You're a nobody to me, my friend. Earn your stripes, prove yourself, and maybe we can talk. But for now, get lost.",
        "You talk a big game, but I ain't seein' shit that impresses me. Step it up or step the fuck off.",
        "Who the fuck let you in, huh? I don't remember handing out invites to every lame-ass wannabe.",
    }

    local highRepIntro = {
        "I got no time for small talk. ¿Qué buscas, vato? You want in on the action or you just playin' pretend?",
        "Alright, ese. You lookin' to score somethin'? Wanna get your hands on the good shit?",
        "Alright, alright. So, qué pasó? What's the deal, ese? You lookin' to make moves or just talkin' shit?",
        "So, what's your play, compa? You want a taste of the good shit or you just window shopping?",
        "Ey, puto! What brings you to my block, eh? You lookin' for some product?",
        "Hold up, carnal. You tryna make moves or you lost? What can I do for you?",
        "Hold up, chico. You playin' in the big leagues now. So, qué hay? What can I do for you?",
        "Hold up, puto. You think you can roll with the big dogs? Talk, vato. What do you want?"
    }

    local lowRepResponse = {
        [1] = "I'll be back, just you wait and see..",
    }

    local highRepResponse = {
        [1] = "What do you have in stock?",
        [2] = "Actually, nevermind.",
    }

    local playerDealerRep = PlayerData.metadata["dealerrep"]

    if playerDealerRep > 100 then
        possibleIntroSpeeches = highRepIntro
        possibleresponses = highRepResponse
    else
        possibleIntroSpeeches = lowRepIntro
        possibleresponses = lowRepResponse
    end

    local introSpeech = possibleIntroSpeeches[math.random(#possibleIntroSpeeches)]

    local dialogData = {
        asker = "Marciano",
        question = introSpeech,
        options = possibleresponses
    }

    local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(dialogData, entity))

    if playerDealerRep > 100 then
        if selectedOption == 1 then
            print("What u sellin")
        elseif selectedOption == 2 or selectedOption == "none" then end
    elseif playerDealerRep <= 100 then
        if selectedOption == 1 or selectedOption == "none" then end
    end
end)

RegisterCommand('sizetest', function()
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)

        if IsVehicleBig(vehicle) then
            print("The player's vehicle is big.")
        else
            print("The player's vehicle is not big.")
        end
    else
        print("The player is not in a vehicle.")
    end
end)