-- Cached Data --
_playerPed = PlayerPedId() ---@diagnostic disable-line
lib.onCache("ped", function(key)
    _playerPed = key ---@diagnostic disable-line
end)

-- Variables
local OptionSelected = nil
local cameraWorking
local isDialogUiVisible = false

-- Natives --
local Citizen = Citizen
local Await = Citizen.Await
local SetCamActive = SetCamActive
local DestroyCam = DestroyCam
local RenderScriptCams = RenderScriptCams
local FreezeEntityPosition = FreezeEntityPosition
local GetEntityCoords = GetEntityCoords
local GetOffsetFromEntityInWorldCoords = GetOffsetFromEntityInWorldCoords
local CreateCamWithParams = CreateCamWithParams
local PointCamAtCoord = PointCamAtCoord
local SetNuiFocus = SetNuiFocus
local SendNUIMessage = SendNUIMessage


-- Functions --

local function CloseCamera()
    if cameraWorking then
        SetCamActive(camera['ped'], false)
        DestroyCam(camera['ped'], true)
        RenderScriptCams(false, false, 1, true, true)
        FreezeEntityPosition(_playerPed, false)
        ResetEntityAlpha(_playerPed)
        cameraWorking = false
    end
end

function HandleCamera(entity)
    if not entity or entity == 0 then return end
    local pedCoords = GetEntityCoords(_playerPed, true)
    local coordsCam = GetOffsetFromEntityInWorldCoords(entity, 0.0, 1.0, 0.65)
    local entityCoords = GetEntityCoords(entity)
    camera = {
        ['ped'] = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", (coordsCam.x), (coordsCam.y ), (coordsCam.z ), 0.00, 0.00, 10.00, 50.0, false, 2),
    }
    PointCamAtCoord(camera.ped, entityCoords.x, entityCoords.y, (entityCoords.z + 0.65))
    SetEntityAlpha(_playerPed, 0, false)
    cameraWorking = true
    SetCamActive(camera.ped, true)
    RenderScriptCams(true, true, 500, true, true)
end

RegisterNUICallback('clickedOption', function(data)
	if data.option then
        OptionSelected = data.option
    else
        print("NUICallback Err: data.option is not valid!");
	end
end)



RegisterNUICallback('hideUi', function()
	SetNuiFocus(state, state)
	isDialogUiVisible = false
    OptionSelected = "none"
    CloseCamera()
end)

function DialogSwapState(state, data)
    if not data then print("hiding container because data is nil!") state = false end
    print("Swapping state to: ")
    print(state)
    SendNUIMessage({
        action = "showUI",
        newState = state,
        data = json.encode(data) or nil,
    })
	SetNuiFocus(state, state)
    OptionSelected = nil
end

function ShowDialog(data, entity)
    if not data then
      print("No data provided for Dialog!")
      return
    end

    if data.asker and data.question and data.options then
        if entity then 
            HandleCamera(entity)
        end
        isDialogUiVisible = not isDialogUiVisible
        DialogSwapState(isDialogUiVisible, data)
        if isDialogUiVisible then
            local p = promise:new()
            OptionSelected = nil

            CreateThread(function()
                while not OptionSelected do
                    Wait(300)
                    if OptionSelected then
                        print("An option has been selected!")
                        CloseCamera()
                        p:resolve(OptionSelected)
                    else
                        -- print("no option has been selected!")
                    end
                end
            end)

            Await(p) -- Waits until an option is selected, can be either "none", or a number referencing the option selected.

            return p
        end
    else
        print("Invalid data provided for Dialog!")
        return false
    end
end exports("ShowDialog", ShowDialog)

-- Test Command:
RegisterCommand('dialog:test', function()
    local dialogData = {
        asker = "Michael McCormick",
        question = " What option do you want?  What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want? What option do you want?",
        options = {
            [1] = " This is an option! (#1)  This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1) This is an option! (#1)  This is an option! (#1)  This is an option! (#1)  This is an option! (#1)  This is an option! (#1) ",
            [2] = "This is an option! (#2)",
            [3] = "This is an option! (#3)",
            [4] = "This is an option! (#4)",
        }
    }

    local selectedOption = Await(ShowDialog(dialogData))

    if selectedOption == 'none' then
        print("No option was selected")
        return
    else
        print("Option "..selectedOption.." was selected! Penis")
    end
end, false)