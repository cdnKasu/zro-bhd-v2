local _selectingCharacter = false
createdPeds = {} ---@diagnostic disable-line
local _currentView = "none"
local _currentDisplay = false
local _currentScene

local defaultSpawn = vector4(-75.31, -803.53, 242.39, 248.44)

local scenes = {
    ["sceneId"] = {
        camera = {
            coords = vector4(-1640.65, -1123.63, 18.55, 116.1),       -- vector4(-1642.12, -1124.36, 17.7, 111.8), closer shot --
            offset = -0.25, -- zOffset (Gets Added So Lower = Negative)
            zoomOffset = 0.25, -- zOffset on Zoom
            zoomRotationOffset = {
                x = 0.0,
                y = 0.0,
                z = -45.0, -- This is based on ped's Heading - 180.0
            },
            xOffset = 6.0, -- x Rotation ?
            yOffset = 0.0, -- y Rotation ?
            fov = 32, -- Field of View
            entityOffset = {
                x = 0.35,
                y = -0.25,
                z = 0.0,
            }
        },
        positions = {
            -- Should Always Be 5 Positions Minimum --
            [1] = {
                coords = vector4(-1643.11, -1124.23, 19.23 - 1.2, 324.11),
                animation = {
                    -- scenario = "",
                    dictionary = "timetable@ron@ig_5_p3",
                    anim = "ig_5_p3_base",
                },
            },
            [2] = {
                coords = vector4(-1643.80, -1124.93, 19.23 - 1.2, 324.11),
                animation = {
                    -- scenario = "",
                    dictionary = "timetable@ron@ig_5_p3",
                    anim = "ig_5_p3_base",
                },
            },
            [3] = {
                coords = vector4(-1644.63, -1126.19, 19.23 - 1.2, 324.11),
                animation = {
                    -- scenario = "",
                    dictionary = "timetable@ron@ig_5_p3",
                    anim = "ig_5_p3_base",
                },
            },
            [4] = {
                coords = vector4(-1645.4, -1126.91, 19.23 - 1.2, 324.11),
                animation = {
                    -- scenario = "",
                    dictionary = "timetable@ron@ig_5_p3",
                    anim = "ig_5_p3_base",
                },
            },
            [5] = {
                coords = vector4(-1646.17, -1128.04, 19.23 - 1.0, 324.11),
                animation = {
                    -- scenario = "",
                    dictionary = "timetable@ron@ig_5_p3",
                    anim = "ig_5_p3_base",
                },
            },
        },
        defaultAnimation = {
            scenario = "",
            dictionary = "",
            anim = "",
        }
    }
}

local function formatPhoneNumber(phoneNumber)
    if #phoneNumber ~= 10 then return phoneNumber end
    return phoneNumber:sub(1, 3) .. "-" .. phoneNumber:sub(4, 6) .. "-" .. phoneNumber:sub(7, 10)
end

local function getDefaultSpawn()
    return defaultSpawn
end exports("getDefaultSpawn", getDefaultSpawn)

-- SendCharacterDataToApp() -> example of sending data to the app and changing its corresponding state in the vuex store
local function SendCharacterDataToApp(chars)
    local sendData = {}
    for k, v in pairs(chars) do
        local charInfo = json.decode(v.charinfo)
        sendData[k] = {}
        sendData[k].firstName = charInfo.firstname
        sendData[k].lastName = charInfo.lastname
        sendData[k].citizenid = v.citizenid
        sendData[k].phone = formatPhoneNumber(charInfo.phone)
        sendData[k].bank = charInfo.account
        -- print("Attempt to get mugshot for createdPed".. v.citizenid)
        -- if createdPeds[v.citizenid] and DoesEntityExist(createdPeds[v.citizenid]) then
        --     local result = exports['zro-peds']:getMugshotForPed(createdPeds[v.citizenid])
        --     print(json.encode(result))
            
        --     if result.success then
        --         sendData[k].picture = result.base64
        --     end
        -- end
    end
    SendNUIMessage({
        type = 'setChars',
        data = sendData
    })
    print("Sent Data:", json.encode(sendData, {
        indent = 2,
    }), "to UI")
end

-- SetDisplay() -> changes the toggle state of our vue app ( isVisible = !isVisible )
--              -> it can also be used to change the app view
function SetDisplay(bool, view)
    print("SetDisplay")
    if bool and type(bool) == "boolean" then
        local payload = { visibility = bool }
        if view then
            payload.view = view
        end
        print("Sending Payload To UI", json.encode(payload))
        SendNUIMessage({
            type = 'toggleShow',
            payload = payload
        })
        _currentDisplay = bool
        if view then
            _currentView = view
        end
        SetNuiFocus(bool, bool)
        return
    end
    _currentDisplay = not _currentDisplay
    if (not view) then
        SendNUIMessage({
            type = 'toggleShow',
            payload = { visibility = _currentDisplay }
        })
    else
        SendNUIMessage({
            type = 'toggleShow',
            payload = { visibility = _currentDisplay, view = view }
        })
        if view then
            _currentView = view
        end
    end
    SetNuiFocus(_currentDisplay, _currentDisplay)
end

-- This callback is used as an example of receiving data from the app
RegisterNUICallback('receiveData', function(data)
    local username = data.userName
    local msg = data.message
    local type = data.typeOfMessage


    local color = {}
    if (type == "success") then
        color = { 100, 255, 100 }
    elseif (type == "error") then
        color = { 255, 100, 100 }
    elseif (type == "warning") then
        color = { 255, 165, 0 }
    else
        color = { 100, 100, 255 }
    end

    print(msg and msg or "recievedData null")

    SetDisplay(false)
end)

RegisterNUICallback('selectCharacter', function(selectedCid)
    if not selectedCid then
       return
    end
    print(json.encode(hoveredCid))
    print(("[^4Trace^5] - ^Selected Character ^5(%s)"):format(selectedCid))
    SetDisplay(false)
    DoScreenFadeOut(150)
    local attemptSelection, err = lib.callback.await('zro-character:server:selectCharacter', 250, selectedCid)
    if not attemptSelection then
        print(err)
        SetDisplay(true, "base")
        return
    end
    print("Selected Char")
    _selectingCharacter = false
    CleanupCam()
    print("hide ui")
end)

RegisterNUICallback('deleteCharacter', function(selectedCid)
    if not selectedCid then
       return
    end
    print(json.encode(hoveredCid))
    print(("[^4Trace^5] - ^Selected Character ^5(%s)"):format(selectedCid))
    SetDisplay(false)
    DoScreenFadeOut(150)
    local attemptSelection, err = lib.callback.await('zro-character:server:selectCharacter', 250, selectedCid)
    if not attemptSelection then
        print(err)
        SetDisplay(true, "base")
        return
    end
    print("Selected Char")
    _selectingCharacter = false
    CleanupCam()
    print("hide ui")
end)

RegisterNUICallback('createNewCharacter', function(charData)
    print("lua recieved new character:")
    print(json.encode(charData))
    SetDisplay(false)
    DoScreenFadeOut(150)
    local createdCharacter = lib.callback.await('zro-character:server:createdCharacter', 250, charData)
    _selectingCharacter = false
    CleanupCam()
    print("hide ui")
end)

-- This callback handles closing the app window within our app
RegisterNUICallback('exitMenu', function()
    SetDisplay(false)
end)

-- This callback triggers only if an error occurs
RegisterNUICallback('error', function(data)
    print(("[^2Error^5] ^2%s"):format(data.error))
    SetDisplay(false)
end)

local function playAnimation(ped, dict, anim, looped)
    if not ped or not DoesEntityExist(ped) then
        return
    end
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(5)
    end
    TaskPlayAnim(ped, dict, anim, 5.0, 5.0, -1, looped and 1 or 51, 0, false, false, false)
end

local function setPedLook(ped, data)
    local data = json.decode(data)
    print(("Setting Look For Ped (%s) To:\n%s"):format(ped, json.encode(data)))
    exports['fivem-appearance']:setPedAppearance(ped, data)
end

local function fetchCharacters()
    if not _selectingCharacter then
        print("cannot fetch characters while not in selection!")
        return false
    end

    local characters = lib.callback.await('zro-character:server:getAllCharacters', false)
    local numChars = characters and #characters or 0

    print(numChars)
    print(json.encode(characters, {
        indent = 2,
    }))

    return characters, numChars
end

local function loadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(5)
    end
end

local function handleMath(vParam0)
    return (-(Sin(vParam0.z)) * Cos(vParam0.x)), (Cos(vParam0.z) * Cos(vParam0.x)), Sin(vParam0.x)
end

local function CreateSceneWithCharacters(characters)
    local characters = characters and characters or lib.callback.await('zro-character:server:getAllCharacters', 250)
    local numChars = characters and #characters or 0
    local sceneId = "sceneId"
    local scene = scenes[sceneId]
    if not scene then
        print(("Scene %s Doesn't Exist!"):format(sceneId))
        return
    end

    _currentScene = sceneId

    print(("Attempting to Create Scene (%s) with Characters: "):format(sceneId), json.encode(characters))

    if createdPeds then
        for _, v in pairs(createdPeds) do
            SetEntityAsMissionEntity(v, true, true)
            DeleteEntity(v)
            print(("Deleted Old Ped (%s)"):format(v))
        end
    end

    local loadCoords = scene.positions[1].coords

    SetEntityCoords(PlayerPedId(), loadCoords.x - 50.0, loadCoords.y + 50.0, loadCoords.z - 5.0)

    -- local radius = vector3(2.5652, 0, -4.1481)

    -- CreateThread(function ()
    --     if NewLoadSceneStart(loadCoords.x, loadCoords.y, loadCoords.z, handleMath(radius), 250.0, 0) then
    --         while not IsNewLoadSceneLoaded() and _selectingCharacter do
    --             Wait(0)
    --         end
    --         print("stopping load scene")
    --         NewLoadSceneStop()
    --         SetFocusPosAndVel(loadCoords.x, loadCoords.y, loadCoords.z, handleMath(radius))
    --     end
    -- end)


    createdPeds = {} ---@diagnostic disable-line

    local index = 0
    for _, char in pairs(characters) do
        index += 1
        local pos = scene.positions[index] or false
        local cid = char.citizenid
        
        print(("Attempting To Create Ped (%s) At Pos (%s)"):format(cid, pos))
        if pos then
            local coords = pos.coords
            local anim = pos.animation and pos.animation or false
            local scenario = pos.animation.scenario and pos.animation.scenario or false
            local model = char?.ped?.model or `mp_m_freemode_01`

            print(("Position Data:\nCoords: %s\nAnim: %s\nScenario: %s\nModel:"):format(
                coords, json.encode(anim), scenario, model
            ))

            print(("Loading Model %s"):format(model))
            if not HasModelLoaded(model) then loadModel(model) end
            local ped = CreatePed(0, model, coords.x, coords.y, coords.z - 0.98, coords.w, false, false)
            if char.ped then setPedLook(ped, char.ped.skin) end
            FreezeEntityPosition(ped, true)
            SetEntityVisible(ped, true)
            SetEntityInvincible(ped, true)
            PlaceObjectOnGroundProperly(ped)
            SetBlockingOfNonTemporaryEvents(ped, true)
            createdPeds[tostring(cid)] = ped
            print(("Created Ped (%s) for Character (%s)"):format(ped, tostring(cid)))
            if scenario then
                -- Do Scenario
            elseif anim then
                playAnimation(ped, anim.dictionary, anim.anim, true)
            end
        else
            print("pos doesn't exist! Cannot Create Ped")
        end
    end

    return true, scene.camera, createdPeds
end


local function showSelect()
    SetDisplay(true, "loading")
    print("Showing Loading Screen")
    -- Toggle Controls For Player --
    _selectingCharacter = true
    local characters, _ = fetchCharacters()
    while not characters do
        Wait(5)
    end

    -- Hide HUD --
    -- exports['zro-hud']:hideHud()
    SendCharacterDataToApp(characters)
    local _, camera = CreateSceneWithCharacters(characters)
    createEnhancedCamera(camera)
    Wait(3000)
    SetDisplay(true, "select")
    
    print("Showing Welcome")
end exports("showSelect", showSelect)

-- RegisterCommand("selectChar", function (s, a)
--     -- Toggle Controls
--     showSelect()
-- end, false)

-- RegisterNetEvent("zro-character:client:showCharSelect", showSelect)

RegisterNUICallback('loadCharacters', showSelect)

RegisterNUICallback('screenFade', function()
    DoScreenFadeIn(1000)
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        for _, v in pairs(createdPeds) do
            SetEntityAsMissionEntity(v, true, true)
            DeleteEntity(v)
        end
    end
end)

CreateThread(function ()
    DoScreenFadeOut(0)

    while not NetworkIsSessionStarted() do
        Wait(0)
    end

    Wait(1000)

    if NetworkIsSessionStarted() then
        showSelect()
        return
    end
end)

-- CreateThread(function()
--     while true do
--         local screenX = GetDisabledControlNormal(0, 239)
--         local screenY = GetDisabledControlNormal(0, 240)
    
--         local world, normal = GetWorldCoordFromScreenCoord(screenX, screenY)
    
--         local depth = 10
    
--         local target = world + normal * depth
    
--         print("mouse is here:")
--         print(("X: %s Y: %s"):format(screenX, screenY))

--         -- DrawSphere(target.x, target.y, target.z, 1.0, 255, 0, 0, 1.0)
    
    
--         local rayCastHandle = StartShapeTestCapsule(
--             _camCoords?.x, _camCoords?.y, _camCoords?.z,
--             target.x, target.y, target.z, 
--             0.1 --[[ number ]], 
--             492 --[[ integer ]], 
--             0 --[[ Entity ]], 
--             4 --[[ integer ]]
--         )

--         local retval --[[ integer ]], hit --[[ boolean ]], endCoords --[[ vector3 ]], surfaceNormal --[[ vector3 ]], entityHit --[[ Entity ]] = GetShapeTestResult(
--             rayCastHandle --[[ integer ]]
--         )

--         if entityHit then
--             print(entityHit)
--             for k, v in pairs(createdPeds) do
--                 if v == entityHit then
--                     print(k.. "has been hovered in game.")
--                 end
--             end
--         end
    

--         Wait(500)
--     end
--   end)