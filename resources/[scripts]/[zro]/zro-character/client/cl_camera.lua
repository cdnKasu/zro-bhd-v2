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

local _dofOn = false
local cam
local _camConfig

local function renderCamera(cam, bool)
    SetCamActive(cam, bool) -- Activate the camera
    RenderScriptCams(bool, false, 1, bool, bool) -- Render the camera
end

-- Function: AddDepthOfFieldToCam
local function AddDepthOfFieldToCam(cam)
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

local function setCamDefaultPos()
    local coords = _camConfig?.coords or Config.DefaultPosition
    local offset = _camConfig?.offset or 0.5
    local fov = _camConfig?.fov or 32

    SetCamParams(
        cam,
        coords and coords.x or Config.DefaultPosition.x,
        coords and coords.y or Config.DefaultPosition.y,
        coords and coords.z + _camConfig.offset or Config.DefaultPosition.z + offset, -- Raise the camera up a bit
        -5.5 + _camConfig.xOffset, -- Camera X Rotation
        0.0 + _camConfig.yOffset, -- Camera Y Rotation
        coords and coords.w or Config.DefaultPosition.w, -- Camera Z Rotation/Heading
        fov, -- Camera Field of View
        500,
        1,
        3,
        1
    )
    _dofOn = false
end

local function PointCamToPed(ped)
    local pedHeading = (GetEntityHeading(ped) + 180.0) -- Make the camera face the opposite direction of the ped
    local camCoords = GetOffsetFromEntityInWorldCoords(ped, _camConfig?.entityOffset?.x or 0.0, _camConfig?.entityOffset?.y or 1.0, _camConfig?.entityOffset?.z or 0.0) -- Set the coordinates slightly in front of the player
    SetCamParams(
        cam,
        camCoords.x,
        camCoords.y,
        camCoords.z + _camConfig?.zoomOffset, -- Raise the camera up a bit
        -5.5 + _camConfig?.zoomRotationOffset?.x, -- Camera X Rotation
        0.0 + _camConfig?.zoomRotationOffset?.y, -- Camera Y Rotation
        pedHeading + _camConfig?.zoomRotationOffset?.z or 0.0,
        50.0,
        500,
        1,
        3,
        1
    )
    local dist = #(GetCamCoord(cam) - vector3(camCoords.x, camCoords.y, camCoords.z + _camConfig?.zoomOffset))
    while dist > 0.2 do
        Wait(5)
        dist = #(GetCamCoord(cam) - vec3(camCoords.x,camCoords.y,camCoords.z + _camConfig?.zoomOffset))
    end
    AddDepthOfFieldToCam(cam)
end

function CleanupCam()
    _camConfig = nil
    renderCamera(cam, false)
    cam = nil
    _dofOn = false
end

-- Function: createEnhancedCamera
function createEnhancedCamera(config)
    local coords = config?.coords or Config.DefaultPosition
    local offset = config?.offset or 0.5
    local fov = config?.fov or 32

    -- Local Variables
    cam = CreateCamWithParams( -- Create the camera with specific parameters
        "DEFAULT_SCRIPTED_CAMERA",
        coords and coords.x or Config.DefaultPosition.x,
        coords and coords.y or Config.DefaultPosition.y,
        coords and coords.z or Config.DefaultPosition.z + offset, -- Raise the camera up a bit
        -5.5, -- Camera X 
        0.0, -- Camera Y Rotation
        coords and coords.w or Config.DefaultPosition.w, -- Camera Z Rotation/Heading
        fov, -- Camera Field of View
        false, -- Camera Active
        0 -- Rotation Order
    )

    _camConfig = config
    -- Native Functions
    ShakeCam(cam, Config.ShakeType, Config.CameraShake) -- Apply camera shake
    renderCamera(cam, true)
end

RegisterNUICallback('resetCamera', function ()
    setCamDefaultPos()
end)

RegisterNUICallback('hoveredCharacter', function(hoveredCid)
    print("[^4Trace^5] - ^2Hovered on Character ^1(Invalid)")

    if not hoveredCid then
       return
    end

    print(json.encode(hoveredCid))
    print(("[^4Trace^5] - ^2Hovered on Character ^5(%s)"):format(hoveredCid))

    local ped = createdPeds[tostring(hoveredCid)] and createdPeds[tostring(hoveredCid)]
    if not ped then
        print("no ped to hvr")
        return
    end

    PointCamToPed(ped)
end)