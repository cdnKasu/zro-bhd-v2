--[[
    ZIRØ house robberies (server): Dee (tools, respec, selling, the collector, small safes, the big score),
    the specialty buyers, hot serials (/serialcheck for police) and cold-wallet USBs.
    Loads after sv_houserobbery.lua and shares its HRS table. Config: shared/sh_houserobbery.lua
]]

local QBCore = exports['zro-core']:GetCoreObject()
local HR = Config.HouseRobbery
local S = HRS

local function nearDee(src) return S.near(src, S.vec(HR.Contact.coords), 6.0) end

---------------------------------------------------------------------------------------------------
-- Hot serials. Jewelry and electronics get a serial when they're found (one per item type per job,
-- so they still stack). Kept in MySQL for HR.Hot.keep hours so police can run them after a restart.
---------------------------------------------------------------------------------------------------

local Serials = {} -- [serial] = { item, house, at }
local dbReady = false

CreateThread(function()
    local ok, err = pcall(function()
        MySQL.query.await([[
            CREATE TABLE IF NOT EXISTS `zro_hr_serials` (
                `serial` VARCHAR(16) NOT NULL,
                `item` VARCHAR(50) NOT NULL,
                `house` VARCHAR(100) NOT NULL,
                `stolen_at` INT NOT NULL,
                PRIMARY KEY (`serial`),
                KEY `stolen_at` (`stolen_at`)
            )
        ]])
        MySQL.query.await('DELETE FROM `zro_hr_serials` WHERE `stolen_at` < ?', { os.time() - HR.Hot.keep * 3600 })
    end)
    dbReady = ok
    if not ok then S.warn('could not set up the serial table: ' .. tostring(err)) end
end)

local Alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'

local function newSerial()
    local serial
    repeat
        local chars = {}
        for i = 1, 8 do
            local n = math.random(#Alphabet)
            chars[i] = Alphabet:sub(n, n)
        end
        serial = table.concat(chars, '', 1, 4) .. '-' .. table.concat(chars, '', 5, 8)
    until not Serials[serial]
    return serial
end

function S.registerSerial(item, house)
    local serial = newSerial()
    local at = os.time()
    Serials[serial] = { item = item, house = house, at = at }
    if dbReady then
        MySQL.insert('INSERT IGNORE INTO `zro_hr_serials` (`serial`, `item`, `house`, `stolen_at`) VALUES (?, ?, ?, ?)', { serial, item, house, at })
    end
    return serial
end

local function lookupSerial(serial)
    local hit = Serials[serial]
    if hit or not dbReady then return hit end
    local row = MySQL.single.await('SELECT `item`, `house`, `stolen_at` FROM `zro_hr_serials` WHERE `serial` = ?', { serial })
    if row then
        hit = { item = row.item, house = row.house, at = tonumber(row.stolen_at) or 0 }
        Serials[serial] = hit
    end
    return hit
end

QBCore.Commands.Add('serialcheck', 'Run a serial number against stolen property reports', { { name = 'serial', help = 'e.g. 7KQ2-M9XD' } }, true, function(src, args)
    if not S.isPolice(src) then return S.notify(src, 'Police only.', 'error') end
    local serial = tostring(args[1] or ''):upper():gsub('%s', '')
    if #serial == 8 and not serial:find('-', 1, true) then serial = serial:sub(1, 4) .. '-' .. serial:sub(5) end
    CreateThread(function()
        local hit = lookupSerial(serial)
        if not hit then return S.notify(src, ('%s: no report on file.'):format(serial), 'primary') end
        local def = exports.ox_inventory:Items(hit.item)
        local ago = os.time() - hit.at
        local hot = ago < HR.Hot.minutes * 60
        local when = ago < 3600 and ('%d minutes ago'):format(math.floor(ago / 60)) or ('%.1f hours ago'):format(ago / 3600)
        S.notify(src, ('%s: %s reported stolen from %s, %s.%s'):format(serial, def and def.label or hit.item, hit.house, when,
            hot and ' Still on the hot list.' or ''), hot and 'error' or 'primary')
    end)
end)

---------------------------------------------------------------------------------------------------
-- Prices
---------------------------------------------------------------------------------------------------

-- prices drift up or down a little every real day
local function dailySwing(item)
    local day = tonumber(os.date('%Y%m%d'))
    local hash = 0
    for i = 1, #item do hash = (hash * 31 + item:byte(i)) % 100000 end
    return 1 + ((((day * 7919 + hash) % 1000) / 500) - 1) * HR.Fence.swing
end

local function isHot(meta)
    local hot = type(meta) == 'table' and tonumber(meta.hot)
    return hot ~= nil and hot ~= false and hot > os.time()
end

-- one unit, or nil (and why) when this buyer won't take it. buyerKey 'dee' or a key of HR.Buyers.
local function unitPrice(src, buyerKey, item, hot)
    local base = HR.Fence.prices[item]
    if not base then return nil end
    local mult = dailySwing(item)
    local hotMult = HR.Fence.hotMult
    local buyer = HR.Buyers[buyerKey]
    if buyer then
        if buyer.items then
            if not buyer.items[item] then return nil end
            mult = mult * buyer.items[item]
        else
            mult = mult * (buyer.mult or 1.0)
        end
        if hot and buyer.coldOnly then return nil, 'hot' end
        hotMult = buyer.hotMult or hotMult
    end
    if hot then mult = mult * hotMult end
    if S.perk(src, 'haggler') then mult = mult * (1 + HR.Fence.haggler) end
    return math.max(1, math.floor(base * mult))
end

local function quote(src, buyerKey)
    local lines, total, hot, refused = {}, 0, 0, 0
    for _, slot in pairs(exports.ox_inventory:GetInventoryItems(src) or {}) do
        if type(slot) == 'table' and slot.name and HR.Fence.prices[slot.name] and (slot.count or 0) > 0 then
            local slotHot = isHot(slot.metadata)
            local price, why = unitPrice(src, buyerKey, slot.name, slotHot)
            if price then
                lines[#lines + 1] = { slot = slot.slot, item = slot.name, label = slot.label or slot.name, count = slot.count, price = price, hot = slotHot }
                total = total + price * slot.count
                if slotHot then hot = hot + slot.count end
            elseif why == 'hot' then
                refused = refused + slot.count
            end
        end
    end
    -- the collector: Dee pays extra for the first one of what his buyer asked for
    local bonus
    if buyerKey == 'dee' then
        local cid = S.citizenId(src)
        local want = cid and S.Collector[cid]
        if want and want.expires > os.time() then
            for _, line in ipairs(lines) do
                if line.item == want.item then
                    bonus = { item = want.item, label = line.label, amount = math.floor(line.price * (HR.Collector.mult - 1)) }
                    total = total + bonus.amount
                    break
                end
            end
        end
    end
    table.sort(lines, function(a, b) return a.price * a.count > b.price * b.count end)
    return lines, total, hot, refused, bonus
end

-- can this player sell to this buyer right now (close enough, the perk, opening hours)
local function buyerOpen(src, key)
    if key == 'dee' then return nearDee(src) end
    local buyer = HR.Buyers[key]
    if not buyer then return false end
    if not S.near(src, vector3(buyer.coords.x, buyer.coords.y, buyer.coords.z), 6.0) then return false end
    if buyer.perk and not S.perk(src, buyer.perk) then return false, 'perk' end
    if buyer.hours and not S.inWindow(S.gameMinute(), buyer.hours[1] * 60, buyer.hours[2] * 60) then return false, 'closed' end
    return true
end

lib.callback.register('zro-crimes:hr:quote', function(src, key)
    key = key or 'dee'
    local ok, why = buyerOpen(src, key)
    if not ok then return nil, why end
    local lines, total, hot, refused, bonus = quote(src, key)
    return { lines = lines, total = total, hot = hot, refused = refused, bonus = bonus }
end)

lib.callback.register('zro-crimes:hr:sell', function(src, key)
    key = key or 'dee'
    if not buyerOpen(src, key) then return false end
    local lines, _, _, _, bonus = quote(src, key)
    local total, soldBonus = 0, false
    for _, line in ipairs(lines) do
        if exports.ox_inventory:RemoveItem(src, line.item, line.count, nil, line.slot) then
            total = total + line.price * line.count
            if bonus and line.item == bonus.item then soldBonus = true end
        end
    end
    if total <= 0 then return false end
    if soldBonus then
        total = total + bonus.amount
        local cid = S.citizenId(src)
        if cid then S.Collector[cid] = nil end
        S.addRep(src, HR.Rep.collector)
    end
    exports.ox_inventory:AddItem(src, 'money', total)
    S.log(('%s sold loot to %s for $%d'):format(src, key, total))
    return true, total, soldBonus
end)

---------------------------------------------------------------------------------------------------
-- Dee: the collector, tools, respec, small safes
---------------------------------------------------------------------------------------------------

S.Collector = {} -- [citizenid] = { item, expires }

S.on('collector', function(_, cid, item)
    S.Collector[cid] = { item = item, expires = os.time() + HR.Collector.hours * 3600 }
end)

local function respecPrice(src)
    if GetResourceState('zro-progression') ~= 'started' then return nil, 0 end
    local ok, _, spent = pcall(function() return exports['zro-progression']:GetPerkPoints(src, HR.Skill) end)
    if not ok then return nil, 0 end
    spent = tonumber(spent) or 0
    return HR.Respec.base + HR.Respec.perPoint * spent, spent
end

-- the rest of what Dee can do for this player right now
lib.callback.register('zro-crimes:hr:deeExtra', function(src)
    local cid = S.citizenId(src)
    local want = cid and S.Collector[cid]
    local collector
    if want and want.expires > os.time() then
        local def = exports.ox_inventory:Items(want.item)
        collector = def and def.label or want.item
    end
    local price, spent = respecPrice(src)
    return {
        collector = collector,
        respec = price, spent = spent,
        smallSafe = S.count(src, HR.Safe.carryItem) > 0,
        safeFee = HR.Safe.openFee,
        bigFish = S.perk(src, 'big_fish'),
    }
end)

lib.callback.register('zro-crimes:hr:shop', function(src)
    local trust, lvl = S.rep(src), S.level(src)
    local list = {}
    for i, entry in ipairs(HR.DeeShop) do
        local def = exports.ox_inventory:Items(entry.item)
        local locked
        if trust < (entry.rep or 0) then
            locked = ('Dee has to trust you more (%s)'):format(S.repTitle(entry.rep))
        elseif lvl < (entry.level or 0) then
            locked = ('Burglary %d'):format(entry.level)
        end
        list[#list + 1] = { index = i, item = entry.item, label = def and def.label or entry.item, price = entry.price, locked = locked }
    end
    return list
end)

lib.callback.register('zro-crimes:hr:buy', function(src, index)
    local entry = HR.DeeShop[tonumber(index) or 0]
    if not entry or not nearDee(src) then return false end
    if S.rep(src) < (entry.rep or 0) or S.level(src) < (entry.level or 0) then return false, 'locked' end
    local metadata
    if entry.metadata then
        metadata = {}
        for k, v in pairs(entry.metadata) do metadata[k] = v end
        if metadata.uses then metadata.description = ('%d uses left.'):format(metadata.uses) end
    end
    if not exports.ox_inventory:CanCarryItem(src, entry.item, 1, metadata) then return false, 'full' end
    if not S.takeCash(src, entry.price) then return false, 'poor', entry.price end
    exports.ox_inventory:AddItem(src, entry.item, 1, metadata)
    return true
end)

lib.callback.register('zro-crimes:hr:respec', function(src)
    if not nearDee(src) then return false end
    local price, spent = respecPrice(src)
    if not price or spent <= 0 then return false, 'none' end
    if not S.takeCash(src, price) then return false, 'poor', price end
    local ok = pcall(function() exports['zro-progression']:ResetPerks(src, HR.Skill) end)
    if not ok then
        exports.ox_inventory:AddItem(src, 'money', price)
        return false
    end
    return true, price
end)

lib.callback.register('zro-crimes:hr:deeSafe', function(src)
    if not nearDee(src) then return false end
    local slot
    for _, s in pairs(exports.ox_inventory:Search(src, 'slots', HR.Safe.carryItem) or {}) do
        slot = s
        break
    end
    if not slot then return false, 'none' end
    if not S.takeCash(src, HR.Safe.openFee) then return false, 'poor', HR.Safe.openFee end
    local ok, given, dropped = S.smallSafeLoot(src, slot, false)
    if not ok then
        exports.ox_inventory:AddItem(src, 'money', HR.Safe.openFee)
        return false
    end
    return true, given, dropped
end)

---------------------------------------------------------------------------------------------------
-- The big score (needs Big Fish, a buy-in, once per restart per character, crews included)
---------------------------------------------------------------------------------------------------

local function bigBusy(big)
    local id = big.id
    return S.Breakins[id] or S.HouseLead[id] or S.Scenes[id] or (S.Cooldown[id] or 0) > os.time()
end

lib.callback.register('zro-crimes:hr:bigInfo', function(src)
    local cid = S.citizenId(src)
    local list = {}
    for key, big in pairs(HR.BigScores) do
        local state = 'open'
        if not S.perk(src, big.perk) then state = 'locked'
        elseif cid and S.BigDone[cid] then state = 'done'
        elseif bigBusy(big) then state = 'taken' end
        list[#list + 1] = { key = key, label = big.label, blurb = big.blurb, price = big.buyIn, state = state }
    end
    return list
end)

lib.callback.register('zro-crimes:hr:bigTake', function(src, key)
    local big = HR.BigScores[key]
    local house = big and S.Houses[big.id]
    if not house or not nearDee(src) then return false, 'none' end
    local cid = S.citizenId(src)
    if not cid then return false, 'none' end
    if not S.perk(src, big.perk) then return false, 'bigLocked' end
    if S.BigDone[cid] then return false, 'bigDone' end
    local current = S.Leads[S.LeadOf[cid]]
    if current then return false, 'haveLead', S.Houses[current.house] and S.Houses[current.house].label end
    if bigBusy(big) then return false, 'bigTaken' end
    if S.policeOnDuty() < (HR.Tiers[big.tier].police or 0) then return false, 'police' end
    if not S.takeCash(src, big.buyIn) then return false, 'poor', big.buyIn end
    local lead = S.newLead(cid, house, 'mail', big)
    lead.checked = true
    if not S.giveDocument(src, lead, house) then
        S.clearLead(lead.id)
        exports.ox_inventory:AddItem(src, 'money', big.buyIn)
        return false, 'full'
    end
    S.log(('%s took the big score %s'):format(src, key))
    return true, S.leadView(lead)
end)

---------------------------------------------------------------------------------------------------
-- Cold-wallet USBs: crack with a laptop (Hacking). Three wrong tries and it wipes itself.
---------------------------------------------------------------------------------------------------

local Crypto = {} -- [source] = { slot, at }

local function cryptoChecks(lvl)
    local best, bestLevel = nil, -1
    for need, checks in pairs(HR.Crypto.checks) do
        if lvl >= need and need > bestLevel then best, bestLevel = checks, need end
    end
    return best or { 'medium', 'medium', 'hard' }
end

lib.callback.register('zro-crimes:hr:cryptoStart', function(src, slotId)
    local slot = exports.ox_inventory:GetSlot(src, tonumber(slotId) or -1)
    if not slot or slot.name ~= HR.Crypto.item then return false, 'No wallet.' end
    if S.count(src, HR.Crypto.laptop) < 1 then return false, 'You need a laptop to crack it.' end
    local lvl = S.level(src, HR.HackSkill)
    if lvl < HR.Crypto.level then return false, ('You need Hacking level %d to crack this.'):format(HR.Crypto.level) end
    Crypto[src] = { slot = slot.slot, at = GetGameTimer() }
    return true, {
        checks = cryptoChecks(lvl),
        time = HR.Crypto.time,
        tries = tonumber(slot.metadata and slot.metadata.tries) or HR.Crypto.tries,
    }
end)

lib.callback.register('zro-crimes:hr:cryptoFinish', function(src, passed)
    local session = Crypto[src]
    Crypto[src] = nil
    if not session or GetGameTimer() - session.at < HR.Crypto.time * 0.8 then return false end
    local slot = exports.ox_inventory:GetSlot(src, session.slot)
    if not slot or slot.name ~= HR.Crypto.item then return false, 'Where did the wallet go?' end
    if passed ~= true then
        local meta = slot.metadata or {}
        local tries = (tonumber(meta.tries) or HR.Crypto.tries) - 1
        if tries <= 0 then
            exports.ox_inventory:RemoveItem(src, HR.Crypto.item, 1, nil, slot.slot)
            return false, 'Wrong again. The wallet wiped itself.'
        end
        local word = tries == 1 and 'try' or 'tries'
        meta.tries = tries
        meta.description = ('%d %s left before it wipes itself.'):format(tries, word)
        exports.ox_inventory:SetMetadata(src, slot.slot, meta)
        return false, ('Wrong key. %d %s left.'):format(tries, word)
    end
    if not exports.ox_inventory:RemoveItem(src, HR.Crypto.item, 1, nil, slot.slot) then return false end
    local payout = math.random(HR.Crypto.payout[1], HR.Crypto.payout[2])
    if S.level(src, HR.HackSkill) >= HR.Crypto.bonusLevel then payout = math.floor(payout * HR.Crypto.bonus) end
    exports.ox_inventory:AddItem(src, 'money', payout)
    S.addXP(src, HR.Crypto.xp, 'Cracked a cold wallet', HR.HackSkill)
    return true, payout
end)

AddEventHandler('playerDropped', function()
    Crypto[source] = nil
end)
