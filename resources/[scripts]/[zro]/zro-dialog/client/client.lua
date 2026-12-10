--[[
    zro-dialog: talk to a ped.

    local choice = Citizen.Await(exports['zro-dialog']:ShowDialog({
        asker = 'Name', question = 'What they say', options = { 'Reply 1', 'Reply 2' },
    }, entity))
    -- choice = the number of the reply, or 'none' (Escape)

    A conversation is fluid: after a reply the camera and the box stay up for a moment. If the
    script asks the next line in that time, the text just changes in place. Nothing to do for that,
    call ShowDialog again. exports['zro-dialog']:CloseDialog() ends a conversation right away.
]]

local GRACE = 500           -- ms the conversation waits for a follow-up line before it closes
local CAM_EASE = 650        -- ms for the camera to move in and out
local HEAD_BONE = 31086

local active = nil          -- { p = promise } for the line on screen
local closeToken = 0        -- bumps whenever a pending close should be called off
local cam, camEntity = nil, nil
local focused = false        -- we hold NUI focus (released on a reply, so a menu opened next keeps its own)

local function setFocus(on)
    if on == focused then return end
    focused = on
    SetNuiFocus(on, on)
end

---------------------------------------------------------------------------------------------------
-- Camera
---------------------------------------------------------------------------------------------------

local function lookAt(entity)
    if IsEntityAPed(entity) then
        return GetPedBoneCoords(entity, HEAD_BONE, 0.0, 0.0, 0.0)
    end
    local c = GetEntityCoords(entity)
    return vector3(c.x, c.y, c.z + 0.65)
end

local function startCamera(entity)
    if cam and camEntity == entity then return end
    local ped = cache.ped
    local head = lookAt(entity)
    local me = GetEntityCoords(ped)
    local pos

    -- over the player's shoulder, looking at them: the player stays in the scene
    local away = vector3(me.x - head.x, me.y - head.y, 0.0)
    local dist = #away
    if dist > 0.4 and dist < 4.0 then
        local dir = away / dist
        local right = vector3(dir.y, -dir.x, 0.0)
        pos = vector3(me.x, me.y, head.z) + dir * 0.85 + right * 0.42 + vector3(0.0, 0.0, 0.12)
        TaskTurnPedToFaceEntity(ped, entity, 1200)
    else
        -- too far or right on top of them: in front of them, a touch to the side
        local front = GetOffsetFromEntityInWorldCoords(entity, 0.22, 1.05, 0.0)
        pos = vector3(front.x, front.y, head.z + 0.04)
    end

    local newCam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 45.0, false, 2)
    PointCamAtCoord(newCam, head.x, head.y, head.z - 0.05)

    if cam then
        -- talking to someone else now: glide over
        local old = cam
        SetCamActiveWithInterp(newCam, old, CAM_EASE, 1, 1)
        SetTimeout(CAM_EASE + 50, function()
            if DoesCamExist(old) then DestroyCam(old, false) end
        end)
    else
        SetCamActive(newCam, true)
        RenderScriptCams(true, true, CAM_EASE, true, true)
    end
    cam, camEntity = newCam, entity
end

local function stopCamera()
    if not cam then return end
    local old = cam
    cam, camEntity = nil, nil
    RenderScriptCams(false, true, CAM_EASE, true, true)
    SetTimeout(CAM_EASE + 50, function()
        if DoesCamExist(old) then DestroyCam(old, false) end
    end)
end

---------------------------------------------------------------------------------------------------
-- The conversation
---------------------------------------------------------------------------------------------------

local function closeNow()
    closeToken = closeToken + 1
    SendNUIMessage({ action = 'close' })
    setFocus(false)
    stopCamera()
end

-- a reply came in: hand it to the script, keep everything up in case another line follows
local function answer(result)
    local current = active
    if not current then return end
    active = nil
    setFocus(false)

    if result == 'none' then
        closeNow()
    else
        closeToken = closeToken + 1
        local token = closeToken
        SetTimeout(GRACE, function()
            if token == closeToken and not active then closeNow() end
        end)
    end
    current.p:resolve(result)
end

local function toList(options)
    local list = {}
    for i = 1, #options do list[i] = tostring(options[i]) end
    return list
end

function ShowDialog(data, entity)
    if type(data) ~= 'table' or not data.asker or not data.question or type(data.options) ~= 'table' then
        print('^1[zro-dialog] ShowDialog needs { asker, question, options }^0')
        return false
    end

    -- a new line replaces one that is still open
    if active then
        local old = active
        active = nil
        old.p:resolve('none')
    end
    closeToken = closeToken + 1 -- call off a pending close: the conversation goes on

    if entity and entity ~= 0 and DoesEntityExist(entity) then
        startCamera(entity)
    end

    local p = promise.new()
    active = { p = p }
    SendNUIMessage({
        action = 'open',
        data = { asker = tostring(data.asker), question = tostring(data.question), options = toList(data.options) },
    })
    setFocus(true)

    Citizen.Await(p)
    return p
end
exports('ShowDialog', ShowDialog)

function CloseDialog()
    if active then
        local old = active
        active = nil
        old.p:resolve('none')
    end
    closeNow()
end
exports('CloseDialog', CloseDialog)

RegisterNUICallback('answer', function(data, cb)
    cb('ok')
    local option = data and data.option
    if option ~= 'none' then option = tonumber(option) end
    answer(option or 'none')
end)

-- dying or getting ragdolled mid-conversation ends it
CreateThread(function()
    while true do
        if active or cam then
            if IsEntityDead(cache.ped) or IsPedRagdoll(cache.ped) then CloseDialog() end
            Wait(250)
        else
            Wait(1000)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
    end
end)

-- /dialog:test runs a three-line conversation with the closest ped (or none)
RegisterCommand('dialog:test', function()
    local ped = lib.getClosestPed(GetEntityCoords(cache.ped), 5.0)
    local first = Citizen.Await(ShowDialog({
        asker = 'Stranger',
        question = "You look like you've got somewhere to be. What do you want?",
        options = { 'Just looking around.', 'Got any work?', 'Nothing. Bye.' },
    }, ped))
    if first == 'none' or first == 3 then return CloseDialog() end
    local second = Citizen.Await(ShowDialog({
        asker = 'Stranger',
        question = first == 1 and "Look somewhere else then." or "Maybe. Depends what you're good at.",
        options = { 'Driving.', 'Keeping quiet.' },
    }, ped))
    if second == 'none' then return end
    Citizen.Await(ShowDialog({
        asker = 'Stranger',
        question = 'Good. Come back tomorrow.',
        options = { 'See you then.' },
    }, ped))
    CloseDialog()
end, false)
