-- Functions

local QBCore = exports['zro-core']:GetCoreObject()
local selectedspawnposition = nil
local choosingSpawn = false
local _resourceName = GetCurrentResourceName()
local library = exports['library']:LoadModule({"DebugPrint"})

function DisableControls()
    CreateThread(function ()
        while true do
            Wait(0)
            if choosingSpawn then
                DisableAllControlActions(0)
            else
                break
            end
        end
    end)
end

local function SetupUI()
    DoScreenFadeOut(500)
    choosingSpawn = true
    DisableControls()
    local spawnPoints = {}

    for i = 1, #Config.Spawns, 1 do
        local curLocation = Config.Spawns[i]
        local curLocationCoords = curLocation.coords
        local curLabel = curLocation.label
        local index = #spawnPoints+1
        spawnPoints[index] = {
            location = i,
            posX = curLocationCoords.x,
            posY = curLocationCoords.y,
            label = curLabel,
        }
        if curLocation.isApartment then
            spawnPoints[index].iconOverwrite = 2
        end
    end

    QBCore.Functions.TriggerCallback('zro-spawn:spawnLastLocation', function(coords)
        if coords then
            spawnPoints[#spawnPoints+1] = {
                location = "lastlocation",
                posX = coords.x,
                posY = coords.y,
                label = "Last Location",
                iconOverwrite = "lastlocation",
                isApartment = false,
            }
            if Shared.Debug then
                library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("^7[^2zro-spawn:spawnLastLocation^7] - ^2Adding Location To UI: (x: %s, y: %s, z: %s)!"):format(
                    coords.x or "Default", coords.y or "Default", coords.z or "Default"
                ))
                library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("^7[^2zro-spawn:spawnLastLocation^7] - ^2( %s )"):format(
                    json.encode(coords)
                ))
            end
        end
    end)

    Wait(300)

    SendNUIMessage({
        action = "setupMap",
        points = spawnPoints,
    })
    SetNuiFocus(true, true)
end


AddEventHandler('zro-spawn:playerSpawned', function(fadeIn)
    if fadeIn ~= nil and fadeIn == true then
        Wait(2500)
        DoScreenFadeIn(100)
        choosingSpawn = false
    end
end)


RegisterCommand('spawn', function()
    TriggerEvent('spawnselector:setNui', GetEntityCoords(PlayerPedId()))
end, false)


RegisterNUICallback("SpawnPlayer", function()
	if selectedspawnposition ~= nil then
		SpawnPlayer(selectedspawnposition)
	else
        TriggerEvent('spawnselector:setNui')
	end
end)

local cloudOpacity = 0.01
local muteSound = true

function ToggleSound(state)
    if state then
        StartAudioScene("MP_LEADERBOARD_SCENE");
    else
        StopAudioScene("MP_LEADERBOARD_SCENE");
    end
end

function ClearScreen()
    SetCloudHatOpacity(cloudOpacity)
    HideHudAndRadarThisFrame()
    SetDrawOrigin(0.0, 0.0, 0.0, 0)
end

function InitialSetup()
    ToggleSound(muteSound)
    -- SwitchOutPlayer(PlayerPedId(), 0, 1)
end

function SpawnPlayer(Location, label)
    DoScreenFadeOut(0)
    TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    TriggerEvent('QBCore:Client:OnPlayerLoaded')
    local pos

    if label ~= "Last Location" then
        Location = Config.Spawns[Location]
        pos = Location.spawnCoords
    else
        QBCore.Functions.TriggerCallback('zro-spawn:spawnLastLocation', function(coords)
            if coords then
                pos = coords
            else
                Location = Config.Spawns[math.random(#Config.Spawns)]
            end
        end)
    end

    local ped = PlayerPedId()

    SetNuiFocus(false, false)
    FreezeEntityPosition(ped, false)
    InitialSetup()
    RenderScriptCams(false, true, 500, true, true)
    SetCamActive(cam, false)
    DestroyCam(cam, true)
    SetCamActive(cam2, false)
    DestroyCam(cam2, true)
    SetEntityVisible(ped, true)
    Wait(500)
    SetNuiFocus(false, false)
    if Location.isApartment then
        print("Player spawning in apartment!!! ")
        TriggerEvent('zro-apt:client:enterApartment', true --[[spawnedInside?]])
    elseif pos then
        if Location.isAnimation then
            while not IsScreenFadedOut() do
                Wait(10)
            end
            if type(pos) == "table" then
                local numPossiblePos = #pos
                if numPossiblePos > 1 then
                    pos = pos[math.random(#pos)]
                else
                    pos = pos[1]
                end
            end
            SetEntityCoords(PlayerPedId(), pos.x, pos.y, pos.z, 0, 0, 0, false)
            SetEntityHeading(PlayerPedId(), pos.w)
            Wait(500)
            TriggerEvent('animations:client:EmoteCommandStart', {Location.animation or "sitchair"})
        else
            Wait(500)
            SetEntityCoords(PlayerPedId(), vector3(pos.x, pos.y, pos.z))
        end
    end
    ShutdownLoadingScreen()
    ClearScreen()
    Wait(0)
    DoScreenFadeOut(0)
    ShutdownLoadingScreenNui()
    ClearScreen()
    local timer = GetGameTimer()
    while true do
        ClearScreen()
        Wait(0)
        if GetGameTimer() - timer > 500 then
            ToggleSound(false)
            ClearScreen()
            break
        end
    end
    TriggerEvent('zro-spawn:playerSpawned', true)
    ClearDrawOrigin()
    -- DoScreenFadeIn(2500)

    if Location.actionsAfterSpawn then
        if type(Location.actionsAfterSpawn) ~= "function" then
            return;
        else
            Location.actionsAfterSpawn();
        end
    end

    -- This should be that last thing:
    if Location.isAnimation then
        Wait(5000)
        TriggerEvent('animations:client:EmoteCommandStart', {"c"})
    end
end


RegisterNetEvent("spawnselector:setNui")
AddEventHandler("spawnselector:setNui", function()
    SetupUI()
end)

AddEventHandler('zro-spawn:playerSpawned', function(state)
    SendNUIMessage({
        action = "clearMap",
    })
    SetNuiFocus(false, false)
    TriggerServerEvent('zro-emotes:server:walkstyles', 'get')
end)

RegisterNUICallback("spawnAtLocation", function(data)
    if data and data.location and data.label then
        local location = data.location
        local label = data.label
        -- print(location, "|", json.encode(Config.Spawns[location]))
        SendNUIMessage({
            action = "clearMap",
        })
        SetNuiFocus(false, false)
        SpawnPlayer(location, label)
    end
end)

RegisterCommand('removeUi', function ()
    SendNUIMessage({
        action = "clearMap",
    })
    SetNuiFocus(false, false)
end, false)

RegisterCommand('testUi', function ()
    SetupUI()
end, false)

RegisterCommand('removeFade', function ()
    DoScreenFadeIn(500)
end, false)

-- Events

RegisterNetEvent('zro-spawn:client:openUI', function(value)
    --- Prison Check
    -- local PlayerData = QBCore.Functions.GetPlayerData()
    -- if PlayerData.metadata['injail'] == 0 then
    --     print("Player is not in Jail!")
    --     SetEntityVisible(PlayerPedId(), false)
    --     DoScreenFadeOut(250)
    --     Wait(1000)
    --     DoScreenFadeIn(250)
    --     QBCore.Functions.GetPlayerData(function(PlayerData)
    --         cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", PlayerData.position.x, PlayerData.position.y, PlayerData.position.z + camZPlus1, -85.00, 0.00, 0.00, 100.00, false, 0)
    --         SetCamActive(cam, true)
    --         RenderScriptCams(true, false, 1, true, true)
    --     end)
    --     Wait(500)
    -- elseif PlayerData.metadata['injail'] == 1 then
    --     print("Player is in Jail!")
    --     SetEntityVisible(PlayerPedId(), false)
    --     DoScreenFadeOut(250)
    --     Wait(1000)
    --     DoScreenFadeIn(250)
    --     QBCore.Functions.GetPlayerData(function(PlayerData)
    --         cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", PlayerData.position.x, PlayerData.position.y, PlayerData.position.z + camZPlus1, -85.00, 0.00, 0.00, 100.00, false, 0)
    --         SetCamActive(cam, true)
    --         RenderScriptCams(true, false, 1, true, true)
    --     end)
    --     Wait(500)
    --     SetDisplay(value)
    -- else
    --     TriggerEvent('zro-debug:print', GetCurrentResourceName(), 'PlayerData.metadata is nil. Meta Data: '..json.decode(PlayerData.metadata)..' | Jail Status: '..PlayerData.metadata['injail'])
    -- end
    -- print("Player is in Jail!")
    -- SetEntityVisible(PlayerPedId(), false)
    -- DoScreenFadeOut(250)
    -- Wait(1000)
    -- DoScreenFadeIn(250)
    -- QBCore.Functions.GetPlayerData(function(PlayerData)
    --     cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", PlayerData.position.x, PlayerData.position.y, PlayerData.position.z + camZPlus1, -85.00, 0.00, 0.00, 100.00, false, 0)
    --     SetCamActive(cam, true)
    --     RenderScriptCams(true, false, 1, true, true)
    -- end)
    -- Wait(500)
    -- SetDisplay(value)

    --  This is for checking if someone is in prison or not.

    local inPrison = false

    if not inPrison then
        SetupUI()
    else
        -- Spawn At Prison.
    end
end)

-- NUI Callbacks


-- Threads
