local QBCore = exports['zro-core']:GetCoreObject()
local CreatedZones = {}
local InApartment = false
local ClosestHouse = nil
local CurrentApartment = nil
local IsOwned = false
local CurrentDoorBell = 0
local CurrentOffset = 0
local HouseObj = {}
local POIOffsets = nil
local RangDoorbell = nil
local listen = false
-- target variables
local InApartmentTargets = {}
local InApartmentTargetZones = {}
-- polyzone variables
local IsInsideStashZone = false
local IsInsideOutfitsZone = false
local IsInsideLogoutZone = false

function inApartment()
    if inApartment then
        return CurrentApartment
    end
end

local function CreateTargets()
    CreatedZones = nil
    CreatedZones = {}

    -- vector4(136.68, -763.21, 44.11, 339.7)
    -- vector3(136.63, -763.51, 45.05)
    exports['zro-target']:AddBoxZone("apartments_elevator_keypad_1", vector3(136.63, -763.51, 46.05), 0.35, 0.55, { -- vector4(-270.88, -959.27, 31.01, 297.17)
        name = "apartments_elevator_keypad_1",
        heading = 339.7,
        debugPoly = false,
        minZ = 45.334,
        maxZ = 46.434,
    }, {
        options = {
            {
                event = "zro-apartments:client:elevator:menu",
                icon = "fas fa-elevator",
                label = "Select Floor",
                interactionLabel = "Elevator Keypad",
                
            },
        },
        distance = 2.0,
        drawSprite = true,
    })

    CreatedZones[#CreatedZones+1] = "apartments_elevator_keypad_1"

    -- vector4(139.38, -764.61, 45.06, 339.25)
    -- exports.ox_target:addBoxZone({
    --     name = "apartments_elevator_keypad_2",
    --     coords = vector3(139.38, -764.61, 45.5),
    --     size = vector3(0.425, 0.5, 1.1),
    --     rotation = 339.7,
    --     options = {
    --         {
    --             event = "zro-apartments:client:elevator:menu",
    --             icon = "fas fa-elevator",
    --             label = "Select Floor",
    --             interactionLabel = "Elevator Keypad",
    --         },
    --     },
    -- })

    exports['zro-target']:AddBoxZone("apartments_elevator_keypad_2", vector3(139.38, -764.61, 46.05), 0.425, 0.5, { -- vector4(-270.88, -959.27, 31.01, 297.17)
        name = "apartments_elevator_keypad_2",
        heading = 339.7,
        debugPoly = false,
        minZ = 45.334,
        maxZ = 46.434,
    }, {
        options = {
            {
                event = "zro-apartments:client:elevator:menu",
                icon = "fas fa-elevator",
                label = "Select Floor",
                interactionLabel = "Elevator Keypad",
            },
        },
        distance = 2.0,
        drawSprite = true,
    })

    CreatedZones[#CreatedZones+1] = "apartments_elevator_keypad_2"
end

local function DeleteTargets()
    for i = 1, #CreatedZones, 1 do
        exports['zro-target']:RemoveZone(CreatedZones[i])
        print("Removing Zone: "..CreatedZones[i])
    end

    CreatedZones = nil
    CreatedZones = {}
end

local function startListening4Control(JobName)
    listen = true
    CreateThread(function()
        while listen do
            if IsControlJustReleased(0, 38) then -- E
                local far = false
                local apartcoords = vector3(136.74, -764.13, 45.75) -- Front Door of Apartments
                if not InApartment and #(GetEntityCoords(PlayerPedId()) - apartcoords) > 3.0 then
                    far = true
                    listen = false
                end 
                if not InApartment and not far then
                    TriggerEvent('Unattach')
                    TriggerEvent('propattach:destroyCurrent')
                    TriggerEvent('zro-apartments:client:enterApartment')
                else
                   TriggerEvent('zro-apartments:client:LeaveApartment')
                end
            end
            if IsControlJustReleased(0, 47) then -- G
                if not InApartment then
                    TriggerEvent('Unattach')
                    TriggerEvent('propattach:destroyCurrent')
                    TriggerEvent('apartments:client:elevator:garage')
                -- else
                --    TriggerEvent('zro-apartments:client:LeaveApartment')
                end
            end
            Wait(1)
        end
    end)
end


local function RegisterApartmentEntranceZone(apartmentID, apartmentData)
    -- local coords = apartmentData.coords['enter']
    -- local boxName = 'apartmentEntrance_' .. apartmentID
    -- local boxData = apartmentData.polyzoneBoxData

    -- if boxData.created then
    --     return
    -- end

    -- local zone = BoxZone:Create(coords, boxData.length, boxData.width, {
    --     name = boxName,
    --     heading = 340.0,
    --     minZ = coords.z - 1.0,
    --     maxZ = coords.z + 5.0,
    --     debugPoly = false
    -- })

    -- zone:onPlayerInOut(function (isPointInside)
    --     if isPointInside and not InApartment then
    --         local PlayerData = QBCore.Functions.GetPlayerData()
    --         if PlayerData.job.name == "police" then
    --             EnterText = '[E] Enter Apartment [G] Execute Raid'
    --         else
    --             EnterText = '[E] Enter Apartment [G] Enter Garage'
    --         end
    --         exports['zro-core']:DrawText(EnterText,'left')
    --         startListening4Control(PlayerData.job.name)
    --     else
    --         exports['zro-core']:HideText()
    --         listen = false
    --     end
    -- end)
    
    -- boxData.created = true
    -- boxData.zone = zone
end

local function RegisterInApartmentZone(targetKey, coords, heading, text)
    if not InApartment then
        return
    end

    if InApartmentTargets[targetKey] and InApartmentTargets[targetKey].created then
        return
    end

    Wait(1500)



    -- local boxName = 'inApartmentTarget_' .. targetKey

    -- local zone = BoxZone:Create(coords, 1.5, 1.5, {
    --     name = boxName,
    --     heading = heading,
    --     minZ = coords.z - 1.0,
    --     maxZ = coords.z + 5.0,
    --     debugPoly = false
    -- })

    -- zone:onPlayerInOut(function (isPointInside)
    --     if isPointInside and text then
    --         if targetKey == "entrancePos" then
    --             -- ShowExitHeaderMenu() --- Exit Apartment
    --             exports['zro-core']:DrawText('[E] Exit Apartment', 'left')
    --             startListening4Control()
    --         else
    --             exports['zro-core']:DrawText(text, 'left')
    --         end
    --     else
    --         if targetKey == "entrancePos" then
    --             exports['zro-core']:HideText()
    --             listen = false
    --         else
    --             exports['zro-core']:HideText()
    --         end
    --     end

    --     if targetKey == "stashPos" then
    --         IsInsideStashZone = isPointInside
    --     end

    --     if targetKey == "outfitsPos" then
    --         IsInsideOutfitsZone = isPointInside
    --     end

    --     if targetKey == "logoutPos" then
    --         IsInsideLogoutZone = isPointInside
    --     end

    -- end)

    -- InApartmentTargets[targetKey] = InApartmentTargets[targetKey] or {}
    -- InApartmentTargets[targetKey].created = true
    -- InApartmentTargets[targetKey].zone = zone
end


-- shared

local function SetApartmentsEntranceTargets()
    if Apartments.Locations and next(Apartments.Locations) then
        for id, apartment in pairs(Apartments.Locations) do
            if apartment and apartment.coords and apartment.coords['enter'] then
                RegisterApartmentEntranceZone(id, apartment)
            end
        end
    end
end

local function SetInApartmentTargets()
    -- local entrancePos = vector3(134.79, -760.97, 109.52)
    -- local stashPos = vector3(137.78, -761.82, 109.52)
    -- local outfitsPos = vector3(144.03, -758.41, 109.49)
    -- local logoutPos = vector3(135.84, -756.5, 109.49)

    -- RegisterInApartmentZone('stashPos', stashPos, 0, "[E] " .. Lang:t('text.open_stash'))
    -- RegisterInApartmentZone('outfitsPos', outfitsPos, 0, "[E] " .. Lang:t('text.change_outfit'))
    -- RegisterInApartmentZone('logoutPos', logoutPos, 0, "[E] " .. Lang:t('text.logout'))
    -- RegisterInApartmentZone('entrancePos', entrancePos, 0, "Exit Apartment")

    InApartmentTargetZones = nil
    InApartmentTargetZones = {}


    exports.ox_target:addBoxZone({
        name = "apartments_interior_door_zone",
        coords = vector3(134.48, -760.83, 110.0),
        size = vector3(0.425, 1.9, 2.0),
        rotation = 250.7,
        options = {
            {
                event = "zro-apartments:client:LeaveApartment:menu",
                icon = "fas fa-door-closed",
                label = "Exit",
                interactionLabel = "Front Door",
                shouldHideTarget = true,
            },
        },
    })

    -- Front Door Coordinates: vector4(134.48, -760.83, 109.02, 250.03)
    -- exports['zro-target']:AddBoxZone("apartments_interior_door_zone", vector3(134.48, -760.83, 110.0), 0.425, 1.9, { -- vector4(-270.88, -959.27, 31.01, 297.17)
    --     name = "apartments_interior_door_zone",
    --     heading = 250.0,
    --     debugPoly = false,
    --     minZ = 108.434,
    --     maxZ = 110.934,
    -- }, {
    --     options = {
    --         {
    --             event = "zro-apartments:client:LeaveApartment:menu",
    --             icon = "fas fa-door-closed",
    --             label = "Exit",
    --             interactionLabel = "Front Door",
    --         },
    --     },
    --     distance = 2.0,
    --     drawSprite = true,
    -- })

    InApartmentTargetZones[#InApartmentTargetZones+1] = "apartments_interior_door_zone"


    -- vector4(144.21, -757.8, 109.49, 160.8) -- Wardrobe
    exports['zro-target']:AddBoxZone("apartments_interior_wardrobe_zone", vector3(144.21, -757.8, 109.85), 0.65, 1.75, {
        name = "apartments_interior_wardrobe_zone",
        heading = 160.0,
        debugPoly = false,
        minZ = 108.434,
        maxZ = 110.934,
    }, {
        options = {
            {
                event = "zro-apartments:client:accessWardrobe",
                icon = "fas fa-user-tie",
                label = "Manage Clothing",
                interactionLabel = "Wardrobe",
            },
        },
        distance = 2.5,
        drawSprite = true,
    })

    InApartmentTargetZones[#InApartmentTargetZones+1] = "apartments_interior_wardrobe_zone"


    -- Stash Coords: vector4(138.05, -762.61, 108.1, 21.21)
    exports['zro-target']:AddBoxZone("apartments_interior_stash_zone", vector3(138.05, -762.61, 108.75), 1.95, 1.85, {
        name = "apartments_interior_stash_zone",
        heading = 22.0,
        debugPoly = false,
        minZ = 107.434,
        maxZ = 109.334,
    }, {
        options = {
            {
                event = "zro-apartments:client:accessStash",
                icon = "fas fa-box",
                label = "Open Storage",
                interactionLabel = "Boxes",
                shouldHideTarget = true,
            },
        },
        distance = 2.0,
        drawSprite = true,
    })

    InApartmentTargetZones[#InApartmentTargetZones+1] = "apartments_interior_stash_zone"
end


local function DeleteApartmentsEntranceTargets()
    if Apartments.Locations and next(Apartments.Locations) then
        for _, apartment in pairs(Apartments.Locations) do
            if apartment.polyzoneBoxData.zone then
                apartment.polyzoneBoxData.zone:destroy()
                apartment.polyzoneBoxData.zone = nil
            end
            apartment.polyzoneBoxData.created = false
        end
    end
end

local function DeleteInApartmentTargets()
    for curZone = 1, #InApartmentTargetZones, 1 do
        exports['zro-target']:RemoveZone(InApartmentTargetZones[curZone])
    end
end

-- Utility functions

local function loadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

local function openHouseAnim()
    loadAnimDict("anim@heists@keycard@")
    TaskPlayAnim( PlayerPedId(), "anim@heists@keycard@", "exit", 5.0, 1.0, -1, 16, 0, 0, 0, 0 )
    Wait(400)
    ClearPedTasks(PlayerPedId())
end

local function EnterApartment(fromElevator)
    local ped = PlayerPedId()
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "houses_door_open", 0.1)
    CurrentApartment = apartmentId
    -- Add Progress Bar & Sounds --
    if fromElevator then

    end
    openHouseAnim()
    Wait(250)
    TriggerServerEvent('zro-apartments:server:SetInsideMeta', house, apartmentId, true, false)
    TriggerServerEvent("QBCore:Server:SetMetaData", "currentapartment", CurrentApartment)
    DoScreenFadeOut(1500)
    while not IsScreenFadedOut() do Wait(10) end
    if spawnIn then
        TriggerEvent('zro-apartments:client:SpawnInAnim')
        InApartment = true
    else
        SetEntityCoords(ped, 134.74, -761.07, 109.52, 250.36, 0, 0, 0, false) -- Apartment Coords: 134.82, -761.07, 109.52, 250.36
        SetEntityHeading(ped, 250.0)
        Wait(500)
        DoScreenFadeIn(1500)
        InApartment = true
    end

    SetInApartmentTargets()
end

local apartmentExitCoords = {
    [1] = vector4(139.27, -770.79, 44.75, 339.66),
    [2] = vector4(136.43, -769.94, 44.75, 338.17),
    [3] = vector4(133.56, -768.88, 44.75, 337.02),
}

local function LeaveApartment()
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "houses_door_open", 0.1)
    openHouseAnim()
    TriggerServerEvent("zro-apartments:returnBucket")
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(10) end
    if InApartment then
        -- vector4(136.79, -764.31, 45.75, 162.43)
        local random = math.random(#apartmentExitCoords)
        local exitCoords = apartmentExitCoords[random]
        SetEntityCoords(PlayerPedId(), exitCoords.x, exitCoords.y, exitCoords.z)
        SetEntityHeading(PlayerPedId(), exitCoords[4])
        Wait(1000)
        TriggerServerEvent('zro-apartments:server:SetInsideMeta', CurrentApartment, false)
        CurrentApartment = nil
        InApartment = false
        DoScreenFadeIn(1000)
        TriggerServerEvent("InteractSound_SV:PlayOnSource", "houses_door_close", 0.1)
        TriggerServerEvent("QBCore:Server:SetMetaData", "currentapartment", nil)
        DeleteInApartmentTargets()
        DeleteApartmentsEntranceTargets()
    else
        QBCore.Functions.Notify('You are not in an apartment!', 'error', 7500)
    end
end

local function SetClosestApartment()
    local pos = GetEntityCoords(PlayerPedId())
    local current = nil
    local dist = 100
    for id, _ in pairs(Apartments.Locations) do
        local distcheck = #(pos - vector3(Apartments.Locations[id].coords.enter.x, Apartments.Locations[id].coords.enter.y, Apartments.Locations[id].coords.enter.z))
        if distcheck < dist then
            current = id
        end
    end
    if current ~= ClosestHouse and LocalPlayer.state.isLoggedIn and not InApartment then
        ClosestHouse = current
        QBCore.Functions.TriggerCallback('apartments:IsOwner', function(result)
            IsOwned = result
            DeleteApartmentsEntranceTargets()
            DeleteInApartmentTargets()
        end, ClosestHouse)
    end
end

function MenuOwners()
    QBCore.Functions.TriggerCallback('apartments:GetAvailableApartments', function(apartments)
        if next(apartments) == nil then
            QBCore.Functions.Notify(Lang:t('error.nobody_home'), "error", 3500)
            CloseMenuFull()
        else
            local apartmentMenu = {
                {
                    header = Lang:t('text.tennants'),
                    isMenuHeader = true
                }
            }

            for k, v in pairs(apartments) do
                apartmentMenu[#apartmentMenu+1] = {
                    header = v,
                    txt = "",
                    params = {
                        event = "apartments:client:RingMenu",
                        args = {
                            apartmentId = k
                        }
                    }

                }
            end

            apartmentMenu[#apartmentMenu+1] = {
                header = Lang:t('text.close_menu'),
                txt = "",
                params = {
                    event = "zro-menus:client:closeMenu"
                }

            }
            exports['zro-menus']:openMenu(apartmentMenu)
        end
    end, ClosestHouse)
end

function CloseMenuFull()
    exports['zro-menus']:closeMenu()
end


-- Event Handlers

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if HouseObj ~= nil then
            exports['zro-interiors']:DespawnInterior(HouseObj, function()
                CurrentApartment = nil
                TriggerEvent('zro-weather:client:EnableSync')
                DoScreenFadeIn(500)
                while not IsScreenFadedOut() do
                    Wait(10)
                end
                SetEntityCoords(PlayerPedId(), Apartments.Locations[ClosestHouse].coords.enter.x, Apartments.Locations[ClosestHouse].coords.enter.y,Apartments.Locations[ClosestHouse].coords.enter.z)
                SetEntityHeading(PlayerPedId(), Apartments.Locations[ClosestHouse].coords.enter.w)
                Wait(1000)
                InApartment = false
                DoScreenFadeIn(1000)
            end)
        end

        DeleteApartmentsEntranceTargets()
        DeleteInApartmentTargets()
    end
end)


-- Events

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    CurrentApartment = nil
    InApartment = false

    DeleteApartmentsEntranceTargets()
    DeleteInApartmentTargets()
end)

RegisterNetEvent('apartments:client:setupSpawnUI', function(cData)
    QBCore.Functions.TriggerCallback('apartments:GetOwnedApartment', function(result)
        if result then
            TriggerEvent('zro-spawn:client:setupSpawns', cData, false, nil)
            TriggerEvent('zro-spawn:client:openUI', true)
            TriggerEvent("apartments:client:SetHomeBlip", result.type)
        else
            if Apartments.Starting then
                TriggerEvent('zro-spawn:client:setupSpawns', cData, true, Apartments.Locations)
                TriggerEvent('zro-spawn:client:openUI', true)
            else
                TriggerEvent('zro-spawn:client:setupSpawns', cData, false, nil)
                TriggerEvent('zro-spawn:client:openUI', true)
            end
        end
    end, cData.citizenid)
end)

RegisterNetEvent('zro-apartments:client:SpawnInApartment', function(apartmentId, apartment)
    local pos = GetEntityCoords(PlayerPedId())
    if RangDoorbell ~= nil then
        local doorbelldist = #(pos - vector3(Apartments.Locations[RangDoorbell].coords.enter.x, Apartments.Locations[RangDoorbell].coords.enter.y,Apartments.Locations[RangDoorbell].coords.enter.z))
        if doorbelldist > 5 then
            QBCore.Functions.Notify(Lang:t('error.to_far_from_door'))
            return
        end
    end
    ClosestHouse = apartment
    if apartmentId ~= nil then
        EnterApartment(apartment, apartmentId)
    else
        QBCore.Functions.TriggerCallback('apartments:GetOwnedApartment', function(result)
            if result ~= nil then
                EnterApartment(ClosestHouse, result.name, true)
            else
                TriggerServerEvent('apartments:server:CreateApartment', "starter", "Eclipse Towers")
            end
        end)
    end
    IsOwned = true
end)

RegisterNetEvent('zro-apartments:client:LastLocationHouse', function(apartmentType, apartmentId)
    ClosestHouse = apartmentType
    EnterApartment(apartmentType, apartmentId, false)
end)

RegisterNetEvent('apartments:client:SetHomeBlip', function(home)
    CreateThread(function()
        SetClosestApartment()
        for name, _ in pairs(Apartments.Locations) do
            RemoveBlip(Apartments.Locations[name].blip)

            Apartments.Locations[name].blip = AddBlipForCoord(Apartments.Locations[name].coords.enter.x, Apartments.Locations[name].coords.enter.y, Apartments.Locations[name].coords.enter.z)
            if (name == home) then
                SetBlipSprite(Apartments.Locations[name].blip, 475)
            else
                SetBlipSprite(Apartments.Locations[name].blip, 476)
            end
            SetBlipDisplay(Apartments.Locations[name].blip, 4)
            SetBlipScale(Apartments.Locations[name].blip, 0.65)
            SetBlipAsShortRange(Apartments.Locations[name].blip, true)
            SetBlipColour(Apartments.Locations[name].blip, 3)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentSubstringPlayerName(Apartments.Locations[name].label)
            EndTextCommandSetBlipName(Apartments.Locations[name].blip)
        end
    end)
end)

RegisterNetEvent('apartments:client:RingMenu', function(data)
    RangDoorbell = ClosestHouse
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "doorbell", 0.1)
    TriggerServerEvent("apartments:server:RingDoor", data.apartmentId, ClosestHouse)
end)

RegisterNetEvent('apartments:client:RingDoor', function(player, _)
    CurrentDoorBell = player
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "doorbell", 0.1)
    QBCore.Functions.Notify(Lang:t('info.at_the_door'))
end)

RegisterNetEvent('apartments:client:DoorbellMenu', function()
    MenuOwners()
end)

RegisterNetEvent('zro-apartments:client:enterApartment', function()
    QBCore.Functions.TriggerCallback('apartments:GetOwnedApartment', function(result)
        if result ~= nil then
            EnterApartment(ClosestHouse, result.name)
        else
            TriggerServerEvent('apartments:server:CreateApartment', "starter", "Eclipse Towers")
        end
    end)
end)

RegisterNetEvent('apartments:client:UpdateApartment', function()
    local apartmentType = ClosestHouse
    local apartmentLabel = Apartments.Locations[ClosestHouse].label
    TriggerServerEvent("apartments:server:UpdateApartment", apartmentType, apartmentLabel)
    IsOwned = true

    DeleteApartmentsEntranceTargets()
    DeleteInApartmentTargets()
end)

RegisterNetEvent('apartments:client:OpenDoor', function()
    if CurrentDoorBell == 0 then
        QBCore.Functions.Notify(Lang:t('error.nobody_at_door'))
        return
    end

    TriggerServerEvent("apartments:server:OpenDoor", CurrentDoorBell, CurrentApartment, ClosestHouse)
    CurrentDoorBell = 0
end)

RegisterNetEvent('zro-apartments:client:LeaveApartment', function()
    LeaveApartment(ClosestHouse)
end)

RegisterNetEvent('zro-apartments:client:accessStash', function()
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "StashOpen", 0.4)
    local PlayerData = QBCore.Functions.GetPlayerData()
    Wait(50)
    print(json.encode(PlayerData))
    local stashid = 'apartment_'..PlayerData.citizenid
    print(stashid)
    exports.ox_inventory:openInventory('stash', {id=stashid, owner=PlayerData.citizenid})

    
end)

RegisterNetEvent('zro-apartments:client:accessWardrobe', function()
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "Clothes1", 0.4)
    TriggerEvent('zro-clothing:client:openOutfitMenu')
end)

RegisterNetEvent('apartments:client:Logout', function()
    TriggerServerEvent('qb-houses:server:LogoutLocation')
end)


-- Threads

CreateThread(function ()
    local sleep = 5000
    while not LocalPlayer.state.isLoggedIn do
        -- do nothing
        Wait(sleep)
        if Config.RoutingBucketChecker then TriggerServerEvent('apartments:server:CheckRoutingBucket', 'beforelogin') end
    end

    while true do
        sleep = 1000
        if not InApartment then
            SetClosestApartment()
            SetApartmentsEntranceTargets()
            if Config.RoutingBucketChecker then TriggerServerEvent('apartments:server:CheckRoutingBucket', false) end
        elseif InApartment then
            sleep = 0
            if Config.RoutingBucketChecker then TriggerServerEvent('apartments:server:CheckRoutingBucket', true) end
            -- SetInApartmentTargets()

            -- if IsInsideStashZone then
            --     if IsControlJustPressed(0, 38) then
            --         TriggerEvent('zro-apartments:client:accessStash')
            --         exports['zro-core']:HideText()
            --     end
            -- end

            -- if IsInsideOutfitsZone then
            --     if IsControlJustPressed(0, 38) then
            --         TriggerEvent('zro-apartments:client:accessWardrobe')
            --         exports['zro-core']:HideText()
            --     end
            -- end

            -- if IsInsideLogoutZone then
            --     if IsControlJustPressed(0, 38) then
            --         TriggerEvent('apartments:client:Logout')
            --         exports['zro-core']:HideText()
            --     end
            -- end
            
        end

        Wait(sleep)
    end
end)

RegisterNetEvent('zro-apartments:client:SpawnInAnim', function()
	local getOutDict = 'switch@franklin@bed'
	local getOutAnim = 'sleep_getup_rubeyes'
	local ped = PlayerPedId()
    -- vector3(142.5, -758.7, 108.28)256.71
	SetEntityCoords(ped, 142.5, -758.7, 108.4, 0.0, 0.0, 0.0, false) -- vector3(-801.15, 315.3, 159.71)
	SetEntityHeading(ped, 256.71)
	FreezeEntityPosition(ped, true)
	local testdic2 = getOutDict
	local testanim2 = getOutAnim
	if math.random(4) == 1 then
		testanim2 = getOutAnim
	elseif math.random(3) > 1 then
		testanim2 = getOutAnim
	else
		testanim2 = getOutAnim
	end
	RequestAnimDict(testdic2)
	while not HasAnimDictLoaded(testdic2) do
		Wait(0)
	end
    DoScreenFadeIn(4000)


	TaskPlayAnim(ped, testdic2, testanim2, 1.0, 1.0, -1, 1, -1, 0, 0, 0)
	Wait(3950)
	FreezeEntityPosition(ped, false)
	Wait(1450)
	FreezeEntityPosition(ped, false)
	TaskPlayAnim(ped, 'nil', 'nil', 1.0, 1.0, -1, 1, -1, 0, 0, 0)
end)

RegisterNetEvent('apartments:client:SoggySack', function(item)
    TriggerEvent('zro-debug:print', GetCurrentResourceName(), "Using Item: "..json.encode(item))
    ItemName = "soggysack"
    ItemSlot = item.slot
    local foodchance = math.random(1,100)
    local drinkchance = math.random(1,100)

    if foodchance <= 20 then
        FoodItem = "burnt_burrito"
    elseif foodchance > 20 and foodchance <= 40 then
        FoodItem = "sloppy_burrito_bowl"
    elseif foodchance > 40 and foodchance <= 60 then
        FoodItem = "fucked_up_burrito"
    elseif foodchance > 60 and foodchance <= 80 then
        FoodItem = "cheesy_burrito"
    elseif foodchance > 60 and foodchance <= 80 then
        FoodItem = "burnt_burrito"
    elseif foodchance > 80 and foodchance <= 100 then
        FoodItem = "burnt_burrito"
    end

    if drinkchance <= 20 then
        DrinkItem = "choccy_milk"
    elseif drinkchance > 20 and drinkchance <= 40 then
        DrinkItem = "cool_aid_jammers"
    elseif drinkchance > 40 and drinkchance <= 60 then
        DrinkItem = "cool_aid_bursts"
    elseif drinkchance > 60 and drinkchance <= 80 then
        DrinkItem = "choccy_milk"
    elseif drinkchance > 60 and drinkchance <= 80 then
        DrinkItem = "cool_aid_bursts"
    elseif drinkchance > 80 and drinkchance <= 100 then
        DrinkItem = "cool_aid_jammers"
    end

    TriggerEvent('zro-debug:print', GetCurrentResourceName(), "Items to give have been declared!: ^4Food: "..FoodItem.. " Drink: "..DrinkItem)
    
    QBCore.Functions.Progressbar("open_bag", "Opening Soggy Sack..", 3500, false, true, {
        disableMovement = false,
        disableCarMovement = false,
        disableMouse = false,
        disableCombat = false,
    }, {}, {}, {}, 
    function() -- Done
        TriggerServerEvent('apartments:server:handleItem', ItemName, ItemSlot, "remove", amount)
        TriggerEvent("inventory:client:ItemBox", QBCore.Shared.Items[ItemName], "remove")
        Wait(250)
        TriggerEvent("inventory:client:ItemBox", QBCore.Shared.Items[FoodItem], "add")
        TriggerEvent("inventory:client:ItemBox", QBCore.Shared.Items[DrinkItem], "add")
        TriggerServerEvent('apartments:server:handleItem', FoodItem, 0, "add", amount)
        TriggerServerEvent('apartments:server:handleItem', DrinkItem, 0, "add", amount)
        QBCore.Functions.Notify('Welcome to Los Santos!', 'primary', 7500)
    end,     
    function() -- Cancel
        QBCore.Functions.Notify('Cancelled.', "error")
        StopAnimTask(ped, "missfinale_c2ig_11", "pushcar_offcliff_m", 3.0, 3.0, -1, 2, 0, 0, 0, 0)
    end)
end)

RegisterNetEvent('zro-apartments:client:elevator:menu', function()

    local ElevatorMenu = {}

    ElevatorMenu[#ElevatorMenu+1] = {
        header = "Cedar Apartments Elevator",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    ElevatorMenu[#ElevatorMenu + 1] = {
        header = "Lobby",
        txt = "You are currently here.",
        params = {
            event = "zro-jobs:client:fishing:sellAllFish",
        },
        icon = "fas fa-right-from-bracket",
        disabled = true,
    }


    ElevatorMenu[#ElevatorMenu+1] = {
        header = "Floors 11-30 - Studio/Maidenless Apartments",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    ElevatorMenu[#ElevatorMenu + 1] = {
        header = "(11) Studio Apartment #312",
        txt = "Enter your Apartment!",
        params = {
            event = "zro-apartments:client:enterApartment",
            args = {
                fromElevator = true,
            }
        },
        icon = "fas fa-arrow-up-wide-short",
    }

    ElevatorMenu[#ElevatorMenu+1] = {
        header = "Floors 31-40",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }
    
    ElevatorMenu[#ElevatorMenu + 1] = {
        header = "(32) Medium Apartment #322",
        txt = "Update your Apartment to enter here!",
        params = {
            -- event = "zro-jobs:client:fishing:sellAllFish",
        },
        icon = "fas fa-arrow-up-wide-short",
        disabled = true,
    }

    ElevatorMenu[#ElevatorMenu+1] = {
        header = "Roof Access",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    ElevatorMenu[#ElevatorMenu + 1] = {
        header = "Roof",
        txt = "Access the rooftop!",
        params = {
            -- event = "zro-jobs:client:fishing:sellAllFish",
        },
        icon = "fas fa-arrow-up-wide-short",
        disabled = true,
    }

    ElevatorMenu[#ElevatorMenu+1] = {
        header = "Exit",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    ElevatorMenu[#ElevatorMenu + 1] = {
        header = "Cancel",
        txt = "I actually don't want to use the elevator right now!",
        params = {
            event = "qb-menu:closeMenu",
        },
        icon = "fas fa-circle-xmark",
    }

    exports['zro-menus']:openMenu(ElevatorMenu)
end)

RegisterNetEvent('zro-apartments:client:LeaveApartment:menu', function(data)
    local LeaveApartmentMenu = {}

    LeaveApartmentMenu[#LeaveApartmentMenu+1] = {
        header = "Cedar Apartments Elevator",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    LeaveApartmentMenu[#LeaveApartmentMenu + 1] = {
        header = "Lobby",
        txt = "Exit to the main lobby.",
        params = {
            event = "zro-apartments:client:LeaveApartment",
        },
        icon = "fas fa-right-from-bracket",
    }

    LeaveApartmentMenu[#LeaveApartmentMenu+1] = {
        header = "Cancel",
        isMenuHeader = true, -- Set to true to make a nonclickable title
    }

    LeaveApartmentMenu[#LeaveApartmentMenu + 1] = {
        header = "Cancel",
        txt = "I actually don't want to exit right now!",
        params = {
            event = "qb-menu:closeMenu",
        },
        icon = "fas fa-circle-xmark",
    }

    exports['zro-menus']:openMenu(LeaveApartmentMenu);
end)

RegisterNetEvent("apartments:client:elevator:garage", function()
    local ped = PlayerPedId()
    DoScreenFadeOut(1000)
    Wait(1500)
    -- vector4(124.68, -741.94, 33.13, 338.64)
    SetEntityCoords(ped, 124.68, -741.94, 33.13, 0, 0, 0, false) -- Apartment Coords: 134.79, -760.97, 109.52, 248.87
    SetEntityHeading(ped, 338.64)
    Wait(500)
    DoScreenFadeIn(1500)
end)

local function Startup()
    CreateTargets()
    print(GetCurrentResourceName().." has been initialized!")
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Startup()
    print("cockinmy")
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function(data)
    DeleteTargets()
    DeleteInApartmentTargets()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        if LocalPlayer.state['isLoggedIn'] then
            Startup()
        end 
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        DeleteTargets()
        DeleteInApartmentTargets()
    end
end)