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
local function AddDepthOfFieldToCam(cam, camCoords)
    -- Native Functions
    SetCamUseShallowDofMode(cam, true) -- Enable shallow depth of field
    SetCamNearDof(cam, Config.CameraNearDof) -- Set near DOF
    SetCamFarDof(cam, Config.CameraFarDof) -- Set far DOF
    SetCamDofStrength(cam, Config.CameraDofStrength) -- Set DOF strength

    _dofOn = false
    Wait(1)

    -- Loops
    CreateThread(function()
        _dofOn = true

        while DoesCamExist(cam) and _dofOn and (#(GetCamCoord(cam) - vec3(camCoords.x,camCoords.y,camCoords.z + _camConfig?.zoomOffset)) < 0.2) do
            SetUseHiDof() -- Enable high depth of field
            Citizen.Wait(0) -- Loop with no delay
        end

        _dofOn = false
    end)
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

-- local function MoveCameraInCurve(camera, startCoords, startRotation, targetCoords, targetRotation, duration)
--     local steps = 100
--     local stepDuration = duration / steps
--     local heightOffset = 1.0 -- Adjust this for the curve height

--     -- SetCamActive(camera, true)
--     -- RenderScriptCams(true, false, 0, true, true)

--     for i = 0, steps do
--         Citizen.Wait(stepDuration)
--         local t = i / steps
--         local x = lerp(startCoords.x, targetCoords.x, t)
--         local y = lerp(startCoords.y, targetCoords.y, t)
--         local z = lerp(startCoords.z, targetCoords.z, t)

--         local pitch = lerp(startRotation.x, targetRotation.x, t)
--         local roll = lerp(startRotation.y, targetRotation.y, t)
--         local yaw = lerp(startRotation.z, targetRotation.z, t)
--         SetCamCoord(camera, x, y, z)
--         SetCamRot(camera, pitch, roll, yaw, 2)
--     end
--     SetCamCoord(camera, targetCoords.x, targetCoords.y, targetCoords.z)
--     SetCamRot(camera, targetRotation.x, targetRotation.y, targetRotation.z, 2)
--     return true
-- end

local function setCamDefaultPos()
    local coords = _camConfig?.coords or Config.DefaultPosition
    local offset = _camConfig?.offset or 0.5
    local fov = _camConfig?.fov or 32
    local curCoords = GetCamCoord(cam)

    -- if #(vec3(curCoords.x, curCoords.y, curCoords.z) - vec3(coords.x, coords.y, coords.z)) > 2.0 then
    --     MoveCameraInCurve(cam, curCoords, GetCamRot(cam), {
    --         x = coords and coords.x or Config.DefaultPosition.x,
    --         y = coords and coords.y or Config.DefaultPosition.y,
    --         z = coords and coords.z + _camConfig.offset or Config.DefaultPosition.z + offset,
    --     }, {
    --         x = -5.5 + _camConfig.xOffset, -- Camera X Rotation
    --         y = 0.0 + _camConfig.yOffset, -- Camera Y Rotation
    --         z = coords and coords.w or Config.DefaultPosition.w, -- Camera Z Rotation/Heading
    --     }, 25)
    -- else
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
    -- end

    _dofOn = false
end

function PointCamToPed(ped)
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
        Wait(1)
        dist = #(GetCamCoord(cam) - vec3(camCoords.x,camCoords.y,camCoords.z + _camConfig?.zoomOffset))
    end
    AddDepthOfFieldToCam(cam, camCoords)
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

    _camCoords = {
        x = coords.x,
        y = coords.y,
        z = coords.z,
        w = coords.w,
    }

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
        setCamDefaultPos()
        return
    end
    print(json.encode(hoveredCid))
    print(("[^4Trace^5] - ^2Hovered on Character ^5(%s)"):format(hoveredCid))
    local ped = createdPeds[tostring(hoveredCid)] and createdPeds[tostring(hoveredCid)]
    if not ped then
        setCamDefaultPos()
        return
    end

    PointCamToPed(ped)
end)