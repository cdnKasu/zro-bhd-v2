--[[
    ZIRØ chop shop (server)
    Owns every list: who is on it, which cars are wanted, which parts are off which car,
    who is holding what, and what everybody gets paid in materials. Config: shared/sh_chop.lua
]]

local QBCore = exports['zro-core']:GetCoreObject()
local Chop = Config.Chop
local Slots = Chop.Slots

local Contracts = {}   -- [contract id] = contract
local Players = {}     -- [source] = contract id
local Burners = {}     -- [burner number] = contract id
local Tokens = {}      -- [token] = a part pulled off a car: carried (holder) or set down (netId)
local Carrying = {}    -- [source] = token
local Cooldowns = {}   -- [citizenid] = os.time() when the cooldown ends
local SpotsInUse = {}  -- [lead spot index] = contract id
local lastContract = 0
local lastToken = 0

local function log(...)
    if Config.Debug and Config.Debug.print then
        print('^5[zro-crimes:chop]^7', ...)
    end
end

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

local function hashOf(model)
    return GetHashKey(model) & 0xFFFFFFFF
end

local function modelOf(entity)
    return GetEntityModel(entity) & 0xFFFFFFFF
end

---------------------------------------------------------------------------------------------------
-- Players
---------------------------------------------------------------------------------------------------

local function citizenId(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.citizenid
end

local function pedCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function near(src, coords, range)
    local pos = pedCoords(src)
    return pos ~= nil and #(pos - coords) <= range
end

local function notify(src, text, kind)
    QBCore.Functions.Notify(src, text, kind or 'primary', 6000)
end

local function getRep(cid)
    return GetResourceKvpInt(('chop:rep:%s'):format(cid)) or 0
end

local function addRep(cid, amount)
    SetResourceKvpInt(('chop:rep:%s'):format(cid), getRep(cid) + amount)
end

local function cooldownLeft(cid)
    local ends = cid and Cooldowns[cid]
    if not ends then return 0 end
    return math.max(0, ends - os.time())
end

---------------------------------------------------------------------------------------------------
-- lb-phone
---------------------------------------------------------------------------------------------------

local function phoneReady()
    return GetResourceState('lb-phone') == 'started'
end

local function phoneNumber(src)
    if not phoneReady() then return nil end
    local ok, number = pcall(function() return exports['lb-phone']:GetEquippedPhoneNumber(src) end)
    if ok and number then return tostring(number) end
end

local function sourceFromNumber(number)
    if not phoneReady() then return nil end
    local ok, src = pcall(function() return exports['lb-phone']:GetSourceFromNumber(number) end)
    if ok and src then return tonumber(src) end
end

local function replyDelay()
    return math.random(Chop.Phone.replyDelay[1], Chop.Phone.replyDelay[2])
end

local function textNumber(burner, number, message)
    if not number or not phoneReady() then return end
    local ok, err = pcall(function() exports['lb-phone']:SendMessage(burner, number, message) end)
    if not ok then log('could not text', number, err) end
end

local function text(contract, src, message, delay)
    local burner = contract.burner
    SetTimeout(delay or 0, function()
        textNumber(burner, phoneNumber(src), message)
    end)
end

local function pin(contract, src, coords, delay)
    local burner = contract.burner
    SetTimeout(delay or 0, function()
        local number = phoneNumber(src)
        if not number then return end
        local ok, err = pcall(function() exports['lb-phone']:SendCoords(burner, number, vector2(coords.x, coords.y)) end)
        if not ok then log('could not send a location to', number, err) end
    end)
end

local function textCrew(contract, message, delay)
    for src in pairs(contract.members) do text(contract, src, message, delay) end
end

local function pinCrew(contract, coords, delay)
    for src in pairs(contract.members) do pin(contract, src, coords, delay) end
end

local function newBurner()
    for _ = 1, 25 do
        local number = pick(Chop.Phone.prefixes)
        for _ = 1, Chop.Phone.digits do number = number .. math.random(0, 9) end
        if not Burners[number] and not sourceFromNumber(number) then return number end
    end
end

---------------------------------------------------------------------------------------------------
-- slrn_groups (the lb-phone Groups app)
---------------------------------------------------------------------------------------------------

local function groupsReady()
    return GetResourceState('slrn_groups') == 'started'
end

local function groupCall(fn)
    if not groupsReady() then return nil end
    local ok, result = pcall(fn)
    if ok then return result end
    log('slrn_groups call failed:', result)
end

local function groupOf(src)
    return groupCall(function() return exports.slrn_groups:GetGroupByMembers(src) end)
end

local function groupMembers(groupId)
    local members = groupCall(function() return exports.slrn_groups:getGroupMembers(groupId) end)
    return type(members) == 'table' and members or {}
end

---------------------------------------------------------------------------------------------------
-- Entities
---------------------------------------------------------------------------------------------------

local function exists(entity)
    return entity ~= nil and entity ~= 0 and DoesEntityExist(entity)
end

local function deleteEntity(entity)
    if exists(entity) then DeleteEntity(entity) end
end

local function fromNet(netId)
    netId = tonumber(netId)
    if not netId then return 0 end
    return NetworkGetEntityFromNetworkId(netId)
end

local function deleteNet(netId)
    if netId then deleteEntity(fromNet(netId)) end
end

-- leave a car alone if somebody is driving it
local function deleteUnlessDriven(vehicle)
    if exists(vehicle) and GetPedInVehicleSeat(vehicle, -1) == 0 then DeleteEntity(vehicle) end
end

local function keep(entity)
    if SetEntityOrphanMode then SetEntityOrphanMode(entity, 2) end
end

---------------------------------------------------------------------------------------------------
-- Materials
---------------------------------------------------------------------------------------------------

local function rollMaterials(list, multiplier)
    local out = {}
    for _, entry in ipairs(list) do
        if not entry.chance or math.random(100) <= entry.chance then
            local amount = math.floor(math.random(entry.min, entry.max) * multiplier + 0.5)
            if not entry.chance then amount = math.max(1, amount) end
            if amount > 0 then out[entry.item] = (out[entry.item] or 0) + amount end
        end
    end
    return out
end

-- returns { {item, amount}, ... } and whether some of it had to go on the ground
local function giveMaterials(src, materials)
    local given, ground = {}, {}
    for item, amount in pairs(materials) do
        if not exports.ox_inventory:Items(item) then
            print(('^1[zro-crimes:chop] item "%s" is missing from ox_inventory/data/items.lua^7'):format(item))
        elseif exports.ox_inventory:CanCarryItem(src, item, amount) then
            exports.ox_inventory:AddItem(src, item, amount)
            given[#given + 1] = { item = item, amount = amount }
        else
            ground[#ground + 1] = { item, amount }
            given[#given + 1] = { item = item, amount = amount }
        end
    end
    if #ground > 0 then
        local pos = pedCoords(src)
        if pos then exports.ox_inventory:CustomDrop('Scrap', ground, pos) end
    end
    return given, #ground > 0
end

---------------------------------------------------------------------------------------------------
-- Contract views
---------------------------------------------------------------------------------------------------

local function contractOf(src)
    local id = Players[src]
    return id and Contracts[id] or nil
end

local function memberCount(contract)
    local count = 0
    for _ in pairs(contract.members) do count = count + 1 end
    return count
end

local function countStatus(contract, status)
    local count = 0
    for _, car in ipairs(contract.cars) do
        if car.status == status then count = count + 1 end
    end
    return count
end

local function partsLeft(bay)
    local left, total = 0, 0
    for _, status in pairs(bay.slots) do
        total = total + 1
        if status == 'on' then left = left + 1 end
    end
    return left, total
end

local function timeLeft(contract)
    local ends = contract.phase == 'active' and contract.expires or contract.wrapUntil or os.time()
    return math.max(0, ends - os.time())
end

local function wantedLabels(contract)
    local labels = {}
    for _, car in ipairs(contract.cars) do
        if car.status == 'wanted' then labels[#labels + 1] = car.label end
    end
    return labels
end

local function publicView(contract, src)
    local cars = {}
    for i, car in ipairs(contract.cars) do
        local entry = { model = car.model, label = car.label, status = car.status }
        local bay = car.netId and contract.bay[car.netId]
        if bay then entry.left, entry.total = partsLeft(bay) end
        cars[i] = entry
    end
    local tips = {}
    for _, tip in pairs(contract.tips) do
        if not tip.found then
            tips[#tips + 1] = { area = tip.area, radius = Chop.Tips.radius, label = contract.cars[tip.car].label }
        end
    end
    return {
        id = contract.id,
        tier = contract.tier,
        tierLabel = Chop.Tiers[contract.tier].label,
        phase = contract.phase,
        remaining = timeLeft(contract),
        leader = contract.leader == src,
        cars = cars,
        tips = tips,
    }
end

local function sync(contract)
    for src in pairs(contract.members) do
        TriggerClientEvent('zro-crimes:chop:sync', src, publicView(contract, src))
    end
end

local function pushStages(contract, status)
    if not contract.groupId then return end
    local stages = {}
    for i, car in ipairs(contract.cars) do
        local name = car.label
        if car.status == 'bay' then name = car.label .. ' (in the bay)'
        elseif car.status == 'done' then name = car.label .. ' (crushed)'
        elseif car.status == 'missed' then name = car.label .. ' (missed)' end
        stages[i] = { id = i, name = name, isDone = car.status == 'done' or car.status == 'missed' }
    end
    local groupId = contract.groupId
    groupCall(function() exports.slrn_groups:setJobStatus(groupId, status or 'IN_PROGRESS', stages) end)
end

-- the car's state bag drives the visuals (doors and wheels coming off) and the target options
local function pushVehicleState(contract, netId)
    local bay = contract.bay[netId]
    if not bay or not exists(bay.entity) then return end
    local slots = {}
    for slot, status in pairs(bay.slots) do
        slots[slot] = (status == 'on' and bay.busy[slot]) and 'busy' or status
    end
    Entity(bay.entity).state:set('zroChop', {
        contract = contract.id,
        car = bay.car,
        label = contract.cars[bay.car].label,
        slots = slots,
        rear = bay.rear,
        crushing = bay.crushing ~= nil,
    }, true)
end

-- returns contract, bay, vehicle, netId, or nil and a reason
local function bayFor(src, netId)
    local contract = contractOf(src)
    if not contract then return nil, 'no_list' end
    netId = tonumber(netId)
    local bay = netId and contract.bay[netId]
    if not bay then return nil, 'not_ours' end
    if not exists(bay.entity) then return nil, 'gone' end
    return contract, bay, bay.entity, netId
end

local function listText(contract)
    local lines = { pick(Chop.Texts.listHead) }
    for _, car in ipairs(contract.cars) do
        if car.status == 'wanted' then lines[#lines + 1] = '- ' .. car.label
        elseif car.status == 'bay' then lines[#lines + 1] = '- ' .. car.label .. ' (in the bay)'
        elseif car.status == 'done' then lines[#lines + 1] = '- ' .. car.label .. ' (done)' end
    end
    if contract.phase == 'active' then
        lines[#lines + 1] = ''
        lines[#lines + 1] = fill(Chop.Texts.listFoot, { time = timeText(timeLeft(contract)) })
    end
    return table.concat(lines, '\n')
end

local function sendList(contract, src, delay)
    text(contract, src, listText(contract), delay)
end

local function sendIntro(contract, src)
    text(contract, src, pick(Chop.Texts.intro), 2000)
    sendList(contract, src, 4500)
    pin(contract, src, Chop.Yard.bay.coords, 7000)
    text(contract, src, Chop.Texts.yard, 9000)
    text(contract, src, Chop.Texts.commands, 11500)
end

---------------------------------------------------------------------------------------------------
-- Members and the end of a list
---------------------------------------------------------------------------------------------------

local function dropCarry(src)
    local token = Carrying[src]
    if not token then return end
    local part = Tokens[token]
    if part and part.prop then deleteNet(part.prop) end
    Tokens[token] = nil
    Carrying[src] = nil
end

local function addMember(contract, src, late)
    contract.members[src] = true
    Players[src] = contract.id
    TriggerClientEvent('zro-crimes:chop:sync', src, publicView(contract, src))
    if late then
        text(contract, src, pick(Chop.Texts.joined), 1500)
        sendList(contract, src, 4000)
        pin(contract, src, Chop.Yard.bay.coords, 6500)
    end
end

local function removeMember(contract, src)
    if not contract.members[src] then return end
    contract.members[src] = nil
    Players[src] = nil
    dropCarry(src)
    for netId, bay in pairs(contract.bay) do
        local changed = false
        for slot, worker in pairs(bay.busy) do
            if worker == src then
                bay.busy[slot] = nil
                changed = true
            end
        end
        if bay.crushing == src then
            bay.crushing = nil
            changed = true
        end
        if changed then pushVehicleState(contract, netId) end
    end
    TriggerClientEvent('zro-crimes:chop:sync', src, false)
end

local function freeTip(contract, tip, keepCar)
    if not keepCar then deleteUnlessDriven(tip.entity) end
    for _, netId in ipairs(tip.guards) do deleteNet(netId) end
    tip.guards = {}
    if SpotsInUse[tip.spot] == contract.id then SpotsInUse[tip.spot] = nil end
end

-- Part props lying at the bench that no part is tracking any more (a delete that didn't go
-- through, a crash mid-breakdown). Parts still being carried or worked are tracked, so they stay.
local PART_MODELS = {}
for _, def in pairs(Chop.Parts) do PART_MODELS[hashOf(def.prop)] = true end

local function sweepBench()
    local tracked = {}
    for _, part in pairs(Tokens) do
        if part.prop then tracked[part.prop] = true end
        if part.netId then tracked[part.netId] = true end
    end
    local center = Chop.Yard.bench.coords.xyz
    for _, obj in ipairs(GetAllObjects()) do
        if PART_MODELS[modelOf(obj)] and #(GetEntityCoords(obj) - center) < 6.0
            and not tracked[NetworkGetNetworkIdFromEntity(obj)] then
            DeleteEntity(obj)
        end
    end
end

local function endContract(contract, reason)
    if contract.ended then return end
    contract.ended = true
    log(('list %s ended: %s'):format(contract.id, reason))

    for _, bay in pairs(contract.bay) do deleteEntity(bay.entity) end
    for _, tip in pairs(contract.tips) do freeTip(contract, tip, tip.found) end
    for token, part in pairs(Tokens) do
        if part.contract == contract.id then
            deleteNet(part.netId)
            deleteNet(part.prop)
            if part.holder then Carrying[part.holder] = nil end
            Tokens[token] = nil
        end
    end
    sweepBench()

    local cooldown = os.time() + Chop.Crew.cooldown * 60
    for src in pairs(contract.members) do
        Players[src] = nil
        local cid = citizenId(src)
        if cid and reason ~= 'admin' then Cooldowns[cid] = cooldown end
        TriggerClientEvent('zro-crimes:chop:sync', src, false)
    end
    if contract.leaderCid and reason ~= 'admin' then Cooldowns[contract.leaderCid] = cooldown end

    local groupId = contract.groupId
    if groupId then
        -- leave "DONE" up in the Groups app for a minute after a finished list
        SetTimeout(reason == 'complete' and 60000 or 0, function()
            for _, other in pairs(Contracts) do
                if other.groupId == groupId and not other.ended then return end
            end
            groupCall(function() exports.slrn_groups:resetJobStatus(groupId) end)
        end)
    end

    Burners[contract.burner] = nil
    Contracts[contract.id] = nil
end

-- the list is over once nothing is wanted and nothing is left in the bay
local function settle(contract)
    if contract.ended then return end
    if countStatus(contract, 'wanted') > 0 or countStatus(contract, 'bay') > 0 then return end

    local done, missed = countStatus(contract, 'done'), countStatus(contract, 'missed')
    contract.phase = 'done'
    if done > 0 and missed == 0 then
        local tier = Chop.Tiers[contract.tier]
        for src in pairs(contract.members) do
            local given, ground = giveMaterials(src, rollMaterials(Chop.Bonus.materials, tier.multiplier))
            TriggerClientEvent('zro-crimes:chop:reward', src, given, ground, true)
            local cid = citizenId(src)
            if cid then addRep(cid, Chop.Bonus.rep) end
        end
        textCrew(contract, pick(Chop.Texts.complete), 2500)
        textCrew(contract, pick(Chop.Texts.bonus), 5500)
    elseif done > 0 then
        textCrew(contract, pick(Chop.Texts.partial), 2500)
    else
        textCrew(contract, pick(Chop.Texts.failed), 2500)
    end
    pushStages(contract, 'DONE')
    endContract(contract, 'complete')
end

local function expire(contract)
    contract.phase = 'wrapup'
    contract.wrapUntil = os.time() + Chop.WrapUp * 60
    for _, car in ipairs(contract.cars) do
        if car.status == 'wanted' then car.status = 'missed' end
    end
    for key, tip in pairs(contract.tips) do
        if not tip.found then
            freeTip(contract, tip)
            contract.tips[key] = nil
        end
    end
    if countStatus(contract, 'bay') > 0 then textCrew(contract, pick(Chop.Texts.expired)) end
    pushStages(contract)
    sync(contract)
    settle(contract)
end

local function quit(contract)
    textCrew(contract, pick(Chop.Texts.quit), 1500)
    endContract(contract, 'quit')
end

---------------------------------------------------------------------------------------------------
-- Leads
---------------------------------------------------------------------------------------------------

local function freeSpot()
    local free = {}
    for i in ipairs(Chop.Tips.spots) do
        if not SpotsInUse[i] then free[#free + 1] = i end
    end
    if #free == 0 then return nil end
    return free[math.random(#free)]
end

local function randomPlate()
    local chars = 'ABCDEFGHJKLMNPRSTUVWXYZ0123456789'
    local plate = {}
    for i = 1, 8 do
        local n = math.random(#chars)
        plate[i] = chars:sub(n, n)
    end
    return table.concat(plate)
end

local function spawnLeadCar(model, at)
    local vehicle = CreateVehicleServerSetter(GetHashKey(model), 'automobile', at.x, at.y, at.z, at.w)
    local timeout = GetGameTimer() + 3000
    while not exists(vehicle) and GetGameTimer() < timeout do Wait(50) end
    if not exists(vehicle) then return nil end
    SetVehicleNumberPlateText(vehicle, randomPlate())
    SetVehicleDoorsLocked(vehicle, 1)
    keep(vehicle)
    return vehicle
end

local function giveTip(contract, src)
    if contract.phase ~= 'active' then return false, 'expired' end
    if contract.tipsGiven >= Chop.Tips.perList then return false, 'no_tips' end
    if contract.nextTip and os.time() < contract.nextTip then return false, 'tip_wait' end

    local candidates = {}
    for i, car in ipairs(contract.cars) do
        if car.status == 'wanted' and not car.tip then candidates[#candidates + 1] = i end
    end
    if #candidates == 0 then return false, 'no_car' end

    local spotIndex = freeSpot()
    if not spotIndex then return false, 'no_spot' end
    SpotsInUse[spotIndex] = contract.id -- hold it while the car spawns

    local carIndex = candidates[math.random(#candidates)]
    local car = contract.cars[carIndex]
    local spot = Chop.Tips.spots[spotIndex]
    local vehicle = spawnLeadCar(car.model, spot.car)
    if not vehicle or contract.ended or car.status ~= 'wanted' then
        deleteEntity(vehicle)
        if SpotsInUse[spotIndex] == contract.id then SpotsInUse[spotIndex] = nil end
        return false, contract.ended and 'expired' or 'no_spot'
    end

    -- the pin is near the car, never on it
    local angle = math.random() * math.pi * 2
    local offset = math.random() * Chop.Tips.radius * 0.6
    local area = vector3(spot.car.x + math.cos(angle) * offset, spot.car.y + math.sin(angle) * offset, spot.car.z)

    contract.tipKey = contract.tipKey + 1
    contract.tipsGiven = contract.tipsGiven + 1
    contract.nextTip = os.time() + Chop.Tips.wait * 60

    local tip = { key = contract.tipKey, car = carIndex, spot = spotIndex, entity = vehicle, area = area, guards = {} }
    local guards = Chop.Tiers[contract.tier].guards
    if Chop.Tips.guards and guards and spot.guards and #spot.guards > 0 and math.random(100) <= (guards.chance or 0) then
        local positions = {}
        for i, pos in ipairs(spot.guards) do positions[i] = pos end
        for i = #positions, 2, -1 do
            local j = math.random(i)
            positions[i], positions[j] = positions[j], positions[i]
        end
        tip.plan = {}
        for i = 1, math.min(math.random(guards.count[1], guards.count[2]), #positions) do
            tip.plan[i] = { coords = positions[i], model = pick(Chop.Tips.guardModels), weapon = pick(guards.weapons) }
        end
    end
    car.tip = tip.key
    contract.tips[tip.key] = tip

    textCrew(contract, fill(pick(Chop.Texts.tip), { car = car.label }), 1500)
    pinCrew(contract, area, 3500)
    if tip.plan then textCrew(contract, pick(Chop.Texts.tipGuards), 6000) end
    sync(contract)
    log(('lead for list %s: %s at spot %d (%s)'):format(contract.id, car.model, spotIndex, src))
    return true, car.label
end

-- a listed car got checked in: any lead for that car is finished
local function resolveTips(contract, carIndex, delivered)
    for _, tip in pairs(contract.tips) do
        if tip.car == carIndex and not tip.found then
            tip.found = true
            freeTip(contract, tip, tip.entity == delivered)
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Talking to the contact
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:chop:talk', function(src)
    local contract = contractOf(src)
    if contract then
        return {
            active = true,
            leader = contract.leader == src,
            phase = contract.phase,
            remaining = timeLeft(contract),
            wanted = wantedLabels(contract),
        }
    end
    local cid = citizenId(src)
    local rep = cid and getRep(cid) or 0
    local tiers = {}
    for _, key in ipairs(Chop.TierOrder) do
        local tier = Chop.Tiers[key]
        if tier then
            tiers[#tiers + 1] = { key = key, label = tier.label, blurb = tier.blurb, unlocked = rep >= (tier.rep or 0) }
        end
    end
    return { active = false, cooldown = cooldownLeft(cid), tiers = tiers }
end)

local starting = {}

local function startList(src, tierKey)
    local tier = Chop.Tiers[tierKey]
    if not tier then return false, 'default' end
    if contractOf(src) then return false, 'busy' end
    local cid = citizenId(src)
    if not cid then return false, 'default' end
    if not near(src, Chop.Contact.coords.xyz, 10.0) then return false, 'too_far' end
    local wait = cooldownLeft(cid)
    if wait > 0 then return false, 'cooldown', timeText(wait) end
    if getRep(cid) < (tier.rep or 0) then return false, 'locked' end
    if Chop.Phone.required and not phoneNumber(src) then return false, 'no_phone' end

    local crew = { src }
    local groupId = groupOf(src)
    if groupId then
        if not groupCall(function() return exports.slrn_groups:isGroupLeader(src, groupId) end) then return false, 'not_leader' end
        if groupCall(function() return exports.slrn_groups:getJobStatus(groupId) end) == 'IN_PROGRESS' then return false, 'group_busy' end
        crew = groupMembers(groupId)
        if #crew == 0 then crew = { src } end
        if #crew > Chop.Crew.max then return false, 'too_many' end
        for _, member in ipairs(crew) do
            if Players[member] then return false, 'member_busy' end
            if cooldownLeft(citizenId(member)) > 0 then return false, 'member_cooldown' end
        end
    end

    local burner = newBurner()
    if not burner then return false, 'no_burner' end

    -- the list: a random pick from the tier, longer for bigger crews
    local pool = {}
    for model, label in pairs(tier.models) do pool[#pool + 1] = { model = model, label = label } end
    for i = #pool, 2, -1 do
        local j = math.random(i)
        pool[i], pool[j] = pool[j], pool[i]
    end
    local count = math.random(tier.cars.min, tier.cars.max) + math.min((#crew - 1) * tier.cars.perExtraMember, tier.cars.maxExtra)
    local cars = {}
    for i = 1, math.min(count, #pool) do
        cars[i] = { model = pool[i].model, label = pool[i].label, hash = hashOf(pool[i].model), status = 'wanted' }
    end

    lastContract = lastContract + 1
    local contract = {
        id = lastContract,
        tier = tierKey,
        groupId = groupId,
        leader = src,
        leaderCid = cid,
        members = {},
        burner = burner,
        cars = cars,
        phase = 'active',
        expires = os.time() + tier.time * 60,
        bay = {},
        tips = {},
        tipKey = 0,
        tipsGiven = 0,
    }
    Contracts[contract.id] = contract
    Burners[burner] = contract.id

    for _, member in ipairs(crew) do
        addMember(contract, member, false)
        sendIntro(contract, member)
    end
    pushStages(contract)
    log(('list %s (%s, %d cars) for %s, crew of %d, burner %s'):format(contract.id, tierKey, #cars, src, #crew, burner))
    return true
end

lib.callback.register('zro-crimes:chop:start', function(src, tierKey)
    if starting[src] then return false, 'default' end
    starting[src] = true
    local ok, started, reason, extra = pcall(startList, src, tierKey)
    starting[src] = nil
    if not ok then
        print(('^1[zro-crimes:chop] starting a list failed: %s^7'):format(started))
        return false, 'default'
    end
    return started, reason, extra
end)

lib.callback.register('zro-crimes:chop:remind', function(src)
    local contract = contractOf(src)
    if not contract then return nil end
    sendList(contract, src, 1500)
    return wantedLabels(contract)
end)

lib.callback.register('zro-crimes:chop:tip', function(src)
    local contract = contractOf(src)
    if not contract then return false, 'expired' end
    return giveTip(contract, src)
end)

lib.callback.register('zro-crimes:chop:quit', function(src)
    local contract = contractOf(src)
    if not contract then return false end
    if contract.leader ~= src then return false end
    quit(contract)
    return true
end)

---------------------------------------------------------------------------------------------------
-- Checking a car in
---------------------------------------------------------------------------------------------------

local function isOwned(vehicle)
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate or plate == '' then return false end
    local trimmed = plate:gsub('^%s+', ''):gsub('%s+$', '')
    local ok, found = pcall(function()
        return MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE plate = ? OR plate = ? LIMIT 1', { plate, trimmed })
    end)
    return ok and found ~= nil
end

local function wantedIndex(contract, model)
    for i, car in ipairs(contract.cars) do
        if car.status == 'wanted' and car.hash == model then return i end
    end
end

lib.callback.register('zro-crimes:chop:checkIn', function(src, netId, slots, rear, health)
    local contract = contractOf(src)
    if not contract then return false, 'no_list' end
    if contract.phase ~= 'active' then return false, 'closed' end
    netId = tonumber(netId)
    local vehicle = fromNet(netId)
    if not exists(vehicle) or GetEntityType(vehicle) ~= 2 then return false, 'invalid' end
    if contract.bay[netId] or Entity(vehicle).state.zroChop then return false, 'already' end
    local pos = GetEntityCoords(vehicle)
    if #(pos - Chop.Yard.bay.coords) > Chop.Yard.bay.radius + 1.5 then return false, 'not_in_bay' end
    if not near(src, pos, 8.0) then return false, 'too_far' end
    if GetPedInVehicleSeat(vehicle, -1) ~= 0 then return false, 'occupied' end
    local model = modelOf(vehicle)
    if not wantedIndex(contract, model) then return false, 'not_listed' end
    if isOwned(vehicle) then return false, 'owned' end

    -- the database check yields: look again in case a crewmate checked the same model in meanwhile
    if contract.ended or contract.phase ~= 'active' then return false, 'closed' end
    if contract.bay[netId] or Entity(vehicle).state.zroChop then return false, 'already' end
    local carIndex = wantedIndex(contract, model)
    if not carIndex then return false, 'not_listed' end

    -- the parts this car has, as the client saw them
    local list, count = {}, 0
    if type(slots) == 'table' then
        for _, slot in ipairs(slots) do
            if Slots[slot] and not list[slot] and count < #Chop.SlotOrder then
                list[slot] = 'on'
                count = count + 1
            end
        end
    end
    if count == 0 then
        for _, slot in ipairs({ 'door_dside_f', 'door_pside_f', 'bonnet', 'boot', 'wheel_lf', 'wheel_rf', 'wheel_lr', 'wheel_rr', 'engine', 'dash' }) do
            list[slot] = 'on'
        end
    end

    -- condition: what the server sees, or what the client saw if the server has nothing yet
    local body, engine = GetVehicleBodyHealth(vehicle), GetVehicleEngineHealth(vehicle)
    if body <= 0 and engine <= 0 and type(health) == 'table' then
        body, engine = tonumber(health.body) or 1000.0, tonumber(health.engine) or 1000.0
    end
    local condition = (math.max(0.0, math.min(1000.0, body)) + math.max(0.0, math.min(1000.0, engine))) / 2000.0
    local quality = Chop.Quality.min + (1.0 - Chop.Quality.min) * condition

    local car = contract.cars[carIndex]
    car.status = 'bay'
    car.netId = netId
    contract.bay[netId] = { car = carIndex, entity = vehicle, slots = list, busy = {}, started = {}, quality = quality, rear = rear == true }
    FreezeEntityPosition(vehicle, true)
    SetVehicleDoorsLocked(vehicle, 1)
    keep(vehicle)
    pushVehicleState(contract, netId)
    resolveTips(contract, carIndex, vehicle)

    local wanted = countStatus(contract, 'wanted')
    if wanted > 0 then
        textCrew(contract, fill(pick(Chop.Texts.checkedIn), { car = car.label, left = wanted }), 2500)
    else
        textCrew(contract, pick(Chop.Texts.allIn), 2500)
    end
    if quality < Chop.Quality.roughBelow then text(contract, src, pick(Chop.Texts.rough), 6000) end
    pushStages(contract)
    sync(contract)
    log(('list %s: %s checked in by %s (quality %.2f)'):format(contract.id, car.model, src, quality))
    return true, car.label
end)

---------------------------------------------------------------------------------------------------
-- Pulling parts off
---------------------------------------------------------------------------------------------------

local function slotBlocked(bay, slot)
    if slot == 'engine' then
        return bay.slots[bay.rear and 'boot' or 'bonnet'] == 'on'
    elseif slot == 'dash' then
        return bay.slots.door_dside_f == 'on' and bay.slots.door_pside_f == 'on'
    end
    return false
end

lib.callback.register('zro-crimes:chop:partStart', function(src, netId, slot)
    local contract, bay, vehicle, id = bayFor(src, netId)
    if not contract then return false, bay end
    if Carrying[src] then return false, 'hands_full' end
    if bay.crushing then return false, 'crushing' end
    if not Slots[slot] or bay.slots[slot] ~= 'on' then return false, 'gone' end
    if bay.busy[slot] then return false, 'taken' end
    if slotBlocked(bay, slot) then return false, 'invalid' end
    if not near(src, GetEntityCoords(vehicle), 6.0) then return false, 'too_far' end

    -- one part at a time per person
    for otherId, other in pairs(contract.bay) do
        for otherSlot, worker in pairs(other.busy) do
            if worker == src then
                other.busy[otherSlot] = nil
                if otherId ~= id then pushVehicleState(contract, otherId) end
            end
        end
    end
    bay.busy[slot] = src
    bay.started[slot] = GetGameTimer()
    pushVehicleState(contract, id)
    return true
end)

lib.callback.register('zro-crimes:chop:partCancel', function(src, netId, slot)
    local contract, bay, _, id = bayFor(src, netId)
    if not contract then return false end
    if bay.busy[slot] == src then
        bay.busy[slot] = nil
        pushVehicleState(contract, id)
    end
    return true
end)

lib.callback.register('zro-crimes:chop:partFinish', function(src, netId, slot)
    local contract, bay, _, id = bayFor(src, netId)
    if not contract then return false, bay end
    if bay.busy[slot] ~= src then return false, 'not_yours' end
    bay.busy[slot] = nil
    local def = Slots[slot]
    local part = Chop.Parts[def.part]
    if GetGameTimer() - (bay.started[slot] or 0) < part.remove.time * 0.8 then
        pushVehicleState(contract, id)
        return false, 'too_fast'
    end
    if Carrying[src] then
        pushVehicleState(contract, id)
        return false, 'hands_full'
    end

    bay.slots[slot] = 'off'
    lastToken = lastToken + 1
    Tokens[lastToken] = { contract = contract.id, tier = contract.tier, part = def.part, quality = bay.quality, holder = src }
    Carrying[src] = lastToken
    pushVehicleState(contract, id)
    sync(contract)
    return true, lastToken, def.part
end)

-- the client tells us which networked prop is in its hands so it can be cleaned up if they vanish
RegisterNetEvent('zro-crimes:chop:carrying', function(token, netId)
    local src = source
    local part = Tokens[token]
    if not part or part.holder ~= src then return end
    local prop = fromNet(netId)
    if not exists(prop) or GetEntityType(prop) ~= 3 or modelOf(prop) ~= hashOf(Chop.Parts[part.part].prop) then return end
    if not near(src, GetEntityCoords(prop), 6.0) then return end
    part.prop = tonumber(netId)
end)

-- set down: the prop the player was holding is now on the ground
lib.callback.register('zro-crimes:chop:drop', function(src, token, netId)
    local part = Tokens[token]
    if not part or part.holder ~= src then return false end
    netId = tonumber(netId)
    if not netId then return false end
    local prop = fromNet(netId)
    local timeout = GetGameTimer() + 2000
    while not exists(prop) and GetGameTimer() < timeout do
        Wait(100)
        prop = fromNet(netId)
    end
    if not exists(prop) or GetEntityType(prop) ~= 3 then return false end
    if modelOf(prop) ~= hashOf(Chop.Parts[part.part].prop) then return false end
    if not near(src, GetEntityCoords(prop), 6.0) then return false end

    part.holder = nil
    part.prop = nil
    part.netId = netId
    Carrying[src] = nil
    keep(prop)
    Entity(prop).state:set('zroChopPart', { token = token, part = part.part, contract = part.contract }, true)
    return true
end)

lib.callback.register('zro-crimes:chop:pickup', function(src, netId)
    local contract = contractOf(src)
    if not contract then return false, 'no_list' end
    if Carrying[src] then return false, 'hands_full' end
    local prop = fromNet(netId)
    if not exists(prop) then return false, 'gone' end
    local state = Entity(prop).state.zroChopPart
    local token = state and state.token
    local part = token and Tokens[token]
    if not part or part.holder or part.netId ~= tonumber(netId) then return false, 'gone' end
    if part.contract ~= contract.id then return false, 'not_ours' end
    if not near(src, GetEntityCoords(prop), 4.0) then return false, 'too_far' end

    DeleteEntity(prop)
    part.netId = nil
    part.holder = src
    Carrying[src] = token
    return true, token, part.part
end)

---------------------------------------------------------------------------------------------------
-- The bench
---------------------------------------------------------------------------------------------------

local function atBench(src)
    local bench = Chop.Yard.bench
    return near(src, bench.coords.xyz, math.max(bench.size.x, bench.size.y) + 2.5)
end

-- the prop in the player's hands, if the netId they sent really is that part near them
local function heldProp(src, part, netId)
    local prop = fromNet(netId)
    if not exists(prop) or GetEntityType(prop) ~= 3 then return end
    if modelOf(prop) ~= hashOf(Chop.Parts[part.part].prop) then return end
    if not near(src, GetEntityCoords(prop), 6.0) then return end
    return tonumber(netId)
end

lib.callback.register('zro-crimes:chop:benchStart', function(src, token, netId)
    local part = Tokens[token]
    if not part or part.holder ~= src then return false, 'not_yours' end
    if not atBench(src) then return false, 'too_far' end
    part.prop = heldProp(src, part, netId) or part.prop
    part.benchAt = GetGameTimer()
    return true
end)

lib.callback.register('zro-crimes:chop:benchFinish', function(src, token, hits, netId)
    local part = Tokens[token]
    if not part or part.holder ~= src then return false, 'not_yours' end
    if not atBench(src) then return false, 'too_far' end
    local def = Chop.Parts[part.part]
    if not part.benchAt or GetGameTimer() - part.benchAt < def.bench.time * 0.8 then return false, 'too_fast' end

    local steps = Chop.Bench.steps
    hits = math.max(0, math.min(steps, math.floor(tonumber(hits) or 0)))
    local yield = math.max(Chop.Bench.minYield, 1.0 - (steps - hits) * Chop.Bench.missPenalty)
    local multiplier = Chop.Tiers[part.tier].multiplier * part.quality * yield
    local given, ground = giveMaterials(src, rollMaterials(def.materials, multiplier))

    deleteNet(heldProp(src, part, netId) or part.prop)
    Tokens[token] = nil
    Carrying[src] = nil
    sweepBench()
    return true, given, ground, yield
end)

---------------------------------------------------------------------------------------------------
-- Crushing the shell
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:chop:crushStart', function(src, netId)
    local contract, bay, vehicle, id = bayFor(src, netId)
    if not contract then return false, bay end
    if Carrying[src] then return false, 'hands_full' end
    if next(bay.busy) then return false, 'busy' end
    if bay.crushing and bay.crushing ~= src then return false, 'taken' end
    if not near(src, GetEntityCoords(vehicle), 8.0) then return false, 'too_far' end
    bay.crushing = src
    bay.crushAt = GetGameTimer()
    pushVehicleState(contract, id)
    return true, (partsLeft(bay))
end)

lib.callback.register('zro-crimes:chop:crushCancel', function(src, netId)
    local contract, bay, _, id = bayFor(src, netId)
    if not contract then return false end
    if bay.crushing == src then
        bay.crushing = nil
        pushVehicleState(contract, id)
    end
    return true
end)

lib.callback.register('zro-crimes:chop:crushFinish', function(src, netId)
    local contract, bay, vehicle, id = bayFor(src, netId)
    if not contract then return false, bay end
    if bay.crushing ~= src then return false, 'not_yours' end
    if GetGameTimer() - (bay.crushAt or 0) < Chop.Crush.time * 0.8 then
        bay.crushing = nil
        pushVehicleState(contract, id)
        return false, 'too_fast'
    end

    local tier = Chop.Tiers[contract.tier]
    local given, ground = giveMaterials(src, rollMaterials(Chop.Crush.materials, tier.multiplier * bay.quality))
    local car = contract.cars[bay.car]
    car.status = 'done'
    contract.bay[id] = nil
    DeleteEntity(vehicle)

    for member in pairs(contract.members) do
        local cid = citizenId(member)
        if cid then addRep(cid, 1) end
    end
    textCrew(contract, fill(pick(Chop.Texts.crushed), { car = car.label }), 2500)
    pushStages(contract)
    sync(contract)
    settle(contract)
    return true, given, ground
end)

---------------------------------------------------------------------------------------------------
-- Guards at a lead (spawned by the first crew member who gets close)
---------------------------------------------------------------------------------------------------

RegisterNetEvent('zro-crimes:chop:guardsSpawned', function(contractId, key, netIds)
    local src = source
    local contract = Contracts[contractId]
    local tip = contract and contract.tips[key]
    if not tip or tip.guardsBy ~= src or tip.guardsIn or type(netIds) ~= 'table' then return end
    tip.guardsIn = true
    local spot = Chop.Tips.spots[tip.spot].car.xyz
    for i = 1, math.min(#netIds, #tip.plan) do
        local ped = fromNet(netIds[i])
        if exists(ped) and GetEntityType(ped) == 1 and not IsPedAPlayer(ped) and #(GetEntityCoords(ped) - spot) < 80.0 then
            keep(ped)
            tip.guards[#tip.guards + 1] = tonumber(netIds[i])
        end
    end
end)

local function checkGuards(contract)
    for key, tip in pairs(contract.tips) do
        if tip.plan and not tip.guardsBy and not tip.found then
            local spot = Chop.Tips.spots[tip.spot].car.xyz
            for src in pairs(contract.members) do
                if near(src, spot, Chop.Tips.guardRange) then
                    tip.guardsBy = src
                    TriggerClientEvent('zro-crimes:chop:guards', src, contract.id, key, tip.plan)
                    break
                end
            end
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Texting the burner
---------------------------------------------------------------------------------------------------

local function timeLeftText(contract)
    if contract.phase ~= 'active' then return Chop.Texts.timeWrap end
    return fill(Chop.Texts.time, { time = timeText(timeLeft(contract)) })
end

AddEventHandler('lb-phone:messages:messageSent', function(message)
    if type(message) ~= 'table' or not message.recipient or not message.sender then return end
    local burner, sender = tostring(message.recipient), tostring(message.sender)
    local id = Burners[burner]
    if not id or Burners[sender] then return end
    local contract = Contracts[id]
    if not contract or contract.ended then return end

    local delay = replyDelay()
    local src = sourceFromNumber(sender)
    if not src or not contract.members[src] then
        SetTimeout(delay, function() textNumber(burner, sender, pick(Chop.Texts.stranger)) end)
        return
    end

    local words = {}
    for word in tostring(message.message or ''):lower():gmatch('%a+') do words[word] = true end

    if words.list or words.cars then
        sendList(contract, src, delay)
    elseif words.tip or words.lead or words.leads then
        CreateThread(function()
            Wait(delay)
            if contract.ended then return end
            local ok, reason = giveTip(contract, src)
            if not ok then text(contract, src, Chop.Texts.tipRefuse[reason] or Chop.Texts.tipRefuse.default) end
        end)
    elseif words.time then
        text(contract, src, timeLeftText(contract), delay)
    elseif words.out or words.quit or words.cancel then
        if contract.leader ~= src then
            text(contract, src, Chop.Texts.notLeader, delay)
        elseif contract.quitAsked and os.time() - contract.quitAsked < 120 then
            SetTimeout(delay, function()
                if not contract.ended then quit(contract) end
            end)
        else
            contract.quitAsked = os.time()
            text(contract, src, 'you sure? text OUT again and we never talked.', delay)
        end
    else
        text(contract, src, pick(Chop.Texts.unknown), delay)
    end
end)

---------------------------------------------------------------------------------------------------
-- People coming and going
---------------------------------------------------------------------------------------------------

local function reconcile(contract)
    if not contract.groupId or not groupsReady() then return end
    local current = {}
    for _, src in ipairs(groupMembers(contract.groupId)) do current[src] = true end
    for src in pairs(contract.members) do
        if not current[src] then
            text(contract, src, pick(Chop.Texts.left))
            removeMember(contract, src)
        end
    end
    for src in pairs(current) do
        if not contract.members[src] and not Players[src] and memberCount(contract) < Chop.Crew.max then
            addMember(contract, src, true)
        end
    end
    local groupId = contract.groupId
    local leader = groupCall(function() return exports.slrn_groups:GetGroupLeader(groupId) end)
    if leader and contract.members[leader] and contract.leader ~= leader then
        contract.leader = leader
        sync(contract)
    end
    if not next(contract.members) then endContract(contract, 'abandoned') end
end

local function playerGone(src)
    local contract = contractOf(src)
    if not contract then
        dropCarry(src)
        return
    end
    removeMember(contract, src)
    if not next(contract.members) then
        endContract(contract, 'abandoned')
    elseif contract.leader == src then
        contract.leader = next(contract.members)
        sync(contract)
    end
end

AddEventHandler('slrn_groups:server:GroupDeleted', function(groupId)
    for _, contract in pairs(Contracts) do
        if contract.groupId == groupId and not contract.ended then
            contract.groupId = nil
            textCrew(contract, pick(Chop.Texts.disband))
            endContract(contract, 'disbanded')
        end
    end
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
    playerGone(src)
end)

AddEventHandler('playerDropped', function()
    playerGone(source)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, contract in pairs(Contracts) do
        if contract.groupId then
            local groupId = contract.groupId
            groupCall(function() exports.slrn_groups:resetJobStatus(groupId) end)
            contract.groupId = nil
        end
        endContract(contract, 'admin')
    end
end)

---------------------------------------------------------------------------------------------------
-- Clock
---------------------------------------------------------------------------------------------------

CreateThread(function()
    local tick = 0
    while true do
        Wait(2000)
        tick = tick + 1
        local now = os.time()
        for _, contract in pairs(Contracts) do
            if not contract.ended then
                -- a car in the bay that got deleted by something else
                for netId, bay in pairs(contract.bay) do
                    if not exists(bay.entity) then
                        local car = contract.cars[bay.car]
                        car.status = 'missed'
                        contract.bay[netId] = nil
                        textCrew(contract, fill(pick(Chop.Texts.vanished), { car = car.label }))
                        pushStages(contract)
                        sync(contract)
                    end
                end

                if contract.phase == 'active' then
                    local left = contract.expires - now
                    if left <= 0 then
                        expire(contract)
                    elseif not contract.warned and left <= Chop.WarnAt * 60 then
                        contract.warned = true
                        textCrew(contract, fill(pick(Chop.Texts.warn), { time = timeText(left) }))
                    end
                elseif contract.phase == 'wrapup' and now >= (contract.wrapUntil or now) then
                    textCrew(contract, pick(Chop.Texts.closed))
                    endContract(contract, 'timeout')
                end

                if not contract.ended then
                    settle(contract)
                end
                if not contract.ended then
                    checkGuards(contract)
                    if tick % 5 == 0 then reconcile(contract) end
                end
            end
        end
    end
end)

---------------------------------------------------------------------------------------------------
-- Admin
---------------------------------------------------------------------------------------------------

lib.addCommand('chopreset', {
    help = "Clear a player's chop cooldown and end their list",
    params = {
        { name = 'target', type = 'playerId', help = 'Player id (you if left out)', optional = true },
    },
    restricted = 'group.admin',
}, function(source, args)
    local target = args.target or source
    if not target or target <= 0 then return end
    local contract = contractOf(target)
    if contract then endContract(contract, 'admin') end
    local cid = citizenId(target)
    if cid then Cooldowns[cid] = nil end
    if source > 0 then
        notify(source, ('Chop list and cooldown cleared for %s.'):format(GetPlayerName(target) or target), 'success')
    else
        print(('[zro-crimes:chop] cleared list and cooldown for %s'):format(target))
    end
end)
