-- Configuration table
Config = {
    CameraFoV = 32.0, -- Field of View
    ShakeType = "HAND_SHAKE", -- Camera shake type
    CameraShake = 0.2, -- Camera shake intensity
    CameraNearDof = 0.3, -- Near depth of field
    CameraFarDof = 1.5, -- Far depth of field
    CameraDofStrength = 1.0,
    DefaultPosition = vector4(-261.63, -949.26, 75.83, 90.99),
}


local createdPeds = {}
local _dofOn = false
local cam

-- Register the command that triggers the camera creation
RegisterCommand("enhancecam", function()
    TriggerEvent('CameraEnhancements:client:CreateEnhancedCam')
end, false)

-- Register the event
RegisterNetEvent('CameraEnhancements:client:CreateEnhancedCam')
AddEventHandler('CameraEnhancements:client:CreateEnhancedCam', function()
    -- Functions
    createEnhancedCamera() -- Create and apply the enhanced camera
end)

-- Function: createEnhancedCamera
function createEnhancedCamera()
    -- Local Variables
    cam = CreateCamWithParams( -- Create the camera with specific parameters
        "DEFAULT_SCRIPTED_CAMERA",
        Config.DefaultPosition.x,
        Config.DefaultPosition.y,
        Config.DefaultPosition.z + 0.5, -- Raise the camera up a bit
        -5.5, -- Camera X Rotation
        0.0, -- Camera Y Rotation
        Config.DefaultPosition.w, -- Camera Z Rotation/Heading
        Config.CameraFoV, -- Camera Field of View
        false, -- Camera Active
        0 -- Rotation Order
    )

    -- Native Functions
    ShakeCam(cam, Config.ShakeType, Config.CameraShake) -- Apply camera shake

    -- Functions
    -- cameraDoF(cam) -- Apply depth of field to the camera

    renderCamera(cam, true)
end

function renderCamera(cam, bool)
    SetCamActive(cam, bool) -- Activate the camera
    RenderScriptCams(bool, false, 1, bool, bool) -- Render the camera
    _renderingCam = bool
end

function setCamDefaultPos()
    SetCamParams(
        cam,
        Config.DefaultPosition.x,
        Config.DefaultPosition.y,
        Config.DefaultPosition.z + 0.5, -- Raise the camera up a bit
        -5.5, -- Camera X Rotation
        0.0, -- Camera Y Rotation
        Config.DefaultPosition.w, -- Camera Z Rotation/Heading
        Config.CameraFoV,
        500,
        1,
        3,
        1
    )
    _dofOn = false
end

function testCam(ped)
    local pedHeading = (GetEntityHeading(ped) + 180.0) -- Make the camera face the opposite direction of the ped
    local camCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0) -- Set the coordinates slightly in front of the player
    SetCamParams(
        cam,
        camCoords.x,
        camCoords.y,
        camCoords.z + 0.65, -- Raise the camera up a bit
        -5.5, -- Camera X Rotation
        0.0, -- Camera Y Rotation
        pedHeading,
        50.0,
        500,
        1,
        3,
        1
    )
    cameraDoF(cam)
end

RegisterCommand("resetCam", function ()
    setCamDefaultPos()
end, false)

RegisterCommand("faceEntity", function (s, args)
    local ped = args[1] and (createdPeds[tostring(args[1])] and createdPeds[tostring(args[1])] or PlayerPedId()) or PlayerPedId()

    testCam(ped)
end, false)

RegisterNUICallback('resetCamera', function ()
    setCamDefaultPos()
end)


RegisterNUICallback('hoveredCharacter', function(hoveredCid)
    print("penis is soft rn, will be hard later.")
 
    if not hoveredCid then
       return
    end
 
    print("penis?")
    
    print(json.encode(hoveredCid))
 
    print(("[^4Trace^5] - ^2Hovered on Character ^5(%s)"):format(hoveredCid))
 
    hoveredCid = tonumber(hoveredCid) - 1000

    local ped = createdPeds[tostring(hoveredCid)] and createdPeds[tostring(hoveredCid)]
 
    if not ped then
        print("no ped to hvr")
        return
    end

    testCam(ped)

    -- local entity = Characters[hoveredCid].ped
    -- if not DoesEntityExist(entity) then
    --    print("Cannot Attach Camera To Entity Asw It Doesn't Exist!")
    -- end
 
    -- Attach To Ped.
 
 end)

-- Function: cameraDoF
function cameraDoF(cam)
    -- Native Functions
    SetCamUseShallowDofMode(cam, true) -- Enable shallow depth of field
    SetCamNearDof(cam, Config.CameraNearDof) -- Set near DOF
    SetCamFarDof(cam, Config.CameraFarDof) -- Set far DOF
    SetCamDofStrength(cam, Config.CameraDofStrength) -- Set DOF strength

    _dofOn = false
    Wait(1)

    -- Loops
    Citizen.CreateThread(function()
        _dofOn = true

        while DoesCamExist(cam) and _dofOn do
            SetUseHiDof() -- Enable high depth of field
            Citizen.Wait(0) -- Loop with no delay
        end
    end)
end

local function EnsurePedModel(pedModel)
    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(10)
    end
end

function CreatePedAtCoords(pedModel, coords)
    pedModel = type(pedModel) == "string" and joaat(pedModel) or pedModel
    EnsurePedModel(pedModel)
    local ped = CreatePed(0, pedModel, coords.x, coords.y, coords.z - 0.98, coords.w, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, true)
    SetEntityInvincible(ped, true)
    PlaceObjectOnGroundProperly(ped)
    SetBlockingOfNonTemporaryEvents(ped, true)
    return ped
end

local pedsTable = {
    [1] = {
        model = `csb_brucie2`,
        coords = vector4(-271.68, -946.65, 75.83, 248.21),
    },
    [2] = {
        model = `csb_tomcasino`,
        coords = vector4(-272.85, -949.34, 75.83, 261.1),
    },
    [3] = {
        model = `csb_ramp_gang`,
        coords = vector4(-267.93, -950.58, 75.83, 274.29),
    },
}

for k, v in pairs(pedsTable) do
    local entity = CreatePedAtCoords(v.model, v.coords)
    createdPeds[tostring(k)] = entity
    print("Created Ped: " .. createdPeds[tostring(k)])
end