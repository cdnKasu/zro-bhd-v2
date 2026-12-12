--[[
    ZIRØ house robberies (client): casing with binoculars, guard dogs, cameras.
    Shares HRC with client/cl_houserobbery.lua. Server side: server/sv_hr_security.lua
]]

local HR = Config.HouseRobbery
local C = HRC

local function myId() return GetPlayerServerId(PlayerId()) end

local function masked(ped)
    return GetPedDrawableVariation(ped, 1) > 0
end

-- tell the server whether you're masked (it can't read clothes), only while inside a house
CreateThread(function()
    local last
    while true do
        local now = C.inside() and masked(PlayerPedId()) or false
        if now ~= last then
            last = now
            LocalPlayer.state:set('hrMask', now, true)
        end
        Wait(500)
    end
end)

local function rotToDir(rot)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

-- a clear line from a to b (vegetation doesn't block): true if nothing is hit, or the hit is near b
local function clearLine(a, b, ignore, slack)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(a.x, a.y, a.z, b.x, b.y, b.z, 1 + 16, ignore or 0, 4)
    local _, hit, point = GetShapeTestResult(ray)
    if hit ~= 1 then return true end
    return #(point - b) <= (slack or 1.0)
end

---------------------------------------------------------------------------------------------------
-- Casing: binoculars on the front door, hold still, learn something
---------------------------------------------------------------------------------------------------

local looking = false

local function caseTargets()
    local list, houses = {}, C.houses()
    for id in pairs(C.docs()) do
        if houses[id] then list[id] = houses[id] end
    end
    local lead = C.lead()
    if lead and houses[lead.house] then list[lead.house] = houses[lead.house] end
    return list
end

local function binocularText(text, y, r, g, b, x, scale)
    SetTextFont(4)
    SetTextScale(scale or 0.4, scale or 0.4)
    SetTextColour(r or 235, g or 235, b or 240, 230)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x or 0.5, y)
end

-- four corner brackets around a door-shaped box centred on x, y (h = box height, share of the screen)
local function drawBrackets(x, y, h, r, g, b, a)
    local aspect = GetAspectRatio(false)
    local w = h * 0.6 / aspect
    local th, tw = 0.0025, 0.0025 / aspect -- line thickness, the same on screen both ways
    local lh, lw = h * 0.25, w * 0.35      -- corner arm lengths
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            local cx, cy = x + sx * w * 0.5, y + sy * h * 0.5
            DrawRect(cx - sx * lw * 0.5, cy, lw, th, r, g, b, a)
            DrawRect(cx, cy - sy * lh * 0.5, tw, lh, r, g, b, a)
        end
    end
end

-- where an off-screen point is from where the camera looks: words, and -1 left / 1 right / 0 neither
local function whichWay(camPos, rot, point, fov)
    local d = point - camPos
    local diff = (GetHeadingFromVector_2d(d.x, d.y) - rot.z + 180.0) % 360.0 - 180.0 -- +: left, -: right
    if math.abs(diff) > 110.0 then return 'behind you', 0 end
    local halfWidth = math.deg(math.atan(math.tan(math.rad(fov * 0.5)) * GetAspectRatio(false)))
    if diff > halfWidth then return 'to your left', -1 end
    if diff < -halfWidth then return 'to your right', 1 end
    local pitch = math.deg(math.atan(d.z, math.sqrt(d.x * d.x + d.y * d.y)))
    return pitch > rot.x and 'higher up' or 'lower down', 0
end

-- props stuck to the ped (the scenario's binoculars)
local function attachedObjects(ped)
    local list = {}
    for _, obj in ipairs(GetGamePool('CObject')) do
        if IsEntityAttachedToEntity(obj, ped) then list[#list + 1] = obj end
    end
    return list
end

local function showCaseResult(found, live, allSeen)
    if live then C.notify(live, 'primary') end
    if allSeen then
        C.notify("You've learned all you can from out here.", 'primary')
        return
    end
    for _, line in ipairs(found or {}) do C.notify(line, 'success') end
    if C.count('house_document') > 0 then
        C.notify('Written into the house document. Hover it in your inventory to read it.', 'primary')
    else
        C.notify("Noted. It goes into the house document when you get it from the mailbox.", 'primary')
    end
end

local function useBinoculars()
    if looking or C.isBusy() or C.inside() then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) and GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) == ped and GetEntitySpeed(ped) > 1.0 then
        return C.notify('Not while driving.', 'error')
    end
    looking = true
    local inCar = IsPedInAnyVehicle(ped, false)
    if not inCar then TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_BINOCULARS', 0, true) end
    Wait(inCar and 0 or 1200)

    local scaleform = RequestScaleformMovie('BINOCULARS')
    local timeout = GetGameTimer() + 2000
    while not HasScaleformMovieLoaded(scaleform) and GetGameTimer() < timeout do Wait(10) end
    BeginScaleformMovieMethod(scaleform, 'SET_CAM_LOGO')
    ScaleformMovieMethodAddParamInt(0)
    EndScaleformMovieMethod()

    local cam = CreateCam('DEFAULT_SCRIPTED_FLY_CAMERA', true)
    AttachCamToEntity(cam, ped, 0.0, inCar and 0.3 or 0.0, inCar and 0.6 or 0.75, true)
    SetCamRot(cam, 0.0, 0.0, GetEntityHeading(ped), 2)
    local fov, minFov, maxFov = 40.0, 5.0, 60.0
    SetCamFov(cam, fov)
    RenderScriptCams(true, false, 0, true, false)

    local held, target = 0.0, nil
    local losFor, lastLos, losOk = nil, 0, false
    local waiting = false
    local lastTick = GetGameTimer()
    local props, nextPropScan = {}, 0
    while looking do
        local now = GetGameTimer()
        local dt = (now - lastTick) / 1000.0
        lastTick = now

        -- your hands and the binoculars sit right in front of the lens: hide them (for you only)
        SetEntityLocallyInvisible(ped)
        if now >= nextPropScan then props, nextPropScan = attachedObjects(ped), now + 1000 end
        for i = 1, #props do
            if DoesEntityExist(props[i]) then SetEntityLocallyInvisible(props[i]) end
        end
        if inCar then
            local veh = GetVehiclePedIsIn(ped, false)
            if veh ~= 0 then SetEntityLocallyInvisible(veh) end
        end

        DisableAllControlActions(0)
        EnableControlAction(0, 249, true) -- push to talk
        HideHudAndRadarThisFrame()
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)

        if IsDisabledControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 25) or IsDisabledControlJustPressed(0, 38) or IsEntityDead(ped) then
            break
        end

        -- look and zoom
        local zoom = (fov - minFov) / (maxFov - minFov)
        local ax, ay = GetDisabledControlNormal(0, 220), GetDisabledControlNormal(0, 221)
        local rot = GetCamRot(cam, 2)
        if ax ~= 0.0 or ay ~= 0.0 then
            local speed = 8.0 * (zoom + 0.1)
            local z = rot.z - ax * speed
            local x = math.max(-60.0, math.min(40.0, rot.x - ay * speed))
            SetCamRot(cam, x, 0.0, z, 2)
            if not inCar then SetEntityHeading(ped, z) end
            rot = vector3(x, 0.0, z)
        end
        if IsDisabledControlJustPressed(0, 241) then fov = math.max(minFov, fov - 5.0) end
        if IsDisabledControlJustPressed(0, 242) then fov = math.min(maxFov, fov + 5.0) end
        local current = GetCamFov(cam)
        if math.abs(current - fov) > 0.1 then SetCamFov(cam, current + (fov - current) * 0.15) end

        -- what am I looking at
        local camPos = GetCamCoord(cam)
        local forward = rotToDir(rot)
        local targets = caseTargets()
        local aimed, aimedAngle, nearest, nearestDist
        for id, house in pairs(targets) do
            local door = vector3(house.door.x, house.door.y, house.door.z)
            local dist = #(door - camPos)
            if not nearestDist or dist < nearestDist then nearest, nearestDist = id, dist end
            if dist <= HR.Casing.range then
                local dir = (door - camPos) / dist
                local angle = math.deg(math.acos(math.max(-1.0, math.min(1.0, forward.x * dir.x + forward.y * dir.y + forward.z * dir.z))))
                if angle <= math.max(1.5, current * 0.18) and (not aimedAngle or angle < aimedAngle) then
                    aimed, aimedAngle = id, angle
                end
            end
        end
        if aimed and (aimed ~= losFor or now - lastLos > 400) then
            local house = targets[aimed]
            losFor, lastLos = aimed, now
            losOk = clearLine(camPos, vector3(house.door.x, house.door.y, house.door.z), ped, 4.0)
        end
        local best = aimed and losOk and aimed or nil
        if best and best ~= target then held, target = 0.0, best end

        -- mark every door in range, so you know what you're looking for
        local doorOnScreen = false
        for id, house in pairs(targets) do
            local door = vector3(house.door.x, house.door.y, house.door.z)
            local dist = #(door - camPos)
            if dist <= HR.Casing.range then
                local on, sx, sy = GetScreenCoordFromWorldCoord(door.x, door.y, door.z)
                if on then
                    doorOnScreen = true
                    local r, g, b = 235, 235, 240
                    if id == aimed then
                        if losOk then r, g, b = 120, 220, 140 else r, g, b = 240, 180, 80 end
                    end
                    local h = math.max(0.05, math.min(0.45, 2.6 / (2.0 * dist * math.tan(math.rad(current) * 0.5))))
                    drawBrackets(sx, sy, h, r, g, b, 220)
                    binocularText(('Front door  ·  %d m'):format(math.floor(dist + 0.5)), math.min(0.8, sy + h * 0.5 + 0.01), r, g, b, sx, 0.3)
                end
            end
        end

        if not best then
            target = nil
            held = math.max(0.0, held - dt)
            local text
            if not nearest then
                text = 'No house to look at. You need a lead or a document.'
            elseif nearestDist > HR.Casing.range then
                text = ('%s is %d m away. Get within %d m.'):format(targets[nearest].label or 'The house', math.floor(nearestDist + 0.5), math.floor(HR.Casing.range))
            elseif aimed then
                text = "Something's in the way. Find a clearer view of the door."
            elseif doorOnScreen then
                text = 'Put the front door in the middle and hold still.'
            else
                local door = targets[nearest].door
                local way, side = whichWay(camPos, rot, vector3(door.x, door.y, door.z), current)
                text = ('The front door is %s.'):format(way)
                if side ~= 0 then binocularText(side < 0 and '<' or '>', 0.47, 235, 235, 240, side < 0 and 0.15 or 0.85, 1.2) end
            end
            binocularText(text, 0.86)
        elseif not waiting then
            held = held + dt
            local house = targets[best]
            local pct = math.min(1.0, held / HR.Casing.hold)
            binocularText(('Watching %s  %d%%'):format(house.label or 'the house', math.floor(pct * 100)), 0.86, 120, 220, 140)
            if pct >= 1.0 then
                waiting = true
                held = 0.0
                local houseId = best
                CreateThread(function()
                    local ok, found, live, allSeen = lib.callback.await('zro-crimes:hr:case', false, houseId)
                    if ok then
                        showCaseResult(found, live, allSeen)
                    elseif found then
                        C.notify(found, 'error')
                    end
                    Wait(600)
                    waiting = false
                end)
            end
        else
            binocularText('...', 0.86)
        end
        binocularText('Scroll to zoom  ·  E or right-click to stop', 0.92, 200, 200, 205)
        Wait(0)
    end

    looking = false
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    SetScaleformMovieAsNoLongerNeeded(scaleform)
    if not inCar then ClearPedTasks(ped) end
end

exports('useBinoculars', function()
    CreateThread(useBinoculars)
end)

---------------------------------------------------------------------------------------------------
-- Guard dogs: the server makes the dog, the controller (one client) tells it what to do,
-- every client inside checks whether it noticed them and hears it bark
---------------------------------------------------------------------------------------------------

local Breeds = {
    a_c_rottweiler = 'ROTTWEILER', a_c_shepherd = 'SHEPHERD', a_c_husky = 'SHEPHERD', a_c_retriever = 'RETRIEVER',
    a_c_pug = 'SMALL', a_c_westy = 'SMALL', a_c_poodle = 'SMALL',
}

local function breedOf(ped)
    local model = GetEntityModel(ped)
    for name, breed in pairs(Breeds) do
        if model == joaat(name) then return breed end
    end
    return 'SMALL'
end

local function lieDown(ped, breed)
    if breed == 'ROTTWEILER' or breed == 'SHEPHERD' then
        if C.loadDict('creatures@rottweiler@amb@sleep_in_kennel@') then
            TaskPlayAnim(ped, 'creatures@rottweiler@amb@sleep_in_kennel@', 'sleep_in_kennel', 2.0, 2.0, -1, 1, 0, false, false, false)
            return
        end
    end
    TaskStartScenarioInPlace(ped, 'WORLD_DOG_SITTING_' .. (breed == 'SMALL' and 'SMALL' or breed), 0, true)
end

local dog = { net = nil, applied = nil, treatProp = nil, zone = nil, noticeFor = 0.0, noticed = false, nextBark = 0, nextBite = 0, nextChase = 0 }

local function clearTreat()
    if dog.treatProp and DoesEntityExist(dog.treatProp) then DeleteEntity(dog.treatProp) end
    dog.treatProp = nil
end

local function placeTreat(pos)
    clearTreat()
    if pos and C.loadModel('prop_cs_steak') then
        local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.5, false)
        dog.treatProp = CreateObject(joaat('prop_cs_steak'), pos.x, pos.y, found and ground or (pos.z - 0.95), false, false, false)
        FreezeEntityPosition(dog.treatProp, true)
        SetModelAsNoLongerNeeded(joaat('prop_cs_steak'))
    end
end

local function targetPed(serverId)
    local player = serverId and GetPlayerFromServerId(serverId)
    if player and player ~= -1 then return GetPlayerPed(player) end
    return nil
end

local function dogTask(ped, info)
    local breed = breedOf(ped)
    local state = info.state
    SetBlockingOfNonTemporaryEvents(ped, state ~= 'attack')
    if state == 'idle' then
        ClearPedTasks(ped)
        TaskStartScenarioInPlace(ped, 'WORLD_DOG_SITTING_' .. breed, 0, true)
    elseif state == 'barking' then
        ClearPedTasks(ped)
        local tp = targetPed(info.target)
        if tp then TaskTurnPedToFaceEntity(ped, tp, 1000) end
        Wait(500)
        TaskStartScenarioInPlace(ped, 'WORLD_DOG_BARKING_' .. (breed == 'RETRIEVER' and 'RETRIEVER' or breed), 0, true)
    elseif state == 'attack' then
        ClearPedTasks(ped)
        local tp = targetPed(info.target)
        if tp then
            SetPedCombatAttributes(ped, 46, true)
            SetPedCombatAttributes(ped, 5, true)
            local inside = C.inside()
            if inside and inside.def.origin then
                TaskCombatPed(ped, tp, 0, 16)
            else
                local p = GetEntityCoords(tp)
                TaskGoStraightToCoord(ped, p.x, p.y, p.z, 3.0, -1, 0.0, 0.5)
            end
        end
    elseif state == 'eating' then
        ClearPedTasks(ped)
        local t = info.treat
        if t then TaskGoStraightToCoord(ped, t.x, t.y, t.z, 1.0, 8000, 0.0, 0.4) end
    elseif state == 'asleep' then
        ClearPedTasks(ped)
        lieDown(ped, breed)
    end
end

local function dogZone(net)
    if dog.zone == net then return end
    if dog.zone then exports.ox_target:removeEntity(dog.zone, 'hr_treat') end
    exports.ox_target:addEntity(net, {
        {
            name = 'hr_treat', label = 'Toss it a treat', icon = 'fas fa-bone', distance = HR.Dogs.treatRange,
            canInteract = function()
                local view = C.inside() and C.inside().dog
                return view and (view.state == 'idle' or view.state == 'barking' or view.state == 'attack') and not C.isBusy() and C.count(HR.Dogs.treatItem) > 0
            end,
            onSelect = function()
                CreateThread(function()
                    if C.isBusy() then return end
                    C.setBusy(true)
                    if C.loadDict('weapons@projectile@') then
                        TaskPlayAnim(PlayerPedId(), 'weapons@projectile@', 'throw_m_fb_stand', 8.0, 8.0, 900, 48, 0, false, false, false)
                    end
                    Wait(700)
                    local ok, err = lib.callback.await('zro-crimes:hr:treat', false)
                    C.setBusy(false)
                    if ok then C.notify("It's going for the treat. Give it a few seconds.", 'success') else C.notify(err or 'It ignored you.', 'error') end
                end)
            end,
        },
    })
    dog.zone = net
end

local function resetDog()
    clearTreat()
    if dog.zone then exports.ox_target:removeEntity(dog.zone, 'hr_treat') end
    dog = { net = nil, applied = nil, treatProp = nil, zone = nil, noticeFor = 0.0, noticed = false, nextBark = 0, nextBite = 0, nextChase = 0 }
end

local function dogThread(state)
    CreateThread(function()
        local whisper = C.perk('dog_whisperer') and 2.0 or 1.0
        while C.inside() == state do
            local wait = 500
            local info = state.dog
            if info and info.net and NetworkDoesNetworkIdExist(info.net) then
                local ped = NetworkGetEntityFromNetworkId(info.net)
                if ped ~= 0 and DoesEntityExist(ped) then
                    wait = 100
                    dogZone(info.net)
                    local now = GetGameTimer()
                    local me = PlayerPedId()
                    local dist = #(GetEntityCoords(me) - GetEntityCoords(ped))

                    -- the controller tells it what to do
                    if C.isController() and dog.applied ~= info.state then
                        if not NetworkHasControlOfEntity(ped) then NetworkRequestControlOfEntity(ped) end
                        if NetworkHasControlOfEntity(ped) then
                            dogTask(ped, info)
                            dog.applied = info.state
                        end
                    elseif not C.isController() then
                        dog.applied = info.state
                    end
                    -- shells have no navmesh: keep steering an attacking dog at its target
                    if info.state == 'attack' and C.isController() and not state.def.origin and now >= dog.nextChase and NetworkHasControlOfEntity(ped) then
                        dog.nextChase = now + 600
                        local tp = targetPed(info.target)
                        if tp then
                            local p = GetEntityCoords(tp)
                            TaskGoStraightToCoord(ped, p.x, p.y, p.z, 3.0, -1, 0.0, 0.5)
                        end
                    end

                    -- the treat on the floor
                    if info.state == 'eating' and not dog.treatProp then placeTreat(info.treat) end
                    if info.state ~= 'eating' and dog.treatProp then clearTreat() end

                    -- everyone hears it
                    if (info.state == 'barking' or info.state == 'attack') and now >= dog.nextBark then
                        dog.nextBark = now + math.random(700, 1400)
                        PlayAnimalVocalization(ped, 3, info.state == 'attack' and 'GROWL' or 'BARK')
                    end

                    -- a bite (shells: no melee AI, so the victim's client does the damage)
                    if info.state == 'attack' and info.target == myId() and dist < 1.6 and now >= dog.nextBite and not IsEntityDead(ped) then
                        dog.nextBite = now + 1500
                        ApplyDamageToPed(me, info.big and 8 or 4, false)
                        ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.04)
                    end

                    -- did it notice me
                    if info.state == 'idle' and not C.isHidden() and not dog.noticed then
                        local sees = dist <= HR.Dogs.range and HasEntityClearLosToEntity(ped, me, 17)
                        dog.noticeFor = sees and (dog.noticeFor + 0.1) or math.max(0.0, dog.noticeFor - 0.05)
                        if dog.noticeFor >= HR.Dogs.notice * whisper then
                            dog.noticed = true
                            TriggerServerEvent('zro-crimes:hr:dogNotice')
                        end
                    end

                    if info.state ~= 'dead' and IsEntityDead(ped) then
                        TriggerServerEvent('zro-crimes:hr:dogDead')
                        info.state = 'dead'
                    end
                end
            end
            Wait(wait)
        end
    end)
end

---------------------------------------------------------------------------------------------------
-- Cameras: a red light while they record. Masks beat them, spray paint blinds them, the panel loops them.
---------------------------------------------------------------------------------------------------

local cams = {} -- { pos, dir, obj, zone }

local function spotsCentre(state)
    local sum, n = vector3(0.0, 0.0, 0.0), 0
    for _, spot in ipairs(state.spots) do
        sum = sum + vector3(spot.x, spot.y, spot.z)
        n = n + 1
    end
    if n == 0 then return state.exit end
    return state.origin + sum / n
end

-- where camera i sits: the shell's camera spots (/hr_spot camera), or above the door and over the bedroom
local function cameraPlaces(state, count)
    local places = {}
    local shell = C.shells()[state.shell] or {}
    local centre = spotsCentre(state)
    for i = 1, count do
        local spot = shell.cameras and shell.cameras[i]
        local pos
        if spot then
            pos = state.origin + vector3(spot.x, spot.y, spot.z)
        elseif i == 1 then
            pos = state.exit + vector3(0.0, 0.0, 1.3)
        else
            local home = shell.owner or shell.bed
            pos = home and (state.origin + vector3(home.x, home.y, home.z + 1.5)) or (centre + vector3(1.5, 1.5, 1.4))
        end
        local look = centre + vector3(0.0, 0.0, 0.0) - pos
        if spot and spot.h then
            local h = math.rad(spot.h)
            look = vector3(-math.sin(h), math.cos(h), -0.35)
        elseif #look < 0.5 then
            look = vector3(0.0, 1.0, -0.3)
        end
        local dir = look / #look
        places[i] = { pos = pos, dir = dir }
    end
    return places
end

local function sprayCamera(i)
    if C.isBusy() then return end
    C.setBusy(true)
    local cam = cams[i]
    if cam then C.face(cam.pos) end
    local done = C.progress('Spraying the lens', HR.Cameras.sprayTime, { dict = 'switch@franklin@lamar_tagging_wall', clip = 'lamar_tagging_wall_loop_lamar' })
    if done then
        local ok, err = lib.callback.await('zro-crimes:hr:spray', false, i)
        if ok then C.notify("That one's blind now.", 'success') else C.notify(err or "Didn't work.", 'error') end
    end
    C.setBusy(false)
end

local function buildCameras(state)
    local list = state.cameras
    if type(list) ~= 'table' or #list == 0 then return end
    local places = cameraPlaces(state, #list)
    for i, place in ipairs(places) do
        local cam = { pos = place.pos, dir = place.dir, seenFor = 0.0 }
        if C.loadModel(HR.Cameras.prop) then
            cam.obj = CreateObject(joaat(HR.Cameras.prop), place.pos.x, place.pos.y, place.pos.z, false, false, false)
            SetEntityHeading(cam.obj, (GetHeadingFromVector_2d(place.dir.x, place.dir.y) + 180.0) % 360.0)
            FreezeEntityPosition(cam.obj, true)
            SetEntityCollision(cam.obj, false, false)
            SetModelAsNoLongerNeeded(joaat(HR.Cameras.prop))
        end
        cam.zone = C.addInsideZone(place.pos, {
            {
                name = 'hr_spray_' .. i, label = 'Spray paint the lens', icon = 'fas fa-spray-can', distance = 3.5,
                canInteract = function()
                    local s = C.inside()
                    return s and s.cameras and s.cameras[i] == 'live' and not C.isBusy() and C.count(HR.Cameras.sprayItem) > 0
                end,
                onSelect = function() CreateThread(function() sprayCamera(i) end) end,
            },
        }, 0.6)
        cams[i] = cam
    end
end

local function cameraThread(state)
    CreateThread(function()
        local reported, nextCheck, last = {}, 0, GetGameTimer()
        while C.inside() == state do
            local anyLive = false
            local list = state.cameras
            if type(list) == 'table' and #cams > 0 and not state.scene then
                local now = GetGameTimer()
                local check = now >= nextCheck
                local dt = 0.0
                if check then
                    dt = (now - last) / 1000.0
                    last, nextCheck = now, now + 200
                end
                local ped = PlayerPedId()
                local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
                local exposed = not state.onCamera and not C.isHidden() and not masked(ped)
                for i, cam in ipairs(cams) do
                    if list[i] == 'live' and not state.dark then
                        anyLive = true
                        -- the little red light
                        if (now // 800) % 2 == 0 then DrawLightWithRange(cam.pos.x, cam.pos.y, cam.pos.z, 255, 20, 20, 0.5, 3.0) end
                        if check and exposed and not reported[i] then
                            local to = head - cam.pos
                            local dist = #to
                            local sees = false
                            if dist <= HR.Cameras.range and dist > 0.1 then
                                local dir = to / dist
                                if dir.x * cam.dir.x + dir.y * cam.dir.y + dir.z * cam.dir.z >= HR.Cameras.cone then
                                    sees = clearLine(cam.pos + cam.dir * 0.3, head, cam.obj or 0, 0.6)
                                end
                            end
                            cam.seenFor = sees and (cam.seenFor + dt) or math.max(0.0, cam.seenFor - dt * 0.5)
                            if cam.seenFor >= HR.Cameras.seconds then
                                reported[i] = true
                                TriggerServerEvent('zro-crimes:hr:seen', i)
                            end
                        end
                    end
                end
            end
            Wait(anyLive and 0 or 250)
        end
    end)
end

local function clearCameras()
    for _, cam in ipairs(cams) do
        if cam.obj and DoesEntityExist(cam.obj) then DeleteEntity(cam.obj) end
    end
    cams = {}
end

---------------------------------------------------------------------------------------------------
-- Hooks
---------------------------------------------------------------------------------------------------

C.on('build', function(state)
    if state.scene then return end
    resetDog()
    clearCameras()
    buildCameras(state)
    cameraThread(state)
    dogThread(state)
end)

C.on('view', function(state, view)
    -- cameras turned up after the build (shouldn't happen, but keep them in step)
    if #cams == 0 and type(view.cameras) == 'table' and #view.cameras > 0 and not state.scene then
        buildCameras(state)
    end
    if not view.dog then return end
    if view.dog.state ~= (dog.lastState or view.dog.state) then dog.applied = nil end
    if view.dog.state == 'idle' then dog.noticed = false end
    dog.lastState = view.dog.state
    if view.controller ~= dog.controller then
        dog.controller = view.controller
        dog.applied = nil -- a new controller re-applies the current state
    end
end)

C.on('teardown', function()
    resetDog()
    clearCameras()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    clearTreat()
    clearCameras()
    if looking then
        looking = false
        RenderScriptCams(false, false, 0, true, false)
    end
end)
