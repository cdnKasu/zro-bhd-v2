--[[
    ZIRØ chop shop (client)
    The contact and his conversation, target options on the cars, carrying parts, the bench,
    blips, and the setup helpers. The server decides everything: see server/sv_chop.lua.
]]

QBCore = exports['zro-core']:GetCoreObject()

local Chop = Config.Chop
local Slots = Chop.Slots

local CARRY_DICT, CARRY_CLIP = 'anim@heists@box_carry@', 'idle'
local DOOR_SLOTS = { 'door_dside_f', 'door_pside_f', 'door_dside_r', 'door_pside_r' }
local WHEEL_SLOTS = { 'wheel_lf', 'wheel_rf', 'wheel_lr', 'wheel_rr' }
local GUARD_SCENARIOS = { 'WORLD_HUMAN_SMOKING', 'WORLD_HUMAN_STAND_MOBILE', 'WORLD_HUMAN_DRUG_DEALER_HARD', 'WORLD_HUMAN_HANG_OUT_STREET' }

local Contract = nil -- the list we're on, as the server last sent it
local Deadline = 0   -- GetGameTimer() when the clock runs out
local Carry = nil    -- { token, part, obj, heavy, busy }
local acting = false -- in the middle of a progress bar or a server call
local talking = false
local contactSpawned = false
local benchProp = nil
local benchAt = nil  -- the bench spot on the ground, set once the player has been close to it
local hint = nil
local blips = {}
local blipKey = nil

---------------------------------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------------------------------

local function pick(list)
    return list[math.random(#list)]
end

local function fill(text, vars)
    return (text:gsub('{(%w+)}', function(key)
        local value = vars and vars[key]
        if value == nil then return '{' .. key .. '}' end
        return tostring(value)
    end))
end

local function timeText(seconds)
    if seconds < 60 then return 'less than a minute' end
    local minutes = math.floor(seconds / 60 + 0.5)
    return minutes == 1 and '1 minute' or (minutes .. ' minutes')
end

local function joinList(list)
    if #list == 1 then return list[1] end
    return table.concat(list, ', ', 1, #list - 1) .. ' and ' .. list[#list]
end

local function notify(text, kind)
    QBCore.Functions.Notify(text, kind or 'primary', 6000)
end

-- a message from Chop.Notify (or the text itself)
local function say(key, vars, kind)
    local text = Chop.Notify[key] or tostring(key)
    notify(vars and fill(text, vars) or text, kind or 'error')
end

local function setHint(text, icon)
    if text == hint then return end
    hint = text
    if text then
        lib.showTextUI(text, { icon = icon })
    else
        lib.hideTextUI()
    end
end

local function secondsLeft()
    return math.max(0, math.floor((Deadline - GetGameTimer()) / 1000))
end

local function modelHash(entity)
    return GetEntityModel(entity) & 0xFFFFFFFF
end

local function isWanted(vehicle)
    if not Contract then return false end
    local model = modelHash(vehicle)
    for _, car in ipairs(Contract.cars) do
        if car.status == 'wanted' and car.hash == model then return true end
    end
    return false
end

local function itemLabel(name)
    local item = exports.ox_inventory:Items(name)
    return item and item.label or name
end

local function showReward(given, ground, yield, bonus)
    if not given or #given == 0 then return say('nothing') end
    local list = {}
    for _, entry in ipairs(given) do
        list[#list + 1] = ('%dx %s'):format(entry.amount, itemLabel(entry.item))
    end
    local text = table.concat(list, ', ')
    if bonus then text = 'Bonus for the whole list: ' .. text end
    if yield and yield < 1.0 then text = ('%s (%d%% yield)'):format(text, math.floor(yield * 100 + 0.5)) end
    if ground then text = text .. '. Your pockets are full, the rest is on the ground.' end
    notify(text, 'success')
end

---------------------------------------------------------------------------------------------------
-- Blips
---------------------------------------------------------------------------------------------------

local function clearBlips()
    for _, blip in ipairs(blips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    blips = {}
    blipKey = nil
end

local function nameBlip(blip, name)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(name)
    EndTextCommandSetBlipName(blip)
end

local function refreshBlips()
    if not Contract then return clearBlips() end
    -- only rebuild when something on the map changed (keeps the player's route)
    local key = tostring(Contract.id)
    for _, tip in ipairs(Contract.tips or {}) do
        key = key .. ('|%.0f,%.0f'):format(tip.area.x, tip.area.y)
    end
    if key == blipKey then return end
    clearBlips()
    blipKey = key

    local yard, bay = Chop.Yard.blip, Chop.Yard.bay.coords
    local blip = AddBlipForCoord(bay.x, bay.y, bay.z)
    SetBlipSprite(blip, yard.sprite)
    SetBlipColour(blip, yard.color)
    SetBlipScale(blip, yard.scale)
    SetBlipAsShortRange(blip, false)
    nameBlip(blip, yard.label)
    blips[#blips + 1] = blip

    for _, tip in ipairs(Contract.tips or {}) do
        local area = AddBlipForRadius(tip.area.x, tip.area.y, tip.area.z, tip.radius)
        SetBlipColour(area, 1)
        SetBlipAlpha(area, 90)
        blips[#blips + 1] = area
        local mark = AddBlipForCoord(tip.area.x, tip.area.y, tip.area.z)
        SetBlipSprite(mark, 225)
        SetBlipColour(mark, 1)
        SetBlipScale(mark, 0.8)
        nameBlip(mark, 'Lead: ' .. tip.label)
        blips[#blips + 1] = mark
    end
end

---------------------------------------------------------------------------------------------------
-- Carrying a part
---------------------------------------------------------------------------------------------------

local function carryHint(part)
    return ('[G] Set the %s down  \nBring it to the bench'):format(Chop.Parts[part].label)
end

-- Rotate a model-space point: about X then about Z (degrees), like the attach rotations below use.
local function rotate(v, rx, rz)
    local a, b = math.rad(rx), math.rad(rz)
    local y = v.y * math.cos(a) - v.z * math.sin(a)
    local z = v.y * math.sin(a) + v.z * math.cos(a)
    return vector3(v.x * math.cos(b) - y * math.sin(b), v.x * math.sin(b) + y * math.cos(b), z)
end

-- Works out bone/pos/rot from the prop's size, once per part (then /chopcarry can fine-tune it).
-- panel: the thin side faces forward, the panel stands upright, its bottom edge at hand height.
-- block: no turn, centred at the waist in front of you.
local function autoCarry(obj, carry)
    local min, max = GetModelDimensions(GetEntityModel(obj))
    local size = max - min
    local rx, rz = 0.0, 0.0
    if carry.auto == 'panel' then
        if size.z <= size.x and size.z <= size.y then
            rx = 90.0                                   -- lies flat (a hood): stand it up
            if size.x < size.y then rz = 90.0 end       -- keep the long side across
        elseif size.x <= size.y then
            rz = 90.0                                   -- faces sideways (a door): turn it to face forward
        end
    end
    local lo, hi = rotate(min, rx, rz), rotate(max, rx, rz)
    local rmin = vector3(math.min(lo.x, hi.x), math.min(lo.y, hi.y), math.min(lo.z, hi.z))
    local rmax = vector3(math.max(lo.x, hi.x), math.max(lo.y, hi.y), math.max(lo.z, hi.z))
    local centre = (rmin + rmax) / 2
    local depth, height = rmax.y - rmin.y, rmax.z - rmin.z
    local want
    if carry.auto == 'panel' then
        want = vector3(0.0, 0.36 + depth / 2, 0.02 + height / 2) -- bottom edge just above the hands
    else
        want = vector3(0.0, 0.30 + depth / 2, 0.05)
    end
    carry.bone = 0
    carry.pos = want - centre
    carry.rot = vector3(rx, 0.0, rz)
    carry.auto = nil
end

local function attach(obj, part)
    local carry = Chop.Parts[part].carry
    if carry.auto then autoCarry(obj, carry) end
    local ped = cache.ped
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, carry.bone), carry.pos.x, carry.pos.y, carry.pos.z,
        carry.rot.x, carry.rot.y, carry.rot.z, true, true, false, true, 1, true)
end

local function playCarryAnim()
    lib.requestAnimDict(CARRY_DICT)
    TaskPlayAnim(cache.ped, CARRY_DICT, CARRY_CLIP, 5.0, 5.0, -1, 49, 0, false, false, false)
end

local function stopCarry()
    if not Carry then return end
    local obj = Carry.obj
    Carry = nil
    if DoesEntityExist(obj) then
        DetachEntity(obj, true, false)
        DeleteEntity(obj)
    end
    StopAnimTask(cache.ped, CARRY_DICT, CARRY_CLIP, 1.0)
    setHint(nil)
end

local function setDown(dropped)
    if not Carry or Carry.busy then return end
    local carry = Carry
    carry.busy = true
    CreateThread(function()
        local ped = cache.ped
        local obj = carry.obj
        if not dropped then
            lib.requestAnimDict('random@domestic')
            TaskPlayAnim(ped, 'random@domestic', 'pickup_low', 5.0, 1.0, 1000, 48, 0, false, false, false)
            Wait(600)
        end
        DetachEntity(obj, true, true)
        local spot = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.7, 0.0)
        SetEntityCoords(obj, spot.x, spot.y, spot.z, false, false, false, false)
        SetEntityHeading(obj, GetEntityHeading(ped))
        SetEntityCollision(obj, true, true)
        PlaceObjectOnGroundProperly(obj)
        FreezeEntityPosition(obj, true)

        local ok = NetworkGetEntityIsNetworked(obj) and lib.callback.await('zro-crimes:chop:drop', false, carry.token, ObjToNet(obj))
        if ok then
            if Carry == carry then Carry = nil end
            StopAnimTask(ped, CARRY_DICT, CARRY_CLIP, 1.0)
            setHint(nil)
            say(dropped and 'lost' or 'set_down', { part = Chop.Parts[carry.part].label }, dropped and 'error' or 'primary')
        elseif Carry == carry then
            -- the server didn't take it: keep holding it
            FreezeEntityPosition(obj, false)
            SetEntityCollision(obj, false, false)
            attach(obj, carry.part)
            carry.busy = false
        end
    end)
end

local function carryLoop()
    CreateThread(function()
        while Carry do
            local ped = cache.ped
            DisableControlAction(0, 21, true)  -- sprint
            DisableControlAction(0, 22, true)  -- jump
            DisableControlAction(0, 23, true)  -- enter vehicle
            DisableControlAction(0, 24, true)  -- attack
            DisableControlAction(0, 25, true)  -- aim
            DisableControlAction(0, 37, true)  -- weapon wheel
            DisableControlAction(0, 44, true)  -- cover
            DisableControlAction(0, 140, true) -- melee
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            if Carry.heavy then SetPedMoveRateOverride(ped, 0.8) end
            if not Carry.busy then
                if IsEntityDead(ped) or IsPedRagdoll(ped) or IsPedSwimming(ped) or IsPedFalling(ped) then
                    setDown(true)
                elseif IsControlJustPressed(0, 47) then -- G
                    setDown(false)
                elseif not IsEntityPlayingAnim(ped, CARRY_DICT, CARRY_CLIP, 3) then
                    playCarryAnim()
                end
            end
            Wait(0)
        end
    end)
end

local function startCarry(token, part)
    local def = Chop.Parts[part]
    local ped = cache.ped
    local model = lib.requestModel(def.prop)
    local pos = GetEntityCoords(ped)
    local obj = CreateObject(model, pos.x, pos.y, pos.z + 0.2, true, true, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityCollision(obj, false, false)
    attach(obj, part)
    playCarryAnim()
    Carry = { token = token, part = part, obj = obj, heavy = def.heavy }
    setHint(carryHint(part), 'hand')
    carryLoop()

    -- tell the server which prop this is, so it can clean up if we disappear
    CreateThread(function()
        local timeout = GetGameTimer() + 2000
        while not NetworkGetEntityIsNetworked(obj) and GetGameTimer() < timeout do Wait(50) end
        if Carry and Carry.obj == obj and NetworkGetEntityIsNetworked(obj) then
            TriggerServerEvent('zro-crimes:chop:carrying', token, ObjToNet(obj))
        end
    end)
end

local function pickUp(entity)
    if Carry or acting then return end
    acting = true
    local ok, token, part = lib.callback.await('zro-crimes:chop:pickup', false, ObjToNet(entity))
    if ok then
        lib.requestAnimDict('random@domestic')
        TaskPlayAnim(cache.ped, 'random@domestic', 'pickup_low', 5.0, 1.0, 1000, 48, 0, false, false, false)
        Wait(700)
        startCarry(token, part)
        say('picked_up', { part = Chop.Parts[part].label }, 'success')
    else
        say(token or 'gone')
    end
    acting = false
end

---------------------------------------------------------------------------------------------------
-- What a checked-in car looks like (every client applies it from the car's state bag)
---------------------------------------------------------------------------------------------------

local function wheelIndex(vehicle, def)
    for i = 0, GetVehicleNumberOfWheels(vehicle) - 1 do
        if (GetVehicleWheelXOffset(vehicle, i) < 0.0) == def.left and (i < 2) == def.front then return i end
    end
end

local function applyChop(vehicle, state)
    if not state or not DoesEntityExist(vehicle) then return end
    FreezeEntityPosition(vehicle, true)
    SetVehicleUndriveable(vehicle, true)
    if GetIsVehicleEngineRunning(vehicle) then SetVehicleEngineOn(vehicle, false, true, true) end
    for slot, status in pairs(state.slots or {}) do
        local def = Slots[slot]
        if status == 'off' and def then
            if def.door then
                if not IsVehicleDoorDamaged(vehicle, def.door) then SetVehicleDoorBroken(vehicle, def.door, true) end
            elseif def.part == 'wheel' and not IsVehicleTyreBurst(vehicle, def.tyre, false) then
                SetVehicleTyreBurst(vehicle, def.tyre, true, 1000.0)
                local index = wheelIndex(vehicle, def)
                if index then
                    SetVehicleWheelsCanBreak(vehicle, true)
                    BreakOffVehicleWheel(vehicle, index, false, true, true, false)
                end
            end
        end
    end
end

AddStateBagChangeHandler('zroChop', nil, function(bagName, _, value)
    if not value then return end
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then return end
    applyChop(entity, value)
end)

-- cars that stream in after the change still need it
CreateThread(function()
    while true do
        local sleep = 2500
        local bay = Chop.Yard.bay.coords
        if #(GetEntityCoords(cache.ped) - bay) < 150.0 then
            sleep = 1000
            for _, vehicle in ipairs(GetGamePool('CVehicle')) do
                if #(GetEntityCoords(vehicle) - bay) < 40.0 then
                    local state = Entity(vehicle).state.zroChop
                    if state then applyChop(vehicle, state) end
                end
            end
        end
        Wait(sleep)
    end
end)

---------------------------------------------------------------------------------------------------
-- Working on a car
---------------------------------------------------------------------------------------------------

local stateCache = { entity = 0, at = 0, value = nil }

local function chopState(entity)
    local now = GetGameTimer()
    if stateCache.entity ~= entity or now - stateCache.at > 150 then
        stateCache.entity = entity
        stateCache.at = now
        stateCache.value = Entity(entity).state.zroChop
    end
    return stateCache.value
end

-- the car's chop state, if it's on our list and free to work on
local function ours(entity)
    if not Contract or Carry or acting then return nil end
    local state = chopState(entity)
    if state and state.contract == Contract.id and not state.crushing then return state end
end

local function isOn(state, slot)
    return state.slots[slot] == 'on'
end

local function isGone(state, slot)
    local status = state.slots[slot]
    return status == nil or status == 'off'
end

local function dashSide(entity, coords)
    local driver = GetEntityBoneIndexByName(entity, 'seat_dside_f')
    local passenger = GetEntityBoneIndexByName(entity, 'seat_pside_f')
    if driver == -1 then return 'door_pside_f' end
    if passenger == -1 then return 'door_dside_f' end
    local toDriver = #(coords - GetEntityBonePosition_2(entity, driver))
    local toPassenger = #(coords - GetEntityBonePosition_2(entity, passenger))
    return toDriver <= toPassenger and 'door_dside_f' or 'door_pside_f'
end

-- Which part of the car the crosshair is on, worked out in the car's own space:
-- a wheel hub, a door panel (hinge back ~1.2m on that side), the front (hood / engine), the back
-- (trunk lid / rear engine) or the cabin by a front seat (dash). nil = nothing to pull there.
local function localBone(entity, name)
    local bone = GetEntityBoneIndexByName(entity, name)
    if bone == -1 then return nil end
    local w = GetEntityBonePosition_2(entity, bone)
    return GetOffsetFromEntityGivenWorldCoords(entity, w.x, w.y, w.z)
end

local aim = { frame = -1 }

local function partAt(entity, coords)
    local frame = GetFrameCount()
    if aim.frame == frame and aim.entity == entity and aim.coords == coords then return aim.slot end

    local p = GetOffsetFromEntityGivenWorldCoords(entity, coords.x, coords.y, coords.z)
    local min, max = GetModelDimensions(GetEntityModel(entity))
    local halfWidth = math.max(-min.x, max.x)
    local length = max.y - min.y
    local slot

    for _, name in ipairs(WHEEL_SLOTS) do
        local hub = localBone(entity, Slots[name].bone)
        if hub and #(p - hub) < 0.5 then slot = name break end
    end

    if not slot then
        for _, seat in ipairs({ 'seat_dside_f', 'seat_pside_f' }) do
            local s = localBone(entity, seat)
            if s and math.abs(p.x) < halfWidth * 0.6 and #(p - s) < 0.75 then slot = 'dash' break end
        end
    end

    if not slot and math.abs(p.x) > halfWidth * 0.6 then
        local best, bestGap
        for _, name in ipairs(DOOR_SLOTS) do
            local hinge = localBone(entity, Slots[name].bone)
            if hinge and (hinge.x > 0) == (p.x > 0) and p.y <= hinge.y + 0.15 and p.y >= hinge.y - 1.25
                and p.z > min.z + 0.3 then
                local gap = math.abs(p.y - (hinge.y - 0.55))
                if not bestGap or gap < bestGap then best, bestGap = name, gap end
            end
        end
        slot = best
    end

    if not slot and math.abs(p.x) <= halfWidth * 0.75 then
        local bonnet, boot = localBone(entity, 'bonnet'), localBone(entity, 'boot')
        local front = bonnet and bonnet.y - 0.15 or max.y - length * 0.3
        local back = boot and boot.y + 0.15 or min.y + length * 0.25
        if p.y >= front then
            slot = 'bonnet'
        elseif p.y <= back then
            slot = 'boot'
        end
    end

    aim.frame, aim.entity, aim.coords, aim.slot = frame, entity, coords, slot
    return slot
end

-- Reaching for the stereo: through a front door that's already off (the car's collision is a solid
-- shell, so the aim stops in the door gap), or straight at a front seat. Returns true if it's there.
local FRONT_DOORS = { door_dside_f = true, door_pside_f = true }

local function aimingAtDash(entity, coords, state)
    if not isOn(state, 'dash') then return false end
    local slot = partAt(entity, coords)
    if slot and FRONT_DOORS[slot] then return isGone(state, slot) end
    return slot == 'dash' and isGone(state, dashSide(entity, coords))
end

local function removePart(vehicle, slot)
    if acting or Carry then return end
    local def = Slots[slot]
    local part = Chop.Parts[def.part]
    acting = true
    local netId = VehToNet(vehicle)
    local ok, reason = lib.callback.await('zro-crimes:chop:partStart', false, netId, slot)
    if not ok then
        acting = false
        return say(reason or 'invalid')
    end

    local bone = GetEntityBoneIndexByName(vehicle, def.bone)
    if bone ~= -1 then
        local pos = GetWorldPositionOfEntityBone(vehicle, bone)
        TaskTurnPedToFaceCoord(cache.ped, pos.x, pos.y, pos.z, 800)
        Wait(800)
    end
    if def.door and def.door < 4 then SetVehicleDoorOpen(vehicle, def.door, false, false) end

    local success = true
    if part.skill then
        success = lib.skillCheck(part.skill, Chop.Bench.keys)
        if not success then say('slipped') end
    end
    if success then
        success = lib.progressBar({
            duration = part.remove.time,
            label = part.remove.label,
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = { dict = part.remove.anim.dict, clip = part.remove.anim.clip, flag = 1 },
        })
    end
    if not success then
        lib.callback.await('zro-crimes:chop:partCancel', false, netId, slot)
        acting = false
        return
    end

    local done, token, partName = lib.callback.await('zro-crimes:chop:partFinish', false, netId, slot)
    acting = false
    if not done then return say(token or 'invalid') end
    startCarry(token, partName)
    say('stripped', { part = part.label }, 'success')
end

local function scanSlots(vehicle)
    local slots = {}
    for _, slot in ipairs(Chop.SlotOrder) do
        local def = Slots[slot]
        local has = GetEntityBoneIndexByName(vehicle, def.bone) ~= -1
        if has and def.door then
            has = GetIsDoorValid(vehicle, def.door) and not IsVehicleDoorDamaged(vehicle, def.door)
        end
        if has then slots[#slots + 1] = slot end
    end
    -- mid and rear engined cars: the engine comes out the back
    local rear = false
    local engine = GetEntityBoneIndexByName(vehicle, 'engine')
    if engine ~= -1 then
        local pos = GetWorldPositionOfEntityBone(vehicle, engine)
        rear = GetOffsetFromEntityGivenWorldCoords(vehicle, pos.x, pos.y, pos.z).y < 0.0
    end
    return slots, rear
end

local function checkIn(vehicle)
    if acting or Carry then return end
    if not NetworkGetEntityIsNetworked(vehicle) then return say('invalid') end
    acting = true

    -- take the car over so it isn't cleaned up as traffic
    NetworkRequestControlOfEntity(vehicle)
    local timeout = GetGameTimer() + 1500
    while not NetworkHasControlOfEntity(vehicle) and GetGameTimer() < timeout do
        Wait(50)
        NetworkRequestControlOfEntity(vehicle)
    end
    if NetworkHasControlOfEntity(vehicle) then
        SetEntityAsMissionEntity(vehicle, true, true)
        SetVehicleEngineOn(vehicle, false, true, true)
    end

    local looked = lib.progressBar({
        duration = 4000,
        label = 'Looking it over',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'missfam4', clip = 'base', flag = 49 },
        prop = { model = 'p_amb_clipboard_01', bone = 36029, pos = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
    })
    if not looked then
        acting = false
        return
    end

    local slots, rear = scanSlots(vehicle)
    local health = { body = GetVehicleBodyHealth(vehicle), engine = GetVehicleEngineHealth(vehicle) }
    local ok, result = lib.callback.await('zro-crimes:chop:checkIn', false, VehToNet(vehicle), slots, rear, health)
    acting = false
    if ok then
        say('checked_in', { car = result }, 'success')
    else
        say(result or 'invalid')
    end
end

-- Scenarios like WORLD_HUMAN_WELDING hand the ped a prop and drop it on the ground when they end.
-- Sweep up the ones that fell off us (attached to someone else = theirs, leave it).
local SCENARIO_PROPS = { [GetHashKey('prop_weld_torch') & 0xFFFFFFFF] = true }

local function clearScenarioProps()
    CreateThread(function()
        for _ = 1, 8 do
            local ped = cache.ped
            local pos = GetEntityCoords(ped)
            for _, obj in ipairs(GetGamePool('CObject')) do
                if SCENARIO_PROPS[GetEntityModel(obj) & 0xFFFFFFFF] and #(GetEntityCoords(obj) - pos) < 4.0 then
                    local holder = IsEntityAttached(obj) and GetEntityAttachedTo(obj) or 0
                    if holder == 0 or holder == ped then
                        if NetworkGetEntityIsNetworked(obj) then NetworkRequestControlOfEntity(obj) end
                        SetEntityAsMissionEntity(obj, true, true)
                        DeleteEntity(obj)
                    end
                end
            end
            Wait(250)
        end
    end)
end

local function crush(vehicle)
    if acting or Carry then return end
    acting = true
    local netId = VehToNet(vehicle)
    local ok, left = lib.callback.await('zro-crimes:chop:crushStart', false, netId)
    if not ok then
        acting = false
        return say(left or 'invalid')
    end
    if left > 0 then
        local answer = lib.alertDialog({
            header = 'Crush it now?',
            content = ("There's still %d part%s on it. Whatever is still on the car goes in the crusher with it."):format(left, left == 1 and '' or 's'),
            centered = true,
            cancel = true,
            labels = { confirm = 'Crush it', cancel = 'Not yet' },
        })
        if answer ~= 'confirm' then
            lib.callback.await('zro-crimes:chop:crushCancel', false, netId)
            acting = false
            return
        end
    end
    local done = lib.progressBar({
        duration = Chop.Crush.time,
        label = Chop.Crush.label,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { scenario = Chop.Crush.scenario },
    })
    clearScenarioProps()
    if not done then
        lib.callback.await('zro-crimes:chop:crushCancel', false, netId)
        acting = false
        return
    end
    local crushed, given, ground = lib.callback.await('zro-crimes:chop:crushFinish', false, netId)
    acting = false
    if crushed then
        showReward(given, ground)
    else
        say(given or 'invalid')
    end
end

---------------------------------------------------------------------------------------------------
-- The bench
---------------------------------------------------------------------------------------------------

local function holdAgain(carry)
    FreezeEntityPosition(carry.obj, false)
    SetEntityCollision(carry.obj, false, false)
    attach(carry.obj, carry.part)
    playCarryAnim()
    setHint(carryHint(carry.part), 'hand')
    carry.busy = false
end

local function breakDown()
    if not Carry or Carry.busy or acting then return end
    local carry = Carry
    carry.busy = true
    acting = true
    local propNet = NetworkGetEntityIsNetworked(carry.obj) and ObjToNet(carry.obj) or nil
    local ok, reason = lib.callback.await('zro-crimes:chop:benchStart', false, carry.token, propNet)
    if not ok then
        carry.busy = false
        acting = false
        return say(reason or 'invalid')
    end

    local ped = cache.ped
    local bench = benchAt or Chop.Yard.bench.coords
    local def = Chop.Parts[carry.part]

    -- put the part on the bench
    StopAnimTask(ped, CARRY_DICT, CARRY_CLIP, 1.0)
    DetachEntity(carry.obj, true, false)
    local top = vector3(bench.x, bench.y, bench.z + Chop.Bench.height)
    SetEntityCoords(carry.obj, top.x, top.y, top.z, false, false, false, false)
    SetEntityRotation(carry.obj, def.place.x, def.place.y, bench.w + def.place.z, 2, true)
    FreezeEntityPosition(carry.obj, true)
    setHint(nil)
    TaskTurnPedToFaceCoord(ped, top.x, top.y, top.z, 800)
    Wait(800)

    -- the work: a stretch of progress, then a skill check, per step
    local steps = Chop.Bench.steps
    local hits = 0
    local finished = true
    if def.bench.scenario then TaskStartScenarioInPlace(ped, def.bench.scenario, 0, true) end
    for step = 1, steps do
        local done = lib.progressBar({
            duration = math.floor(def.bench.time / steps),
            label = ('%s (%d/%d)'):format(def.bench.label, step, steps),
            canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = def.bench.anim and { dict = def.bench.anim.dict, clip = def.bench.anim.clip, flag = 1 } or nil,
        })
        if not done then
            finished = false
            break
        end
        if lib.skillCheck(Chop.Bench.difficulty[step] or 'medium', Chop.Bench.keys) then hits = hits + 1 end
    end
    ClearPedTasks(ped)
    clearScenarioProps()

    if not finished then
        holdAgain(carry)
        acting = false
        return
    end

    local success, given, ground, yield = lib.callback.await('zro-crimes:chop:benchFinish', false, carry.token, hits, propNet)
    acting = false
    if not success then
        holdAgain(carry)
        return say(given or 'invalid')
    end
    if DoesEntityExist(carry.obj) then
        SetEntityAsMissionEntity(carry.obj, true, true)
        DeleteEntity(carry.obj)
    end
    if Carry == carry then Carry = nil end
    setHint(nil)
    showReward(given, ground, yield)
end

local function showList()
    if not Contract then return say('no_list') end
    local options = {}
    if Contract.phase == 'active' then
        options[1] = { title = ('%s left'):format(timeText(secondsLeft())), icon = 'clock', readOnly = true }
    else
        options[1] = { title = "Clock's done", description = "Finish what's in the bay.", icon = 'clock', readOnly = true }
    end
    for _, car in ipairs(Contract.cars) do
        local description, icon
        if car.status == 'wanted' then
            description, icon = 'Still out there', 'magnifying-glass'
        elseif car.status == 'bay' then
            description, icon = ('In the bay, %d of %d parts still on it'):format(car.left or 0, car.total or 0), 'wrench'
        elseif car.status == 'done' then
            description, icon = 'Crushed', 'check'
        else
            description, icon = 'Missed', 'xmark'
        end
        options[#options + 1] = { title = car.label, description = description, icon = icon, readOnly = true }
    end
    lib.registerContext({ id = 'zro_chop_list', title = ('The list: %s'):format(Contract.tierLabel), options = options })
    lib.showContext('zro_chop_list')
end

-- The ground under a spot. It looks down from a little above the spot, so a z that is a bit too
-- low still finds the ground. Needs the map there, which only loads once the player is close.
local function groundAt(coords)
    local found, z = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 1.5, false)
    if found then return z end
end

local function placeBench(z)
    local bench = Chop.Yard.bench
    local at = bench.coords
    benchAt = vector4(at.x, at.y, z, at.w)

    local options = {}
    for name, part in pairs(Chop.Parts) do
        options[#options + 1] = {
            name = 'zro_chop_bench_' .. name,
            icon = 'fa-solid fa-screwdriver-wrench',
            label = ('Break down the %s'):format(part.label),
            distance = 2.5,
            canInteract = function()
                return Carry ~= nil and Carry.part == name and not Carry.busy and not acting
            end,
            onSelect = function()
                breakDown()
            end,
        }
    end
    -- with empty hands the bench still answers, so it never looks dead
    options[#options + 1] = {
        name = 'zro_chop_bench_use',
        icon = 'fa-solid fa-screwdriver-wrench',
        label = 'Use the bench',
        distance = 2.5,
        canInteract = function()
            return Carry == nil and not acting
        end,
        onSelect = function()
            say('no_bench_part', nil, 'primary')
        end,
    }
    options[#options + 1] = {
        name = 'zro_chop_bench_list',
        icon = 'fa-solid fa-list-check',
        label = 'Look over the list',
        distance = 2.5,
        canInteract = function()
            return Contract ~= nil and not acting
        end,
        onSelect = function()
            showList()
        end,
    }
    exports.ox_target:addBoxZone({
        coords = vec3(at.x, at.y, z + bench.size.z / 2),
        size = bench.size,
        rotation = at.w,
        debug = Chop.Setup,
        options = options,
    })

    if bench.prop then
        local ok, model = pcall(lib.requestModel, bench.prop)
        if not ok then
            return print(('^1[chop] the bench prop %s did not load: check Chop.Yard.bench.prop^0'):format(bench.prop))
        end
        -- the bottom of the model goes on the ground, whatever height its origin is at
        local bottom = GetModelDimensions(model)
        benchProp = CreateObjectNoOffset(model, at.x, at.y, z - bottom.z, false, false, false)
        SetEntityHeading(benchProp, at.w)
        FreezeEntityPosition(benchProp, true)
        SetModelAsNoLongerNeeded(model)
    end
end

-- Waits until the player is close, then puts the bench down. The example prop goes on the ground
-- under its spot. With prop = false the spot is used as it is, since it may sit on a map bench.
local function setupBench()
    local bench = Chop.Yard.bench
    local at = bench.coords
    if not bench.prop then return placeBench(at.z) end

    local spot = vector3(at.x, at.y, at.z)
    local tries = 0
    while not benchAt do
        if #(GetEntityCoords(cache.ped) - spot) < 60.0 then
            tries = tries + 1
            local z = groundAt(spot)
            if z or tries >= 10 then
                placeBench(z or at.z) -- no ground after ten tries up close: trust the config
                if Chop.Setup then
                    print(('[chop] bench is on the ground at vector4(%.2f, %.2f, %.2f, %.2f)'):format(at.x, at.y, benchAt.z, at.w))
                end
            else
                Wait(1000)
            end
        else
            Wait(2000)
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Target options
---------------------------------------------------------------------------------------------------

exports.ox_target:addGlobalVehicle({
    {
        name = 'zro_chop_checkin',
        icon = 'fa-solid fa-clipboard-check',
        label = 'Check it in',
        distance = 3.0,
        canInteract = function(entity)
            if not Contract or Contract.phase ~= 'active' or Carry or acting or cache.vehicle then return false end
            if chopState(entity) then return false end
            local bay = Chop.Yard.bay
            if #(GetEntityCoords(entity) - bay.coords) > bay.radius + 1.0 then return false end
            return IsVehicleSeatFree(entity, -1) and isWanted(entity)
        end,
        onSelect = function(data)
            checkIn(data.entity)
        end,
    },
    {
        name = 'zro_chop_door',
        icon = 'fa-solid fa-car-side',
        label = 'Unbolt the door',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            if not state then return false end
            local slot = partAt(entity, coords)
            return slot ~= nil and Slots[slot].part == 'door' and isOn(state, slot)
        end,
        onSelect = function(data)
            local slot = partAt(data.entity, data.coords)
            if slot and Slots[slot].part == 'door' then removePart(data.entity, slot) end
        end,
    },
    {
        name = 'zro_chop_dash',
        icon = 'fa-solid fa-microchip',
        label = 'Rip out the stereo and wiring',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            return state ~= nil and aimingAtDash(entity, coords, state)
        end,
        onSelect = function(data)
            removePart(data.entity, 'dash')
        end,
    },
    {
        name = 'zro_chop_wheel',
        icon = 'fa-solid fa-circle-dot',
        label = 'Pull the wheel',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            if not state then return false end
            local slot = partAt(entity, coords)
            return slot ~= nil and Slots[slot].part == 'wheel' and isOn(state, slot)
        end,
        onSelect = function(data)
            local slot = partAt(data.entity, data.coords)
            if slot and Slots[slot].part == 'wheel' then removePart(data.entity, slot) end
        end,
    },
    {
        name = 'zro_chop_hood',
        icon = 'fa-solid fa-car',
        label = 'Unbolt the hood',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            return state ~= nil and partAt(entity, coords) == 'bonnet' and isOn(state, 'bonnet')
        end,
        onSelect = function(data)
            removePart(data.entity, 'bonnet')
        end,
    },
    {
        name = 'zro_chop_engine_front',
        icon = 'fa-solid fa-gears',
        label = 'Pull the engine',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            return state ~= nil and not state.rear and partAt(entity, coords) == 'bonnet'
                and isOn(state, 'engine') and isGone(state, 'bonnet')
        end,
        onSelect = function(data)
            removePart(data.entity, 'engine')
        end,
    },
    {
        name = 'zro_chop_trunk',
        icon = 'fa-solid fa-car-rear',
        label = 'Unbolt the trunk lid',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            return state ~= nil and partAt(entity, coords) == 'boot' and isOn(state, 'boot')
        end,
        onSelect = function(data)
            removePart(data.entity, 'boot')
        end,
    },
    {
        name = 'zro_chop_engine_rear',
        icon = 'fa-solid fa-gears',
        label = 'Pull the engine',
        distance = 2.0,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            return state ~= nil and state.rear and partAt(entity, coords) == 'boot'
                and isOn(state, 'engine') and isGone(state, 'boot')
        end,
        onSelect = function(data)
            removePart(data.entity, 'engine')
        end,
    },
    {
        name = 'zro_chop_crush',
        icon = 'fa-solid fa-compress',
        label = "Crush what's left",
        distance = 2.5,
        canInteract = function(entity, _, coords)
            local state = ours(entity)
            if not state then return false end
            for _, status in pairs(state.slots) do
                if status == 'busy' then return false end
            end
            local slot = partAt(entity, coords)
            if slot and isOn(state, slot) then return false end -- a part still on: that part's option only
            return not aimingAtDash(entity, coords, state)
        end,
        onSelect = function(data)
            crush(data.entity)
        end,
    },
})

do
    local models = {}
    for _, part in pairs(Chop.Parts) do models[#models + 1] = part.prop end
    exports.ox_target:addModel(models, {
        {
            name = 'zro_chop_pickup',
            icon = 'fa-solid fa-hand',
            label = 'Pick it up',
            distance = 2.0,
            canInteract = function(entity)
                if not Contract or Carry or acting then return false end
                local state = Entity(entity).state.zroChopPart
                return state ~= nil and state.contract == Contract.id
            end,
            onSelect = function(data)
                pickUp(data.entity)
            end,
        },
    })
end

---------------------------------------------------------------------------------------------------
-- The bay: marker and a hint while you drive a listed car in
---------------------------------------------------------------------------------------------------

CreateThread(function()
    local bay = Chop.Yard.bay
    local markerZ, nextTry = nil, 0 -- the ground under the bay, so the marker never hides underground
    while true do
        local sleep = 1000
        local dist = #(GetEntityCoords(cache.ped) - bay.coords)
        if (Contract or Chop.Setup) and dist < 60.0 then
            sleep = 0
            if not markerZ and GetGameTimer() >= nextTry then
                markerZ = groundAt(bay.coords)
                nextTry = GetGameTimer() + 1000
            end
            DrawMarker(1, bay.coords.x, bay.coords.y, (markerZ or bay.coords.z) - 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                bay.radius * 2.0, bay.radius * 2.0, 0.35, 98, 224, 255, 50, false, false, 2, false, nil, nil, false)
        end
        if not Carry then
            local show = Contract ~= nil and Contract.phase == 'active' and cache.vehicle and cache.seat == -1
                and dist < bay.radius + 4.0 and isWanted(cache.vehicle)
            setHint(show and 'Park it in the bay, kill the engine and step out to check it in' or nil, 'car-side')
        end
        Wait(sleep)
    end
end)

---------------------------------------------------------------------------------------------------
-- Guards at a lead
---------------------------------------------------------------------------------------------------

RegisterNetEvent('zro-crimes:chop:guards', function(contractId, key, plan)
    AddRelationshipGroup('ZRO_CHOP_GUARDS')
    local group = GetHashKey('ZRO_CHOP_GUARDS')
    local players = GetHashKey('PLAYER')
    SetRelationshipBetweenGroups(5, group, players)
    SetRelationshipBetweenGroups(5, players, group)

    local netIds = {}
    for _, guard in ipairs(plan or {}) do
        local loaded, model = pcall(lib.requestModel, guard.model, 5000)
        if loaded then
            local at = guard.coords
            local ped = CreatePed(4, model, at.x, at.y, at.z, math.random(0, 359) + 0.0, true, true)
            SetModelAsNoLongerNeeded(model)
            if ped ~= 0 then
                SetPedRelationshipGroupHash(ped, group)
                SetPedArmour(ped, 25)
                SetPedAccuracy(ped, 35)
                SetPedSeeingRange(ped, 45.0)
                SetPedHearingRange(ped, 45.0)
                SetPedCombatAttributes(ped, 46, true) -- always fight
                SetPedCombatAttributes(ped, 5, true)  -- fight armed players unarmed
                SetPedFleeAttributes(ped, 0, false)
                SetPedCombatAbility(ped, 1)
                SetPedCombatMovement(ped, 2)
                SetPedDropsWeaponsWhenDead(ped, false)
                GiveWeaponToPed(ped, GetHashKey(guard.weapon), 120, false, true)
                TaskStartScenarioInPlace(ped, pick(GUARD_SCENARIOS), 0, true)
                local timeout = GetGameTimer() + 1000
                while not NetworkGetEntityIsNetworked(ped) and GetGameTimer() < timeout do Wait(0) end
                if NetworkGetEntityIsNetworked(ped) then netIds[#netIds + 1] = PedToNet(ped) end
            end
        end
    end
    TriggerServerEvent('zro-crimes:chop:guardsSpawned', contractId, key, netIds)
end)

---------------------------------------------------------------------------------------------------
-- Talking to the contact (zro-dialog)
---------------------------------------------------------------------------------------------------

local function ask(entity, question, options)
    local ok, result = pcall(function()
        return Citizen.Await(exports['zro-dialog']:ShowDialog({ asker = Chop.Contact.name, question = question, options = options }, entity))
    end)
    if not ok then
        print(('^1[zro-crimes:chop] dialog failed: %s^7'):format(result))
        return 'none'
    end
    return result
end

local function explain(entity)
    local lines = Chop.Lines.explain
    for i, line in ipairs(lines) do
        if ask(entity, line, { i == #lines and Chop.Lines.ok or 'Go on.' }) ~= 1 then return false end
    end
    return true
end

-- returns 'done' when the conversation is over, 'back' to go back to the first question
local function chooseTier(entity, info)
    local options, tiers = {}, {}
    for _, tier in ipairs(info.tiers) do
        options[#options + 1] = tier.unlocked and ('%s. %s'):format(tier.label, tier.blurb) or ('%s (not yet)'):format(tier.label)
        tiers[#tiers + 1] = tier
    end
    options[#options + 1] = Chop.Lines.back

    local choice = ask(entity, pick(Chop.Lines.tierAsk), options)
    if choice == 'none' then return 'done' end
    local tier = type(choice) == 'number' and tiers[choice] or nil
    if not tier then return 'back' end
    if not tier.unlocked then
        return ask(entity, pick(Chop.Lines.locked), { Chop.Lines.ok }) == 'none' and 'done' or 'back'
    end

    local ok, reason, extra = lib.callback.await('zro-crimes:chop:start', false, tier.key)
    if ok then
        ask(entity, pick(Chop.Lines.accepted), { 'On it.' })
    else
        local line = Chop.Lines.refuse[reason] or Chop.Lines.refuse.default
        ask(entity, fill(line, { time = extra or 'a while' }), { Chop.Lines.ok })
    end
    return 'done'
end

local function idleTalk(entity, info)
    if info.cooldown and info.cooldown > 0 then
        ask(entity, fill(Chop.Lines.refuse.cooldown, { time = timeText(info.cooldown) }), { Chop.Lines.ok })
        return
    end
    local question = pick(Chop.Lines.greet)
    while true do
        local choice = ask(entity, question, { Chop.Lines.yes, Chop.Lines.how, Chop.Lines.no })
        if choice == 1 then
            if chooseTier(entity, info) == 'done' then return end
        elseif choice == 2 then
            if not explain(entity) then return end
        else
            if choice == 3 then ask(entity, pick(Chop.Lines.bye), { 'Leave.' }) end
            return
        end
        question = 'So? You in or not?'
    end
end

local function activeTalk(entity, info)
    while info and info.active do
        local menu = {
            { label = Chop.Lines.remindAsk, action = 'remind' },
            { label = Chop.Lines.tipAsk, action = 'tip' },
            { label = Chop.Lines.timeAsk, action = 'time' },
        }
        if info.leader then menu[#menu + 1] = { label = Chop.Lines.quitAsk, action = 'quit' } end
        menu[#menu + 1] = { label = Chop.Lines.leave, action = 'leave' }
        local options = {}
        for i, entry in ipairs(menu) do options[i] = entry.label end

        local choice = ask(entity, pick(Chop.Lines.active), options)
        local action = type(choice) == 'number' and menu[choice] and menu[choice].action or 'leave'
        local reply
        if action == 'remind' then
            local wanted = lib.callback.await('zro-crimes:chop:remind', false)
            if wanted and #wanted > 0 then
                reply = fill(Chop.Lines.remind, { cars = joinList(wanted) })
            else
                reply = Chop.Lines.remindNone
            end
        elseif action == 'tip' then
            local ok, result = lib.callback.await('zro-crimes:chop:tip', false)
            if ok then
                reply = fill(pick(Chop.Lines.tipGiven), { car = result })
            else
                reply = Chop.Lines.tipRefuse[result] or Chop.Lines.tipRefuse.default
            end
        elseif action == 'time' then
            if info.phase == 'active' then
                reply = fill(Chop.Lines.time, { time = timeText(info.remaining or 0) })
            else
                reply = Chop.Lines.timeWrap
            end
        elseif action == 'quit' then
            local confirm = ask(entity, Chop.Lines.quitConfirm, { Chop.Lines.quitYes, Chop.Lines.quitNo })
            if confirm == 1 then
                lib.callback.await('zro-crimes:chop:quit', false)
                ask(entity, Chop.Lines.quitDone, { 'Leave.' })
                return
            end
            if confirm == 'none' then return end
        else
            return
        end

        if reply and ask(entity, reply, { Chop.Lines.ok }) == 'none' then return end
        info = lib.callback.await('zro-crimes:chop:talk', false)
    end
end

local function talk(entity)
    if talking or acting or Carry then return end
    talking = true
    local info = lib.callback.await('zro-crimes:chop:talk', false)
    if info then
        local ok, err = pcall(info.active and activeTalk or idleTalk, entity, info)
        if not ok then print(('^1[zro-crimes:chop] %s^7'):format(err)) end
    end
    talking = false
end

-- called from client/cl_main.lua when the resource starts
function SpawnChopPed()
    if contactSpawned then return end
    local contact = Chop.Contact
    local ok = exports['zro-peds']:CreateInteractionPed(contact.id, contact.model, contact.coords, contact.spawnDistance, {
        options = {
            {
                label = contact.target.label,
                icon = contact.target.icon,
                interactionLabel = contact.name,
                action = function(entity)
                    CreateThread(function() talk(entity) end)
                end,
            },
        },
        distance = 2.0,
    }, contact.anim)
    if ok then
        contactSpawned = true
    else
        print('^1[zro-crimes:chop] could not create the contact ped^7')
    end
end

function DeleteChopPed()
    if not contactSpawned then return end
    exports['zro-peds']:DeleteInteractionPed(Chop.Contact.id)
    contactSpawned = false
end

---------------------------------------------------------------------------------------------------
-- Server updates
---------------------------------------------------------------------------------------------------

RegisterNetEvent('zro-crimes:chop:sync', function(data)
    if data then
        for _, car in ipairs(data.cars) do car.hash = GetHashKey(car.model) & 0xFFFFFFFF end
        Contract = data
        Deadline = GetGameTimer() + (data.remaining or 0) * 1000
    else
        Contract = nil
        stopCarry()
    end
    refreshBlips()
end)

RegisterNetEvent('zro-crimes:chop:reward', function(given, ground, bonus)
    showReward(given, ground, nil, bonus)
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    Contract = nil
    stopCarry()
    refreshBlips()
end)

RegisterCommand('choplist', function()
    showList()
end, false)

---------------------------------------------------------------------------------------------------
-- Setup helpers (only while Config.Chop.Setup is on)
---------------------------------------------------------------------------------------------------

if Chop.Setup then
    RegisterCommand('chopcoords', function()
        local ped = cache.ped
        local pos = GetEntityCoords(ped)
        local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z, false)
        local z = found and ground or (pos.z - 1.0)
        local heading = GetEntityHeading(ped)
        local v4 = ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(pos.x, pos.y, z, heading)
        local v3 = ('vector3(%.2f, %.2f, %.2f)'):format(pos.x, pos.y, z)
        lib.setClipboard(v4)
        print(('[chop] bench/contact: %s   bay: %s'):format(v4, v3))
        notify(('Copied %s (F8 has the vector3 for the bay)'):format(v4), 'success')
    end, false)

    RegisterCommand('chopcarry', function()
        if not Carry then return notify('Pull a part off a car or pick one up first, then run /chopcarry.', 'error') end
        local part = Carry.part
        local carry = Chop.Parts[part].carry
        local input = lib.inputDialog(('How the %s sits in your hands'):format(Chop.Parts[part].label), {
            { type = 'number', label = 'Bone id (0 = root, 60309 = left hand, 57005 = right hand)', default = carry.bone },
            { type = 'number', label = 'X (right)', default = carry.pos.x, precision = 3, step = 0.01 },
            { type = 'number', label = 'Y (forward)', default = carry.pos.y, precision = 3, step = 0.01 },
            { type = 'number', label = 'Z (up)', default = carry.pos.z, precision = 3, step = 0.01 },
            { type = 'number', label = 'Rotation X', default = carry.rot.x, precision = 1, step = 5 },
            { type = 'number', label = 'Rotation Y', default = carry.rot.y, precision = 1, step = 5 },
            { type = 'number', label = 'Rotation Z', default = carry.rot.z, precision = 1, step = 5 },
        })
        if not input or not Carry then return end
        carry.bone = math.floor(tonumber(input[1]) or carry.bone)
        carry.pos = vector3(tonumber(input[2]) or 0.0, tonumber(input[3]) or 0.0, tonumber(input[4]) or 0.0)
        carry.rot = vector3(tonumber(input[5]) or 0.0, tonumber(input[6]) or 0.0, tonumber(input[7]) or 0.0)
        attach(Carry.obj, part)
        local line = ('carry = { bone = %d, pos = vector3(%.3f, %.3f, %.3f), rot = vector3(%.1f, %.1f, %.1f) },'):format(
            carry.bone, carry.pos.x, carry.pos.y, carry.pos.z, carry.rot.x, carry.rot.y, carry.rot.z)
        lib.setClipboard(line)
        print(('[chop] %s %s'):format(part, line))
        notify(('Applied. The line for Config.Chop.Parts.%s is on your clipboard.'):format(part), 'success')
    end, false)
end

---------------------------------------------------------------------------------------------------
-- Start and stop
---------------------------------------------------------------------------------------------------

CreateThread(setupBench)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    DeleteChopPed()
    stopCarry()
    if benchProp and DoesEntityExist(benchProp) then DeleteEntity(benchProp) end
    clearBlips()
    if hint then lib.hideTextUI() end
end)
