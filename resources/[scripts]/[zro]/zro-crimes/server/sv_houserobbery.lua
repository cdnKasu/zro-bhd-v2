--[[
    ZIRØ house robberies (server core)
    Owns everything: houses and loot spots (data/*.json), leads, documents, break-ins, noise, owners,
    alarms, power, hiding, loot and XP. The client only asks. Config: shared/sh_houserobbery.lua

    The other server files share the HRS table (same resource, same Lua state):
      sv_hr_security.lua  dogs, cameras, casing, the spare key under the mat
      sv_hr_safes.lua     safes (dial, note, drill, carry out), display cases, hidden stash, wall safes
      sv_hr_market.lua    Dee (rep, tools, respec, selling, collector), buyers, hot serials, cold wallets,
                          small safes, the big score
    They hook in with HRS.on(event, fn): leadProps, create, view, tick, close, searched, enter.
]]

local QBCore = exports['zro-core']:GetCoreObject()
local HR = Config.HouseRobbery
local RES = GetCurrentResourceName()

HRS = HRS or {}
local S = HRS

S.Houses = {}      -- [id] = { id, tier, shell, door = {x,y,z,w}, label, mail?, window?, fuse?, skip? }
S.Shells = {}      -- [shell key] = { spots = { {type,x,y,z,h} }, bed?, owner?, panel?, back?, dog?, cameras? }
S.Leads = {}       -- [lead id] = lead
S.LeadOf = {}      -- [citizenid] = lead id
S.LeadWait = {}    -- [citizenid] = os.time() Dee talks again
S.HouseLead = {}   -- [house id] = lead id
S.Cooldown = {}    -- [house id] = os.time() it can be hit again
S.Breakins = {}    -- [house id] = break-in
S.Scenes = {}      -- [house id] = crime scene (police)
S.InHouse = {}     -- [source] = house id
S.InScene = {}     -- [source] = house id (police in a crime scene)
S.PowerCut = {}    -- [house id] = os.time() the cut wears off
S.BigDone = {}     -- [citizenid] = true: did a big score this restart
local Pending = {}     -- [source] = { house, method, at, item, leadId, kicks }
local Searching = {}   -- [source] = { house, spot, at, time, style }
local lastLead = os.time() -- lead ids start from the clock, so a document from before a restart can't match a new lead

local function log(...)
    if Config.Debug and Config.Debug.print then print('^5[zro-crimes:houses]^7', ...) end
end

local function warn(text)
    print(('^3[zro-crimes:houses] %s^7'):format(text))
end
S.log, S.warn = log, warn

---------------------------------------------------------------------------------------------------
-- Hooks for the other files
---------------------------------------------------------------------------------------------------

S.hooks = S.hooks or {}
function S.on(name, fn)
    S.hooks[name] = S.hooks[name] or {}
    table.insert(S.hooks[name], fn)
end

function S.emit(name, ...)
    for _, fn in ipairs(S.hooks[name] or {}) do
        local ok, err = pcall(fn, ...)
        if not ok then warn(('%s hook failed: %s'):format(name, err)) end
    end
end

---------------------------------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------------------------------

local function pick(list) return list[math.random(#list)] end
S.pick = pick

local function fill(text, vars)
    return (text:gsub('{(%w+)}', function(key)
        local value = vars and vars[key]
        if value == nil then return '{' .. key .. '}' end
        return tostring(value)
    end))
end
S.fill = fill

local function timeText(seconds)
    if seconds < 60 then return 'less than a minute' end
    local minutes = math.floor(seconds / 60 + 0.5)
    return minutes == 1 and '1 minute' or (minutes .. ' minutes')
end
S.timeText = timeText

local function vec(t) return vector3(t.x, t.y, t.z) end
S.vec = vec

local function notify(src, text, kind)
    QBCore.Functions.Notify(src, text, kind or 'primary', 6000)
end
S.notify = notify

local function citizenId(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.citizenid
end
S.citizenId = citizenId

local function pedCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end
S.pedCoords = pedCoords

local function near(src, coords, range)
    local pos = pedCoords(src)
    return pos ~= nil and #(pos - coords) <= range
end
S.near = near

local function isAdmin(src)
    return QBCore.Functions.HasPermission(src, 'admin') or QBCore.Functions.HasPermission(src, 'god') or IsPlayerAceAllowed(src, 'command')
end

local function progressionOn() return GetResourceState('zro-progression') == 'started' end

local function level(src, skill)
    if not progressionOn() then return 1 end
    local ok, lvl = pcall(function() return exports['zro-progression']:GetLevel(src, skill or HR.Skill) end)
    return ok and tonumber(lvl) or 1
end
S.level = level

-- burglary perks (zro-progression)
local function perk(src, key)
    if not src or not progressionOn() then return false end
    local ok, has = pcall(function() return exports['zro-progression']:HasPerk(src, HR.Skill, key) end)
    return ok and has == true
end
S.perk = perk

local function addXP(src, amount, reason, skill)
    if not amount or amount <= 0 or not progressionOn() then return end
    pcall(function() exports['zro-progression']:AddXP(src, skill or HR.Skill, math.floor(amount), reason) end)
end
S.addXP = addXP

local function pickBreak(src, base)
    if not progressionOn() then return base end
    local ok, chance = pcall(function() return exports['zro-progression']:PickBreakChance(src, base) end)
    return ok and tonumber(chance) or base
end
S.pickBreak = pickBreak

local function isPolice(src)
    local player = QBCore.Functions.GetPlayer(src)
    local job = player and player.PlayerData.job
    return job ~= nil and job.onduty and (job.type == 'leo' or job.name == 'police')
end
S.isPolice = isPolice

local function policeOnDuty()
    local count = 0
    for _, player in pairs(QBCore.Functions.GetQBPlayers()) do
        local job = player.PlayerData.job
        if job and job.onduty and (job.type == 'leo' or job.name == 'police') then count = count + 1 end
    end
    return count
end
S.policeOnDuty = policeOnDuty

-- cash is the ox_inventory 'money' item
local function cash(src) return exports.ox_inventory:Search(src, 'count', 'money') or 0 end
local function takeCash(src, amount)
    if amount <= 0 then return true end
    if cash(src) < amount then return false end
    return exports.ox_inventory:RemoveItem(src, 'money', amount) and true or false
end
S.cash, S.takeCash = cash, takeCash

local function count(src, item) return exports.ox_inventory:Search(src, 'count', item) or 0 end
S.count = count

local function hasAny(src, items)
    for _, item in ipairs(items) do
        if count(src, item) > 0 then return item end
    end
end
S.hasAny = hasAny

-- in-game minute of the day (0-1439)
local function gameMinute()
    if GetResourceState('zro-weather') == 'started' then
        local ok, h, m = pcall(function() return exports['zro-weather']:getTime() end)
        if ok and h then return h * 60 + (m or 0) end
    end
    local t = os.date('*t')
    return t.hour * 60 + t.min
end
S.gameMinute = gameMinute

local function clockText(minute)
    minute = minute % 1440
    return ('%02d:%02d'):format(math.floor(minute / 60), minute % 60)
end
S.clockText = clockText

local function inWindow(minute, from, to)
    if from <= to then return minute >= from and minute < to end
    return minute >= from or minute < to -- crosses midnight
end
S.inWindow = inWindow

local function isNight(minute)
    return inWindow(minute, HR.Night.from * 60, HR.Night.to * 60)
end
S.isNight = isNight

-- in-game minutes from `now` until `target`, negative if it passed in the last 12 hours
local function minutesUntil(now, target)
    local diff = (target - now) % 1440
    if diff > 720 then diff = diff - 1440 end
    return diff
end

-- the server can't read clothes: the client keeps the 'hrMask' state bag up to date while inside
local function hasMask(src)
    local state = Player(src).state
    return state and state.hrMask == true
end
S.hasMask = hasMask

-- weapon hashes compared unsigned (natives and joaat don't agree on the sign)
local function u32(n) return (tonumber(n) or 0) & 0xFFFFFFFF end
S.u32 = u32

local Melee = {}
for _, name in ipairs({ 'WEAPON_BAT', 'WEAPON_CROWBAR', 'WEAPON_HAMMER', 'WEAPON_GOLFCLUB', 'WEAPON_NIGHTSTICK', 'WEAPON_WRENCH',
    'WEAPON_POOLCUE', 'WEAPON_HATCHET', 'WEAPON_MACHETE', 'WEAPON_KNUCKLE', 'WEAPON_FLASHLIGHT', 'WEAPON_BATTLEAXE',
    'WEAPON_STONE_HATCHET', 'WEAPON_DAGGER', 'WEAPON_KNIFE' }) do
    Melee[u32(joaat(name))] = true
end
local Unarmed = u32(joaat('WEAPON_UNARMED'))

local function weaponInHand(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return 0 end
    return u32(GetSelectedPedWeapon(ped))
end

function S.meleeInHand(src)
    return Melee[weaponInHand(src)] == true
end

-- a gun (not fists, not a bat)
function S.gunInHand(src)
    local w = weaponInHand(src)
    return w ~= 0 and w ~= Unarmed and not Melee[w]
end

---------------------------------------------------------------------------------------------------
-- Dee's trust (character metadata)
---------------------------------------------------------------------------------------------------

local function rep(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and tonumber(player.PlayerData.metadata[HR.Rep.meta]) or 0
end

local function addRep(src, amount)
    local player = QBCore.Functions.GetPlayer(src)
    if not player or not amount or amount == 0 then return end
    player.Functions.SetMetaData(HR.Rep.meta, math.max(0, rep(src) + amount))
end

local function repTitle(value)
    local title = HR.Rep.titles[1][2]
    for _, entry in ipairs(HR.Rep.titles) do
        if value >= entry[1] then title = entry[2] end
    end
    return title
end
S.rep, S.addRep, S.repTitle = rep, addRep, repTitle

---------------------------------------------------------------------------------------------------
-- Groups (slrn_groups)
---------------------------------------------------------------------------------------------------

local function groupOf(src)
    if GetResourceState('slrn_groups') ~= 'started' then return nil end
    local ok, id = pcall(function() return exports.slrn_groups:GetGroupByMembers(src) end)
    return ok and id or nil
end

local function groupMembers(groupId)
    if not groupId or GetResourceState('slrn_groups') ~= 'started' then return {} end
    local ok, members = pcall(function() return exports.slrn_groups:getGroupMembers(groupId) end)
    return ok and type(members) == 'table' and members or {}
end
S.groupOf, S.groupMembers = groupOf, groupMembers

---------------------------------------------------------------------------------------------------
-- Data files
---------------------------------------------------------------------------------------------------

-- a shell can be used once it has loot spots placed
local function hasSpots(key)
    local shell = S.Shells[key]
    return HR.Shells[key] ~= nil and type(shell) == 'table' and type(shell.spots) == 'table' and #shell.spots > 0
end

local function shellHasSafe(key)
    for _, spot in ipairs((S.Shells[key] or {}).spots or {}) do
        if spot.type == 'safe' then return true end
    end
    return false
end
S.shellHasSafe = shellHasSafe

-- the big scores are houses too, added from the config (never saved to houses.json)
local function addBigScores()
    for key, big in pairs(HR.BigScores or {}) do
        S.Houses[big.id] = { id = big.id, tier = big.tier, shell = big.shell, door = big.door, label = big.label, skip = 'bigscore', bigScore = key }
    end
end

local function loadData()
    local raw = LoadResourceFile(RES, 'data/houses.json')
    local list = raw and json.decode(raw) or {}
    S.Houses = {}
    for _, house in ipairs(list) do
        if house.id and house.door and HR.Tiers[house.tier] then S.Houses[house.id] = house end
    end
    -- buyers stand at some front doors: those houses are off the list
    for _, buyer in pairs(HR.Buyers or {}) do
        local house = buyer.houseId and S.Houses[buyer.houseId]
        if house then house.skip = house.skip or 'buyer' end
    end
    addBigScores()
    raw = LoadResourceFile(RES, 'data/shells.json')
    S.Shells = raw and json.decode(raw) or {}
    local total, perTier = 0, {}
    for _, house in pairs(S.Houses) do
        if not house.bigScore then
            total = total + 1
            if not house.skip then perTier[house.tier] = (perTier[house.tier] or 0) + 1 end
        end
    end
    print(('[zro-crimes:houses] %d houses loaded (tier 1: %d, tier 2: %d, tier 3: %d)'):format(total, perTier[1] or 0, perTier[2] or 0, perTier[3] or 0))
    if total == 0 then warn('no houses yet: stand at a front door and use /hr_addhouse [tier]') end
    for _, tier in ipairs(HR.Tiers) do
        local ready = 0
        for _, key in ipairs(tier.shells) do if hasSpots(key) then ready = ready + 1 end end
        if ready == 0 then warn(('no %s shell has loot spots yet: place some with /hr_shell'):format(tier.label)) end
    end
end

local function saveData()
    local list = {}
    for _, house in pairs(S.Houses) do
        if not house.bigScore then
            local copy = {}
            for k, v in pairs(house) do copy[k] = v end
            if copy.skip == 'buyer' then copy.skip = nil end
            list[#list + 1] = copy
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    SaveResourceFile(RES, 'data/houses.json', json.encode(list, { indent = true }), -1)
    SaveResourceFile(RES, 'data/shells.json', json.encode(S.Shells, { indent = true }), -1)
end

local function broadcastData(target)
    TriggerClientEvent('zro-crimes:hr:data', target or -1, S.Houses, S.Shells)
end

local function nextHouseId()
    local id = 0
    for houseId, house in pairs(S.Houses) do
        if not house.bigScore then id = math.max(id, houseId) end
    end
    return id + 1
end

---------------------------------------------------------------------------------------------------
-- Dispatch
---------------------------------------------------------------------------------------------------

-- b (optional): the break-in this is about. It's now a reported job (crime scene, no clean bonus), and any
-- unmasked camera footage goes with the call.
local function dispatch(house, message, priority, b)
    if b then
        b.reported = true
        b.dirty = true
        local seen = b.footageCount or 0
        if seen > 0 then
            local descs = {}
            for _, d in pairs(b.footage or {}) do descs[#descs + 1] = d end
            message = ('%s. Camera caught %d unmasked suspect%s (%s)'):format(message, seen, seen == 1 and '' or 's', table.concat(descs, ', '))
            b.footageReported = seen
        end
    end
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    TriggerEvent('ps-dispatch:server:notify', {
        message = message,
        codeName = 'houserobbery',
        code = '10-90',
        icon = 'fas fa-house',
        priority = priority or 2,
        coords = vec(house.door),
        street = house.label,
        jobs = { 'leo' },
    })
end
S.dispatch = dispatch

---------------------------------------------------------------------------------------------------
-- Documents
---------------------------------------------------------------------------------------------------

-- the document slot for a house in someone's pockets
local function documentFor(src, houseId)
    local slots = exports.ox_inventory:Search(src, 'slots', 'house_document') or {}
    for _, slot in pairs(slots) do
        local meta = slot.metadata
        if meta and meta.houseId == houseId and (meta.expires or 0) > os.time() then return slot, meta end
    end
end
S.documentFor = documentFor

local LeadHints = {
    mail = 'Reading between the lines, nobody is home every day between %s.',
    vacation = 'A hold-mail notice: they are away. The house is empty every day between %s at least.',
    nightshift = 'A pay slip for night shifts. Out of the house between %s. Sometimes home early.',
    insider = 'Nobody is home every day between %s. The cleaner gave Dee the alarm code.',
    collector = 'Reading between the lines, nobody is home every day between %s.',
    bigscore = 'The owner is out of town. The place is empty.',
}

-- the document's text: the window, plus whatever casing turned up
local function documentText(lead, house)
    local window = ('%s and %s'):format(clockText(lead.from), clockText(lead.to))
    local text = ('Addressed to %s. ' .. (LeadHints[lead.type] or LeadHints.mail)):format(house.label, window)
    local lines = {}
    for _, card in ipairs(HR.Casing.cards) do
        if lead.cards and lead.cards[card] then lines[#lines + 1] = lead.cards[card] end
    end
    if #lines > 0 then text = text .. '\n\nCased: ' .. table.concat(lines, ' ') end
    return text, window
end
S.documentText = documentText

local function giveDocument(src, lead, house)
    local text, window = documentText(lead, house)
    local metadata = {
        houseId = house.id,
        leadId = lead.id,
        from = lead.from,
        to = lead.to,
        expires = lead.expires,
        label = (lead.type == 'bigscore' and 'Contract: ' or 'Mail: ') .. house.label,
        description = text,
    }
    if not exports.ox_inventory:CanCarryItem(src, 'house_document', 1, metadata) then return false end
    return exports.ox_inventory:AddItem(src, 'house_document', 1, metadata), window
end
S.giveDocument = giveDocument

-- rewrite the document text after casing (only the slot of the player who cased it)
function S.refreshDocument(src, lead)
    local house = S.Houses[lead.house]
    local slot = house and documentFor(src, house.id)
    if not slot then return end
    local meta = slot.metadata
    meta.description = documentText(lead, house)
    exports.ox_inventory:SetMetadata(src, slot.slot, meta)
end

local function giveCode(src, house, code)
    local metadata = {
        houseId = house.id,
        code = code,
        label = 'Alarm code: ' .. house.label,
        description = ('The alarm code for %s: %s'):format(house.label, code),
    }
    if exports.ox_inventory:CanCarryItem(src, HR.Alarm.codeItem, 1, metadata) then
        exports.ox_inventory:AddItem(src, HR.Alarm.codeItem, 1, metadata)
        return true
    end
    return false
end
S.giveCode = giveCode

---------------------------------------------------------------------------------------------------
-- Leads
---------------------------------------------------------------------------------------------------

local function clearLead(id)
    local lead = id and S.Leads[id]
    if not lead then return end
    S.Leads[id] = nil
    if S.LeadOf[lead.cid] == id then S.LeadOf[lead.cid] = nil end
    if S.HouseLead[lead.house] == id then S.HouseLead[lead.house] = nil end
    local player = QBCore.Functions.GetPlayerByCitizenId(lead.cid)
    if player then TriggerClientEvent('zro-crimes:hr:lead', player.PlayerData.source, nil) end
end
S.clearLead = clearLead

local function leadView(lead)
    if not lead then return nil end
    local house = S.Houses[lead.house]
    if not house then return nil end
    return { id = lead.id, house = house.id, label = house.label, mail = house.mail or house.door, checked = lead.checked, type = lead.type }
end
S.leadView = leadView

local function freeHouses(tier)
    local now = os.time()
    local list = {}
    for id, house in pairs(S.Houses) do
        if house.tier == tier and not house.skip and not S.HouseLead[id] and not S.Breakins[id] and not S.Scenes[id] and (S.Cooldown[id] or 0) <= now then
            list[#list + 1] = house
        end
    end
    return list
end

-- mostly city leads; now and then one out in the county (Sandy, Grapeseed, Paleto) if the tier has enough of them
local function pickHouse(options)
    local city, county = {}, {}
    for _, house in ipairs(options) do
        local list = house.region == 'county' and county or city
        list[#list + 1] = house
    end
    if #city > 0 and #county >= 10 then
        return pick(math.random() < (HR.Lead.countyChance or 0.25) and county or city)
    end
    return pick(options)
end

-- a shell for this tier that has loot spots; shells with none yet are skipped
local function pickShell(tier)
    local ready = {}
    for _, key in ipairs(tier.shells) do
        if hasSpots(key) then ready[#ready + 1] = key end
    end
    if #ready > 0 then return pick(ready) end
    warn(('no %s shell has loot spots yet: place some with /hr_shell'):format(tier.label))
    return pick(tier.shells)
end

local function leadType(key)
    for _, t in ipairs(HR.LeadTypes) do
        if t.key == key then return t end
    end
end
S.leadType = leadType

-- what this house has, decided when Dee hands out the lead (so casing can tell you about it)
local function rollProps(house, ltype, big)
    local tier = HR.Tiers[house.tier]
    local props = {}
    props.shell = (big and big.shell) or (house.shell and HR.Shells[house.shell] and house.shell) or pickShell(tier)
    props.alarm = big ~= nil or tier.alarm == true or (ltype and ltype.alarm == true) or false
    props.code = ('%04d'):format(math.random(0, 9999))
    if big then
        props.dog = big.dog and pick(HR.Dogs.big) or nil
        props.cameras = big.cameras or 0
        props.key, props.stash = false, false
    else
        if math.random() < (tier.dogChance or 0) then
            props.dog = math.random() < HR.Dogs.bigChance and pick(HR.Dogs.big) or pick(HR.Dogs.small)
        end
        props.cameras = tier.cameras or 0
        props.key = math.random() < (tier.keyChance or 0)
        props.stash = math.random() < (tier.stashChance or 0)
    end
    if props.dog then
        props.dogBig = false
        for _, model in ipairs(HR.Dogs.big) do if model == props.dog then props.dogBig = true end end
    end
    props.safe = shellHasSafe(props.shell)
    props.safeCode = {}
    for i = 1, HR.Safe.digits[house.tier] or 3 do props.safeCode[i] = math.random(0, 99) end
    S.emit('leadProps', props, house, ltype, big)
    return props
end

local function newLead(cid, house, typeKey, big)
    local ltype = leadType(typeKey) or leadType('mail')
    lastLead = lastLead + 1
    local now = gameMinute()
    local from, to
    if big then
        from, to = 0, 1440 -- always empty
    elseif ltype.fixed then
        from, to = ltype.fixed[1], ltype.fixed[2]
    else
        from = (now + math.random(HR.Lead.startIn[1], HR.Lead.startIn[2])) % 1440
        from = from - from % 15 -- round to the quarter hour, reads better on paper
        to = (from + (ltype.length or HR.Lead.length)) % 1440
    end
    local lead = {
        id = lastLead, cid = cid, house = house.id, tier = house.tier, type = big and 'bigscore' or ltype.key,
        from = from, to = to,
        expires = os.time() + HR.Lead.expires * 60,
        checked = big ~= nil,
        cards = {},
        props = rollProps(house, ltype, big),
        bigScore = big and house.bigScore or nil,
    }
    -- night shift: sometimes they come home early (a minute inside the window)
    if ltype.earlyChance and math.random() < ltype.earlyChance then
        local span = (to - from) % 1440
        lead.props.early = (from + math.floor(span * (0.4 + math.random() * 0.45))) % 1440
    end
    lead.returns = not big and not ltype.noReturn
    S.Leads[lead.id] = lead
    S.LeadOf[cid] = lead.id
    S.HouseLead[house.id] = lead.id
    return lead, ltype
end
S.newLead = newLead

local function tierList(src)
    local lvl = level(src)
    local tiers = {}
    for key, tier in ipairs(HR.Tiers) do
        tiers[#tiers + 1] = { key = key, label = tier.label, blurb = tier.blurb, level = tier.level, unlocked = lvl >= tier.level }
    end
    return tiers, lvl
end

local function typeList(src, tierKey)
    local trust = rep(src)
    local list = {}
    for _, t in ipairs(HR.LeadTypes) do
        list[#list + 1] = {
            key = t.key, label = t.label, text = t.text, rep = t.rep, unlocked = trust >= t.rep,
            price = t.price and t.price[tierKey or 1] or nil,
        }
    end
    return list
end

lib.callback.register('zro-crimes:hr:talk', function(src)
    local cid = citizenId(src)
    if not cid then return nil end
    local tiers, lvl = tierList(src)
    local wait = math.max(0, (S.LeadWait[cid] or 0) - os.time())
    local trust = rep(src)
    return {
        tiers = tiers, level = lvl, lead = leadView(S.Leads[S.LeadOf[cid]]), cooldown = wait,
        rep = trust, title = repTitle(trust),
    }
end)

lib.callback.register('zro-crimes:hr:leadTypes', function(src, tierKey)
    return typeList(src, tonumber(tierKey))
end)

lib.callback.register('zro-crimes:hr:requestLead', function(src, tierKey, typeKey)
    local cid = citizenId(src)
    tierKey = tonumber(tierKey) or 0
    local tier = HR.Tiers[tierKey]
    if not cid or not tier then return false, 'none' end
    if not near(src, vec(HR.Contact.coords), 6.0) then return false, 'none' end

    local current = S.Leads[S.LeadOf[cid]]
    if current then return false, 'haveLead', S.Houses[current.house] and S.Houses[current.house].label end
    local wait = (S.LeadWait[cid] or 0) - os.time()
    if wait > 0 then return false, 'cooldown', timeText(wait) end
    if level(src) < tier.level then return false, 'locked' end
    if policeOnDuty() < tier.police then return false, 'police' end
    local ltype = leadType(typeKey) or leadType('mail')
    if rep(src) < ltype.rep then return false, 'locked' end

    local options = freeHouses(tierKey)
    if #options == 0 then return false, 'none' end

    local price = ltype.price and ltype.price[tierKey] or 0
    if price > 0 and not takeCash(src, price) then return false, 'poor', price end

    local house = pickHouse(options)
    local lead = newLead(cid, house, ltype.key)
    S.LeadWait[cid] = os.time() + HR.Lead.cooldown * 60

    local extra = {}
    -- insider: the alarm code up front. The Insider perk: sometimes it's thrown in for free.
    if lead.props.alarm and (ltype.code or (perk(src, 'insider') and math.random() < 0.3)) then
        if giveCode(src, house, lead.props.code) then extra.code = ltype.code and 'paid' or 'free' end
    end
    if ltype.collector then
        local want = pick(HR.Collector.items[tierKey] or HR.Collector.items[1])
        lead.collector = want
        S.emit('collector', src, cid, want)
        local def = exports.ox_inventory:Items(want)
        extra.collector = def and def.label or want
    end
    log(('lead %d (%s): %s -> house %d'):format(lead.id, lead.type, cid, house.id))
    return true, leadView(lead), extra
end)

lib.callback.register('zro-crimes:hr:checkMail', function(src, leadId)
    local cid = citizenId(src)
    local lead = S.Leads[tonumber(leadId) or 0]
    if not cid or not lead or lead.cid ~= cid then return false, 'Nothing for you in there.' end
    if lead.checked then return false, 'You already went through it.' end
    local house = S.Houses[lead.house]
    if not house then clearLead(lead.id) return false, 'Nothing here.' end
    if not near(src, vec(house.mail or house.door), 4.0) then return false, 'Get closer.' end

    local ok, window = giveDocument(src, lead, house)
    if not ok then return false, "You can't carry anything else." end
    lead.checked = true

    if math.random() < HR.Lead.mailWitness then
        dispatch(house, 'Neighbour reports someone going through mail', 3)
    end
    return true, window
end)

---------------------------------------------------------------------------------------------------
-- Break-ins
---------------------------------------------------------------------------------------------------

local function shellOrigin(house, shellKey)
    local def = HR.Shells[shellKey]
    if def and def.origin then return def.origin end -- real interior: always the same spot, buckets keep crews apart
    local base = vector3(house.door.x, house.door.y, house.door.z - HR.ShellDepth)
    local origin = base
    local tries = 0
    local clash = true
    while clash and tries < 20 do
        clash = false
        for _, other in pairs(S.Breakins) do
            local o = other.fixed and vector3(1e6, 1e6, 0.0) or other.origin
            if #(vector2(o.x, o.y) - vector2(origin.x, origin.y)) < HR.ShellSpacing and math.abs(o.z - origin.z) < 30.0 then
                clash = true
                break
            end
        end
        if clash then
            tries = tries + 1
            origin = base + vector3(HR.ShellSpacing * tries, 0.0, 0.0)
        end
    end
    return origin
end

-- spots: the shell's own (index 1..n) plus ones that turn up during the job (wall safes: 1000 + n)
local function spotOf(b, index)
    index = tonumber(index) or 0
    if index > 1000 then return b.extra[index - 1000] end
    local shell = S.Shells[b.shell] or {}
    return shell.spots and shell.spots[index]
end
S.spotOf = spotOf

local function spotWorld(b, spot)
    return b.origin + vector3(spot.x, spot.y, spot.z)
end
S.spotWorld = spotWorld

local function toInside(b, event, ...)
    for src in pairs(b.inside) do TriggerClientEvent(event, src, ...) end
end
S.toInside = toInside

local function canEnter(b, src)
    if b.allowed[src] then return true end
    local group = b.groupId and groupOf(src)
    return group ~= nil and group == b.groupId
end

local function ownerSpot(b)
    local shell = S.Shells[b.shell] or {}
    if b.ownerState == 'asleep' or b.ownerState == 'sitting' then return shell.bed or shell.owner end
    return shell.owner or shell.bed
end

local function view(b, src)
    local shell = S.Shells[b.shell] or {}
    local spots = {}
    for i, spot in ipairs(shell.spots or {}) do
        spots[i] = {
            type = spot.type, x = spot.x, y = spot.y, z = spot.z, h = spot.h,
            prop = spot.prop, take = spot.take, label = spot.label, tz = spot.tz, hide = spot.hide, ground = spot.ground,
            searched = b.searched[i] == true,
        }
    end
    local extra = {}
    for i, spot in ipairs(b.extra) do
        extra[i] = { type = spot.type, x = spot.x, y = spot.y, z = spot.z, h = spot.h, label = spot.label, tz = spot.tz, wall = spot.wall, searched = b.searched[1000 + i] == true }
    end
    local now = os.time()
    local home = ownerSpot(b)
    local v = {
        house = b.house.id,
        tier = b.house.tier,
        shell = b.shell,
        origin = b.origin,
        controller = b.controller, -- the client that drives the owner and the dog
        mode = b.mode,
        scene = b.scene,
        occupancy = b.occupancy,
        owner = b.ownerState,
        ownerNet = b.ownerNet,
        ownerTarget = b.ownerTarget,
        ownerHome = home and { x = home.x, y = home.y, z = home.z, h = home.h } or nil,
        bedAnim = shell.bedAnim,
        hasBed = shell.bed ~= nil,
        investigate = b.investigate and b.investigate.pos or nil,
        alarm = b.alarm,
        alarmLeft = b.alarm == 'armed' and math.max(0, b.alarmEnds - now) or 0,
        panel = shell.panel,
        back = (shell.back and b.house.window) and shell.back or nil,
        silent = b.alarm == 'silent' or b.silentCalled == true,
        noise = b.noise,
        dark = b.power == false,
        -- the hidden stash only shows for whoever can see it: cased, or the Keen Eye perk
        stash = (b.stash and (b.stashKnown or perk(src, 'keen_eye'))) and b.stash or nil,
        stashTaken = b.searched['stash'] == true,
        spots = spots,
        extra = extra,
    }
    S.emit('view', b, v, src)
    return v
end
S.view = view

local function syncAll(b)
    for src in pairs(b.inside) do TriggerClientEvent('zro-crimes:hr:state', src, view(b, src)) end
end
S.syncAll = syncAll

local function goLoud(b, why)
    if b.mode == 'loud' then return end
    b.mode = 'loud'
    b.dirty = true
    log(('house %d went loud: %s'):format(b.house.id, why or ''))
    syncAll(b)
end
S.goLoud = goLoud

local function triggerAlarm(b, why)
    if b.alarm == 'triggered' then return end
    b.alarm = 'triggered'
    b.dirty = true
    local delay = b.hotExit and 15000 or 0
    local houseId = b.house.id
    SetTimeout(delay, function()
        if S.Breakins[houseId] ~= b then return end
        dispatch(b.house, 'Burglar alarm activated', 2, b)
    end)
    toInside(b, 'zro-crimes:hr:notify', 'The alarm is going off. Grab what you can and go.', 'error')
    toInside(b, 'zro-crimes:hr:sound', 'alarm')
    goLoud(b, why or 'alarm')
end
S.triggerAlarm = triggerAlarm

-- a failed panel: the keypad goes red and police are called in a minute or so. The crew doesn't know when.
local function silentAlarm(b, why)
    if b.alarm ~= 'armed' then return end
    b.alarm = 'silent'
    b.dirty = true
    b.silentAt = os.time() + math.random(HR.Alarm.silentDelay[1], HR.Alarm.silentDelay[2])
    toInside(b, 'zro-crimes:hr:notify', 'The keypad flashed red, then went quiet. That was a silent alarm. Move.', 'error')
    log(('house %d silent alarm: %s'):format(b.house.id, why or ''))
    syncAll(b)
end
S.silentAlarm = silentAlarm

local function deleteOwner(b)
    if b.ownerEntity and DoesEntityExist(b.ownerEntity) then DeleteEntity(b.ownerEntity) end
    b.ownerEntity, b.ownerNet = nil, nil
end

local function hiddenList(b)
    local list = {}
    for src in pairs(b.hidden) do
        if b.inside[src] then list[#list + 1] = src end
    end
    return list
end

-- the owner gave up looking: anyone hiding gets the XP (once per job)
local function hidingPaidOff(b)
    for _, src in ipairs(hiddenList(b)) do
        if not b.hidePaid[src] then
            b.hidePaid[src] = true
            addXP(src, HR.XP.hide, 'Stayed hidden')
        end
    end
end

-- properly awake: they run (and call it in) or, sometimes, grab a gun
local function alertOwner(b, culprit, why)
    local s = b.ownerState
    if s ~= 'asleep' and s ~= 'sitting' and s ~= 'awake' and s ~= 'investigating' and s ~= 'arriving' then return end
    b.wokeUp = true
    b.investigate = nil
    b.ownerTarget = culprit
    local armed = math.random() < (HR.Owner.armedChance[b.house.tier] or 0)
    if armed then
        b.ownerState = 'hostile'
        dispatch(b.house, 'Shots fired: homeowner confronting intruders', 1, b)
        goLoud(b, 'owner armed')
        toInside(b, 'zro-crimes:hr:notify', "They've got a gun!", 'error')
    else
        b.ownerState = 'fled'
        b.fleeAt = os.time() + 5
        b.callAt = os.time() + HR.Owner.callDelay
        toInside(b, 'zro-crimes:hr:notify', "They're panicking. Hold them at gunpoint, or they're out the door and calling the cops.", 'error')
    end
    log(('house %d owner alerted (%s): %s'):format(b.house.id, why or '', b.ownerState))
    syncAll(b)
end
S.alertOwner = alertOwner

local function spawnOwner(b, atDoor)
    local spot = ownerSpot(b)
    if not spot then
        warn(('shell "%s" has no bed/owner spot: house %d is treated as empty. Add one with /hr_spot bed or /hr_spot owner'):format(b.shell, b.house.id))
        b.occupancy, b.ownerState = 'empty', 'none'
        return false
    end
    local pos, heading
    if atDoor then
        local def = HR.Shells[b.shell]
        local door = def and def.door
        if door then
            pos, heading = vector3(door.x, door.y, door.z - 1.0), door.w
        else
            pos, heading = b.origin + vector3(spot.x, spot.y, spot.z), spot.h or 0.0
        end
    else
        pos, heading = b.origin + vector3(spot.x, spot.y, spot.z), spot.h or 0.0
    end
    local ped = CreatePed(4, joaat(pick(HR.Owner.models)), pos.x, pos.y, pos.z, heading, true, true)
    local timeout = GetGameTimer() + 3000
    while not DoesEntityExist(ped) and GetGameTimer() < timeout do Wait(25) end
    if not DoesEntityExist(ped) then
        warn('could not create the homeowner ped')
        b.occupancy, b.ownerState = 'empty', 'none'
        return false
    end
    SetEntityRoutingBucket(ped, b.bucket)
    if not atDoor then FreezeEntityPosition(ped, true) end
    SetEntityOrphanMode(ped, 2)
    b.ownerEntity = ped
    b.ownerNet = NetworkGetNetworkIdFromEntity(ped)
    return true
end

-- everyone inside a break-in is in its own routing bucket
local function toBucket(src, bucket)
    SetPlayerRoutingBucket(src, bucket)
end

local function fromBucket(src, bucket)
    if GetPlayerRoutingBucket(src) == bucket then SetPlayerRoutingBucket(src, 0) end
end

local function rewardCrew(b)
    -- the clean bonus goes to the whole crew, lookouts included, if anyone took anything
    if b.dirty or b.searchCount < 1 then return end
    local crew = {}
    for src in pairs(b.allowed) do crew[src] = true end
    for _, member in ipairs(groupMembers(b.groupId)) do crew[member] = true end
    local door = vec(b.house.door)
    for src in pairs(crew) do
        if not b.rewarded[src] and GetPlayerPing(src) > 0 and (b.entered[src] or near(src, door, 150.0)) then
            S.reward(b, src, true)
        end
    end
end

local function openScene(b)
    local houseId = b.house.id
    S.Scenes[houseId] = {
        house = b.house, shell = b.shell, origin = b.origin, bucket = b.bucket, fixed = b.fixed,
        searched = b.searched, extra = b.extra, inside = {},
        expires = os.time() + HR.Instance.scene * 60,
    }
    TriggerClientEvent('zro-crimes:hr:scene', -1, houseId, true, b.house.door)
    log(('house %d is a crime scene for %d minutes'):format(houseId, HR.Instance.scene))
end

local function closeScene(houseId)
    local scene = S.Scenes[houseId]
    if not scene then return end
    for src in pairs(scene.inside) do
        fromBucket(src, scene.bucket)
        S.InScene[src] = nil
        TriggerClientEvent('zro-crimes:hr:kicked', src, scene.house.door)
    end
    S.Scenes[houseId] = nil
    TriggerClientEvent('zro-crimes:hr:scene', -1, houseId, false)
end

local function closeBreakin(houseId, why)
    local b = S.Breakins[houseId]
    if not b then return end
    for src in pairs(b.inside) do
        fromBucket(src, b.bucket)
        S.InHouse[src] = nil
        TriggerClientEvent('zro-crimes:hr:kicked', src, b.house.door)
    end
    deleteOwner(b)
    S.emit('close', b, why)
    rewardCrew(b)
    S.Breakins[houseId] = nil
    S.PowerCut[houseId] = nil
    S.Cooldown[houseId] = os.time() + HR.Instance.cooldown * 60
    if b.leadId then clearLead(b.leadId) end
    TriggerClientEvent('zro-crimes:hr:open', -1, houseId, false)
    -- zip-tied owner gets free and reports an armed home invasion
    if b.ownerState == 'tied' then
        local house = b.house
        SetTimeout(HR.Owner.invasionDelay * 1000, function()
            dispatch(house, 'Homeowner reports an armed home invasion. They were tied up', 1)
        end)
    end
    if b.reported and why ~= 'deleted' and why ~= 'admin' then openScene(b) end
    log(('house %d closed (%s)'):format(houseId, why or ''))
end
S.closeBreakin = closeBreakin

local function enterBreakin(b, src)
    b.inside[src] = true
    if not b.controller or not b.inside[b.controller] then b.controller = src end
    b.allowed[src] = true
    b.entered[src] = true
    b.joinedAt[src] = os.time()
    b.lastInside = os.time()
    S.InHouse[src] = b.house.id
    toBucket(src, b.bucket)
    if b.bigScore then
        local cid = citizenId(src)
        if cid then S.BigDone[cid] = true end
    end
    S.emit('enter', b, src)
    return view(b, src)
end

local function createBreakin(src, house, method, lead)
    local now = os.time()
    local minute = gameMinute()
    local props = lead and lead.props or rollProps(house, leadType('mail'))
    local occupancy = 'empty'
    if lead and lead.bigScore then
        occupancy = 'empty'
    elseif not (lead and inWindow(minute, lead.from, lead.to)) then
        occupancy = isNight(minute) and 'asleep' or 'awake'
    elseif props.early and inWindow(minute, props.early, lead.to) then
        occupancy = 'awake' -- home early from the night shift
    end
    local tier = HR.Tiers[house.tier]
    local shellKey = props.shell
    if not shellKey or not HR.Shells[shellKey] then shellKey = pickShell(tier) end
    local loud = method == 'force' or method == 'kick'
    local big = lead and lead.bigScore and HR.BigScores[lead.bigScore]

    local b = {
        house = house,
        shell = shellKey,
        origin = shellOrigin(house, shellKey),
        fixed = HR.Shells[shellKey] and HR.Shells[shellKey].origin ~= nil,
        bucket = HR.BucketBase + house.id,
        mode = loud and 'loud' or 'stealth',
        method = method,
        occupancy = occupancy,
        startedHome = occupancy ~= 'empty',
        ownerState = occupancy == 'empty' and 'none' or occupancy,
        alarm = 'none',
        searched = {},
        searchCount = 0,
        noise = 0,
        inside = {},
        allowed = { [src] = true },
        entered = {},
        joinedAt = {},
        searchedBy = {},
        rewarded = {},
        hidden = {},
        hidePaid = {},
        extra = {},
        serials = {},
        groupId = groupOf(src),
        leadId = lead and lead.id or nil,
        lead = lead,
        props = props,
        code = props.code,
        safeCode = props.safeCode,
        power = not ((S.PowerCut[house.id] or 0) > now),
        bigScore = lead and lead.bigScore or nil,
        startedAt = now,
        lastInside = now,
        dirty = loud,
        hotExit = perk(src, 'hot_exit'),
        stashKnown = lead and lead.cards and lead.cards.stash ~= nil or false,
    }
    S.Breakins[house.id] = b
    SetRoutingBucketPopulationEnabled(b.bucket, false)

    -- allow the whole crew in (a crew member who already did a big score this restart stays out)
    for _, member in ipairs(groupMembers(b.groupId)) do b.allowed[member] = true end

    if b.occupancy ~= 'empty' then spawnOwner(b) end

    -- owners on a mail / night shift lead come home when the window ends
    if lead and lead.returns and b.occupancy == 'empty' then
        b.returnMinute = props.early or lead.to
    end

    -- a hidden stash at one of the ordinary spots
    if props.stash then
        local options = {}
        for i, spot in ipairs((S.Shells[shellKey] or {}).spots or {}) do
            if spot.type == 'drawer' or spot.type == 'cabinet' or spot.type == 'wardrobe' then options[#options + 1] = i end
        end
        if #options > 0 then b.stash = pick(options) end
    end

    local alarmOn = props.alarm and b.power
    if b.mode == 'loud' then
        b.alarm = alarmOn and 'triggered' or 'none'
        local text = alarmOn and 'Burglar alarm activated' or (method == 'kick' and 'Break-in reported: door kicked in' or 'Break-in reported: door forced')
        SetTimeout(b.hotExit and 15000 or 0, function()
            if S.Breakins[house.id] == b then dispatch(house, text, 2, b) end
        end)
        if b.ownerState == 'asleep' or b.ownerState == 'awake' then
            SetTimeout(2500, function() if S.Breakins[house.id] == b then alertOwner(b, src, 'door') end end)
        end
    elseif alarmOn and b.occupancy == 'empty' then
        b.alarm = 'armed'
        b.alarmEnds = now + (big and big.alarmTime or HR.Alarm.time) + (perk(src, 'alarm_whisperer') and 10 or 0)
    end

    S.emit('create', b, src, method, lead)

    for member in pairs(b.allowed) do TriggerClientEvent('zro-crimes:hr:open', member, house.id, true) end
    log(('house %d broken into by %s (%s, %s, shell %s)'):format(house.id, src, b.mode, b.occupancy, shellKey))
    return b
end

-- methods: 'lockpick' | 'bump' | 'key' | 'window' (pry) | 'cut' (glass cutter) | 'force' (crowbar) | 'kick'
local EntryItems = {
    window = function() return { HR.Entry.windowItem }, 'You need a screwdriver set.' end,
    cut = function() return { HR.Entry.cutItem }, 'You need a glass cutter.' end,
    force = function() return { HR.Entry.forceItem }, 'You need a crowbar.' end,
    bump = function() return { HR.Entry.bumpItem }, 'You need a bump key.' end,
    lockpick = function() return HR.Entry.lockpickItems, 'You need a lockpick.' end,
}

local function entryTime(src, method)
    if method == 'window' then return HR.Entry.windowTime end
    if method == 'cut' then return HR.Entry.cutTime end
    if method == 'force' then return HR.Entry.forceTime * (perk(src, 'breacher') and 0.6 or 1.0) end
    if method == 'bump' then return HR.Entry.bumpTime end
    if method == 'key' then return HR.Entry.keyTime end
    return 0
end
S.entryTime = entryTime

local function houseKeySlot(src, houseId)
    local slots = exports.ox_inventory:Search(src, 'slots', HR.Entry.keyItem) or {}
    for _, slot in pairs(slots) do
        if slot.metadata and slot.metadata.houseId == houseId then return slot end
    end
end
S.houseKeySlot = houseKeySlot

lib.callback.register('zro-crimes:hr:startEntry', function(src, houseId, method)
    local house = S.Houses[tonumber(houseId) or 0]
    if not house or S.InHouse[src] or S.InScene[src] then return false, 'Not now.' end
    local throughWindow = method == 'window' or method == 'cut'
    local spot = throughWindow and house.window or house.door
    if not spot or not near(src, vec(spot), 3.0) then return false, 'Get closer.' end
    if S.Breakins[house.id] then return false, 'Someone already got in.' end
    if S.Scenes[house.id] then return false, 'Police tape. Not a chance.' end
    if (S.Cooldown[house.id] or 0) > os.time() then return false, 'Looks like this place was just hit. The owners are on edge.' end

    local slot, meta = documentFor(src, house.id)
    if not slot then return false, "You don't know enough about this place." end
    if house.bigScore then
        local cid = citizenId(src)
        if cid and S.BigDone[cid] then return false, "You've already done one of these. Lay low." end
    end

    local tier = HR.Tiers[house.tier]
    local loud = method == 'force' or method == 'kick'
    local needed = tier.police + (loud and HR.Loud.extraPolice or 0)
    if policeOnDuty() < needed then return false, 'Something feels off. Not now.' end

    local item, kicks
    if method == 'key' then
        if not houseKeySlot(src, house.id) then return false, "You don't have a key to this place." end
    elseif method == 'kick' then
        if tier.reinforced or house.bigScore then return false, "This door isn't going anywhere. You'd need a crowbar." end
        kicks = math.random(HR.Entry.kicks[1], HR.Entry.kicks[2]) - (perk(src, 'breacher') and 1 or 0)
        kicks = math.max(1, kicks)
    elseif EntryItems[method] then
        if method == 'window' then
            if not house.window then return false, 'No way in here.' end
            if tier.reinforced then return false, "The glass is reinforced. You'd need to cut it." end
        elseif method == 'cut' then
            if not house.window then return false, 'No way in here.' end
        elseif method == 'bump' and (tier.reinforced or house.bigScore) then
            return false, 'Good lock. A bump key won\'t touch it.'
        end
        local items, missing = EntryItems[method]()
        item = hasAny(src, items)
        if not item then return false, missing end
    else
        return false, 'Not now.'
    end

    Pending[src] = { house = house.id, method = method, at = GetGameTimer(), item = item, leadId = meta.leadId, kicks = kicks }
    return true, { kicks = kicks, time = entryTime(src, method) }
end)

-- a failed pick or bump: the tool might break, a neighbour might notice
local function failedPick(src, house, pending)
    local base = pending.method == 'bump' and HR.Entry.bumpBreak or HR.Entry.breakChance
    local broke = math.random() < pickBreak(src, base)
    if broke and pending.item then exports.ox_inventory:RemoveItem(src, pending.item, 1) end
    if math.random() < (HR.Entry.neighbourChance[house.tier] or 0) then
        dispatch(house, 'Suspicious person trying doors', 3)
    end
    addXP(src, HR.XP.pickFail, 'Lockpicking', HR.LockSkill)
    if pending.method == 'bump' then return broke and 'The bump key snapped.' or "The pins wouldn't jump." end
    return broke and 'Your lockpick snapped.' or "It didn't give."
end

lib.callback.register('zro-crimes:hr:finishEntry', function(src, houseId, success)
    local pending = Pending[src]
    Pending[src] = nil
    local house = S.Houses[tonumber(houseId) or 0]
    if not pending or not house or pending.house ~= house.id then return false, 'Not now.' end
    if success == 'cancel' then return false, 'You stopped.' end
    if S.Breakins[house.id] then return false, 'Someone already got in.' end
    local throughWindow = pending.method == 'window' or pending.method == 'cut'
    local spot = throughWindow and house.window or house.door
    if not near(src, vec(spot), 4.0) then return false, 'You moved away.' end

    local minTime = entryTime(src, pending.method) * 0.8
    if pending.method == 'kick' then minTime = HR.Entry.kickTime * 0.8 * (pending.kicks or 1) end
    if pending.method == 'lockpick' then minTime = 1500 end
    if GetGameTimer() - pending.at < minTime then return false, 'Not now.' end

    if (pending.method == 'lockpick' or pending.method == 'bump') and not success then
        return false, failedPick(src, house, pending)
    end
    if success == false then return false, 'You stopped.' end

    -- bump keys wear out even when they work
    if pending.method == 'bump' and math.random() < pickBreak(src, HR.Entry.bumpBreak) * 0.5 then
        exports.ox_inventory:RemoveItem(src, pending.item, 1)
        notify(src, 'The bump key bent. That was its last door.', 'error')
    end
    if pending.method == 'lockpick' then addXP(src, HR.XP.lockpick, 'Picked a door', HR.LockSkill) end
    if pending.method == 'bump' then addXP(src, HR.XP.bump, 'Bumped a lock', HR.LockSkill) end
    if pending.method == 'key' then
        local key = houseKeySlot(src, house.id)
        if key then exports.ox_inventory:RemoveItem(src, HR.Entry.keyItem, 1, nil, key.slot) end
    end

    -- the document is used up getting in
    local slot, meta = documentFor(src, house.id)
    if not slot then return false, "You don't know enough about this place." end
    exports.ox_inventory:RemoveItem(src, 'house_document', 1, nil, slot.slot)

    local lead = S.Leads[meta.leadId or pending.leadId]
    local b = createBreakin(src, house, pending.method, lead)
    return true, enterBreakin(b, src)
end)

-- join a break-in that's already open (crew)
lib.callback.register('zro-crimes:hr:enter', function(src, houseId)
    local b = S.Breakins[tonumber(houseId) or 0]
    if not b or S.InHouse[src] or S.InScene[src] then return false, 'Not now.' end
    if not canEnter(b, src) then return false, "It's locked." end
    if b.bigScore and not b.entered[src] then
        local cid = citizenId(src)
        if cid and S.BigDone[cid] then return false, "You've already done one of these. Lay low." end
    end
    local doorNear = near(src, vec(b.house.door), 3.0) or (b.house.window and near(src, vec(b.house.window), 3.0))
    if not doorNear then return false, 'Get closer.' end
    return true, enterBreakin(b, src)
end)

function S.reward(b, src, atClose)
    if b.rewarded[src] then return end
    local tookSomething = (b.searchedBy[src] or 0) >= 1
    local clean = not b.dirty
    if not tookSomething and not (clean and b.searchCount >= 1 and (b.entered[src] or atClose)) then return end
    b.rewarded[src] = true
    local tier = HR.Tiers[b.house.tier]
    local big = b.bigScore and HR.BigScores[b.bigScore]
    local xp, why
    if not clean then
        xp, why = big and big.loudXP or tier.loudXP, 'House robbery (loud)'
        addRep(src, b.bigScore and HR.Rep.bigScore or HR.Rep.loud)
    else
        xp, why = big and big.cleanXP or tier.cleanXP, 'Clean house robbery'
        if b.startedHome then xp, why = math.floor(xp * HR.XP.ownerHome), 'Clean robbery with someone home' end
        local phantom = not b.wokeUp and not b.reported and (b.footageCount or 0) == 0 and b.alarm ~= 'triggered' and b.alarm ~= 'silent' and not b.silentCalled
        if phantom and perk(src, 'phantom') then xp, why = math.floor(xp * HR.XP.phantom), why .. ' (Phantom)' end
        addRep(src, b.bigScore and HR.Rep.bigScore or HR.Rep.clean)
    end
    addXP(src, xp, why)
end

local function leave(src, gotAway)
    local houseId = S.InHouse[src]
    S.InHouse[src] = nil
    Searching[src] = nil
    local b = houseId and S.Breakins[houseId]
    if not b then return nil end
    b.inside[src] = nil
    b.hidden[src] = nil
    b.lastInside = os.time()
    fromBucket(src, b.bucket)
    if b.controller == src then
        b.controller = next(b.inside)
        if b.controller then syncAll(b) end
    end
    if gotAway then S.reward(b, src) end
    return b
end
S.leave = leave

lib.callback.register('zro-crimes:hr:exit', function(src, how)
    local sceneId = S.InScene[src]
    if sceneId then
        local scene = S.Scenes[sceneId]
        S.InScene[src] = nil
        if scene then
            scene.inside[src] = nil
            fromBucket(src, scene.bucket)
            return true, scene.house.door
        end
        SetPlayerRoutingBucket(src, 0)
        return true, nil
    end
    local b = S.InHouse[src] and S.Breakins[S.InHouse[src]]
    if not b then return false end
    local shell = S.Shells[b.shell] or {}
    if how == 'back' and shell.back and b.house.window then
        if not near(src, spotWorld(b, shell.back), 4.0) then return false end
        leave(src, true)
        return true, b.house.window
    end
    leave(src, true)
    return true, b.house.door
end)

---------------------------------------------------------------------------------------------------
-- Inside: searching
---------------------------------------------------------------------------------------------------

local function insideOf(src)
    return S.InHouse[src] and S.Breakins[S.InHouse[src]]
end
S.insideOf = insideOf

local function rollLoot(tier, spotType, extraRolls, rollsOverride)
    local tbl = HR.Loot[tier] and HR.Loot[tier][spotType]
    if not tbl then return {} end
    local results = {}
    local total = 0
    for _, entry in ipairs(tbl) do total = total + entry[4] end
    for _ = 1, (rollsOverride or tbl.rolls or 1) + (extraRolls or 0) do
        if math.random() <= (tbl.chance or 1.0) and total > 0 then
            local roll = math.random() * total
            for _, entry in ipairs(tbl) do
                roll = roll - entry[4]
                if roll <= 0 then
                    local amount = math.random(entry[2], entry[3])
                    results[entry[1]] = (results[entry[1]] or 0) + amount
                    break
                end
            end
        end
    end
    return results
end
S.rollLoot = rollLoot

local function carryingBig(src)
    for item in pairs(HR.BigItems) do
        if count(src, item) > 0 then return item end
    end
end
S.carryingBig = carryingBig

-- metadata for an item from this break-in: hot goods carry a serial (one per item type per job, so they stack)
local function lootMeta(b, src, item)
    if not HR.Hot.items[item] or not S.registerSerial then return nil end
    local entry = b.serials[item]
    if not entry then
        entry = { serial = S.registerSerial(item, b.house.label), at = b.startedAt }
        b.serials[item] = entry
    end
    local minutes = HR.Hot.minutes * (perk(src, 'cool_hands') and 0.5 or 1.0)
    return { serial = entry.serial, hot = entry.at + math.floor(minutes * 60), stolen = b.house.label }
end

local function giveLoot(src, loot, b)
    local given, dropped = {}, {}
    for item, amount in pairs(loot) do
        local meta = b and lootMeta(b, src, item) or nil
        if item ~= 'money' and not exports.ox_inventory:Items(item) then
            warn(('item "%s" is missing from ox_inventory/data/items.lua'):format(item))
        elseif exports.ox_inventory:CanCarryItem(src, item, amount, meta) then
            exports.ox_inventory:AddItem(src, item, amount, meta)
            given[#given + 1] = { item = item, amount = amount }
        else
            dropped[#dropped + 1] = { item, amount, meta }
        end
    end
    if #dropped > 0 then
        local pos = pedCoords(src)
        if pos then exports.ox_inventory:CustomDrop('Loot', dropped, pos, nil, nil, GetPlayerRoutingBucket(src)) end
    end
    return given, #dropped > 0
end
S.giveLoot = giveLoot

-- what a spot type allows right now. style: careful | rummage | stash | smash
local function searchTime(b, src, spot, style)
    local spotType = HR.SpotTypes[spot.type]
    local time = spotType.time
    if style == 'rummage' then
        time = time * HR.Search.rummageSpeed * (perk(src, 'quick_hands') and HR.Search.quickHands or 1.0)
    elseif style == 'smash' then
        time = HR.Display.time
    elseif style == 'stash' then
        time = HR.SpotTypes.stash.time
    else
        time = time * (perk(src, 'light_fingers') and HR.Search.lightFingers or 1.0)
    end
    if b.mode == 'loud' and style ~= 'smash' then
        time = time * HR.Loud.searchSpeed * (perk(src, 'adrenaline') and HR.Loud.adrenaline or 1.0)
    end
    return math.floor(time)
end

local function ownerHome(b)
    local s = b.ownerState
    return s == 'asleep' or s == 'sitting' or s == 'awake' or s == 'investigating' or s == 'arriving'
end
S.ownerHome = ownerHome

local function addNoise(b, amount, src)
    if amount <= 0 then return end
    b.noise = math.min(HR.Noise.max, b.noise + amount)
    if src then b.lastNoisy = src end
end
S.addNoise = addNoise

lib.callback.register('zro-crimes:hr:searchStart', function(src, index, style)
    local b = insideOf(src)
    if not b then return false, 'Not now.' end
    index = tonumber(index) or 0
    local spot = spotOf(b, index)
    if not spot then return false, 'Nothing here.' end
    style = style or 'careful'
    local spotType = HR.SpotTypes[spot.type]
    if not spotType or spotType.safe then return false, 'Nothing here.' end
    if style == 'stash' then
        if b.stash ~= index or b.searched['stash'] then return false, 'Nothing here.' end
        if not (b.stashKnown or perk(src, 'keen_eye')) then return false, 'Nothing here.' end
    elseif b.searched[index] then
        return false, 'Already cleaned out.'
    end
    if style == 'rummage' and spotType.noRummage then style = 'careful' end
    if style == 'smash' then
        if spot.type ~= 'jewelry' or not HR.Display.tiers[b.house.tier] then return false, 'Nothing to smash.' end
        if not S.meleeInHand(src) then return false, 'You need something heavy in your hands.' end
    end
    if not near(src, spotWorld(b, spot), 3.0) then return false, 'Get closer.' end
    if spot.type == 'big' and carryingBig(src) then return false, 'Your hands are full.' end
    for other, s in pairs(Searching) do
        if other ~= src and s.house == b.house.id and s.spot == index then return false, 'Someone is on it.' end
    end
    local time = searchTime(b, src, spot, style)
    Searching[src] = { house = b.house.id, spot = index, at = GetGameTimer(), time = time, style = style }

    -- rummaging and smashing are loud while someone's home
    if style == 'rummage' and ownerHome(b) then
        addNoise(b, HR.Search.rummageNoise * (perk(src, 'quick_hands') and HR.Search.quickHands or 1.0), src)
    elseif style == 'smash' then
        addNoise(b, HR.Display.noise, src)
        if b.alarm == 'armed' then triggerAlarm(b, 'display case') end
        if not b.dirty then b.dirty = true end
    end
    return true, time
end)

lib.callback.register('zro-crimes:hr:searchFinish', function(src, index, passed)
    local s = Searching[src]
    Searching[src] = nil
    local b = insideOf(src)
    index = tonumber(index) or 0
    if not s or not b or s.house ~= b.house.id or s.spot ~= index then return false end
    local spot = spotOf(b, index)
    local spotType = spot and HR.SpotTypes[spot.type]
    if not spotType then return false end
    local style = s.style
    if style == 'stash' then
        if b.searched['stash'] then return false end
    elseif b.searched[index] then
        return false
    end
    if GetGameTimer() - s.at < s.time * 0.8 then return false end
    if not near(src, spotWorld(b, spot), 3.5) then return false, 'You moved away.' end

    if passed == false and b.mode == 'stealth' and style == 'careful' and ownerHome(b) then
        addNoise(b, HR.Noise.failedSearch, src)
    end

    if style == 'stash' then
        b.searched['stash'] = true
    else
        b.searched[index] = true
    end
    b.searchCount = b.searchCount + 1
    b.searchedBy[src] = (b.searchedBy[src] or 0) + 1

    local loot, broken = {}, {}
    local notes = {}
    if spotType.noLoot then
        loot = {}
    elseif spot.item then
        loot = { [spot.item] = 1 }
    elseif style == 'stash' then
        loot = rollLoot(b.house.tier, 'stash')
        addXP(src, HR.Search.stashXP, 'Found a hidden stash')
    elseif style == 'smash' then
        local rolls = HR.Display.rolls * (perk(src, 'wrecking_ball') and 2 or 1)
        loot = rollLoot(b.house.tier, 'jewelry', 0, rolls)
    else
        local extra = (style == 'rummage' and perk(src, 'grab_bag')) and 1 or 0
        if b.mode == 'loud' and perk(src, 'wrecking_ball') then extra = extra + 1 end
        loot = rollLoot(b.house.tier, spot.type, extra)
    end

    -- rummaging breaks fragile things
    if style == 'rummage' then
        for item in pairs(loot) do
            if HR.Search.fragile[item] and math.random() < HR.Search.fragileChance then
                loot[item] = nil
                broken[#broken + 1] = item
            end
        end
    end

    -- the safe combination, scribbled on something in a drawer
    if b.props.safe and not b.noteFound and (spot.type == 'drawer' or spot.type == 'cabinet' or spot.type == 'wardrobe') and math.random() < HR.Search.noteChance then
        b.noteFound = true
        local code = table.concat((function() local t = {} for i, n in ipairs(b.safeCode) do t[i] = ('%02d'):format(n) end return t end)(), '-')
        local meta = { houseId = b.house.id, code = code, label = 'Scribbled note', description = ('Numbers on the back of a receipt: %s. Looks like a safe combination.'):format(code) }
        if exports.ox_inventory:CanCarryItem(src, HR.Safe.noteItem, 1, meta) then
            exports.ox_inventory:AddItem(src, HR.Safe.noteItem, 1, meta)
            notes[#notes + 1] = 'a scribbled note with numbers on it'
        end
    end

    local given, dropped = giveLoot(src, loot, b)
    local tier = HR.Tiers[b.house.tier]
    if not spotType.noLoot then
        addXP(src, b.mode == 'loud' and math.floor(tier.searchXP / 2) or tier.searchXP, 'Searched a house')
    end

    S.emit('searched', b, src, spot, index, loot, style)
    toInside(b, 'zro-crimes:hr:searched', index, style == 'stash')
    if b.mode == 'loud' then syncAll(b) end

    -- the code note in a big score house
    if spot.type == 'note' then
        if giveCode(src, b.house, b.code) then notes[#notes + 1] = ('the alarm code: %s'):format(b.code) end
    end
    return true, given, dropped, broken, notes
end)

---------------------------------------------------------------------------------------------------
-- Inside: the alarm panel, power, noise, hiding, the owner
---------------------------------------------------------------------------------------------------

local function alarmCodeFor(src, houseId)
    local slots = exports.ox_inventory:Search(src, 'slots', HR.Alarm.codeItem) or {}
    for _, slot in pairs(slots) do
        if slot.metadata and slot.metadata.houseId == houseId then return slot end
    end
end

local function bypassSlot(src)
    local slots = exports.ox_inventory:Search(src, 'slots', HR.Alarm.bypassItem) or {}
    for _, slot in pairs(slots) do return slot end
end

local function bypassChecks(src)
    local lvl = level(src, HR.HackSkill)
    local best, bestLevel = HR.Alarm.bypassChecks[1], 1
    for need, checks in pairs(HR.Alarm.bypassChecks) do
        if lvl >= need and need >= bestLevel then best, bestLevel = checks, need end
    end
    return best
end

-- what the panel offers this player
lib.callback.register('zro-crimes:hr:panel', function(src)
    local b = insideOf(src)
    if not b then return nil end
    local checks = HR.Alarm.checks[b.house.tier] or HR.Alarm.checks[2]
    local whisper = perk(src, 'alarm_whisperer')
    local function trim(list)
        if not whisper or #list <= 1 then return list end
        local copy = {}
        for i = 1, #list - 1 do copy[i] = list[i] end
        return copy
    end
    return {
        alarm = b.alarm,
        hasCode = alarmCodeFor(src, b.house.id) ~= nil,
        bypass = bypassSlot(src) ~= nil,
        bypassChecks = trim(bypassChecks(src)),
        screwdriver = count(src, HR.Alarm.item) > 0,
        screwChecks = trim(checks),
        cameras = S.camerasLive and S.camerasLive(b) or false,
        canLoop = level(src, HR.HackSkill) >= HR.Alarm.loop.level,
        loopLevel = HR.Alarm.loop.level,
        loopChecks = HR.Alarm.loop.checks,
    }
end)

-- method: 'code' (data = typed code) | 'bypass' | 'screwdriver' (data = passed) | 'loop' (data = passed)
lib.callback.register('zro-crimes:hr:alarm', function(src, method, data)
    local b = insideOf(src)
    if not b then return false end
    if method == 'loop' then
        if not S.loopCameras then return false end
        if level(src, HR.HackSkill) < HR.Alarm.loop.level then return false, ('Needs Hacking level %d.'):format(HR.Alarm.loop.level) end
        if data ~= true then
            addNoise(b, 10, src)
            return false, 'The panel beeped at you. Try again.'
        end
        local ok, err = S.loopCameras(b)
        if ok then
            addXP(src, HR.XP.loop, 'Looped the cameras', HR.HackSkill)
            toInside(b, 'zro-crimes:hr:notify', 'Cameras are looping old footage.', 'success')
            syncAll(b)
        end
        return ok, err
    end

    if b.alarm ~= 'armed' then return false, 'The alarm is not armed.' end
    local houseId = b.house.id
    if method == 'code' then
        if type(data) ~= 'string' or not data:match('^%d%d%d%d$') then return false, 'Four digits.' end
        if data ~= b.code then
            silentAlarm(b, 'wrong code')
            return false
        end
        b.alarm = 'disabled'
        addXP(src, HR.XP.alarm.code, 'Alarm off with the code')
    elseif method == 'bypass' then
        local slot = bypassSlot(src)
        if not slot then return false, 'You need a bypass kit.' end
        local meta = slot.metadata or {}
        local uses = (tonumber(meta.uses) or HR.Alarm.bypassUses) - 1
        if uses <= 0 then
            exports.ox_inventory:RemoveItem(src, HR.Alarm.bypassItem, 1, nil, slot.slot)
            notify(src, 'The bypass kit is spent.', 'error')
        else
            meta.uses = uses
            meta.description = ('%d uses left.'):format(uses)
            exports.ox_inventory:SetMetadata(src, slot.slot, meta)
        end
        if data ~= true then
            silentAlarm(b, 'failed bypass')
            return false
        end
        b.alarm = 'disabled'
        addXP(src, HR.XP.alarm.bypass, 'Bypassed an alarm')
        addXP(src, HR.XP.bypass, 'Alarm bypass', HR.HackSkill)
    elseif method == 'screwdriver' then
        if count(src, HR.Alarm.item) < 1 then return false, 'You need a screwdriver set.' end
        if data ~= true then
            silentAlarm(b, 'failed panel')
            return false
        end
        b.alarm = 'disabled'
        addXP(src, HR.XP.alarm.screwdriver, 'Alarm off by hand')
    else
        return false
    end
    if S.Breakins[houseId] ~= b then return false end
    toInside(b, 'zro-crimes:hr:notify', 'Alarm disabled.', 'success')
    syncAll(b)
    return true
end)

-- cut the power at the fuse box (outside, before or during the job)
lib.callback.register('zro-crimes:hr:cutPower', function(src, houseId, passed)
    local house = S.Houses[tonumber(houseId) or 0]
    if not house then return false, 'Not now.' end
    local spot = house.fuse or house.door
    if not near(src, vec(spot), 3.5) then return false, 'Get closer.' end
    if count(src, HR.Power.item) < 1 then return false, 'You need wire cutters.' end
    local b = S.Breakins[house.id]
    if not documentFor(src, house.id) and not (b and canEnter(b, src)) then return false, "You don't know enough about this place." end
    if (S.PowerCut[house.id] or 0) > os.time() or (b and b.power == false) then return false, 'Already dead.' end
    if passed ~= true then
        if math.random() < 0.5 then
            local pos = pedCoords(src)
            if pos then TriggerClientEvent('zro-crimes:hr:spark', src, pos) end
        end
        return false, 'Sparks. You pulled back just in time.'
    end
    S.PowerCut[house.id] = os.time() + HR.Power.lasts * 60
    addXP(src, HR.XP.alarm.power, 'Cut the power')
    if b then
        b.power = false
        if b.alarm == 'armed' then b.alarm = 'none' end
        S.emit('power', b)
        if b.ownerState == 'awake' or b.ownerState == 'arriving' then addNoise(b, 40, src) end -- they notice the lights go out
        toInside(b, 'zro-crimes:hr:notify', 'The power just died.', 'primary')
        syncAll(b)
    end
    return true
end)

-- clients report how much noise they made in the last second (clamped, so cheating only gets you caught)
RegisterNetEvent('zro-crimes:hr:noise', function(amount)
    local src = source
    local b = insideOf(src)
    if not b or b.hidden[src] then return end
    amount = math.max(0, math.min(tonumber(amount) or 0, 10))
    addNoise(b, amount, src)
end)

-- a gunshot inside
RegisterNetEvent('zro-crimes:hr:shot', function()
    local src = source
    local b = insideOf(src)
    if not b then return end
    local now = GetGameTimer()
    if (b.lastShot or 0) + 800 > now then return end
    b.lastShot = now
    addNoise(b, 40, src)
    if ownerHome(b) and b.noise >= HR.Noise.max - 0.01 then alertOwner(b, src, 'gunshot') end
end)

RegisterNetEvent('zro-crimes:hr:spotted', function()
    local src = source
    local b = insideOf(src)
    if not b or b.hidden[src] then return end
    local s = b.ownerState
    if s ~= 'awake' and s ~= 'investigating' and s ~= 'sitting' and s ~= 'arriving' then return end
    alertOwner(b, src, 'spotted')
end)

-- hide in a wardrobe / under a bed (index = spot index, or 'bed')
lib.callback.register('zro-crimes:hr:hide', function(src, index, on)
    local b = insideOf(src)
    if not b then return false end
    if not on then
        b.hidden[src] = nil
        return true
    end
    local shell = S.Shells[b.shell] or {}
    local spot = index == 'bed' and shell.bed or spotOf(b, index)
    if not spot then return false, 'Nowhere to hide here.' end
    if index ~= 'bed' and not (HR.SpotTypes[spot.type] and HR.SpotTypes[spot.type].hide) then return false, 'Nowhere to hide here.' end
    if index == 'bed' and (b.ownerState == 'asleep' or b.ownerState == 'sitting') then return false, "Someone's in it." end
    if not near(src, spotWorld(b, spot), 3.0) then return false, 'Get closer.' end
    for other, at in pairs(b.hidden) do
        if other ~= src and at == index then return false, 'Taken.' end
    end
    b.hidden[src] = index
    return true
end)

-- gun on a woken owner: they freeze (the call doesn't go out while they're held)
RegisterNetEvent('zro-crimes:hr:hold', function()
    local src = source
    local b = insideOf(src)
    if not b or not b.ownerEntity or not DoesEntityExist(b.ownerEntity) then return end
    local s = b.ownerState
    if s ~= 'awake' and s ~= 'investigating' and s ~= 'sitting' and s ~= 'arriving' and s ~= 'fled' and s ~= 'held' then return end
    local ped = GetPlayerPed(src)
    if not S.gunInHand(src) then return end
    if #(GetEntityCoords(ped) - GetEntityCoords(b.ownerEntity)) > HR.Owner.holdRange + 2.0 then return end
    local first = s ~= 'held'
    b.ownerState = 'held'
    b.held = { by = src, untilAt = os.time() + HR.Owner.holdFor }
    b.wokeUp = true
    b.dirty = true
    b.fleeAt = nil
    b.callAt = nil
    b.investigate = nil
    if first then
        toInside(b, 'zro-crimes:hr:notify', 'Hands up. They froze. Zip-tie them or they will run the second you look away.', 'primary')
        syncAll(b)
    end
end)

lib.callback.register('zro-crimes:hr:zip', function(src)
    local b = insideOf(src)
    if not b or b.ownerState ~= 'held' or not b.ownerEntity then return false, 'Not now.' end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(b.ownerEntity)) > 3.0 then return false, 'Get closer.' end
    if count(src, HR.Owner.zipItem) < 1 then return false, 'You need zip ties.' end
    exports.ox_inventory:RemoveItem(src, HR.Owner.zipItem, 1)
    b.ownerState = 'tied'
    b.held = nil
    b.callAt = nil
    b.dirty = true
    toInside(b, 'zro-crimes:hr:notify', "Tied up. They won't be calling anyone... for now.", 'success')
    syncAll(b)
    return true
end)

-- Shells are built under the house. If a house sits next to the sea or a canal, water can end up over the
-- shell and people inside start swimming. The first client to notice reports it: the house is dropped
-- from the list for good (saved as skip = 'water'), the crew is let out and can get a new lead straight away.
RegisterNetEvent('zro-crimes:hr:wet', function()
    local src = source
    local b = insideOf(src)
    if not b or b.house.skip or b.fixed then return end
    b.house.skip = 'water'
    saveData()
    broadcastData()
    warn(('house %d (%s) has water over its shell: it will not be used again'):format(b.house.id, b.house.label))
    local lead = b.leadId and S.Leads[b.leadId]
    if lead then S.LeadWait[lead.cid] = nil end
    b.dirty = true -- no XP for a flooded house
    toInside(b, 'zro-crimes:hr:notify', "The place is flooded. It's a bust, go see Dee for another.", 'error')
    closeBreakin(b.house.id, 'water over the shell')
end)

---------------------------------------------------------------------------------------------------
-- Crime scenes (police)
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:sceneEnter', function(src, houseId)
    local scene = S.Scenes[tonumber(houseId) or 0]
    if not scene or S.InHouse[src] or S.InScene[src] then return false, 'Not now.' end
    if not isPolice(src) then return false, 'Police only.' end
    if not near(src, vec(scene.house.door), 4.0) then return false, 'Get closer.' end
    scene.inside[src] = true
    S.InScene[src] = scene.house.id
    toBucket(src, scene.bucket)
    local shell = S.Shells[scene.shell] or {}
    local spots = {}
    for i, spot in ipairs(shell.spots or {}) do
        spots[i] = { type = spot.type, x = spot.x, y = spot.y, z = spot.z, h = spot.h, prop = spot.prop, take = spot.take, hide = spot.hide, ground = spot.ground, label = spot.label, searched = scene.searched[i] == true }
    end
    return true, {
        house = scene.house.id, tier = scene.house.tier, shell = scene.shell, origin = scene.origin, mode = 'scene', scene = true,
        owner = 'none', alarm = 'none', spots = spots, extra = {},
        left = math.max(0, scene.expires - os.time()),
    }
end)

---------------------------------------------------------------------------------------------------
-- Ticks
---------------------------------------------------------------------------------------------------

local function ownerTick(b, now)
    local s = b.ownerState
    local noise = b.noise

    -- someone home: noise wakes sleepers in stages, an awake owner comes to look
    if s == 'asleep' then
        if noise >= HR.Noise.max - 0.01 then
            alertOwner(b, b.lastNoisy, 'noise')
        elseif noise >= HR.Owner.sit then
            b.ownerState = 'sitting'
            b.sitQuiet = 0
            b.lastNoise = noise
            toInside(b, 'zro-crimes:hr:notify', 'They sat up in bed. Freeze, or hide.', 'error')
            syncAll(b)
        elseif noise >= HR.Owner.stir and not b.stirred then
            b.stirred = true
            toInside(b, 'zro-crimes:hr:notify', 'They stirred in their sleep. Careful.', 'error')
        elseif noise < HR.Owner.stir - 15 then
            b.stirred = false
        end
    elseif s == 'sitting' then
        if noise >= HR.Noise.max - 0.01 then
            alertOwner(b, b.lastNoisy, 'noise')
        else
            if noise > (b.lastNoise or 0) + 0.01 then b.sitQuiet = 0 else b.sitQuiet = (b.sitQuiet or 0) + 1 end
            b.lastNoise = noise
            if b.sitQuiet >= 8 then
                b.ownerState = 'asleep'
                b.noise = math.min(b.noise, HR.Owner.settle)
                b.stirred = false
                hidingPaidOff(b)
                toInside(b, 'zro-crimes:hr:notify', 'They lay back down.', 'success')
                syncAll(b)
            end
        end
    elseif s == 'awake' then
        if noise >= HR.Noise.max - 0.01 then
            alertOwner(b, b.lastNoisy, 'noise')
        elseif noise >= HR.Noise.awakeHears then
            local pos = b.lastNoisy and pedCoords(b.lastNoisy)
            if pos then
                b.ownerState = 'investigating'
                b.investigate = { pos = pos, untilAt = now + HR.Owner.search }
                toInside(b, 'zro-crimes:hr:notify', 'Footsteps. They heard something and they are coming to look.', 'error')
                syncAll(b)
            end
        end
    elseif s == 'investigating' then
        if noise >= HR.Noise.max - 0.01 then
            alertOwner(b, b.lastNoisy, 'noise')
        elseif b.investigate and now >= b.investigate.untilAt then
            b.ownerState = 'awake'
            b.investigate = nil
            b.noise = math.min(b.noise, HR.Noise.awakeHears - 20)
            hidingPaidOff(b)
            toInside(b, 'zro-crimes:hr:notify', 'They gave up looking.', 'success')
            syncAll(b)
        end
    elseif s == 'arriving' then
        if noise >= HR.Noise.max - 0.01 then
            alertOwner(b, b.lastNoisy, 'noise')
        elseif now >= (b.arriveUntil or 0) then
            b.ownerState = 'awake'
            syncAll(b)
        end
    elseif s == 'held' then
        if b.held and now >= b.held.untilAt then
            -- you looked away: they bolt and call it in
            b.ownerState = 'fled'
            b.held = nil
            b.fleeAt = now + 3
            b.callAt = now + HR.Owner.callDelay
            toInside(b, 'zro-crimes:hr:notify', 'They bolted out the door.', 'error')
            syncAll(b)
        end
    end

    if b.ownerState == 'fled' and b.fleeAt and now >= b.fleeAt then
        b.fleeAt = nil
        deleteOwner(b)
        toInside(b, 'zro-crimes:hr:notify', "They ran out the back. They'll be calling the cops.", 'error')
        syncAll(b)
    end
    if b.callAt and now >= b.callAt and b.ownerState ~= 'held' and b.ownerState ~= 'tied' then
        b.callAt = nil
        dispatch(b.house, 'Homeowner reports a break-in in progress', 2, b)
        goLoud(b, 'owner called')
    end

    -- owners coming home at the end of the window
    if b.returnMinute and not b.homeDone then
        local left = minutesUntil(gameMinute(), b.returnMinute)
        if not b.homeWarned and left <= 5 then
            b.homeWarned = true
            if next(b.inside) then
                toInside(b, 'zro-crimes:hr:notify', 'A car just pulled up outside. Keys at the door.', 'error')
                toInside(b, 'zro-crimes:hr:sound', 'home')
            end
        end
        if left <= 0 and now - (b.homeWarnedAt or 0) >= 0 then
            b.homeDone = true
            if next(b.inside) and b.ownerState == 'none' then
                b.occupancy = 'awake'
                b.ownerState = 'arriving'
                if spawnOwner(b, true) then
                    b.arriveUntil = now + 20
                    b.noise = 0
                    toInside(b, 'zro-crimes:hr:notify', "They're home.", 'error')
                else
                    b.ownerState = 'none'
                end
                syncAll(b)
            end
        end
    end
end

CreateThread(function()
    while true do
        Wait(1000)
        local now = os.time()

        for houseId, b in pairs(S.Breakins) do
            -- noise
            if b.noise > 0 then
                b.noise = math.max(0, b.noise - HR.Noise.decay)
                toInside(b, 'zro-crimes:hr:noiseLevel', b.noise)
            end
            ownerTick(b, now)

            -- alarm countdown
            if b.alarm == 'armed' and now >= b.alarmEnds then triggerAlarm(b, 'timer') end
            -- silent alarm: police are on the way, the clock starts without telling anyone
            if b.alarm == 'silent' and b.silentAt and now >= b.silentAt then
                b.silentAt = nil
                b.silentCalled = true
                dispatch(b.house, 'Silent alarm triggered', 2, b)
            end

            S.emit('tick', b, now)

            -- someone wandered off (died, teleported, respawned)
            for src in pairs(b.inside) do
                local pos = pedCoords(src)
                local settled = now - (b.joinedAt[src] or 0) > 8
                if not pos or (settled and #(pos - b.origin) > 80.0) then leave(src, false) end
            end

            if S.Breakins[houseId] == b then
                if next(b.inside) == nil and now - b.lastInside >= HR.Instance.emptyClose then
                    closeBreakin(houseId, 'empty')
                elseif now - b.startedAt >= HR.Instance.maxTime * 60 then
                    closeBreakin(houseId, 'max time')
                end
            end
        end

        for houseId, scene in pairs(S.Scenes) do
            if now >= scene.expires then closeScene(houseId) end
        end

        -- old leads and power cuts
        for id, lead in pairs(S.Leads) do
            if lead.expires <= now and not S.Breakins[lead.house] then clearLead(id) end
        end
        for houseId, untilAt in pairs(S.PowerCut) do
            if untilAt <= now and not S.Breakins[houseId] then S.PowerCut[houseId] = nil end
        end
    end
end)

---------------------------------------------------------------------------------------------------
-- Players
---------------------------------------------------------------------------------------------------

AddEventHandler('playerDropped', function()
    local src = source
    leave(src, false)
    local sceneId = S.InScene[src]
    if sceneId and S.Scenes[sceneId] then S.Scenes[sceneId].inside[src] = nil end
    S.InScene[src] = nil
    Pending[src] = nil
    Searching[src] = nil
end)

lib.callback.register('zro-crimes:hr:sync', function(src)
    local cid = citizenId(src)
    local open = {}
    for houseId, b in pairs(S.Breakins) do
        if canEnter(b, src) then open[#open + 1] = houseId end
    end
    local scenes = {}
    for houseId, scene in pairs(S.Scenes) do scenes[#scenes + 1] = { id = houseId, door = scene.house.door } end
    return S.Houses, S.Shells, cid and leadView(S.Leads[S.LeadOf[cid]]) or nil, open, scenes
end)

---------------------------------------------------------------------------------------------------
-- Setup (admin)
---------------------------------------------------------------------------------------------------

local function nearestHouse(pos, range)
    local best, bestDist
    for _, house in pairs(S.Houses) do
        if not house.bigScore then
            local dist = #(vec(house.door) - pos)
            if dist <= (range or 25.0) and (not bestDist or dist < bestDist) then best, bestDist = house, dist end
        end
    end
    return best
end

local function round(n) return math.floor(n * 100 + 0.5) / 100 end

local ShellPoints = { bed = true, owner = true, panel = true, back = true, dog = true }

lib.callback.register('zro-crimes:hr:admin', function(src, action, data)
    if not isAdmin(src) then return false, 'No permission.' end
    data = type(data) == 'table' and data or {}
    local pos = pedCoords(src)
    if not pos then return false, 'No position.' end
    local heading = round(GetEntityHeading(GetPlayerPed(src)))
    local here = { x = round(pos.x), y = round(pos.y), z = round(pos.z), w = heading }

    if action == 'addhouse' then
        local tier = tonumber(data.tier)
        if not HR.Tiers[tier] then return false, 'Tier must be 1, 2 or 3.' end
        if data.shell and not HR.Shells[data.shell] then return false, ('Unknown shell "%s".'):format(data.shell) end
        local id = nextHouseId()
        S.Houses[id] = { id = id, tier = tier, shell = data.shell, door = here, label = tostring(data.label or ('House ' .. id)):sub(1, 60) }
        saveData() broadcastData()
        return true, ('House %d added (tier %d, %s).'):format(id, tier, S.Houses[id].label)
    elseif action == 'setmail' or action == 'setwindow' or action == 'setfuse' then
        local house = nearestHouse(pos)
        if not house then return false, 'No house within 25m.' end
        local field = ({ setmail = 'mail', setwindow = 'window', setfuse = 'fuse' })[action]
        house[field] = here
        saveData() broadcastData()
        return true, ('%s set for house %d.'):format(({ mail = 'Mailbox', window = 'Window', fuse = 'Fuse box' })[field], house.id)
    elseif action == 'delhouse' then
        local house = nearestHouse(pos, 10.0)
        if not house then return false, 'No house within 10m.' end
        closeBreakin(house.id, 'deleted')
        S.Houses[house.id] = nil
        saveData() broadcastData()
        return true, ('House %d deleted.'):format(house.id)
    elseif action == 'spot' then
        local shell, kind = data.shell, data.type
        if not HR.Shells[shell] then return false, 'Not in a shell.' end
        local origin = data.origin and vector3(data.origin.x, data.origin.y, data.origin.z)
        if not origin then return false, 'No origin.' end
        local offset = { x = round(pos.x - origin.x), y = round(pos.y - origin.y), z = round(pos.z - origin.z), h = heading }
        S.Shells[shell] = S.Shells[shell] or { spots = {} }
        S.Shells[shell].spots = S.Shells[shell].spots or {}
        if ShellPoints[kind] then
            S.Shells[shell][kind] = offset
        elseif kind == 'camera' then
            offset.z = round(offset.z + 1.3) -- up near the ceiling, looking the way you face
            S.Shells[shell].cameras = S.Shells[shell].cameras or {}
            table.insert(S.Shells[shell].cameras, offset)
        elseif HR.SpotTypes[kind] and kind ~= 'stash' then
            offset.type = kind
            table.insert(S.Shells[shell].spots, offset)
        else
            return false, 'Type: drawer, wardrobe, cabinet, jewelry, electronics, safe, big, gold, note, bed, owner, panel, back, dog or camera.'
        end
        saveData() broadcastData()
        return true, ('%s spot saved in %s (%d loot spots).'):format(kind, shell, #S.Shells[shell].spots)
    elseif action == 'delspot' then
        local shell = data.shell
        local origin = data.origin and vector3(data.origin.x, data.origin.y, data.origin.z)
        local list = shell and S.Shells[shell] and S.Shells[shell].spots
        if not list or not origin then return false, 'Not in a shell.' end
        local best, bestDist
        for i, spot in ipairs(list) do
            local dist = #((origin + vector3(spot.x, spot.y, spot.z)) - pos)
            if not bestDist or dist < bestDist then best, bestDist = i, dist end
        end
        if not best or bestDist > 3.0 then return false, 'No spot within 3m.' end
        table.remove(list, best)
        saveData() broadcastData()
        return true, ('Spot removed (%d left).'):format(#list)
    elseif action == 'lead' then
        local house = S.Houses[tonumber(data.house) or 0]
        if not house then return false, 'No house with that id.' end
        local cid = citizenId(src)
        if S.LeadOf[cid] then clearLead(S.LeadOf[cid]) end
        if S.HouseLead[house.id] then clearLead(S.HouseLead[house.id]) end
        local big = house.bigScore and HR.BigScores[house.bigScore]
        local typeKey = leadType(data.type) and data.type or 'mail'
        local lead = newLead(cid, house, typeKey, big)
        if not big then
            local from = gameMinute()
            lead.from = from
            lead.to = (from + (leadType(typeKey).length or HR.Lead.length)) % 1440
            if leadType(typeKey).fixed then lead.from, lead.to = leadType(typeKey).fixed[1], leadType(typeKey).fixed[2] end
        end
        lead.checked = true
        S.Cooldown[house.id] = nil
        local ok = giveDocument(src, lead, house)
        if lead.props.alarm and typeKey == 'insider' then giveCode(src, house, lead.props.code) end
        TriggerClientEvent('zro-crimes:hr:lead', src, leadView(lead))
        return ok and true or false, ok and ('Document for house %d (%s). Empty until %s.'):format(house.id, lead.type, clockText(lead.to)) or 'Inventory full.'
    elseif action == 'reset' then
        if data.house == 'all' then
            for id in pairs(S.Breakins) do closeBreakin(id, 'admin') end
            for id in pairs(S.Scenes) do closeScene(id) end
            S.Cooldown = {}
            S.LeadWait = {}
            S.BigDone = {}
            S.PowerCut = {}
            return true, 'All houses reset.'
        end
        local id = tonumber(data.house)
        if not id or not S.Houses[id] then return false, 'No house with that id.' end
        closeBreakin(id, 'admin')
        closeScene(id)
        S.Cooldown[id] = nil
        S.PowerCut[id] = nil
        return true, ('House %d reset.'):format(id)
    end
    return false, 'Unknown action.'
end)

local function adminCommand(name, help, params, action)
    QBCore.Commands.Add(name, help, params, false, function(src, args)
        TriggerClientEvent('zro-crimes:hr:adminCmd', src, action, args)
    end, 'admin')
end

adminCommand('hr_addhouse', 'House robbery: add a house at this door', { { name = 'tier', help = '1, 2 or 3' }, { name = 'shell', help = 'optional shell key' } }, 'addhouse')
adminCommand('hr_setmail', 'House robbery: set the nearest house mailbox here', {}, 'setmail')
adminCommand('hr_setwindow', 'House robbery: set the nearest house back window here', {}, 'setwindow')
adminCommand('hr_setfuse', 'House robbery: set the nearest house fuse box here', {}, 'setfuse')
adminCommand('hr_delhouse', 'House robbery: delete the nearest house', {}, 'delhouse')
adminCommand('hr_houses', 'House robbery: show/hide all houses', {}, 'houses')
adminCommand('hr_shell', 'House robbery: enter/leave a shell to place loot spots', { { name = 'shell', help = 'shell key' } }, 'shell')
adminCommand('hr_spot', 'House robbery: add a spot here', { { name = 'type', help = 'drawer, wardrobe, cabinet, jewelry, electronics, safe, big, gold, note, bed, owner, panel, back, dog, camera' } }, 'spot')
adminCommand('hr_delspot', 'House robbery: delete the nearest spot', {}, 'delspot')
adminCommand('hr_lead', 'House robbery: give yourself a document for a house', { { name = 'house', help = 'house id' }, { name = 'type', help = 'mail, vacation, nightshift, insider, collector' } }, 'lead')
adminCommand('hr_reset', 'House robbery: reset a house (or all)', { { name = 'house', help = 'house id or all' } }, 'reset')
adminCommand('hr_coords', 'Print a vector4 of where you stand', {}, 'coords')

---------------------------------------------------------------------------------------------------
-- Start / stop
---------------------------------------------------------------------------------------------------

CreateThread(function()
    loadData()
    Wait(1000)
    broadcastData()
end)

S.loadData, S.saveData, S.broadcastData = loadData, saveData, broadcastData

AddEventHandler('onResourceStop', function(resource)
    if resource ~= RES then return end
    for _, b in pairs(S.Breakins) do
        deleteOwner(b)
        S.emit('close', b, 'stop')
        for src in pairs(b.inside) do fromBucket(src, b.bucket) end
    end
    for _, scene in pairs(S.Scenes) do
        for src in pairs(scene.inside) do fromBucket(src, scene.bucket) end
    end
end)
