local QBCore = exports['zro-core']:GetCoreObject()
local inCutsceneState = false -- to fetch cutscene state from other scripts.

-- Definition of the peds list.
local pedsList = {
    [1] = "MP_Plane_Passenger_1",
    [2] = "MP_Plane_Passenger_2",
    [3] = "MP_Plane_Passenger_3",
    [4] = "MP_Plane_Passenger_4",
    [5] = "MP_Plane_Passenger_5",
    -- [6] = "MP_Plane_Passenger_6",
    -- [7] = "MP_Plane_Passenger_7"
}



local availablePedModels = Config.CutscenePossiblePeds
local pedModels = {}
local usedNumbers = {}

-- Definition of the different components types.
local ComponentsTypes = {
    [0] = Config.Faces,
    [1] = Config.Masks,
    [2] = Config.Hairs,
    [3] = Config.Torsos,
    [4] = Config.Legs,
    [5] = Config.ParachuteBags,
    [6] = Config.Shoes,
    [7] = Config.Accessories,
    [8] = Config.Undershirts,
    [9] = Config.Kevlars,
    [10] = Config.Badges,
    [11] = Config.Torsos2s
}

-- Registering the triggering command.
RegisterCommand("startCutscene", function()
	TriggerEvent('introCinematic:start')
end)

function StartIntroCutscene(PlayerData)
	TriggerEvent('introCinematic:start', PlayerData)
end exports('StartIntroCutscene', StartIntroCutscene)

---------------------------
-- And don't forget to comment / remove the register command block! (Look above a bit)
---------------------------

local function RequestAndLoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(5)
    end
end

local function GeneratePedModelsForIntroCutscene()
    CreateThread(function()
        availablePedModels = Config.CutscenePossiblePeds
        pedModels = {}
        usedNumbers = {}

        while true do
            Wait(1)
            print("Continuing to generate peds, we currently have "..#pedModels.." model(s).")
            local ranNum = math.random(#availablePedModels)
            print(ranNum)
            if not usedNumbers[ranNum] then
                pedModels[#pedModels+1] = availablePedModels[ranNum]
                print("New Ped Model Obtained: "..availablePedModels[ranNum])
                usedNumbers[ranNum] = true
            end

            RequestAndLoadModel(joaat(availablePedModels[ranNum]))

            if #pedModels == 7 then
                break
            end
        end
    end)
end exports("GeneratePedModelsForIntroCutscene", GeneratePedModelsForIntroCutscene)

-- Generate main char ped!
function GeneratePed(modelString, modelString2, playerId)
	RegisterEntityForCutscene(0, modelString, 3, GetEntityModel(playerId), 0)
	RegisterEntityForCutscene(playerId, modelString, 0, 0, 0)
	SetCutsceneEntityStreamingFlags(modelString, 0, 1) 

	local ped = RegisterEntityForCutscene(0, modelString2, 3, 0, 64)

	NetworkSetEntityInvisibleToNetwork(ped, true)
end

-- Clear the peds props, all 8 of them.
function ClearPedProps(ped)
    for i = 0, 8, 1 do
        ClearPedProp(ped, i)
    end
end

-- Handle our randomly generated peds clothes.
function HandleRandomPeds(ped)
    SetPedRandomComponentVariation(ped, 0) 
    ClearPedProps(ped)
end

-- Handle our configured peds clothes.
function HandlePassengersClothes(ped, pedIdx)
    if Config.RandomPassengersClothes then
        if pedIdx >= 0 and pedIdx <= 7 then HandleRandomPeds(ped) end
    else
        for i = 1, 7, 1 do -- Loop through all peds.
            if pedIdx >= 1 and pedIdx <= 7 then -- Checkt he player idx.
                for j = 0, 11, 1 do -- Loop through all of the 11 components.
                    local component = ComponentsTypes[j] -- Get omponent config.
                    local numberOfTextures = GetNumberOfPedTextureVariations(ped, j, component[i])
                    local randomTexture = math.random(numberOfTextures)

                    SetPedComponentVariation(ped, j, component[i], randomTexture, 0)
                    ClearPedProps(ped)
                end
            end
        end
    end
end



-- Registering the cut scene event.
RegisterNetEvent("introCinematic:start", function(gender)
    inCutsceneState = true


	PrepareMusicEvent("FM_INTRO_START") -- ``FM_INTRO_START``
	TriggerMusicEvent("FM_INTRO_START") -- ``FM_INTRO_START``

    local playerId = PlayerPedId()
    local PlayerData = QBCore.Functions.GetPlayerData()
    if gender == nil then
        gender = PlayerData.charinfo.gender
    end

    -- print("Starting Cutscene with this Gender: "..gender)


	if gender == 0 or gender == "Male" then
        RequestCutsceneWithPlaybackList("MP_INTRO_CONCAT", 31, 8) -- Male
    else
        RequestCutsceneWithPlaybackList("MP_INTRO_CONCAT", 103, 8) -- FeMale
    end

    repeat Wait(0) until CanRequestAssetsForCutsceneEntity()
    -- print("Requesting Assets for Cutscene has been rendered safe!")
    -- SetCutscenePedComponentVariationFromPed("Michael", PlayerPedId(), 0)
    -- Registering can occur at any point past here before starting the cutscene.
    RegisterEntityForCutscene(PlayerPedId(), "Michael", 0, 0, 64)

    local peds = {}
    if not CanRequestAssetsForCutsceneEntity() then
        print("CanRequestAssetsForCutsceneEntity returned flase.")
    end
    -- print("Models for ambient passengers have been declared: "..json.encode(pedModels))

    -- Load Player Model:
    if gender == 0 or gender == "Male" then
        GeneratePed("MP_Male_Character", "MP_Female_Character", playerId)
    else
        GeneratePed("MP_Female_Character", "MP_Male_Character", playerId)
    end

    -- Load NPCs on plane:

    for i = 1, #pedModels, 1 do
        if i > 5 then
            local nIndex = #peds+1
            RequestAndLoadModel(joaat(pedModels[i]))
            peds[nIndex] = CreatePed(26, joaat(pedModels[i]), -1117.77783203125, -1557.6248779296875, 3.3819, 0.0, false, true)
            -- print("Created New Ped: "..peds[nIndex].." with model: "..pedModels[i].." and index "..nIndex)
            local isCutsceneSafeToChange = CanRequestAssetsForCutsceneEntity()
            if isCutsceneSafeToChange then
                RegisterEntityForCutscene(peds[nIndex], pedsList[i], 0, 0, 64)
                SetModelAsNoLongerNeeded(joaat(pedModels[i]))
                -- print("Registered Entity For Cutscene: "..peds[nIndex].." as "..pedsList[i])
            else
                print("Attempted to Register Entity #"..nIndex.." for cutscene but it was rendered unsafe!");
            end
        end
    end

    while not HasCutsceneLoaded() do Wait(10) end --- Waiting for the cutscene to load!

    NewLoadSceneStartSphere(-1212.79, -1673.52, 7, 1000, 0) -- Avoid texture bugs!
    SetWeatherTypeNow(Config.WeatherType) -- Setting the weather type!
    StartCutscene(4) -- Starting the cutscene!
    DoScreenFadeIn(1500)
    Wait(29750)
    DoScreenFadeOut(1500)
    Wait(1500)
    StopCutsceneImmediately()
    SetEntityCoords(PlayerPedId(), -777.39, 313.03, 85.7) -- vector4(-777.39, 313.03, 85.7,358.01)
    SetEntityHeading(PlayerPedId(), 358.01)
    TriggerEvent('zro-apartments:client:enterApartment', true)
    TriggerEvent('zro-spawn:playerSpawned')
    Wait(2000)
    DoScreenFadeIn(2500)
    for pedIdx = 0, 6, 1 do DeleteEntity(peds[pedIdx]) end

    PrepareMusicEvent("AC_STOP")
    TriggerMusicEvent("AC_STOP")

    inCutsceneState = false
end)

function InCutscene()
    return inCutsceneState
end 

exports('InCutscene', InCutscene)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        GeneratePedModelsForIntroCutscene()
    end
end)