--[[
    ZIRØ house robberies (client core)
    Dee and the mail, the door / window / fuse box options, the inside of the house (careful or rummage,
    hiding, the alarm panel, the owner and the hold-up), carrying big items, the HUD and the setup commands.
    The server decides everything: server/sv_houserobbery.lua and sv_hr_*.lua. Config: shared/sh_houserobbery.lua

    The other client files share the HRC table:
      cl_hr_market.lua    the buyers, Dee's other menus, cold-wallet USBs
      cl_hr_safes.lua     safes and the dial screen (html/js/safe.js), small safes at home
      cl_hr_security.lua  binoculars (casing), guard dogs, cameras
    They hook in with HRC.on(event, fn): build (the inside is set up), view (new state from the server),
    teardown (leaving), and give safe spots their options through HRC.safeOptions(index, spot).
]]

QBCore = QBCore or exports['zro-core']:GetCoreObject()

local HR = Config.HouseRobbery

HRC = HRC or {}
local C = HRC
C.hooks = C.hooks or {}

function C.on(name, fn)
    C.hooks[name] = C.hooks[name] or {}
    table.insert(C.hooks[name], fn)
end

function C.emit(name, ...)
    for _, fn in ipairs(C.hooks[name] or {}) do
        local ok, err = pcall(fn, ...)
        if not ok then print(('^1[zro-crimes:houses] %s hook failed: %s^7'):format(name, err)) end
    end
end

local Houses, Shells = {}, {}
local Lead = nil          -- { id, house, label, mail, checked, type }
local Open = {}           -- [house id] = true: a break-in I can walk into
local Docs = {}           -- [house id] = true: I'm holding a document for it
local Keys = {}           -- [house id] = true: I'm holding its spare key
local Scenes = {}         -- [house id] = door: crime scenes (police)
local Inside = nil        -- the house I'm in
local busy = false
local talking = false
local contactSpawned = false
local doorZones = {}      -- [house id] = { ox_target zone ids }
local matChecked = {}     -- [house id] = true
local powerCut = {}       -- [house id] = GetGameTimer() it comes back
local mail = { zone = nil, prop = nil, blip = nil }
local houseBlip = nil
local debugBlips = nil
local editing = nil       -- shell editor: { shell, origin, objects, back }
local carry = nil         -- { item, prop }
local hidden = nil        -- { index }
local dark = false

function C.inside() return Inside end
function C.houses() return Houses end
function C.shells() return Shells end
function C.docs() return Docs end
function C.lead() return Lead end
function C.isBusy() return busy end
function C.setBusy(state) busy = state == true end
function C.isHidden() return hidden ~= nil end

---------------------------------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------------------------------

local function pick(list) return list[math.random(#list)] end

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

local function notify(text, kind)
    QBCore.Functions.Notify(text, kind or 'primary', 6000)
end

local function vec(t) return vector3(t.x, t.y, t.z) end

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(10) end
    return HasAnimDictLoaded(dict)
end

local function loadModel(model)
    model = type(model) == 'string' and joaat(model) or model
    if not IsModelInCdimage(model) then return false end
    RequestModel(model)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do Wait(10) end
    return HasModelLoaded(model)
end

local function face(coords)
    local ped = PlayerPedId()
    TaskTurnPedToFaceCoord(ped, coords.x, coords.y, coords.z, 600)
    Wait(600)
end

local function itemLabel(item)
    if item == 'money' then return 'cash' end
    local items = exports.ox_inventory:Items()
    return items and items[item] and items[item].label or item
end

local function count(item)
    return exports.ox_inventory:Search('count', item) or 0
end

local function hasAny(items)
    for _, item in ipairs(items) do
        if count(item) > 0 then return item end
    end
end

local function progressionOn() return GetResourceState('zro-progression') == 'started' end

local function level(skill)
    if not progressionOn() then return 1 end
    local ok, lvl = pcall(function() return exports['zro-progression']:GetLevel(skill or HR.Skill) end)
    return ok and tonumber(lvl) or 1
end

local function perk(key)
    if not progressionOn() then return false end
    local ok, has = pcall(function() return exports['zro-progression']:HasPerk(HR.Skill, key) end)
    return ok and has == true
end

local function crouched(ped)
    if GetPedStealthMovement(ped) then return true end
    if GetResourceState('zro-emotes') == 'started' then
        local ok, result = pcall(function() return exports['zro-emotes']:IsPlayerCrouched() end)
        if ok and result then return true end
    end
    return false
end

local function isPolice()
    local data = QBCore.Functions.GetPlayerData()
    local job = data and data.job
    return job ~= nil and job.onduty == true and (job.type == 'leo' or job.name == 'police')
end

local function progress(label, duration, anim, flag)
    return lib.progressBar({
        duration = math.max(500, math.floor(duration or 1000)),
        label = label,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = anim and { dict = anim.dict, clip = anim.clip, flag = flag or 1 } or nil,
    })
end

local function ask(entity, question, options, asker)
    local ok, result = pcall(function()
        return Citizen.Await(exports['zro-dialog']:ShowDialog({ asker = asker or HR.Contact.name, question = question, options = options }, entity))
    end)
    if not ok then
        print(('^1[zro-crimes:houses] dialog failed: %s^7'):format(result))
        return 'none'
    end
    return result
end

local function fadeOut()
    DoScreenFadeOut(400)
    local timeout = GetGameTimer() + 2000
    while not IsScreenFadedOut() and GetGameTimer() < timeout do Wait(10) end
end

local function clockText(minute)
    if not minute then return '?' end
    minute = minute % 1440
    return ('%02d:%02d'):format(math.floor(minute / 60), minute % 60)
end

local function lootText(given)
    local parts = {}
    for _, entry in ipairs(given or {}) do
        if entry.item == 'money' then
            parts[#parts + 1] = ('$%d'):format(entry.amount)
        else
            parts[#parts + 1] = ('%dx %s'):format(entry.amount, itemLabel(entry.item))
        end
    end
    return #parts > 0 and table.concat(parts, ', ') or nil
end

local function playAnim(ped, anim)
    if anim and loadDict(anim.dict) then
        TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, 8.0, -1, 1, 0, false, false, false)
    end
end

-- evidence (r14-evidence keeps it per routing bucket, so prints inside stay with the house)
local function tamper(coords)
    if GetResourceState('r14-evidence') ~= 'started' then return end
    TriggerServerEvent('evidence:server:CreateLockTampering', vector3(coords.x, coords.y, coords.z))
end

local function fingerprint(coords)
    if GetResourceState('r14-evidence') ~= 'started' then return end
    TriggerEvent('evidence:client:CreateFingerprint', coords)
end

C.pick, C.fill, C.timeText, C.notify, C.vec = pick, fill, timeText, notify, vec
C.loadDict, C.loadModel, C.face, C.itemLabel, C.count, C.hasAny = loadDict, loadModel, face, itemLabel, count, hasAny
C.level, C.perk, C.crouched, C.progress, C.ask, C.lootText = level, perk, crouched, progress, ask, lootText
C.playAnim, C.fingerprint, C.clockText, C.isPolice = playAnim, fingerprint, clockText, isPolice

-- the city's lights go out on this client only (a house with its power cut)
local function setDark(on)
    on = on == true
    if dark == on then return end
    dark = on
    TriggerEvent('zro-weather:client:LocalBlackout', on)
    SetArtificialLightsState(on)
end

-- real interiors: stand inside the front door once the room has streamed in
local function teleportInto(def)
    fadeOut()
    if def.ipl and not IsIplActive(def.ipl) then RequestIpl(def.ipl) end
    local ped = PlayerPedId()
    local door = def.door
    RequestCollisionAtCoord(door.x, door.y, door.z)
    FreezeEntityPosition(ped, true)
    SetEntityCoords(ped, door.x, door.y, door.z, false, false, false, false)
    SetEntityHeading(ped, door.w)
    local timeout = GetGameTimer() + 5000
    local interior = GetInteriorAtCoords(door.x, door.y, door.z)
    if interior ~= 0 then
        PinInteriorInMemory(interior)
        while not IsInteriorReady(interior) and GetGameTimer() < timeout do Wait(50) end
    end
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < timeout do Wait(50) end
    FreezeEntityPosition(ped, false)
    DoScreenFadeIn(600)
    local exit = def.exit or door
    return { {}, { exit = { x = exit.x - def.origin.x, y = exit.y - def.origin.y, z = exit.z - def.origin.z } } }
end

-- high-rise apartments: hide the tower's outside model so the windows show the city
local function cullThread(def, active)
    if not def or not def.cull then return end
    local hashes = {}
    for i, model in ipairs(def.cull) do hashes[i] = joaat(model) end
    CreateThread(function()
        while active() do
            for _, hash in ipairs(hashes) do EnableExteriorCullModelThisFrame(hash) end
            Wait(0)
        end
    end)
end

-- a model that is part of a real interior (the TV on the wall) vanishes once it's taken
local function hideSpot(spot)
    if not spot.hide or spot.hidden or not Inside then return end
    local pos = Inside.origin + vector3(spot.x, spot.y, spot.z)
    CreateModelHide(pos.x, pos.y, pos.z, 1.0, joaat(spot.hide), true)
    spot.hidden = pos
end

local function unhideSpots(spots)
    for _, spot in ipairs(spots or {}) do
        if spot.hidden then
            RemoveModelHide(spot.hidden.x, spot.hidden.y, spot.hidden.z, 1.0, joaat(spot.hide), false)
            spot.hidden = nil
        end
    end
end

local function streetLabel(coords)
    local street, cross = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local name = GetStreetNameFromHashKey(street)
    local zone = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    if zone == 'NULL' then zone = nil end
    if name == '' and cross ~= 0 then name = GetStreetNameFromHashKey(cross) end
    if name == '' then return zone or 'Somewhere' end
    return zone and (name .. ', ' .. zone) or name
end

local function spotCoords(spot)
    return Inside.origin + vector3(spot.x, spot.y, spot.z)
end
C.spotCoords = spotCoords

local function ownerHome()
    local s = Inside and Inside.owner
    return s == 'asleep' or s == 'sitting' or s == 'awake' or s == 'investigating' or s == 'arriving'
end
C.ownerHome = ownerHome

---------------------------------------------------------------------------------------------------
-- Lead: mailbox, blips
---------------------------------------------------------------------------------------------------

local function clearMail()
    if mail.zone then exports.ox_target:removeZone(mail.zone) end
    if mail.prop and DoesEntityExist(mail.prop) then DeleteEntity(mail.prop) end
    if mail.blip then RemoveBlip(mail.blip) end
    mail = { zone = nil, prop = nil, blip = nil }
end

local function clearHouseBlip()
    if houseBlip then RemoveBlip(houseBlip) end
    houseBlip = nil
end

local function makeBlip(coords, sprite, color, label, route)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, sprite)
    SetBlipColour(blip, color)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(blip)
    if route then
        SetBlipRoute(blip, true)
        SetBlipRouteColour(blip, color)
    end
    return blip
end

local checkMail

local function setLead(lead)
    Lead = lead
    clearMail()
    clearHouseBlip()
    if not lead then return end
    local house = Houses[lead.house]
    if not house then return end

    if not lead.checked then
        local spot = lead.mail
        mail.blip = makeBlip(spot, 280, 5, 'Mailbox', true)
        if house.mail then
            CreateThread(function()
                if loadModel(HR.Lead.mailProp) and Lead == lead then
                    local found, ground = GetGroundZFor_3dCoord(spot.x, spot.y, spot.z + 1.0, false)
                    mail.prop = CreateObject(joaat(HR.Lead.mailProp), spot.x, spot.y, found and ground or (spot.z - 1.0), false, false, false)
                    SetEntityHeading(mail.prop, (spot.w or 0.0) + 180.0)
                    FreezeEntityPosition(mail.prop, true)
                    SetModelAsNoLongerNeeded(joaat(HR.Lead.mailProp))
                end
            end)
        end
        mail.zone = exports.ox_target:addSphereZone({
            coords = vec(spot),
            radius = 1.2,
            debug = Config.Debug and Config.Debug.zones,
            options = {
                {
                    name = 'hr_mail',
                    label = 'Go through the mail',
                    icon = 'fas fa-envelope',
                    distance = 2.0,
                    canInteract = function() return Lead == lead and not lead.checked and not busy end,
                    onSelect = function() CreateThread(checkMail) end,
                },
            },
        })
    else
        houseBlip = makeBlip(house.door, 40, 1, lead.type == 'bigscore' and 'The job' or 'The house', lead.type == 'bigscore')
    end
end

checkMail = function()
    if not Lead or busy then return end
    busy = true
    local lead = Lead
    face(lead.mail)
    local done = progress('Going through the mail', HR.Lead.mailTime, { dict = 'amb@prop_human_bum_bin@base', clip = 'base' })
    if done then
        local ok, result = lib.callback.await('zro-crimes:hr:checkMail', false, lead.id)
        if ok then
            lead.checked = true
            notify(("Found something. Nobody's home between %s. It's in your pockets. Binoculars will tell you more."):format(result), 'success')
            setLead(lead)
        else
            notify(result or 'Nothing in there.', 'error')
        end
    end
    busy = false
end

-- ox_inventory: using the document puts the house on the map
exports('readHouseDocument', function(_, slot)
    local meta = slot and slot.metadata
    local house = meta and Houses[meta.houseId]
    if not house then return notify('The handwriting is a mess. Useless.', 'error') end
    SetNewWaypoint(house.door.x, house.door.y)
    if meta.from == 0 and meta.to == 1440 then
        return notify(('%s. The owner is out of town. Waypoint set.'):format(house.label), 'primary')
    end
    notify(('%s. Empty every day %s - %s. Waypoint set.'):format(house.label, clockText(meta.from), clockText(meta.to)), 'primary')
end)

---------------------------------------------------------------------------------------------------
-- Doors, windows, fuse boxes
---------------------------------------------------------------------------------------------------

local enterHouse, cutPower, checkMat

local function removeDoorZones(id)
    for _, zone in ipairs(doorZones[id] or {}) do exports.ox_target:removeZone(zone) end
    doorZones[id] = nil
end

local function clearDoorZones()
    for id in pairs(doorZones) do removeDoorZones(id) end
end

local function canTry(id) return Docs[id] and not Open[id] and not Inside and not busy end

local function go(id, method)
    return function() CreateThread(function() enterHouse(id, method) end) end
end

local function fuseOption(id)
    return {
        name = 'hr_fuse_' .. id,
        label = 'Cut the power',
        icon = 'fas fa-bolt',
        distance = 2.0,
        canInteract = function()
            return (Docs[id] or Open[id]) and not Inside and not busy and (powerCut[id] or 0) < GetGameTimer() and count(HR.Power.item) > 0
        end,
        onSelect = function() CreateThread(function() cutPower(id) end) end,
    }
end

local function addDoorZones(id, house)
    local tier = HR.Tiers[house.tier] or {}
    local hard = tier.reinforced or house.bigScore ~= nil
    local zones = {}
    local options = {
        {
            name = 'hr_key_' .. id, label = 'Use the spare key', icon = 'fas fa-key', distance = 2.0,
            canInteract = function() return Keys[id] and not Open[id] and not Inside and not busy end,
            onSelect = go(id, 'key'),
        },
        {
            name = 'hr_mat_' .. id, label = 'Check under the mat', icon = 'fas fa-shoe-prints', distance = 2.0,
            canInteract = function() return canTry(id) and not matChecked[id] and not Keys[id] and not house.bigScore end,
            onSelect = function() CreateThread(function() checkMat(id) end) end,
        },
        {
            name = 'hr_bump_' .. id, label = 'Bump the lock', icon = 'fas fa-key', distance = 2.0,
            canInteract = function() return canTry(id) and not hard and count(HR.Entry.bumpItem) > 0 end,
            onSelect = go(id, 'bump'),
        },
        {
            name = 'hr_pick_' .. id, label = 'Pick the lock', icon = 'fas fa-unlock', distance = 2.0,
            canInteract = function() return canTry(id) and hasAny(HR.Entry.lockpickItems) ~= nil end,
            onSelect = go(id, 'lockpick'),
        },
        {
            name = 'hr_kick_' .. id, label = 'Kick the door in (loud)', icon = 'fas fa-person-running', distance = 2.0,
            canInteract = function() return canTry(id) and not hard end,
            onSelect = go(id, 'kick'),
        },
        {
            name = 'hr_force_' .. id, label = 'Crowbar the door (loud)', icon = 'fas fa-hammer', distance = 2.0,
            canInteract = function() return canTry(id) and count(HR.Entry.forceItem) > 0 end,
            onSelect = go(id, 'force'),
        },
        {
            name = 'hr_enter_' .. id, label = 'Go inside', icon = 'fas fa-door-open', distance = 2.0,
            canInteract = function() return Open[id] and not Inside and not busy end,
            onSelect = go(id, 'join'),
        },
        {
            name = 'hr_scene_' .. id, label = 'Enter the crime scene', icon = 'fas fa-magnifying-glass', distance = 2.0,
            canInteract = function() return Scenes[id] ~= nil and not Open[id] and not Inside and not busy and isPolice() end,
            onSelect = go(id, 'scene'),
        },
    }
    if not house.fuse then options[#options + 1] = fuseOption(id) end
    zones[#zones + 1] = exports.ox_target:addSphereZone({
        coords = vec(house.door), radius = 1.2, debug = Config.Debug and Config.Debug.zones, options = options,
    })
    if house.window then
        zones[#zones + 1] = exports.ox_target:addSphereZone({
            coords = vec(house.window), radius = 1.2, debug = Config.Debug and Config.Debug.zones,
            options = {
                {
                    name = 'hr_window_' .. id, label = 'Pry the window open', icon = 'fas fa-screwdriver', distance = 2.0,
                    canInteract = function() return canTry(id) and not tier.reinforced and count(HR.Entry.windowItem) > 0 end,
                    onSelect = go(id, 'window'),
                },
                {
                    name = 'hr_cut_' .. id, label = 'Cut the glass', icon = 'fas fa-circle-notch', distance = 2.0,
                    canInteract = function() return canTry(id) and count(HR.Entry.cutItem) > 0 end,
                    onSelect = go(id, 'cut'),
                },
                {
                    name = 'hr_windowin_' .. id, label = 'Climb in', icon = 'fas fa-person-through-window', distance = 2.0,
                    canInteract = function() return Open[id] and not Inside and not busy end,
                    onSelect = go(id, 'join'),
                },
            },
        })
    end
    if house.fuse then
        zones[#zones + 1] = exports.ox_target:addSphereZone({
            coords = vec(house.fuse), radius = 1.0, debug = Config.Debug and Config.Debug.zones, options = { fuseOption(id) },
        })
    end
    doorZones[id] = zones
end

-- There are hundreds of houses, so door targets only exist for the ones I have business with.
local function wanted(id)
    return Houses[id] and (Docs[id] or Open[id] or Keys[id] or (Scenes[id] and isPolice()))
end

local function syncDoorZones()
    for id in pairs(doorZones) do
        if not wanted(id) then removeDoorZones(id) end
    end
    for _, set in ipairs({ Docs, Open, Keys, Scenes }) do
        for id in pairs(set) do
            if wanted(id) and not doorZones[id] then addDoorZones(id, Houses[id]) end
        end
    end
end

-- house data changed (an admin moved a door): start over
local function buildDoorZones()
    clearDoorZones()
    syncDoorZones()
end

-- which houses I hold documents and keys for
CreateThread(function()
    while true do
        Wait(2000)
        if LocalPlayer.state.isLoggedIn then
            local docs, keys = {}, {}
            for _, slot in pairs(exports.ox_inventory:Search('slots', 'house_document') or {}) do
                local meta = slot.metadata
                if meta and meta.houseId then docs[meta.houseId] = true end
            end
            for _, slot in pairs(exports.ox_inventory:Search('slots', HR.Entry.keyItem) or {}) do
                local meta = slot.metadata
                if meta and meta.houseId then keys[meta.houseId] = true end
            end
            Docs, Keys = docs, keys
            syncDoorZones()
        end
    end
end)

checkMat = function(id)
    local house = Houses[id]
    if busy or not house then return end
    busy = true
    face(house.door)
    local done = progress('Checking under the mat', HR.Entry.matTime, { dict = 'amb@medic@standing@kneel@base', clip = 'base' })
    if done then
        local ok, err = lib.callback.await('zro-crimes:hr:mat', false, id)
        matChecked[id] = true
        if ok then notify('A spare key. Some people never learn.', 'success') else notify(err or 'Nothing.', 'error') end
    end
    busy = false
end

cutPower = function(id)
    local house = Houses[id]
    if busy or not house then return end
    busy = true
    face(house.fuse or house.door)
    local done = progress('Cutting the wires', HR.Power.time, { dict = 'mini@repair', clip = 'fixing_a_ped' })
    if done then
        local passed = lib.skillCheck(HR.Power.checks, { 'w', 'a', 's', 'd' })
        local ok, err = lib.callback.await('zro-crimes:hr:cutPower', false, id, passed)
        if ok then
            powerCut[id] = GetGameTimer() + HR.Power.lasts * 60000
            notify("The power's dead. No alarm, no cameras, no lights. Hope you brought a flashlight.", 'success')
        else
            notify(err or "It didn't work.", 'error')
        end
    end
    busy = false
end

---------------------------------------------------------------------------------------------------
-- Getting in
---------------------------------------------------------------------------------------------------

local buildInside, teardown

local function lockpickMinigame()
    local p = promise.new()
    TriggerEvent('zro-lockpick:client:openLockpick', function(success) p:resolve(success) end)
    return Citizen.Await(p)
end

local function kickDoor(kicks)
    for k = 1, kicks do
        local done = progress(('Kicking the door (%d/%d)'):format(k, kicks), HR.Entry.kickTime, { dict = 'missprologuemcs_1', clip = 'kick_down_player_zero' })
        if not done then return 'cancel' end
        ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.06)
    end
    return true
end

local Tampers = { lockpick = true, bump = true, window = true, force = true, kick = true }

enterHouse = function(id, method)
    if busy or Inside then return end
    local house = Houses[id]
    if not house then return end
    busy = true

    if method == 'join' or method == 'scene' then
        local ok, result = lib.callback.await(method == 'join' and 'zro-crimes:hr:enter' or 'zro-crimes:hr:sceneEnter', false, id)
        busy = false
        if not ok then return notify(result or "It's locked.", 'error') end
        return buildInside(result)
    end

    local ok, info = lib.callback.await('zro-crimes:hr:startEntry', false, id, method)
    if not ok then
        busy = false
        return notify(info or 'Not now.', 'error')
    end
    info = type(info) == 'table' and info or {}

    local spot = (method == 'window' or method == 'cut') and house.window or house.door
    face(spot)
    local ped = PlayerPedId()
    local success

    if method == 'lockpick' then
        if loadDict('mp_common_heist') then TaskPlayAnim(ped, 'mp_common_heist', 'pick_door', 3.0, 3.0, -1, 1, 0, false, false, false) end
        local result = lockpickMinigame()
        StopAnimTask(ped, 'mp_common_heist', 'pick_door', 1.0)
        if result == nil then success = 'cancel' else success = result == true end
    elseif method == 'bump' then
        local done = progress('Bumping the lock', info.time or HR.Entry.bumpTime, { dict = 'mp_common_heist', clip = 'pick_door' })
        if not done then success = 'cancel' else success = lib.skillCheck({ 'easy', 'medium' }, { 'e' }) end
    elseif method == 'key' then
        local done = progress('Unlocking the door', info.time or HR.Entry.keyTime, { dict = 'mp_common', clip = 'givetake1_a' })
        success = done and true or 'cancel'
    elseif method == 'window' then
        local done = progress('Prying the window', info.time or HR.Entry.windowTime, { dict = 'mini@repair', clip = 'fixing_a_ped' })
        if not done then
            success = 'cancel'
        elseif not lib.skillCheck({ 'easy', 'medium' }, { 'w', 'a', 's', 'd' }) then
            notify('The screwdriver slipped.', 'error')
            success = 'cancel'
        else
            success = true
        end
    elseif method == 'cut' then
        local done = progress('Cutting the glass', info.time or HR.Entry.cutTime, { dict = 'mini@repair', clip = 'fixing_a_ped' })
        success = done and true or 'cancel'
    elseif method == 'force' then
        local done = progress('Forcing the door', info.time or HR.Entry.forceTime, { dict = 'missprologuemcs_1', clip = 'kick_down_player_zero' })
        success = done and true or 'cancel'
    elseif method == 'kick' then
        success = kickDoor(info.kicks or 1)
    end

    if success ~= 'cancel' and Tampers[method] then tamper(spot) end

    local entered, result = lib.callback.await('zro-crimes:hr:finishEntry', false, id, success)
    busy = false
    if not entered then
        if success ~= 'cancel' then notify(result or "It didn't give.", 'error') end
        return
    end
    buildInside(result)
end

---------------------------------------------------------------------------------------------------
-- Inside
---------------------------------------------------------------------------------------------------

local function addInsideZone(coords, options, radius)
    if not Inside then return end
    local id = exports.ox_target:addSphereZone({
        coords = coords,
        radius = radius or 1.0,
        debug = Config.Debug and Config.Debug.zones,
        options = options,
    })
    Inside.zones[#Inside.zones + 1] = id
    return id
end
C.addInsideZone = addInsideZone

local function canSearch()
    return Inside and not busy and not hidden and not Inside.scene
end
C.canSearch = canSearch

local function meleeInHand()
    return IsPedArmed(PlayerPedId(), 1)
end

local function smashEffects(coords)
    PlaySoundFromCoord(-1, 'Glass_Smash', coords.x, coords.y, coords.z, '', false, 0, false)
    RequestNamedPtfxAsset('scr_jewelheist')
    local timeout = GetGameTimer() + 1000
    while not HasNamedPtfxAssetLoaded('scr_jewelheist') and GetGameTimer() < timeout do Wait(10) end
    if HasNamedPtfxAssetLoaded('scr_jewelheist') then
        UseParticleFxAssetNextCall('scr_jewelheist')
        StartParticleFxNonLoopedAtCoord('scr_jewel_cab_smash', coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 1.0, false, false, false)
    end
end

-- style: careful | rummage | smash | stash
local function search(index, style)
    if busy or not Inside or hidden then return end
    local spot = Inside.spots[index]
    if not spot then return end
    if style ~= 'stash' and spot.searched then return end
    busy = true
    local ok, time = lib.callback.await('zro-crimes:hr:searchStart', false, index, style)
    if not ok then
        busy = false
        return notify(time or 'Nothing here.', 'error')
    end
    local spotType = HR.SpotTypes[style == 'stash' and 'stash' or spot.type]
    local pos = spotCoords(spot)
    face(pos)
    local label, anim = spot.label or spotType.label, spotType.anim
    if style == 'rummage' then
        label = 'Rummaging'
    elseif style == 'smash' then
        label, anim = 'Smashing the case', { dict = 'missheist_jewel', clip = 'smash_case' }
        smashEffects(pos + vector3(0.0, 0.0, spot.tz or 0.5))
    elseif style == 'stash' then
        label = 'Prying it loose'
    end
    local done = progress(label, time, anim)
    if not done or not Inside then
        busy = false
        return
    end
    local passed = true
    if style == 'careful' and Inside.mode == 'stealth' and ownerHome() then
        passed = lib.skillCheck({ 'easy' }, { 'e' })
    end
    fingerprint(pos)
    local found, given, dropped, broken, notes = lib.callback.await('zro-crimes:hr:searchFinish', false, index, passed)
    busy = false
    if not found then
        if given then notify(given, 'error') end
        return
    end
    if style == 'stash' then Inside.stashTaken = true else spot.searched = true end
    local parts = {}
    local text = lootText(given)
    if text then parts[#parts + 1] = 'Found ' .. text .. (dropped and '. Some of it fell on the floor' or '') end
    if broken and #broken > 0 then
        local names = {}
        for i, item in ipairs(broken) do names[i] = itemLabel(item) end
        parts[#parts + 1] = ('Broke the %s rummaging'):format(table.concat(names, ' and '))
    end
    if notes and #notes > 0 then parts[#parts + 1] = 'Also found ' .. table.concat(notes, ', ') end
    if #parts > 0 then
        notify(table.concat(parts, '. ') .. '.', text and 'success' or 'primary')
    elseif dropped then
        notify("Your pockets are full. It's on the floor.", 'error')
    else
        notify('Nothing worth taking.', 'primary')
    end
end

local function unhide(silent)
    if not hidden then return end
    hidden = nil
    local ped = PlayerPedId()
    SetEntityVisible(ped, true, false)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)
    lib.hideTextUI()
    if not silent then lib.callback.await('zro-crimes:hr:hide', false, nil, false) end
end

local function hide(index)
    if busy or not Inside or hidden then return end
    busy = true
    local ok, err = lib.callback.await('zro-crimes:hr:hide', false, index, true)
    busy = false
    if not ok then return notify(err or 'Nowhere to hide.', 'error') end
    local ped = PlayerPedId()
    hidden = { index = index }
    SetEntityVisible(ped, false, false)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    lib.showTextUI('[E] Come out', { icon = 'user-secret' })
    local state = Inside
    CreateThread(function()
        while hidden and Inside == state do
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 44, true)
            if IsControlJustPressed(0, 38) then
                unhide()
                break
            end
            Wait(0)
        end
    end)
end

local function zipOwner()
    if busy or not Inside then return end
    busy = true
    local done = progress('Zip-tying them', HR.Owner.zipTime, { dict = 'mp_arresting', clip = 'a_uncuff' })
    if done then
        local ok, err = lib.callback.await('zro-crimes:hr:zip', false)
        if not ok and err then notify(err, 'error') end
    end
    busy = false
end

---------------------------------------------------------------------------------------------------
-- The alarm panel
---------------------------------------------------------------------------------------------------

local function codeFor(houseId)
    for _, slot in pairs(exports.ox_inventory:Search('slots', HR.Alarm.codeItem) or {}) do
        if slot.metadata and slot.metadata.houseId == houseId then return slot.metadata.code end
    end
end

local function panelCode()
    if busy or not Inside then return end
    local known = codeFor(Inside.house and Inside.house.id)
    local input = lib.inputDialog('Alarm keypad', {
        { type = 'input', label = 'Code', placeholder = '0000', default = known, required = true, min = 4, max = 4 },
    })
    if not input or not Inside then return end
    busy = true
    local ok, err = lib.callback.await('zro-crimes:hr:alarm', false, 'code', tostring(input[1] or ''))
    busy = false
    if not ok and err then notify(err, 'error') end
end

local function panelSkill(method, checks)
    if busy or not Inside then return end
    busy = true
    local label = method == 'loop' and 'Patching into the cameras' or method == 'bypass' and 'Hooking up the bypass kit' or 'Opening the panel'
    local done = progress(label, 2500, { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle' })
    if done and Inside then
        local passed = lib.skillCheck(checks or { 'medium' }, { 'w', 'a', 's', 'd' })
        local ok, err = lib.callback.await('zro-crimes:hr:alarm', false, method, passed)
        if not ok and err then notify(err, 'error') end
    end
    busy = false
end

local function camerasLive()
    if not Inside or Inside.dark or type(Inside.cameras) ~= 'table' then return false end
    for _, state in ipairs(Inside.cameras) do
        if state == 'live' then return true end
    end
    return false
end
C.camerasLive = camerasLive

local function usePanel()
    if busy or not Inside then return end
    local info = lib.callback.await('zro-crimes:hr:panel', false)
    if not info then return end
    local armed = info.alarm == 'armed'
    local options = {
        {
            title = 'Punch in the code', icon = 'keyboard',
            description = info.hasCode and 'You have it written down.' or "You don't have the code. Guess wrong and it's a silent alarm.",
            disabled = not armed,
            onSelect = function() CreateThread(panelCode) end,
        },
        {
            title = 'Bypass kit', icon = 'microchip',
            description = info.bypass and ('%d checks (better with Hacking)'):format(#info.bypassChecks) or 'You need an alarm bypass kit.',
            disabled = not (armed and info.bypass),
            onSelect = function() CreateThread(function() panelSkill('bypass', info.bypassChecks) end) end,
        },
        {
            title = 'Screwdriver', icon = 'screwdriver',
            description = info.screwdriver and ('%d checks, the hard way'):format(#info.screwChecks) or 'You need a screwdriver set.',
            disabled = not (armed and info.screwdriver),
            onSelect = function() CreateThread(function() panelSkill('screwdriver', info.screwChecks) end) end,
        },
    }
    if info.cameras then
        options[#options + 1] = {
            title = 'Loop the cameras', icon = 'video',
            description = info.canLoop and 'Feed them old footage.' or ('Needs Hacking level %d.'):format(info.loopLevel),
            disabled = not info.canLoop,
            onSelect = function() CreateThread(function() panelSkill('loop', info.loopChecks) end) end,
        }
    end
    lib.registerContext({ id = 'hr_panel', title = armed and 'Alarm panel: armed' or 'Alarm panel', options = options })
    lib.showContext('hr_panel')
end

local function leaveHouse(how)
    if busy or not Inside then return end
    if hidden then unhide() end
    busy = true
    local ok, door = lib.callback.await('zro-crimes:hr:exit', false, how)
    busy = false
    if ok then teardown(door) end
end

---------------------------------------------------------------------------------------------------
-- State from the server
---------------------------------------------------------------------------------------------------

local function markSearched(index)
    local spot = Inside and Inside.spots[index]
    if not spot then return end
    spot.searched = true
    if spot.take and spot.obj and DoesEntityExist(spot.obj) then
        DeleteEntity(spot.obj)
        spot.obj = nil
    end
    if spot.take then hideSpot(spot) end
end

-- spots that turn up during the job (wall safes): index 1000 + n
local function syncExtra(list)
    if not Inside then return end
    for i, extra in ipairs(list or {}) do
        local mine = Inside.extra[i]
        if not mine then
            mine = { type = extra.type, x = extra.x, y = extra.y, z = extra.z, h = extra.h, tz = extra.tz, label = extra.label, wall = extra.wall }
            Inside.extra[i] = mine
            local options = HR.SpotTypes[mine.type] and HR.SpotTypes[mine.type].safe and C.safeOptions and C.safeOptions(1000 + i, mine)
            if options then addInsideZone(spotCoords(mine) + vector3(0.0, 0.0, mine.tz or 0.0), options) end
        end
        mine.searched = extra.searched
    end
end

local function applyView(view)
    if not Inside or not view then return end
    Inside.view = view
    Inside.mode = view.mode
    Inside.scene = view.scene == true
    Inside.alarm = view.alarm
    Inside.owner = view.owner
    Inside.ownerNet = view.ownerNet
    Inside.ownerTarget = view.ownerTarget
    Inside.ownerHome = view.ownerHome or Inside.ownerHome
    Inside.bedAnim = view.bedAnim
    Inside.hasBed = view.hasBed
    Inside.investigate = view.investigate
    Inside.controller = view.controller
    Inside.noise = view.noise or Inside.noise
    Inside.alarmEnds = view.alarm == 'armed' and (GetGameTimer() + (view.alarmLeft or 0) * 1000) or nil
    Inside.sceneEnds = view.left and (GetGameTimer() + view.left * 1000) or Inside.sceneEnds
    Inside.dark = view.dark == true
    Inside.silent = view.silent == true
    Inside.stash = view.stash
    Inside.stashTaken = view.stashTaken == true
    Inside.cameras = view.cameras
    Inside.dog = view.dog
    Inside.safes = view.safes
    Inside.onCamera = view.onCamera == true
    for i, spot in ipairs(view.spots or {}) do
        local mine = Inside.spots[i]
        if mine and spot.searched and not mine.searched then markSearched(i) end
    end
    syncExtra(view.extra)
    setDark(Inside.dark and not Inside.scene)
    C.emit('view', Inside, view)
end

---------------------------------------------------------------------------------------------------
-- HUD, noise, the owner
---------------------------------------------------------------------------------------------------

local function drawText(text, x, y, scale, r, g, b, a)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, a)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

local function drawText3D(pos, text, scale)
    local onScreen, sx, sy = World3dToScreen2d(pos.x, pos.y, pos.z)
    if not onScreen then return end
    SetTextFont(4)
    SetTextScale(scale or 0.32, scale or 0.32)
    SetTextColour(235, 235, 240, 215)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end
C.drawText3D = drawText3D

local function clock(ms)
    local s = math.max(0, math.ceil(ms / 1000))
    return ('%d:%02d'):format(math.floor(s / 60), s % 60)
end

local OwnerText = {
    asleep = 'SOMEONE IS ASLEEP', sitting = "THEY'RE SITTING UP", awake = 'SOMEONE IS HOME',
    investigating = 'THEY HEARD SOMETHING', arriving = "THEY'RE HOME", held = 'HANDS UP', tied = 'TIED UP',
}

-- owner states that noise can still change (tied up, held, fled: the meter means nothing)
local Reacts = { asleep = true, sitting = true, awake = true, investigating = true, arriving = true }

local function hudThread()
    local state = Inside
    CreateThread(function()
        local nextBeep, siren = 0, false
        while Inside == state do
            local y = 0.885
            local now = GetGameTimer()

            if Inside.scene then
                drawText(('CRIME SCENE  %s'):format(clock((Inside.sceneEnds or now) - now)), 0.5, y - 0.045, 0.38, 120, 170, 255, 255)
                for _, spot in ipairs(Inside.spots) do
                    if spot.searched then drawText3D(spotCoords(spot) + vector3(0.0, 0.0, (spot.tz or 0.0) + 0.25), 'Searched', 0.3) end
                end
            else
                if Inside.alarmEnds then
                    drawText(('ALARM  %s'):format(clock(Inside.alarmEnds - now)), 0.5, y - 0.07, 0.42, 255, 77, 87, 255)
                    if now >= nextBeep then
                        nextBeep = now + 1000
                        PlaySoundFrontend(-1, HR.Alarm.beep.name, HR.Alarm.beep.set, true)
                    end
                elseif Inside.alarm == 'triggered' and now >= nextBeep then
                    -- the siren: two tones, over and over, until you're out
                    nextBeep = now + 450
                    siren = not siren
                    PlaySoundFrontend(-1, siren and 'Beep_Red' or 'Beep_Green', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
                end
                local text = OwnerText[Inside.owner]
                if text and Inside.mode == 'stealth' and Reacts[Inside.owner] then
                    local pct = math.min(1.0, (Inside.noise or 0) / HR.Noise.max)
                    local w = 0.12
                    DrawRect(0.5, y, w, 0.006, 20, 20, 24, 170)
                    if pct > 0 then
                        local r, g, b = 255, 255, 255
                        if pct > 0.7 then r, g, b = 255, 77, 87 elseif pct > 0.4 then r, g, b = 255, 190, 90 end
                        DrawRect(0.5 - w / 2 + (w * pct) / 2, y, w * pct, 0.006, r, g, b, 230)
                    end
                    drawText(text, 0.5, y - 0.03, 0.3, 230, 230, 235, 200)
                elseif text then
                    drawText(text, 0.5, y - 0.03, 0.3, 230, 230, 235, 200)
                end
                local tags = {}
                if hidden then tags[#tags + 1] = 'HIDDEN' end
                if Inside.dark then tags[#tags + 1] = 'POWER OUT' end
                if Inside.onCamera then tags[#tags + 1] = 'ON CAMERA' end
                if #tags > 0 then drawText(table.concat(tags, '   ·   '), 0.5, y + 0.012, 0.28, 200, 200, 210, 190) end

                if IsPedShooting(PlayerPedId()) then TriggerServerEvent('zro-crimes:hr:shot') end
            end
            Wait(0)
        end
    end)
end

local function noiseThread()
    local state = Inside
    CreateThread(function()
        local soft = perk('soft_steps') and HR.Noise.softSteps or 1.0
        local phantom = perk('phantom') and HR.Noise.phantom or 1.0
        while Inside == state do
            local total = 0
            for _ = 1, 4 do
                Wait(250)
                if Inside ~= state then return end
                local ped = PlayerPedId()
                local n = 0
                if IsPedJumping(ped) then n = HR.Noise.jump
                elseif crouched(ped) then n = HR.Noise.crouch
                elseif IsPedSprinting(ped) then n = HR.Noise.sprint
                elseif IsPedRunning(ped) then n = HR.Noise.run
                elseif IsPedWalking(ped) then n = HR.Noise.walk end
                total = total + n / 4
            end
            if not hidden and ownerHome() and Inside.mode == 'stealth' and total > 0 then
                local mult = soft
                if Inside.owner == 'asleep' or Inside.owner == 'sitting' then mult = mult * phantom end
                TriggerServerEvent('zro-crimes:hr:noise', total * mult)
            end
        end
    end)
end

local Seeing = { awake = true, investigating = true, sitting = true, arriving = true }
local Holdable = { awake = true, investigating = true, sitting = true, arriving = true, fled = true, held = true }

local function isController()
    return Inside and Inside.controller == GetPlayerServerId(PlayerId())
end
C.isController = isController

local function homePos()
    local home = Inside and Inside.ownerHome
    if not home then return nil end
    local pos = Inside.origin + vector3(home.x, home.y, home.z)
    -- real interiors: a spot that misses the floor (inside a table, say) moves to the nearest walkable floor.
    -- not a bed: lying on it, off the floor, is the point
    local onBed = Inside.hasBed and (Inside.owner == 'asleep' or Inside.owner == 'sitting')
    if Inside.def.origin and not onBed then
        if Inside.homeFor ~= home then
            local found, safe = GetSafeCoordForPed(pos.x, pos.y, pos.z, true, 0)
            if found and #(safe - pos) < 4.0 then
                Inside.homeFor, Inside.homeSafe = home, safe + vector3(0.0, 0.0, 1.0)
            end
        end
        if Inside.homeFor == home then pos = Inside.homeSafe end
    end
    return pos, home.h or 0.0
end

-- real interiors have a navmesh; prop shells (built under the map) don't, so walk in a straight line there
local function walkTo(ped, pos, heading)
    if Inside and Inside.def.origin then
        TaskFollowNavMeshToCoord(ped, pos.x, pos.y, pos.z, 1.0, -1, 0.5, false, heading or 0.0)
    else
        TaskGoStraightToCoord(ped, pos.x, pos.y, pos.z, 1.0, -1, heading or 0.0, 0.5)
    end
end
C.walkTo = walkTo

-- what the owner ped does in each state (only the controller does this)
local function ownerTask(ped, state)
    local home, heading = homePos()
    SetBlockingOfNonTemporaryEvents(ped, state ~= 'hostile')
    SetPedFleeAttributes(ped, 0, false)
    if state == 'asleep' or state == 'sitting' then
        ClearPedTasksImmediately(ped)
        if home then
            SetEntityCoordsNoOffset(ped, home.x, home.y, home.z, false, false, false)
            SetEntityHeading(ped, heading)
        end
        FreezeEntityPosition(ped, true)
        if state == 'sitting' then
            playAnim(ped, HR.Owner.sitAnim)
        elseif Inside.hasBed then
            playAnim(ped, Inside.bedAnim or HR.Owner.sleepAnim)
        else
            TaskStartScenarioInPlace(ped, HR.Owner.sleepScenario, 0, true)
        end
    elseif state == 'awake' then
        FreezeEntityPosition(ped, false)
        ClearPedTasks(ped)
        if home and #(GetEntityCoords(ped) - home) > 1.5 then
            walkTo(ped, home, heading)
        else
            TaskStartScenarioInPlace(ped, pick(HR.Owner.awakeScenarios), 0, true)
        end
    elseif state == 'investigating' then
        FreezeEntityPosition(ped, false)
        ClearPedTasks(ped)
        local p = Inside.investigate
        if p then walkTo(ped, vector3(p.x, p.y, p.z)) end
    elseif state == 'arriving' then
        FreezeEntityPosition(ped, false)
        ClearPedTasks(ped)
        if home then walkTo(ped, home, heading) end
    elseif state == 'held' then
        FreezeEntityPosition(ped, false)
        ClearPedTasksImmediately(ped)
        TaskHandsUp(ped, -1, PlayerPedId(), -1, true)
    elseif state == 'tied' then
        ClearPedTasksImmediately(ped)
        playAnim(ped, { dict = 'random@arrests@busted', clip = 'idle_a' })
        FreezeEntityPosition(ped, true)
    elseif state == 'fled' then
        FreezeEntityPosition(ped, false)
        ClearPedTasksImmediately(ped)
        local target = Inside.ownerTarget and GetPlayerFromServerId(Inside.ownerTarget)
        local threat = target and target ~= -1 and GetPlayerPed(target) or PlayerPedId()
        TaskSmartFleePed(ped, threat, 50.0, -1, false, false)
    elseif state == 'hostile' then
        ClearPedTasksImmediately(ped)
        FreezeEntityPosition(ped, false)
        GiveWeaponToPed(ped, joaat(HR.Owner.weapon), 60, false, true)
        SetPedCombatAttributes(ped, 46, true)
        SetPedCombatAttributes(ped, 5, true)
        SetPedCombatMovement(ped, 1)
        local target = Inside.ownerTarget and GetPlayerFromServerId(Inside.ownerTarget)
        local targetPed = target and target ~= -1 and GetPlayerPed(target) or PlayerPedId()
        TaskCombatPed(ped, targetPed, 0, 16)
    end
end

-- once they get where they were walking to, they settle into something
local function ownerFollowUp(ped, state, settled)
    if settled[state] then return end
    if state ~= 'awake' and state ~= 'arriving' and state ~= 'investigating' then return end
    if GetEntitySpeed(ped) > 0.15 then return end
    if state == 'investigating' then
        local p = Inside.investigate
        if p and #(GetEntityCoords(ped) - vector3(p.x, p.y, p.z)) < 2.0 then
            TaskStartScenarioInPlace(ped, 'CODE_HUMAN_POLICE_INVESTIGATE', 0, true)
            settled[state] = true
        end
        return
    end
    local home = homePos()
    if not home or #(GetEntityCoords(ped) - home) < 1.6 then
        TaskStartScenarioInPlace(ped, pick(HR.Owner.awakeScenarios), 0, true)
        settled[state] = true
    end
end

local function ownerThread()
    local state = Inside
    CreateThread(function()
        local applied, appliedNet, settled = nil, nil, {}
        local lastController = nil
        local seenFor, reported = 0.0, false
        local lastHold = 0
        local zipNet = nil
        while Inside == state do
            local wait = 500
            local ownerState = Inside.owner
            local net = Inside.ownerNet
            if net and NetworkDoesNetworkIdExist(net) then
                local ped = NetworkGetEntityFromNetworkId(net)
                if ped ~= 0 and DoesEntityExist(ped) then
                    if zipNet ~= net then
                        if zipNet then exports.ox_target:removeEntity(zipNet, 'hr_zip') end
                        exports.ox_target:addEntity(net, {
                            {
                                name = 'hr_zip', label = 'Zip-tie them', icon = 'fas fa-link', distance = 2.0,
                                canInteract = function() return Inside and Inside.owner == 'held' and not busy and count(HR.Owner.zipItem) > 0 end,
                                onSelect = function() CreateThread(zipOwner) end,
                            },
                        })
                        zipNet = net
                    end
                    if appliedNet ~= net then applied, appliedNet = nil, net end
                    if Inside.controller ~= lastController then
                        lastController = Inside.controller
                        applied = nil -- a new controller re-applies the current state
                    end
                    if applied ~= ownerState then settled = {} end
                    if isController() then
                        if applied ~= ownerState then
                            if not NetworkHasControlOfEntity(ped) then NetworkRequestControlOfEntity(ped) end
                            if NetworkHasControlOfEntity(ped) then
                                ownerTask(ped, ownerState)
                                applied = ownerState
                            end
                        elseif NetworkHasControlOfEntity(ped) then
                            ownerFollowUp(ped, ownerState, settled)
                        end
                    else
                        applied = ownerState
                    end

                    -- an owner who's up and about sees you
                    if Seeing[ownerState] and not hidden then
                        wait = 100
                        local me = PlayerPedId()
                        local dist = #(GetEntityCoords(me) - GetEntityCoords(ped))
                        local range = HR.Sight.range * (crouched(me) and 0.5 or 1.0) * (Inside.dark and HR.Power.darkSight or 1.0)
                        local sees = dist <= HR.Sight.touch or (dist <= range and HasEntityClearLosToEntityInFront(ped, me))
                        seenFor = sees and (seenFor + 0.1) or math.max(0.0, seenFor - 0.05)
                        if seenFor >= HR.Sight.seconds and not reported then
                            reported = true
                            TriggerServerEvent('zro-crimes:hr:spotted')
                        end
                    elseif not Seeing[ownerState] then
                        seenFor, reported = 0.0, false
                    end

                    -- a gun on them: they freeze (and stay frozen a few seconds after you look away)
                    if Holdable[ownerState] then
                        wait = math.min(wait, 100)
                        local me = PlayerPedId()
                        if IsPlayerFreeAiming(PlayerId()) and IsPedArmed(me, 4) then
                            local aiming, target = GetEntityPlayerIsFreeAimingAt(PlayerId())
                            if aiming and target == ped and #(GetEntityCoords(me) - GetEntityCoords(ped)) <= HR.Owner.holdRange then
                                local now = GetGameTimer()
                                if now - lastHold > 1000 then
                                    lastHold = now
                                    TriggerServerEvent('zro-crimes:hr:hold')
                                end
                            end
                        end
                    end
                end
            end
            Wait(wait)
        end
        if zipNet then exports.ox_target:removeEntity(zipNet, 'hr_zip') end
    end)
end

---------------------------------------------------------------------------------------------------
-- Building the inside
---------------------------------------------------------------------------------------------------

local function spotOptions(i, spot)
    local spotType = HR.SpotTypes[spot.type]
    if not spotType then return nil end
    if spotType.safe then return C.safeOptions and C.safeOptions(i, spot) or nil end
    local options = {
        {
            name = 'hr_spot_' .. i, label = spot.label or spotType.label, icon = spotType.icon, distance = 1.8,
            canInteract = function() return canSearch() and not spot.searched end,
            onSelect = function() CreateThread(function() search(i, 'careful') end) end,
        },
    }
    if not spotType.noRummage then
        options[#options + 1] = {
            name = 'hr_rummage_' .. i, label = 'Rummage (fast, noisy)', icon = 'fas fa-hand', distance = 1.8,
            canInteract = function() return canSearch() and not spot.searched end,
            onSelect = function() CreateThread(function() search(i, 'rummage') end) end,
        }
    end
    if spot.type == 'jewelry' and HR.Display.tiers[Inside.tier] then
        options[#options + 1] = {
            name = 'hr_smash_' .. i, label = 'Smash the case (loud)', icon = 'fas fa-hammer', distance = 1.8,
            canInteract = function() return canSearch() and not spot.searched and meleeInHand() end,
            onSelect = function() CreateThread(function() search(i, 'smash') end) end,
        }
    end
    options[#options + 1] = {
        name = 'hr_stash_' .. i, label = HR.SpotTypes.stash.label, icon = HR.SpotTypes.stash.icon, distance = 1.8,
        canInteract = function() return canSearch() and Inside.stash == i and not Inside.stashTaken end,
        onSelect = function() CreateThread(function() search(i, 'stash') end) end,
    }
    if spotType.hide then
        options[#options + 1] = {
            name = 'hr_hide_' .. i, label = spotType.hide, icon = 'fas fa-user-secret', distance = 1.8,
            canInteract = function() return Inside and not busy and not hidden and not Inside.scene end,
            onSelect = function() CreateThread(function() hide(i) end) end,
        }
    end
    return options
end

buildInside = function(view)
    local shellDef = HR.Shells[view.shell]
    if not shellDef then return notify('This house is broken. Tell staff.', 'error') end
    Inside = {
        house = Houses[view.house],
        tier = view.tier,
        shell = view.shell,
        def = shellDef,
        origin = vector3(view.origin.x, view.origin.y, view.origin.z),
        spots = {},
        extra = {},
        zones = {},
        noise = view.noise or 0,
    }
    for i, spot in ipairs(view.spots or {}) do
        Inside.spots[i] = {
            type = spot.type, x = spot.x, y = spot.y, z = spot.z, h = spot.h,
            prop = spot.prop, take = spot.take, label = spot.label, tz = spot.tz, hide = spot.hide, ground = spot.ground,
            searched = spot.searched,
        }
    end

    local interiors = exports['zro-interiors']
    local ok, result
    if shellDef.origin then
        ok, result = pcall(teleportInto, shellDef)
    else
        ok, result = pcall(function() return interiors[shellDef.export](interiors, Inside.origin) end)
    end
    if not ok or type(result) ~= 'table' then
        print(('^1[zro-crimes:houses] could not build shell %s: %s^7'):format(view.shell, tostring(result)))
        Inside = nil
        DoScreenFadeIn(500)
        return notify("Couldn't get in. Tell staff.", 'error')
    end
    Inside.objects = result[1]
    if not shellDef.origin then
        TriggerEvent('zro-weather:client:DisableSync') -- shells are props: it would rain indoors
        Inside.weatherOff = true
    end
    local inside = Inside
    for _, spot in ipairs(inside.spots) do
        if spot.prop and not (spot.take and spot.searched) and loadModel(spot.prop) then
            if Inside ~= inside then return end -- kicked out while the models loaded
            local pos = inside.origin + vector3(spot.x, spot.y, spot.z)
            spot.obj = CreateObject(joaat(spot.prop), pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(spot.obj, spot.h or 0.0)
            if spot.ground then PlaceObjectOnGroundProperly(spot.obj) end
            FreezeEntityPosition(spot.obj, true)
            SetModelAsNoLongerNeeded(joaat(spot.prop))
        end
        if spot.take and spot.searched then hideSpot(spot) end
    end
    if Inside ~= inside then return end
    local exit = result[2] and result[2].exit
    Inside.exit = exit and (Inside.origin + vector3(exit.x, exit.y, exit.z)) or Inside.origin

    applyView(view)

    addInsideZone(Inside.exit, {
        { name = 'hr_leave', label = 'Leave', icon = 'fas fa-door-open', distance = 2.0, canInteract = function() return not busy end, onSelect = function() CreateThread(leaveHouse) end },
    }, 1.2)

    if not Inside.scene then
        if view.back then
            addInsideZone(Inside.origin + vector3(view.back.x, view.back.y, view.back.z), {
                { name = 'hr_back', label = 'Leave through the back', icon = 'fas fa-person-walking-arrow-right', distance = 2.0, canInteract = function() return not busy end, onSelect = function() CreateThread(function() leaveHouse('back') end) end },
            }, 1.2)
        end

        for i, spot in ipairs(Inside.spots) do
            local options = spotOptions(i, spot)
            if options then addInsideZone(spotCoords(spot) + vector3(0.0, 0.0, spot.tz or 0.0), options) end
        end

        local shell = Shells[Inside.shell] or {}
        if shell.bed then
            addInsideZone(Inside.origin + vector3(shell.bed.x, shell.bed.y, shell.bed.z), {
                {
                    name = 'hr_hidebed', label = 'Hide under the bed', icon = 'fas fa-bed', distance = 2.0,
                    canInteract = function() return Inside and not busy and not hidden and Inside.owner ~= 'asleep' and Inside.owner ~= 'sitting' end,
                    onSelect = function() CreateThread(function() hide('bed') end) end,
                },
            }, 1.0)
        end

        local panel = view.panel and (Inside.origin + vector3(view.panel.x, view.panel.y, view.panel.z)) or Inside.exit + vector3(0.6, 0.0, 0.0)
        addInsideZone(panel, {
            {
                name = 'hr_alarm', label = 'Alarm panel', icon = 'fas fa-bell-slash', distance = 2.0,
                canInteract = function() return Inside and not busy and (Inside.alarm == 'armed' or camerasLive()) end,
                onSelect = function() CreateThread(usePanel) end,
            },
        }, 1.0)
    end

    clearHouseBlip()
    if Inside.scene then
        notify('Crime scene. Look for prints and the forced lock.', 'primary')
    else
        if Inside.alarm == 'armed' then notify(('The keypad is beeping. %ds to shut it off.'):format(view.alarmLeft or HR.Alarm.time), 'error') end
        if Inside.owner == 'asleep' then notify("Someone's asleep in here. Keep it quiet.", 'error')
        elseif Inside.owner == 'awake' then notify("Someone's home. Stay out of sight.", 'error') end
        if Inside.dark then notify("It's pitch black in here.", 'primary') end
    end

    hudThread()
    if not Inside.scene then
        noiseThread()
        ownerThread()
    end
    local state = Inside
    cullThread(shellDef, function() return Inside == state end)
    C.emit('build', Inside)

    -- water over a prop shell (houses by the sea or a canal): tell the server, it drops the house
    if not shellDef.origin then
        CreateThread(function()
            while Inside == state do
                if IsEntityInWater(PlayerPedId()) then
                    TriggerServerEvent('zro-crimes:hr:wet')
                    return
                end
                Wait(1000)
            end
        end)
    end
end

teardown = function(door)
    if not Inside then return end
    local state = Inside
    unhide(true)
    C.emit('teardown', state)
    Inside = nil
    fadeOut()
    setDark(false)
    for _, id in ipairs(state.zones) do exports.ox_target:removeZone(id) end
    for _, obj in pairs(state.objects or {}) do
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end
    for _, spot in ipairs(state.spots or {}) do
        if spot.obj and DoesEntityExist(spot.obj) then DeleteEntity(spot.obj) end
    end
    unhideSpots(state.spots)
    if state.weatherOff then TriggerEvent('zro-weather:client:EnableSync') end
    -- a carried TV was made inside the house's routing bucket: drop it, the carry loop makes a new one outside
    if carry then
        if carry.prop and DoesEntityExist(carry.prop) then DeleteEntity(carry.prop) end
        carry = nil
    end
    if door then
        local ped = PlayerPedId()
        RequestCollisionAtCoord(door.x, door.y, door.z)
        FreezeEntityPosition(ped, true)
        SetEntityCoords(ped, door.x, door.y, door.z, false, false, false, false)
        if door.w then SetEntityHeading(ped, (door.w + 180.0) % 360.0) end
        local timeout = GetGameTimer() + 3000
        while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < timeout do Wait(50) end
        -- imported doors are roughly at ped height, give or take a metre: put us just above the actual step
        local found, ground = GetGroundZFor_3dCoord(door.x, door.y, door.z + 1.0, false)
        if found and math.abs(ground - door.z) < 3.0 then
            SetEntityCoords(ped, door.x, door.y, ground + 1.0, false, false, false, false)
        end
        FreezeEntityPosition(ped, false)
    end
    Wait(300)
    DoScreenFadeIn(600)
end

---------------------------------------------------------------------------------------------------
-- Server events
---------------------------------------------------------------------------------------------------

RegisterNetEvent('zro-crimes:hr:data', function(houses, shells)
    Houses, Shells = {}, shells or {}
    for id, house in pairs(houses or {}) do Houses[tonumber(id) or house.id] = house end
    buildDoorZones()
    if Lead then setLead(Lead) end
end)

RegisterNetEvent('zro-crimes:hr:lead', function(lead) setLead(lead) end)

RegisterNetEvent('zro-crimes:hr:open', function(houseId, open)
    Open[houseId] = open or nil
    syncDoorZones()
end)

RegisterNetEvent('zro-crimes:hr:scene', function(houseId, open, door)
    Scenes[houseId] = open and (door or true) or nil
    syncDoorZones()
end)

RegisterNetEvent('zro-crimes:hr:state', function(view) applyView(view) end)

RegisterNetEvent('zro-crimes:hr:searched', function(index, stash)
    if not Inside then return end
    if stash then
        Inside.stashTaken = true
    else
        markSearched(index)
    end
end)

RegisterNetEvent('zro-crimes:hr:noiseLevel', function(noise)
    if Inside then Inside.noise = noise end
end)

RegisterNetEvent('zro-crimes:hr:notify', function(text, kind) notify(text, kind) end)

RegisterNetEvent('zro-crimes:hr:kicked', function(door)
    if Inside then teardown(door) end
end)

RegisterNetEvent('zro-crimes:hr:sound', function(kind)
    if kind == 'alarm' then
        CreateThread(function()
            for _ = 1, 6 do
                PlaySoundFrontend(-1, HR.Alarm.beep.name, HR.Alarm.beep.set, true)
                Wait(220)
            end
        end)
    elseif kind == 'home' then
        PlaySoundFrontend(-1, '5_SEC_WARNING', 'HUD_MINI_GAME_SOUNDSET', true)
    elseif kind == 'camera' then
        PlaySoundFrontend(-1, 'Beep_Red', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
    end
end)

RegisterNetEvent('zro-crimes:hr:spark', function(pos)
    RequestNamedPtfxAsset('core')
    local timeout = GetGameTimer() + 1000
    while not HasNamedPtfxAssetLoaded('core') and GetGameTimer() < timeout do Wait(10) end
    UseParticleFxAssetNextCall('core')
    StartParticleFxNonLoopedAtCoord('ent_brk_sparking_wires', pos.x, pos.y, pos.z + 0.6, 0.0, 0.0, 0.0, 1.5, false, false, false)
    ApplyDamageToPed(PlayerPedId(), 8, false)
end)

---------------------------------------------------------------------------------------------------
-- Big items: carried in both hands (Pack Mule: at a jog)
---------------------------------------------------------------------------------------------------

local function dropCarry()
    if not carry then return end
    if carry.prop and DoesEntityExist(carry.prop) then DeleteEntity(carry.prop) end
    StopAnimTask(PlayerPedId(), 'anim@heists@box_carry@', 'idle', 1.0)
    carry = nil
end

local function startCarry(item)
    local def = HR.BigItems[item]
    local ped = PlayerPedId()
    carry = { item = item }
    if def and loadModel(def.prop) then
        local pos = GetEntityCoords(ped)
        carry.prop = CreateObject(joaat(def.prop), pos.x, pos.y, pos.z, true, true, false)
        SetEntityCollision(carry.prop, false, false)
        AttachEntityToEntity(carry.prop, ped, GetPedBoneIndex(ped, def.bone), def.offset.x, def.offset.y, def.offset.z, def.rot.x, def.rot.y, def.rot.z, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(joaat(def.prop))
    end
    local maxBlend = perk('pack_mule') and 2.0 or 1.0
    CreateThread(function()
        while carry and carry.item == item do
            local p = PlayerPedId()
            DisableControlAction(0, 21, true) -- sprint
            DisableControlAction(0, 22, true) -- jump
            DisableControlAction(0, 23, true) -- enter vehicle
            DisableControlAction(0, 24, true) -- attack
            DisableControlAction(0, 25, true) -- aim
            DisableControlAction(0, 37, true) -- weapon wheel
            SetPedMaxMoveBlendRatio(p, maxBlend)
            if not IsEntityPlayingAnim(p, 'anim@heists@box_carry@', 'idle', 3) and not IsPedRagdoll(p) and loadDict('anim@heists@box_carry@') then
                TaskPlayAnim(p, 'anim@heists@box_carry@', 'idle', 4.0, 4.0, -1, 49, 0, false, false, false)
            end
            Wait(0)
        end
    end)
end

CreateThread(function()
    while true do
        Wait(750)
        local holding
        if LocalPlayer.state.isLoggedIn and not IsPedInAnyVehicle(PlayerPedId(), false) then
            for item in pairs(HR.BigItems) do
                if count(item) > 0 then
                    holding = item
                    break
                end
            end
        end
        if holding ~= (carry and carry.item) then
            dropCarry()
            if holding then startCarry(holding) end
        end
    end
end)

---------------------------------------------------------------------------------------------------
-- Dee
---------------------------------------------------------------------------------------------------

local function explain(entity)
    for i, line in ipairs(HR.Lines.explain) do
        if ask(entity, line, { i == #HR.Lines.explain and 'Got it.' or 'Go on.' }) ~= 1 then return false end
    end
    return true
end

local function askForWork(entity, info)
    if info.lead then
        ask(entity, fill(HR.Lines.haveLead, { street = info.lead.label }), { 'Right.' })
        return
    end
    if info.cooldown and info.cooldown > 0 then
        ask(entity, fill(HR.Lines.cooldown, { time = timeText(info.cooldown) }), { 'Fine.' })
        return
    end
    local options, keys = {}, {}
    for _, tier in ipairs(info.tiers) do
        options[#options + 1] = tier.unlocked and ('%s. %s'):format(tier.label, tier.blurb) or ('%s (Burglary %d)'):format(tier.label, tier.level)
        keys[#keys + 1] = tier
    end
    options[#options + 1] = 'Never mind.'
    local choice = ask(entity, HR.Lines.tierAsk, options)
    local tier = type(choice) == 'number' and keys[choice]
    if not tier then return end
    if not tier.unlocked then
        ask(entity, HR.Lines.locked, { 'Fine.' })
        return
    end

    -- the kind of lead (more open up as Dee trusts you)
    local types = lib.callback.await('zro-crimes:hr:leadTypes', false, tier.key) or {}
    local typeOptions, typeKeys = {}, {}
    for _, t in ipairs(types) do
        local price = t.price and (' ($%d up front)'):format(t.price) or ''
        typeOptions[#typeOptions + 1] = t.unlocked and ('%s%s. %s'):format(t.label, price, t.text) or ('%s (Dee needs to trust you more)'):format(t.label)
        typeKeys[#typeKeys + 1] = t
    end
    typeOptions[#typeOptions + 1] = 'Never mind.'
    choice = ask(entity, HR.Lines.typeAsk, typeOptions)
    local ltype = type(choice) == 'number' and typeKeys[choice]
    if not ltype then return end
    if not ltype.unlocked then
        ask(entity, "I don't hand those out to just anyone. Do a few clean jobs first.", { 'Fine.' })
        return
    end

    local ok, result, extra = lib.callback.await('zro-crimes:hr:requestLead', false, tier.key, ltype.key)
    if ok then
        setLead(result)
        extra = type(extra) == 'table' and extra or {}
        if extra.collector then
            ask(entity, fill(HR.Lines.leadCollector, { street = result.label, item = extra.collector }), { 'On it.' })
        elseif extra.code == 'paid' then
            ask(entity, fill(HR.Lines.leadInsider, { street = result.label }), { 'On it.' })
        else
            ask(entity, fill(HR.Lines.lead, { street = result.label }), { 'On it.' })
            if extra.code == 'free' then ask(entity, HR.Lines.insiderFree, { 'Thanks.' }) end
        end
    elseif result == 'haveLead' then
        ask(entity, fill(HR.Lines.haveLead, { street = extra or 'that place' }), { 'Right.' })
    elseif result == 'cooldown' then
        ask(entity, fill(HR.Lines.cooldown, { time = extra or 'a bit' }), { 'Fine.' })
    elseif result == 'locked' then
        ask(entity, HR.Lines.locked, { 'Fine.' })
    elseif result == 'police' then
        ask(entity, HR.Lines.police, { 'Fine.' })
    elseif result == 'poor' then
        ask(entity, fill(HR.Lines.poor, { price = extra or '?' }), { 'Fine.' })
    else
        ask(entity, HR.Lines.none, { 'Fine.' })
    end
end

local function talk(entity)
    if talking or busy then return end
    talking = true
    local okRun, err = pcall(function()
        local question = pick(HR.Lines.greet)
        while true do
            local info = lib.callback.await('zro-crimes:hr:talk', false)
            if not info then return end
            local greeting = question
            if info.title then greeting = ('%s  [%s]'):format(question, info.title) end
            local choice = ask(entity, greeting, { HR.Lines.ask, HR.Lines.sell, HR.Lines.tools, HR.Lines.other, HR.Lines.how, HR.Lines.leave })
            if choice == 1 then
                askForWork(entity, info)
                return
            elseif choice == 2 then
                if C.sellFlow then C.sellFlow(entity, 'dee', HR.Contact.name, HR.Lines) end
                return
            elseif choice == 3 then
                if C.toolsFlow then C.toolsFlow(entity) end
                return
            elseif choice == 4 then
                if C.otherFlow then C.otherFlow(entity, setLead) end
                return
            elseif choice == 5 then
                if not explain(entity) then return end
                question = 'So?'
            else
                return
            end
        end
    end)
    if not okRun then print(('^1[zro-crimes:houses] %s^7'):format(err)) end
    talking = false
end

function SpawnHouseRobberyPed()
    if contactSpawned then return end
    local c = HR.Contact
    local ok = exports['zro-peds']:CreateInteractionPed(c.id, c.model, c.coords, c.spawnDistance, {
        options = {
            {
                label = c.target.label,
                icon = c.target.icon,
                interactionLabel = c.name,
                action = function(entity) CreateThread(function() talk(entity) end) end,
            },
        },
        distance = 2.0,
    }, c.anim)
    contactSpawned = ok and true or false
    if not ok then print('^1[zro-crimes:houses] could not create the contact ped^7') end
end

---------------------------------------------------------------------------------------------------
-- Setup commands (the server checks permission; see the bottom of the config)
---------------------------------------------------------------------------------------------------

local function admin(action, data)
    local ok, msg = lib.callback.await('zro-crimes:hr:admin', false, action, data)
    notify(msg or (ok and 'Done.' or 'Failed.'), ok and 'success' or 'error')
    return ok
end

local function toggleHouseBlips()
    if debugBlips then
        for _, blip in ipairs(debugBlips) do RemoveBlip(blip) end
        debugBlips = nil
        return notify('House blips off.')
    end
    debugBlips = {}
    local colors = { 2, 5, 1 }
    for id, house in pairs(Houses) do
        local blip = AddBlipForCoord(house.door.x, house.door.y, house.door.z)
        SetBlipSprite(blip, 40)
        SetBlipColour(blip, house.skip and 4 or colors[house.tier] or 0)
        SetBlipScale(blip, 0.7)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(('#%d T%d %s%s'):format(id, house.tier, house.shell or '', house.skip and (' (' .. house.skip .. ')') or ''))
        EndTextCommandSetBlipName(blip)
        debugBlips[#debugBlips + 1] = blip
    end
    notify(('%d houses shown (green T1, yellow T2, red T3, grey skipped).'):format(#debugBlips))
end

-- the editor shows the spots' props too, so you see the room the way players will
local function refreshEditorProps()
    if not editing then return end
    for _, obj in ipairs(editing.props or {}) do
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end
    editing.props = {}
    local shell = Shells[editing.shell]
    for _, spot in ipairs(shell and shell.spots or {}) do
        if spot.prop and loadModel(spot.prop) and editing then
            local pos = editing.origin + vector3(spot.x, spot.y, spot.z)
            local obj = CreateObject(joaat(spot.prop), pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(obj, spot.h or 0.0)
            FreezeEntityPosition(obj, true)
            SetModelAsNoLongerNeeded(joaat(spot.prop))
            editing.props[#editing.props + 1] = obj
        end
    end
end

local function editorMarker(pos, label, r, g, b)
    DrawMarker(28, pos.x, pos.y, pos.z, 0, 0, 0, 0, 0, 0, 0.25, 0.25, 0.25, r, g, b, 160, false, false, 2, false, nil, nil, false)
    drawText3D(pos + vector3(0.0, 0.0, 0.35), label, 0.32)
end

local function editorThread()
    CreateThread(function()
        local seen
        while editing do
            local shell = Shells[editing.shell]
            if shell ~= seen then
                seen = shell
                refreshEditorProps() -- new data from the server (a spot was added or removed)
            end
            for i, spot in ipairs(shell and shell.spots or {}) do
                if not editing then break end
                editorMarker(editing.origin + vector3(spot.x, spot.y, spot.z + (spot.tz or 0.0)), ('%d %s%s'):format(i, spot.type, spot.label and (': ' .. spot.label) or ''), 255, 77, 87)
            end
            for _, key in ipairs({ 'bed', 'owner', 'panel', 'back', 'dog' }) do
                local spot = shell and shell[key]
                if spot and editing then editorMarker(editing.origin + vector3(spot.x, spot.y, spot.z), key, 90, 160, 255) end
            end
            for i, cam in ipairs(shell and shell.cameras or {}) do
                if editing then editorMarker(editing.origin + vector3(cam.x, cam.y, cam.z), 'camera ' .. i, 255, 200, 90) end
            end
            Wait(0)
        end
    end)
end

local function toggleShell(key)
    if editing then
        local state = editing
        editing = nil
        fadeOut()
        for _, obj in pairs(state.objects or {}) do
            if DoesEntityExist(obj) then DeleteEntity(obj) end
        end
        for _, obj in ipairs(state.props or {}) do
            if DoesEntityExist(obj) then DeleteEntity(obj) end
        end
        if state.weatherOff then TriggerEvent('zro-weather:client:EnableSync') end
        SetEntityCoords(PlayerPedId(), state.back.x, state.back.y, state.back.z, false, false, false, false)
        Wait(300)
        DoScreenFadeIn(500)
        return notify('Left the shell editor.')
    end
    if Inside then return notify('Not while robbing a house.', 'error') end
    local def = HR.Shells[key or '']
    if not def then
        local keys = {}
        for k in pairs(HR.Shells) do keys[#keys + 1] = k end
        table.sort(keys)
        return notify('Shells: ' .. table.concat(keys, ', '), 'error')
    end
    local back = GetEntityCoords(PlayerPedId())
    local origin = def.origin or vector3(back.x, back.y, back.z - 120.0)
    local interiors = exports['zro-interiors']
    local ok, result
    if def.origin then
        ok, result = pcall(teleportInto, def)
    else
        ok, result = pcall(function() return interiors[def.export](interiors, origin) end)
    end
    if not ok or type(result) ~= 'table' then
        DoScreenFadeIn(500)
        return notify('Could not build that shell.', 'error')
    end
    editing = { shell = key, origin = origin, objects = result[1], back = back }
    if not def.origin then
        TriggerEvent('zro-weather:client:DisableSync')
        editing.weatherOff = true
    end
    local state = editing
    cullThread(def, function() return editing == state end)
    editorThread()
    local n = Shells[key] and Shells[key].spots and #Shells[key].spots or 0
    notify(('Editing %s (%d spots). /hr_spot [type] where you stand, /hr_shell to leave.'):format(key, n))
end

RegisterNetEvent('zro-crimes:hr:adminCmd', function(action, args)
    args = args or {}
    if action == 'addhouse' then
        local pos = GetEntityCoords(PlayerPedId())
        admin('addhouse', { tier = tonumber(args[1]), shell = args[2], label = streetLabel(pos) })
    elseif action == 'setmail' or action == 'setwindow' or action == 'setfuse' or action == 'delhouse' then
        admin(action, {})
    elseif action == 'houses' then
        toggleHouseBlips()
    elseif action == 'shell' then
        toggleShell(args[1])
    elseif action == 'spot' or action == 'delspot' then
        if not editing then return notify('Go into a shell first: /hr_shell [shell]', 'error') end
        admin(action, { shell = editing.shell, origin = editing.origin, type = args[1] })
    elseif action == 'lead' then
        admin('lead', { house = tonumber(args[1]), type = args[2] })
    elseif action == 'reset' then
        admin('reset', { house = args[1] == 'all' and 'all' or tonumber(args[1]) })
    elseif action == 'coords' then
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        -- Your coords are your body's centre, about 1 m up. Give the ground instead, so a ped placed
        -- there stands on it rather than floating.
        local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z, false)
        local z = (found and pos.z - ground > 0.0 and pos.z - ground < 2.0) and ground or (pos.z - 1.0)
        local line = ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(pos.x, pos.y, z, GetEntityHeading(ped))
        print(line)
        lib.setClipboard(line)
        notify(line .. ' (copied)')
    end
end)

---------------------------------------------------------------------------------------------------
-- Start / stop
---------------------------------------------------------------------------------------------------

local function sync()
    local houses, shells, lead, open, scenes = lib.callback.await('zro-crimes:hr:sync', false)
    Houses, Shells = {}, shells or {}
    for id, house in pairs(houses or {}) do Houses[tonumber(id) or house.id] = house end
    Open, Scenes = {}, {}
    for _, id in ipairs(open or {}) do Open[id] = true end
    for _, scene in ipairs(scenes or {}) do Scenes[scene.id] = scene.door or true end
    buildDoorZones()
    setLead(lead)
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    CreateThread(sync)
end)

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do Wait(1000) end
    sync()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    clearMail()
    clearHouseBlip()
    clearDoorZones()
    dropCarry()
    setDark(false)
    if hidden then
        local ped = PlayerPedId()
        SetEntityVisible(ped, true, false)
        SetEntityCollision(ped, true, true)
        FreezeEntityPosition(ped, false)
        lib.hideTextUI()
    end
    if debugBlips then
        for _, blip in ipairs(debugBlips) do RemoveBlip(blip) end
    end
    local state = Inside or editing
    if state then
        if Inside then C.emit('teardown', Inside) end
        for _, obj in pairs(state.objects or {}) do
            if DoesEntityExist(obj) then DeleteEntity(obj) end
        end
        for _, spot in ipairs(state.spots or {}) do
            if spot.obj and DoesEntityExist(spot.obj) then DeleteEntity(spot.obj) end
        end
        for _, obj in ipairs(state.props or {}) do
            if DoesEntityExist(obj) then DeleteEntity(obj) end
        end
        if Inside then unhideSpots(Inside.spots) end
        if state.weatherOff then TriggerEvent('zro-weather:client:EnableSync') end
        local back = Inside and Inside.house and Inside.house.door or (editing and editing.back)
        if back then SetEntityCoords(PlayerPedId(), back.x, back.y, back.z, false, false, false, false) end
        DoScreenFadeIn(0)
    end
    if contactSpawned then exports['zro-peds']:DeleteInteractionPed(HR.Contact.id) end
end)
