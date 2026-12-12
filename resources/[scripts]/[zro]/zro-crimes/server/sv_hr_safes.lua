--[[
    ZIRØ house robberies (server): safes. Crack the dial (html/js/safe.js), punch in the combination from a
    note, drill it, or carry a small one out and crack it later. Wall safes turn up behind paintings.
    Loads after sv_houserobbery.lua and shares its HRS table. Config: shared/sh_houserobbery.lua
]]

local HR = Config.HouseRobbery
local S = HRS

-- a safe's state in this break-in: locked | drilling | jammed | open (drilled, not emptied) | empty | taken | lockout
local function safeOf(b, index)
    local spot = S.spotOf(b, index)
    if not spot or spot.type ~= 'safe' then return nil end
    b.safes = b.safes or {}
    local s = b.safes[index]
    if not s then
        s = { state = 'locked', fails = 0 }
        b.safes[index] = s
    end
    return s, spot
end

-- distance on a 0-99 dial
local function dialDistance(a, b)
    local d = math.abs(a - b) % 100
    return math.min(d, 100 - d)
end

local function codeMatches(numbers, code, window)
    if type(numbers) ~= 'table' or #numbers ~= #code then return false end
    for i, n in ipairs(code) do
        local got = tonumber(numbers[i])
        if not got or dialDistance(got, n) > window then return false end
    end
    return true
end

-- how forgiving the dial is for this player
local function dialParams(src, tier)
    local steth = S.count(src, HR.Safe.stethoscopeItem) > 0
    local cracker = S.perk(src, 'safecracker')
    local window = HR.Safe.window + (steth and HR.Safe.stethoscope or 0) + (cracker and HR.Safe.safecracker or 0)
    if S.level(src, HR.LockSkill) >= HR.Safe.lockLevel.level then window = window + HR.Safe.lockLevel.bonus end
    return {
        window = window,
        feel = steth and HR.Safe.feel.stethoscope or HR.Safe.feel.base,
        strikes = HR.Safe.strikes,
        seconds = HR.Safe.seconds[tier] or 75,
        stethoscope = steth,
    }
end

local function blocked(b)
end

local function noteFor(src, houseId)
    local slots = exports.ox_inventory:Search(src, 'slots', HR.Safe.noteItem) or {}
    for _, slot in pairs(slots) do
        if slot.metadata and slot.metadata.houseId == houseId then return slot end
    end
end

local function drillSlot(src)
    local slots = exports.ox_inventory:Search(src, 'slots', HR.Safe.drillItem) or {}
    for _, slot in pairs(slots) do return slot end
end

-- whoever opens it gets what's inside
local function lootSafe(b, src, index, method)
    local s = b.safes[index]
    s.state = 'empty'
    b.searchCount = b.searchCount + 1
    b.searchedBy[src] = (b.searchedBy[src] or 0) + 1
    local loot = S.rollLoot(b.house.tier, 'safe', S.perk(src, 'lucky_find') and 1 or 0)
    local given, dropped = S.giveLoot(src, loot, b)
    local xp = HR.Safe.xp[b.house.tier] or 20
    if method == 'drill' then xp = xp * HR.XP.safeDrilled end
    S.addXP(src, xp, 'Opened a safe')
    if method == 'dial' then S.addXP(src, HR.Safe.lockXP, 'Cracked a safe', HR.LockSkill) end
    S.emit('searched', b, src, S.spotOf(b, index), index, loot, 'safe')
    S.syncAll(b)
    return given, dropped
end

-- the safe spot this player is at, after the usual checks
local function atSafe(src, index, states)
    local b = S.insideOf(src)
    if not b then return nil, 'Not now.' end
    index = tonumber(index) or 0
    local s, spot = safeOf(b, index)
    if not s then return nil, 'Nothing here.' end
    if states and not states[s.state] then return nil, 'Not now.' end
    if not S.near(src, S.spotWorld(b, spot), 3.0) then return nil, 'Get closer.' end
    return b, s, spot, index
end

local Closed = { locked = true, lockout = true }

---------------------------------------------------------------------------------------------------
-- The dial
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:safeDial', function(src, index)
    local b, s, _, i = atSafe(src, index)
    if not b then return false, s end
    if s.state == 'lockout' then return false, 'The dial seized up. Drill it or carry it out.' end
    if s.state ~= 'locked' then return false, 'Not now.' end
    local why = blocked(b)
    if why then return false, why end
    local tier = b.house.tier
    local params = dialParams(src, tier)
    if tier >= 3 and not params.stethoscope and not S.perk(src, 'safecracker') then
        return false, "This one's too good to crack by ear. You need a stethoscope."
    end
    b.dial = b.dial or {}
    for other, d in pairs(b.dial) do
        if other ~= src and d.index == i and S.InHouse[other] == b.house.id then return false, 'Someone is on it.' end
    end
    b.dial[src] = { index = i, at = GetGameTimer(), window = params.window }
    params.code = b.safeCode
    return true, params
end)

-- result = { ok = true, numbers = { ... } } or { ok = false, reason = 'strikes' | 'time' | 'cancel' }
lib.callback.register('zro-crimes:hr:safeDialDone', function(src, index, result)
    local b = S.insideOf(src)
    index = tonumber(index) or 0
    local session = b and b.dial and b.dial[src]
    if session then b.dial[src] = nil end
    if not session or session.index ~= index then return false end
    local s, spot = safeOf(b, index)
    if not s or s.state ~= 'locked' then return false end
    result = type(result) == 'table' and result or {}
    if result.ok and codeMatches(result.numbers, b.safeCode, session.window) and GetGameTimer() - session.at >= #b.safeCode * 1000 then
        if not S.near(src, S.spotWorld(b, spot), 3.5) then return false, 'You moved away.' end
        local given, dropped = lootSafe(b, src, index, 'dial')
        return true, given, dropped
    end
    if result.reason == 'cancel' then return false end
    s.fails = s.fails + 1
    if S.ownerHome(b) and b.mode == 'stealth' then S.addNoise(b, HR.Noise.failedSafe, src) end
    if s.fails >= 2 then
        s.state = 'lockout'
        S.syncAll(b)
        return false, 'The dial seized up. Drill it or carry it out.'
    end
    return false, 'The dial reset. One more go before it seizes up.'
end)

---------------------------------------------------------------------------------------------------
-- The combination from a note
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:safeNote', function(src, index)
    local b, s, _, i = atSafe(src, index, { locked = true })
    if not b then return false, s end
    local why = blocked(b)
    if why then return false, why end
    local slot = noteFor(src, b.house.id)
    if not slot then return false, "You don't have the combination." end
    exports.ox_inventory:RemoveItem(src, HR.Safe.noteItem, 1, nil, slot.slot)
    local given, dropped = lootSafe(b, src, i, 'note')
    return true, given, dropped
end)

---------------------------------------------------------------------------------------------------
-- The drill: set it up and it runs by itself (loud). It can jam; someone has to free it.
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:safeDrill', function(src, index)
    local b, s = atSafe(src, index, Closed)
    if not b then return false, s end
    local why = blocked(b)
    if why then return false, why end
    local slot = drillSlot(src)
    if not slot then return false, 'You need a safe drill.' end
    local meta = slot.metadata or {}
    local uses = (tonumber(meta.uses) or HR.Safe.drillUses) - 1
    if uses <= 0 then
        exports.ox_inventory:RemoveItem(src, HR.Safe.drillItem, 1, nil, slot.slot)
        S.notify(src, "That was the drill's last bit. It's done after this one.", 'error')
    else
        meta.uses = uses
        meta.description = ('Good for %d more safe%s.'):format(uses, uses == 1 and '' or 's')
        exports.ox_inventory:SetMetadata(src, slot.slot, meta)
    end
    local sergeant = S.perk(src, 'drill_sergeant')
    local total = math.random(HR.Safe.drillTime[1], HR.Safe.drillTime[2])
    if sergeant then total = math.floor(total * 0.65) end
    s.state, s.total, s.done, s.by = 'drilling', total, 0, src
    s.jamAt = (not sergeant and math.random() < HR.Safe.jamChance) and math.floor(total * (0.3 + math.random() * 0.4)) or nil
    S.syncAll(b)
    return true, total
end)

lib.callback.register('zro-crimes:hr:safeUnjam', function(src, index, passed)
    local b, s = atSafe(src, index, { jammed = true })
    if not b then return false, s end
    if passed ~= true then
        S.addNoise(b, 10, src)
        return false, 'Still stuck.'
    end
    s.state = 'drilling'
    S.syncAll(b)
    return true
end)

lib.callback.register('zro-crimes:hr:safeLoot', function(src, index)
    local b, s, _, i = atSafe(src, index, { open = true })
    if not b then return false, s end
    local given, dropped = lootSafe(b, src, i, 'drill')
    return true, given, dropped
end)

---------------------------------------------------------------------------------------------------
-- Carry it out (small safes, tiers in HR.Safe.carry)
---------------------------------------------------------------------------------------------------

lib.callback.register('zro-crimes:hr:safeCarry', function(src, index)
    local b, s, spot = atSafe(src, index, Closed)
    if not b then return false, s end
    if not HR.Safe.carry[b.house.tier] or spot.wall or b.bigScore then return false, "It's bolted in." end
    local why = blocked(b)
    if why then return false, why end
    if S.carryingBig(src) then return false, 'Your hands are full.' end
    local metadata = {
        tier = b.house.tier, stolen = b.house.label, at = os.time(),
        description = ('Still locked. Taken from %s.'):format(b.house.label),
    }
    if not exports.ox_inventory:CanCarryItem(src, HR.Safe.carryItem, 1, metadata) then
        return false, "You can't lift it with everything else you're carrying."
    end
    exports.ox_inventory:AddItem(src, HR.Safe.carryItem, 1, metadata)
    s.state = 'taken'
    b.searchCount = b.searchCount + 1
    b.searchedBy[src] = (b.searchedBy[src] or 0) + 1
    S.syncAll(b)
    return true
end)

---------------------------------------------------------------------------------------------------
-- Small safes, cracked anywhere quiet (no clock, no strikes) or opened by Dee (sv_hr_market.lua)
---------------------------------------------------------------------------------------------------

function S.smallSafeLoot(src, slot, cracked)
    local meta = slot.metadata or {}
    local tier = tonumber(meta.tier) or 1
    if not exports.ox_inventory:RemoveItem(src, HR.Safe.carryItem, 1, nil, slot.slot) then return false end
    local loot = S.rollLoot(tier, 'safe', S.perk(src, 'lucky_find') and 1 or 0)
    -- serials still point at the house it came from
    local origin = { serials = {}, house = { label = meta.stolen or 'a house' }, startedAt = tonumber(meta.at) or os.time() }
    local given, dropped = S.giveLoot(src, loot, origin)
    if cracked then
        S.addXP(src, HR.Safe.xp[tier] or 20, 'Cracked a small safe')
        S.addXP(src, HR.Safe.lockXP, 'Cracked a safe', HR.LockSkill)
    end
    return true, given, dropped
end

local Home = {} -- [source] = { slot, code, at, window }

lib.callback.register('zro-crimes:hr:smallSafeStart', function(src, slotId)
    if S.insideOf(src) then return false, 'Not here. Get it somewhere quiet first.' end
    local slot = exports.ox_inventory:GetSlot(src, tonumber(slotId) or -1)
    if not slot or slot.name ~= HR.Safe.carryItem then return false, 'No safe.' end
    local tier = tonumber(slot.metadata and slot.metadata.tier) or 1
    local params = dialParams(src, tier)
    local code = {}
    for i = 1, HR.Safe.digits[tier] or 3 do code[i] = math.random(0, 99) end
    Home[src] = { slot = slot.slot, code = code, at = GetGameTimer(), window = params.window }
    params.code = code
    params.seconds = 0 -- no clock
    params.strikes = 0 -- and no strikes: take your time
    return true, params
end)

lib.callback.register('zro-crimes:hr:smallSafeDone', function(src, result)
    local session = Home[src]
    Home[src] = nil
    if not session or type(result) ~= 'table' or not result.ok then return false end
    if not codeMatches(result.numbers, session.code, session.window) or GetGameTimer() - session.at < #session.code * 1000 then
        return false, 'Not quite. The dial spun back to zero.'
    end
    local slot = exports.ox_inventory:GetSlot(src, session.slot)
    if not slot or slot.name ~= HR.Safe.carryItem then return false, 'Where did the safe go?' end
    local ok, given, dropped = S.smallSafeLoot(src, slot, true)
    if not ok then return false end
    return true, given, dropped
end)

---------------------------------------------------------------------------------------------------
-- Hooks
---------------------------------------------------------------------------------------------------

-- tier 3: take a painting and there might be a wall safe behind it
S.on('searched', function(b, _, spot, _, loot)
    if b.house.tier ~= 3 or not spot or spot.type ~= 'big' then return end
    if not (loot and loot.painting) and spot.item ~= 'painting' then return end
    if math.random() >= HR.Search.wallSafeChance then return end
    b.extra[#b.extra + 1] = { type = 'safe', x = spot.x, y = spot.y, z = spot.z, h = spot.h, tz = spot.tz, label = 'Wall safe', wall = true }
    S.toInside(b, 'zro-crimes:hr:notify', 'There was a wall safe behind the painting.', 'success')
    S.syncAll(b)
end)

S.on('tick', function(b)
    for _, s in pairs(b.safes or {}) do
        if s.state == 'drilling' then
            s.done = s.done + 1
            if next(b.inside) then S.addNoise(b, HR.Safe.drillNoise / 15, s.by) end
            if s.jamAt and s.done >= s.jamAt then
                s.jamAt = nil
                s.state = 'jammed'
                S.toInside(b, 'zro-crimes:hr:notify', 'The drill jammed. Someone has to free it.', 'error')
                S.syncAll(b)
            elseif s.done >= s.total then
                s.state = 'open'
                S.toInside(b, 'zro-crimes:hr:notify', 'The drill punched through. The safe is open.', 'success')
                S.syncAll(b)
            end
        end
    end
end)

S.on('view', function(b, v)
    local list = {}
    for index, s in pairs(b.safes or {}) do
        list[#list + 1] = {
            index = index, state = s.state,
            left = s.state == 'drilling' and math.max(0, (s.total or 0) - (s.done or 0)) or nil,
            total = s.total,
        }
    end
    v.safes = list
end)

AddEventHandler('playerDropped', function()
    Home[source] = nil
end)
