--[[
    ZIRØ house robberies (server): guard dogs, cameras, casing with binoculars, the spare key under the mat.
    Loads after sv_houserobbery.lua and shares its HRS table. Config: shared/sh_houserobbery.lua
]]

local HR = Config.HouseRobbery
local S = HRS

---------------------------------------------------------------------------------------------------
-- Guard dogs
---------------------------------------------------------------------------------------------------

local function deleteDog(b)
    local dog = b.dog
    if dog and dog.entity and DoesEntityExist(dog.entity) then DeleteEntity(dog.entity) end
    b.dog = nil
end

local function spawnDog(b)
    local shell = S.Shells[b.shell] or {}
    local spot, offset = shell.dog, vector3(0.0, 0.0, 0.0)
    if not spot then
        spot = shell.owner or shell.bed
        offset = vector3(1.2, 0.8, 0.0) -- next to the owner, not on top of them
    end
    if not spot then return end
    local pos = b.origin + vector3(spot.x, spot.y, spot.z) + offset
    local ped = CreatePed(28, joaat(b.props.dog), pos.x, pos.y, pos.z, spot.h or 0.0, true, true)
    local timeout = GetGameTimer() + 3000
    while not DoesEntityExist(ped) and GetGameTimer() < timeout do Wait(25) end
    if not DoesEntityExist(ped) then
        S.warn('could not create the guard dog')
        return
    end
    SetEntityRoutingBucket(ped, b.bucket)
    SetEntityOrphanMode(ped, 2)
    b.dog = {
        entity = ped, net = NetworkGetNetworkIdFromEntity(ped), model = b.props.dog,
        big = b.props.dogBig == true, state = 'idle', since = os.time(),
    }
end

local function setDog(b, state, target)
    local dog = b.dog
    if not dog then return end
    dog.state = state
    dog.since = os.time()
    if target then dog.target = target end
    S.syncAll(b)
end

-- a client inside saw the dog notice them (in range and in sight long enough)
RegisterNetEvent('zro-crimes:hr:dogNotice', function()
    local src = source
    local b = S.insideOf(src)
    local dog = b and b.dog
    if not dog or dog.state ~= 'idle' or b.hidden[src] or not DoesEntityExist(dog.entity) then return end
    local pos = S.pedCoords(src)
    if not pos or #(pos - GetEntityCoords(dog.entity)) > HR.Dogs.range + 4.0 then return end
    dog.barkStart = os.time()
    setDog(b, 'barking', src)
    S.toInside(b, 'zro-crimes:hr:notify', dog.big and "The dog is going crazy. It's about to go for you." or "The dog won't stop yapping. The whole house can hear it.", 'error')
end)

RegisterNetEvent('zro-crimes:hr:dogDead', function()
    local src = source
    local b = S.insideOf(src)
    local dog = b and b.dog
    if not dog or dog.state == 'dead' then return end
    setDog(b, 'dead')
end)

lib.callback.register('zro-crimes:hr:treat', function(src)
    local b = S.insideOf(src)
    local dog = b and b.dog
    if not dog or not DoesEntityExist(dog.entity) then return false, 'No dog here.' end
    if dog.state == 'asleep' or dog.state == 'eating' or dog.state == 'dead' then return false, "It's not interested." end
    local pos = S.pedCoords(src)
    if not pos or #(pos - GetEntityCoords(dog.entity)) > HR.Dogs.treatRange + 1.5 then return false, 'Get closer.' end
    if S.count(src, HR.Dogs.treatItem) < 1 then return false, 'You need a dog treat.' end
    exports.ox_inventory:RemoveItem(src, HR.Dogs.treatItem, 1)
    local dogPos = GetEntityCoords(dog.entity)
    -- the treat lands between you and the dog
    local mid = dogPos + (pos - dogPos) * 0.35
    dog.treat = { x = mid.x, y = mid.y, z = mid.z }
    dog.sleepAt = os.time() + 6
    setDog(b, 'eating', src)
    S.addXP(src, HR.XP.dog, 'Put a dog to sleep')
    return true
end)

S.on('tick', function(b, now)
    local dog = b.dog
    if not dog then return end
    if dog.state ~= 'dead' and (not DoesEntityExist(dog.entity) or GetEntityHealth(dog.entity) <= 0) then
        setDog(b, 'dead')
        return
    end
    if dog.state == 'eating' and now >= (dog.sleepAt or 0) then
        setDog(b, 'asleep')
        return
    end
    if dog.state ~= 'barking' and dog.state ~= 'attack' then return end
    if next(b.inside) then S.addNoise(b, HR.Dogs.barkNoise, dog.target) end
    if dog.big and dog.state == 'barking' and now - dog.since >= HR.Dogs.biteAfter then
        setDog(b, 'attack')
    end
    -- nobody home to shut it up: a neighbour calls it in
    local quietOwner = b.ownerState == 'none' or b.ownerState == 'tied'
    if quietOwner and not dog.reported and now - (dog.barkStart or now) >= HR.Dogs.neighbourAfter then
        dog.reported = true
        S.dispatch(b.house, 'Neighbour reports a dog barking non-stop and someone moving around inside', 3, b)
        S.toInside(b, 'zro-crimes:hr:notify', 'Someone next door is yelling about the dog. Police are on the way.', 'error')
        S.goLoud(b, 'dog')
    end
end)

---------------------------------------------------------------------------------------------------
-- Cameras
---------------------------------------------------------------------------------------------------

-- camera i's position, when the shell has camera spots (/hr_spot camera); otherwise the client picks one
local function cameraWorld(b, i)
    local spots = (S.Shells[b.shell] or {}).cameras
    local spot = spots and spots[i]
    if spot then return b.origin + vector3(spot.x, spot.y, spot.z) end
end

function S.camerasLive(b)
    if b.power == false or not b.cameras then return false end
    for _, state in ipairs(b.cameras) do
        if state == 'live' then return true end
    end
    return false
end

function S.loopCameras(b)
    if not b.cameras or #b.cameras == 0 then return false, 'There are no cameras to loop.' end
    local any = false
    for i, state in ipairs(b.cameras) do
        if state == 'live' then
            b.cameras[i] = 'looped'
            any = true
        end
    end
    if not any then return false, 'None of the cameras are recording.' end
    return true
end

local FemaleModel = S.u32(joaat('mp_f_freemode_01'))

local function describe(src)
    local ped = GetPlayerPed(src)
    return S.u32(GetEntityModel(ped)) == FemaleModel and 'female' or 'male'
end

RegisterNetEvent('zro-crimes:hr:seen', function(i)
    local src = source
    local b = S.insideOf(src)
    i = tonumber(i)
    if not b or not i or not b.cameras or b.cameras[i] ~= 'live' or b.power == false then return end
    if b.hidden[src] or S.hasMask(src) or b.footage[src] then return end
    local cam, pos = cameraWorld(b, i), S.pedCoords(src)
    if cam and pos and #(cam - pos) > HR.Cameras.range + 3.0 then return end
    b.footage[src] = describe(src)
    b.footageCount = (b.footageCount or 0) + 1
    TriggerClientEvent('zro-crimes:hr:notify', src, 'A camera got a clear look at your face.', 'error')
    TriggerClientEvent('zro-crimes:hr:sound', src, 'camera')
end)

lib.callback.register('zro-crimes:hr:spray', function(src, i)
    local b = S.insideOf(src)
    i = tonumber(i)
    if not b or not i or not b.cameras or not b.cameras[i] then return false, 'Nothing to spray.' end
    if b.cameras[i] == 'sprayed' then return false, "It's already blind." end
    if S.count(src, HR.Cameras.sprayItem) < 1 then return false, 'You need a spray can.' end
    local cam, pos = cameraWorld(b, i), S.pedCoords(src)
    if cam and pos and #(cam - pos) > 4.5 then return false, 'Get closer.' end
    exports.ox_inventory:RemoveItem(src, HR.Cameras.sprayItem, 1)
    b.cameras[i] = 'sprayed'
    S.syncAll(b)
    return true
end)

---------------------------------------------------------------------------------------------------
-- Break-in hooks
---------------------------------------------------------------------------------------------------

S.on('create', function(b)
    b.footage, b.footageCount = {}, 0
    local n = b.props.cameras or 0
    if n > 0 then
        b.cameras = {}
        for i = 1, n do b.cameras[i] = 'live' end
    end
    if b.props.dog then spawnDog(b) end
end)

S.on('view', function(b, v, src)
    local dog = b.dog
    if dog then
        v.dog = { net = dog.net, state = dog.state, big = dog.big, target = dog.target, treat = dog.treat }
    end
    v.cameras = b.cameras
    v.onCamera = src and b.footage and b.footage[src] ~= nil or false
end)

S.on('close', function(b, why)
    deleteDog(b)
    if why == 'stop' or why == 'admin' or why == 'deleted' then return end
    -- unmasked footage nobody reported yet: the owner finds it later
    local count = b.footageCount or 0
    if count > (b.footageReported or 0) then
        local descs = {}
        for _, d in pairs(b.footage) do descs[#descs + 1] = d end
        local house = b.house
        SetTimeout(HR.Cameras.reportDelay * 1000, function()
            S.dispatch(house, ('Homeowner checked their cameras: %d unmasked burglar%s (%s)'):format(count, count == 1 and '' or 's', table.concat(descs, ', ')), 3)
        end)
    end
end)

---------------------------------------------------------------------------------------------------
-- Casing (binoculars)
---------------------------------------------------------------------------------------------------

local function cardText(card, lead)
    local p = lead.props
    if card == 'alarm' then
        if p.alarm then return 'Alarm sticker in the window: there is a keypad inside.' end
        return 'No alarm sticker. Probably no alarm.'
    elseif card == 'dog' then
        if p.dog then return p.dogBig and 'A big dog paces behind the glass.' or 'A small dog yaps at the window.' end
        return 'No sign of a dog.'
    elseif card == 'camera' then
        local n = p.cameras or 0
        if n > 0 then return ('%d camera%s inside, pointed at the doors.'):format(n, n == 1 and '' or 's') end
        return 'No cameras.'
    elseif card == 'key' then
        if p.key then return 'The doormat sits funny. A spare key under it?' end
        return 'Nothing under the mat or the plant pots.'
    elseif card == 'safe' then
        if p.safe then
            for _, spot in ipairs((S.Shells[p.shell] or {}).spots or {}) do
                if spot.type == 'safe' and spot.label then return ('Through the window: %s.'):format(spot.label:lower()) end
            end
            return 'There is a safe in there.'
        end
        return 'No safe that you can see.'
    elseif card == 'stash' then
        if p.stash then return 'They keep going back to one spot. Something is hidden in there.' end
        return 'Nothing hidden that you can tell.'
    end
end

-- who is home right now
local function liveText(lead)
    local minute = S.gameMinute()
    local early = lead.props.early and S.inWindow(minute, lead.props.early, lead.to)
    if S.inWindow(minute, lead.from, lead.to) and not early then return "Lights off, no car. Nobody's home right now.", false end
    if S.isNight(minute) then return "Dark, but there's a car outside. Someone's asleep in there.", true end
    return "Someone's moving around inside.", true
end

local CaseWait = {}

-- the lead a player can case for this house: their document's, or their own lead
local function leadFor(src, house)
    local _, meta = S.documentFor(src, house.id)
    local lead = meta and S.Leads[meta.leadId]
    if lead then return lead end
    local cid = S.citizenId(src)
    local own = cid and S.Leads[S.LeadOf[cid]]
    if own and own.house == house.id then return own end
end

lib.callback.register('zro-crimes:hr:case', function(src, houseId)
    local house = S.Houses[tonumber(houseId) or 0]
    if not house then return false, 'Nothing to see.' end
    local lead = leadFor(src, house)
    if not lead then return false, "You don't know what you're looking for." end
    if S.count(src, HR.Casing.item) < 1 then return false, 'You need binoculars.' end
    local pos = S.pedCoords(src)
    if not pos or #(pos - S.vec(house.door)) > HR.Casing.range + 10.0 then return false, 'Too far away.' end
    if S.Breakins[house.id] then return false, 'Too late for that now.' end
    local now = GetGameTimer()
    if (CaseWait[src] or 0) > now then return false end
    CaseWait[src] = now + math.floor(HR.Casing.hold * 800)

    local live, someoneHome = liveText(lead)
    local per = S.perk(src, 'keen_eye') and 2 or 1
    local found = {}
    for _, card in ipairs(HR.Casing.cards) do
        if #found >= per then break end
        if not lead.cards[card] then
            lead.cards[card] = cardText(card, lead)
            found[#found + 1] = lead.cards[card]
            -- awake owner, alarm in the house: sometimes you catch them punching in the code
            if card == 'alarm' and lead.props.alarm and someoneHome and not S.isNight(S.gameMinute())
                and math.random() < (HR.Casing.codeChance or 0.35) and S.giveCode(src, house, lead.props.code) then
                found[#found + 1] = 'You watched them punch in the alarm code. Wrote it down.'
            end
        end
    end
    if #found == 0 then return true, {}, live, true end
    S.addXP(src, HR.Casing.xp * math.min(#found, per), 'Cased a house')
    S.refreshDocument(src, lead)
    return true, found, live, false
end)

---------------------------------------------------------------------------------------------------
-- The spare key under the mat
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:mat', function(src, houseId)
    local house = S.Houses[tonumber(houseId) or 0]
    if not house then return false, 'Nothing here.' end
    if not S.near(src, S.vec(house.door), 3.0) then return false, 'Get closer.' end
    local _, meta = S.documentFor(src, house.id)
    local lead = meta and S.Leads[meta.leadId]
    if not lead then return false, "You don't know enough about this place." end
    if lead.matDone then return false, 'You already looked. Nothing else there.' end
    lead.matDone = true
    if not lead.props.key or lead.keyTaken then return false, 'Nothing under the mat. Nothing in the plant pots either.' end
    local metadata = {
        houseId = house.id,
        label = 'Spare key: ' .. house.label,
        description = ('Found under the mat at %s.'):format(house.label),
    }
    if not exports.ox_inventory:CanCarryItem(src, HR.Entry.keyItem, 1, metadata) then
        lead.matDone = nil
        return false, "You can't carry anything else."
    end
    exports.ox_inventory:AddItem(src, HR.Entry.keyItem, 1, metadata)
    lead.keyTaken = true
    return true
end)

AddEventHandler('playerDropped', function()
    CaseWait[source] = nil
end)
