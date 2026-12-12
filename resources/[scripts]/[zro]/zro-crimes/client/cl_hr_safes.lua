--[[
    ZIRØ house robberies (client): safes. The dial screen (html/js/safe.js), the combination from a note,
    the drill, carrying small safes out and cracking them at home.
    Shares HRC with client/cl_houserobbery.lua. Server side: server/sv_hr_safes.lua
]]

local HR = Config.HouseRobbery
local C = HRC

---------------------------------------------------------------------------------------------------
-- The dial screen
---------------------------------------------------------------------------------------------------

local pending = nil -- promise waiting for the dial screen

RegisterNUICallback('safeResult', function(data, cb)
    cb('ok')
    local p = pending
    pending = nil
    SetNuiFocus(false, false)
    if p then p:resolve(type(data) == 'table' and data or { ok = false, reason = 'cancel' }) end
end)

local function closeDial()
    if not pending then return end
    SendNUIMessage({ action = 'safe:close' })
    SetNuiFocus(false, false)
    local p = pending
    pending = nil
    p:resolve({ ok = false, reason = 'cancel' })
end

-- params from the server: code, window, feel, seconds, strikes, stethoscope
local function openDial(params, title, sub)
    if pending then return { ok = false, reason = 'cancel' } end
    local p = promise.new()
    pending = p
    SendNUIMessage({
        action = 'safe:open',
        code = params.code, window = params.window, feel = params.feel,
        seconds = params.seconds or 0, strikes = params.strikes or 0,
        title = title, sub = sub, stethoscope = params.stethoscope == true,
    })
    SetNuiFocus(true, true)
    local ped = PlayerPedId()
    if C.loadDict('mini@safe_cracking') then
        TaskPlayAnim(ped, 'mini@safe_cracking', 'idle_base', 4.0, 4.0, -1, 1, 0, false, false, false)
    end
    local result = Citizen.Await(p)
    StopAnimTask(ped, 'mini@safe_cracking', 'idle_base', 1.0)
    return result
end

local function lootLine(given, dropped, opener)
    local text = C.lootText(given)
    if text then
        C.notify(('%s %s%s.'):format(opener, text, dropped and '. Some of it is on the floor' or ''), 'success')
    elseif dropped then
        C.notify(opener .. " ...and your pockets are full. It's on the floor.", 'error')
    else
        C.notify(opener .. ' Nothing inside. Of course.', 'primary')
    end
end

---------------------------------------------------------------------------------------------------
-- Safes in a house
---------------------------------------------------------------------------------------------------

local drill = { ends = {}, props = {}, sounds = {} } -- [safe index] = ...

local function safeState(index)
    local s = C.inside()
    for _, safe in ipairs(s and s.safes or {}) do
        if safe.index == index then return safe.state, safe end
    end
    return 'locked'
end

local function safeSpot(index)
    local s = C.inside()
    if not s then return nil end
    if index > 1000 then return s.extra[index - 1000] end
    return s.spots[index]
end

local function safeTitle(spot)
    return spot.label or (spot.wall and 'Wall safe') or 'Safe'
end

local function crackDial(index)
    if C.isBusy() then return end
    local spot = safeSpot(index)
    if not spot then return end
    C.setBusy(true)
    local ok, params = lib.callback.await('zro-crimes:hr:safeDial', false, index)
    if not ok then
        C.setBusy(false)
        return C.notify(params or 'Not now.', 'error')
    end
    C.face(C.spotCoords(spot))
    local digits = #params.code
    local result = openDial(params, safeTitle(spot), ('%d numbers  ·  first one to the right'):format(digits))
    local good, given, dropped = lib.callback.await('zro-crimes:hr:safeDialDone', false, index, result)
    C.setBusy(false)
    if good then
        lootLine(given, dropped, 'The bolt slides back.')
    elseif given then
        C.notify(given, 'error')
    end
end

local function useNote(index)
    if C.isBusy() then return end
    local spot = safeSpot(index)
    if not spot then return end
    C.setBusy(true)
    C.face(C.spotCoords(spot))
    local done = C.progress('Dialing the combination', 3500, { dict = 'mini@safe_cracking', clip = 'idle_base' })
    if done then
        local ok, given, dropped = lib.callback.await('zro-crimes:hr:safeNote', false, index)
        if ok then lootLine(given, dropped, 'It opens first try.') else C.notify(given or "That's not it.", 'error') end
    end
    C.setBusy(false)
end

local function startDrill(index)
    if C.isBusy() then return end
    local spot = safeSpot(index)
    if not spot then return end
    C.setBusy(true)
    C.face(C.spotCoords(spot))
    local done = C.progress('Setting up the drill', 3500, { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_straight_idle' })
    if done then
        local ok, total = lib.callback.await('zro-crimes:hr:safeDrill', false, index)
        if ok then
            C.notify(("The drill's biting. About %d seconds, and everyone on the block can hear it."):format(total), 'primary')
        else
            C.notify(total or "It won't bite.", 'error')
        end
    end
    C.setBusy(false)
end

local function unjam(index)
    if C.isBusy() then return end
    C.setBusy(true)
    local done = C.progress('Freeing the bit', 2500, { dict = 'mini@repair', clip = 'fixing_a_ped' })
    if done then
        local passed = lib.skillCheck({ 'easy', 'medium' }, { 'w', 'a', 's', 'd' })
        local ok, err = lib.callback.await('zro-crimes:hr:safeUnjam', false, index, passed)
        if ok then C.notify("It's turning again.", 'success') else C.notify(err or 'Still stuck.', 'error') end
    end
    C.setBusy(false)
end

local function emptySafe(index)
    if C.isBusy() then return end
    C.setBusy(true)
    local done = C.progress('Emptying the safe', 2500, { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'grab' })
    if done then
        local ok, given, dropped = lib.callback.await('zro-crimes:hr:safeLoot', false, index)
        if ok then lootLine(given, dropped, 'Inside:') else C.notify(given or 'Not now.', 'error') end
    end
    C.setBusy(false)
end

local function carrySafe(index)
    if C.isBusy() then return end
    C.setBusy(true)
    local done = C.progress('Unbolting it from the floor', 5000, { dict = 'mini@repair', clip = 'fixing_a_ped' })
    if done then
        local ok, err = lib.callback.await('zro-crimes:hr:safeCarry', false, index)
        if ok then
            C.notify("Heavy. Crack it somewhere quiet (no clock there), or pay Dee to open it.", 'success')
        else
            C.notify(err or "It won't come loose.", 'error')
        end
    end
    C.setBusy(false)
end

local Closed = { locked = true, lockout = true }

-- the ox_target options for a safe spot (index > 1000: a safe that turned up during the job)
function C.safeOptions(index, spot)
    local function closed() return Closed[safeState(index)] == true end
    return {
        {
            name = 'hr_safe_dial_' .. index, label = 'Crack the dial', icon = 'fas fa-dharmachakra', distance = 1.8,
            canInteract = function() return C.canSearch() and safeState(index) == 'locked' end,
            onSelect = function() CreateThread(function() crackDial(index) end) end,
        },
        {
            name = 'hr_safe_note_' .. index, label = 'Use the combination', icon = 'fas fa-note-sticky', distance = 1.8,
            canInteract = function() return C.canSearch() and safeState(index) == 'locked' and C.count(HR.Safe.noteItem) > 0 end,
            onSelect = function() CreateThread(function() useNote(index) end) end,
        },
        {
            name = 'hr_safe_drill_' .. index, label = 'Drill it (loud)', icon = 'fas fa-screwdriver-wrench', distance = 1.8,
            canInteract = function() return C.canSearch() and closed() and C.count(HR.Safe.drillItem) > 0 end,
            onSelect = function() CreateThread(function() startDrill(index) end) end,
        },
        {
            name = 'hr_safe_unjam_' .. index, label = 'Free the drill', icon = 'fas fa-wrench', distance = 1.8,
            canInteract = function() return not C.isBusy() and safeState(index) == 'jammed' end,
            onSelect = function() CreateThread(function() unjam(index) end) end,
        },
        {
            name = 'hr_safe_loot_' .. index, label = 'Empty the safe', icon = 'fas fa-box-open', distance = 1.8,
            canInteract = function() return C.canSearch() and safeState(index) == 'open' end,
            onSelect = function() CreateThread(function() emptySafe(index) end) end,
        },
        {
            name = 'hr_safe_carry_' .. index, label = 'Carry it out', icon = 'fas fa-dolly', distance = 1.8,
            canInteract = function()
                local s = C.inside()
                return s and C.canSearch() and closed() and HR.Safe.carry[s.tier] and not spot.wall and not (s.house and s.house.bigScore)
            end,
            onSelect = function() CreateThread(function() carrySafe(index) end) end,
        },
    }
end

---------------------------------------------------------------------------------------------------
-- The drill on the safe: a prop, the sound, time left over the safe
---------------------------------------------------------------------------------------------------

local function stopDrillFx(index)
    local prop = drill.props[index]
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    drill.props[index] = nil
    local sound = drill.sounds[index]
    if sound then
        StopSound(sound)
        ReleaseSoundId(sound)
    end
    drill.sounds[index] = nil
end

local function startDrillFx(index, spot, running)
    local pos = C.spotCoords(spot) + vector3(0.0, 0.0, spot.tz or 0.4)
    if not drill.props[index] and C.loadModel('hei_prop_heist_drill') then
        local h = math.rad(spot.h or 0.0)
        local front = pos + vector3(-math.sin(h), math.cos(h), 0.0) * 0.35
        local prop = CreateObject(joaat('hei_prop_heist_drill'), front.x, front.y, front.z, false, false, false)
        SetEntityHeading(prop, (spot.h or 0.0) + 180.0)
        FreezeEntityPosition(prop, true)
        SetEntityCollision(prop, false, false)
        SetModelAsNoLongerNeeded(joaat('hei_prop_heist_drill'))
        drill.props[index] = prop
    end
    local prop = drill.props[index]
    if running and prop and not drill.sounds[index] then
        RequestAmbientAudioBank('DLC_HEIST_FLEECA_DRILL', false)
        RequestAmbientAudioBank('DLC_HEIST_FLEECA_DRILL_2', false)
        local sound = GetSoundId()
        PlaySoundFromEntity(sound, 'Drill', prop, 'DLC_HEIST_FLEECA_SOUNDSET', false, 0)
        SetVariableOnSound(sound, 'DrillState', 0.5)
        drill.sounds[index] = sound
    elseif not running and drill.sounds[index] then
        local sound = drill.sounds[index]
        StopSound(sound)
        ReleaseSoundId(sound)
        drill.sounds[index] = nil
    end
end

local function clearDrills()
    for index in pairs(drill.props) do stopDrillFx(index) end
    for index in pairs(drill.sounds) do stopDrillFx(index) end
    drill = { ends = {}, props = {}, sounds = {} }
end

local function drillThread(state)
    CreateThread(function()
        while C.inside() == state do
            local wait = 500
            for _, safe in ipairs(state.safes or {}) do
                local spot = safeSpot(safe.index)
                if spot then
                    local pos = C.spotCoords(spot) + vector3(0.0, 0.0, (spot.tz or 0.4) + 0.45)
                    if safe.state == 'drilling' then
                        wait = 0
                        local left = math.max(0, math.ceil(((drill.ends[safe.index] or GetGameTimer()) - GetGameTimer()) / 1000))
                        C.drawText3D(pos, ('Drilling  %d:%02d'):format(math.floor(left / 60), left % 60), 0.34)
                    elseif safe.state == 'jammed' then
                        wait = 0
                        C.drawText3D(pos, 'The drill is jammed', 0.34)
                    elseif safe.state == 'open' then
                        wait = 0
                        C.drawText3D(pos, 'Open', 0.34)
                    elseif safe.state == 'lockout' then
                        wait = 0
                        C.drawText3D(pos, 'The dial seized up', 0.3)
                    end
                end
            end
            Wait(wait)
        end
    end)
end

C.on('build', function(state)
    clearDrills()
    if not state.scene then drillThread(state) end
end)

C.on('view', function(_, view)
    local seen = {}
    for _, safe in ipairs(view.safes or {}) do
        seen[safe.index] = true
        local spot = safeSpot(safe.index)
        if safe.state == 'drilling' then
            drill.ends[safe.index] = GetGameTimer() + (safe.left or 0) * 1000
            if spot then startDrillFx(safe.index, spot, true) end
        elseif safe.state == 'jammed' then
            if spot then startDrillFx(safe.index, spot, false) end
        else
            stopDrillFx(safe.index)
        end
    end
    for index in pairs(drill.props) do
        if not seen[index] then stopDrillFx(index) end
    end
end)

C.on('teardown', function()
    closeDial()
    clearDrills()
end)

---------------------------------------------------------------------------------------------------
-- A small safe at home: no clock, no strikes (ox_inventory: small_safe, client.export = 'zro-crimes.useSmallSafe')
---------------------------------------------------------------------------------------------------

exports('useSmallSafe', function(_, slot)
    if not slot or C.isBusy() or C.inside() then return end
    if IsPedInAnyVehicle(PlayerPedId(), false) then return C.notify('Not in a car. Set it down somewhere.', 'error') end
    C.setBusy(true)
    CreateThread(function()
        local ok, params = lib.callback.await('zro-crimes:hr:smallSafeStart', false, slot.slot)
        if not ok then
            C.setBusy(false)
            return C.notify(params or 'Not now.', 'error')
        end
        local ped = PlayerPedId()
        if C.loadDict('amb@medic@standing@kneel@base') then
            TaskPlayAnim(ped, 'amb@medic@standing@kneel@base', 'base', 4.0, 4.0, -1, 1, 0, false, false, false)
        end
        local result = openDial(params, 'Small safe', ('%d numbers  ·  no clock, take your time'):format(#params.code))
        ClearPedTasks(ped)
        if result and result.ok then
            local good, given, dropped = lib.callback.await('zro-crimes:hr:smallSafeDone', false, result)
            if good then
                lootLine(given, dropped, 'The little door pops open.')
            elseif given then
                C.notify(given, 'error')
            end
        end
        C.setBusy(false)
    end)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if pending then SetNuiFocus(false, false) end
    clearDrills()
end)
