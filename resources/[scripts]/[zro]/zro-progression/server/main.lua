--[[
    ZIRØ progression (server)
    Owns everyone's XP and perks. Stored per character (citizenid) in the `zro_skills` and `zro_perks` tables,
    created on start. Only the server can change them: other resources call the exports at the bottom.
]]

local QBCore = exports['zro-core']:GetCoreObject()

local Skills = Config.Skills   -- [name] = definition (config + RegisterSkill)
local Perks = Config.Perks or {} -- [skill] = perk tree (config + RegisterPerks)
local Cache = {}               -- [citizenid] = { [skill] = xp }
local PerkCache = {}           -- [citizenid] = { [skill] = { [perk] = true } }
local Loading = {}             -- [citizenid] = true while the rows are being read

local function log(...)
    if Config.Debug then print('^5[zro-progression]^7', ...) end
end

---------------------------------------------------------------------------------------------------
-- Database
---------------------------------------------------------------------------------------------------

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `zro_skills` (
            `citizenid` VARCHAR(50) NOT NULL,
            `skill` VARCHAR(50) NOT NULL,
            `xp` INT NOT NULL DEFAULT 0,
            `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`citizenid`, `skill`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `zro_perks` (
            `citizenid` VARCHAR(50) NOT NULL,
            `skill` VARCHAR(50) NOT NULL,
            `perk` VARCHAR(50) NOT NULL,
            `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`citizenid`, `skill`, `perk`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
end)

local function load(cid)
    if Cache[cid] then return Cache[cid] end
    while Loading[cid] do Wait(25) end
    if Cache[cid] then return Cache[cid] end
    Loading[cid] = true
    local rows = MySQL.query.await('SELECT `skill`, `xp` FROM `zro_skills` WHERE `citizenid` = ?', { cid }) or {}
    local data = {}
    for _, row in ipairs(rows) do data[row.skill] = tonumber(row.xp) or 0 end
    local perkRows = MySQL.query.await('SELECT `skill`, `perk` FROM `zro_perks` WHERE `citizenid` = ?', { cid }) or {}
    local perks = {}
    for _, row in ipairs(perkRows) do
        perks[row.skill] = perks[row.skill] or {}
        perks[row.skill][row.perk] = true
    end
    Cache[cid] = data
    PerkCache[cid] = perks
    Loading[cid] = nil
    return data
end

local function save(cid, skill, xp)
    MySQL.prepare('INSERT INTO `zro_skills` (`citizenid`, `skill`, `xp`) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE `xp` = VALUES(`xp`)', { cid, skill, xp })
end

---------------------------------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------------------------------

local function playerOf(src)
    return QBCore.Functions.GetPlayer(tonumber(src) or -1)
end

-- accepts a server id or a citizenid; returns citizenid, source (source is nil when offline)
local function resolve(target)
    if type(target) == 'number' or (type(target) == 'string' and tonumber(target) and #target < 8) then
        local player = playerOf(target)
        if player then return player.PlayerData.citizenid, player.PlayerData.source end
        return nil
    end
    if type(target) == 'string' then
        local player = QBCore.Functions.GetPlayerByCitizenId(target)
        return target, player and player.PlayerData.source or nil
    end
end

local function maxLevel(skill)
    return Skills[skill] and Skills[skill].maxLevel or 100
end

local function maxXP(skill)
    return Levels.Total(maxLevel(skill))
end

---------------------------------------------------------------------------------------------------
-- Perks
---------------------------------------------------------------------------------------------------

local function perkSet(cid, skill)
    load(cid)
    local all = PerkCache[cid]
    if not all then
        all = {}
        PerkCache[cid] = all
    end
    all[skill] = all[skill] or {}
    return all[skill]
end

local function findNode(skill, key)
    local def = Perks[skill]
    if not def then return nil end
    for _, branch in ipairs(def.branches or {}) do
        for _, node in ipairs(branch.nodes or {}) do
            if node.key == key then return node, branch end
        end
    end
end

-- one point per level from pointsFrom (pointsFrom 2: level 2 = 1 point, level 20 = 19)
local function pointsTotal(skill, level)
    local def = Perks[skill]
    if not def then return 0 end
    return math.max(0, level - (def.pointsFrom or 2) + 1)
end

local function spentPoints(skill, owned)
    local spent = 0
    for key in pairs(owned or {}) do
        local node = findNode(skill, key)
        if node then spent = spent + (node.cost or 1) end
    end
    return spent
end

-- can this node be bought (ignoring points)? returns ok, reason
local function nodeOpen(node, branch, owned)
    if owned[node.key] then return false, 'owned' end
    for _, req in ipairs(node.requires or {}) do
        if not owned[req] then return false, 'requires' end
    end
    if node.capstone then
        local count = 0
        for _, other in ipairs(branch.nodes) do
            if other.key ~= node.key and owned[other.key] then count = count + 1 end
        end
        if count < node.capstone then return false, 'capstone' end
    end
    return true
end

local function perkView(skill, level, owned)
    local def = Perks[skill]
    if not def then return nil end
    owned = owned or {}
    local total = pointsTotal(skill, level)
    local spent = spentPoints(skill, owned)
    local free = math.max(0, total - spent)
    local branches = {}
    for _, branch in ipairs(def.branches or {}) do
        local nodes, have = {}, 0
        for _, node in ipairs(branch.nodes or {}) do
            local open, why = nodeOpen(node, branch, owned)
            local requires = {}
            for _, req in ipairs(node.requires or {}) do
                local r = findNode(skill, req)
                requires[#requires + 1] = r and r.label or req
            end
            if owned[node.key] then have = have + 1 end
            nodes[#nodes + 1] = {
                key = node.key, label = node.label, text = node.text, cost = node.cost or 1,
                unlocked = owned[node.key] == true,
                available = open and free >= (node.cost or 1),
                locked = (not open and why ~= 'owned') and why or nil,
                requires = requires,
                capstone = node.capstone,
            }
        end
        branches[#branches + 1] = { key = branch.key, label = branch.label, blurb = branch.blurb, nodes = nodes, have = have }
    end
    return { total = total, spent = spent, free = free, pointsFrom = def.pointsFrom or 2, branches = branches }
end

local function describe(skill, xp, owned)
    local def = Skills[skill]
    local info = Levels.Describe(xp, maxLevel(skill))
    info.name = skill
    info.label = def and def.label or skill
    info.category = def and def.category or 'civilian'
    info.icon = def and def.icon or 'star'
    info.description = def and def.description or ''
    info.maxLevel = maxLevel(skill)
    local unlocks = {}
    if def and def.unlocks then
        for level, text in pairs(def.unlocks) do
            unlocks[#unlocks + 1] = { level = level, text = text, unlocked = info.level >= level }
        end
        table.sort(unlocks, function(a, b) return a.level < b.level end)
    end
    info.unlocks = unlocks
    info.perks = perkView(skill, info.level, owned)
    return info
end

local function pushUpdate(src, cid, skill, xp, gained, leveledUp, reason)
    if not src then return end
    TriggerClientEvent('zro-progression:client:update', src, describe(skill, xp, perkSet(cid, skill)), gained, leveledUp, reason)
end

---------------------------------------------------------------------------------------------------
-- Core
---------------------------------------------------------------------------------------------------

local function getXP(target, skill)
    local cid = resolve(target)
    if not cid then return 0 end
    return load(cid)[skill] or 0
end

local function getLevel(target, skill)
    return Levels.FromXP(getXP(target, skill), maxLevel(skill))
end

local function setXP(target, skill, xp, reason, gained)
    if not Skills[skill] then
        print(('^3[zro-progression] unknown skill "%s" (add it to config.lua or RegisterSkill it)^7'):format(tostring(skill)))
        return false
    end
    local cid, src = resolve(target)
    if not cid then return false end
    local data = load(cid)
    local before = data[skill] or 0
    xp = math.max(0, math.min(math.floor(xp), maxXP(skill)))
    if xp == before then return true, getLevel(cid, skill), false end
    data[skill] = xp
    save(cid, skill, xp)

    local oldLevel = Levels.FromXP(before, maxLevel(skill))
    local newLevel = Levels.FromXP(xp, maxLevel(skill))
    local leveledUp = newLevel > oldLevel
    pushUpdate(src, cid, skill, xp, gained or (xp - before), leveledUp, reason)
    if leveledUp then
        TriggerEvent('zro-progression:server:levelUp', src, cid, skill, newLevel, oldLevel)
    end
    log(('%s %s: %d -> %d xp (level %d -> %d) %s'):format(cid, skill, before, xp, oldLevel, newLevel, reason or ''))
    return true, newLevel, leveledUp
end

local function addXP(target, skill, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount == 0 then return false end
    return setXP(target, skill, getXP(target, skill) + amount, reason, amount)
end

local function getAll(target)
    local cid = resolve(target)
    if not cid then return {} end
    local data = load(cid)
    local list = {}
    for name, def in pairs(Skills) do
        if not def.hidden or (data[name] or 0) > 0 then
            list[#list + 1] = describe(name, data[name] or 0, perkSet(cid, name))
        end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

local function hasPerk(target, skill, perk)
    local cid = resolve(target)
    if not cid then return false end
    return perkSet(cid, skill)[perk] == true
end

local REASONS = {
    owned = 'You already have that perk.',
    capstone = 'Unlock more perks in this branch first.',
}

local function unlockPerk(target, skill, key)
    local cid, src = resolve(target)
    if not cid then return false, 'Not online.' end
    if not Perks[skill] then return false, 'This skill has no perks.' end
    local node, branch = findNode(skill, key)
    if not node then return false, 'Unknown perk.' end
    local owned = perkSet(cid, skill)
    local open, why = nodeOpen(node, branch, owned)
    if not open then
        if why == 'capstone' then return false, ('Needs %d other %s perks first.'):format(node.capstone, branch.label) end
        if why == 'requires' then
            local names = {}
            for _, req in ipairs(node.requires or {}) do
                if not owned[req] then
                    local r = findNode(skill, req)
                    names[#names + 1] = r and r.label or req
                end
            end
            return false, ('Unlock %s first.'):format(table.concat(names, ' and '))
        end
        return false, REASONS[why] or 'Not yet.'
    end
    local free = pointsTotal(skill, getLevel(cid, skill)) - spentPoints(skill, owned)
    if free < (node.cost or 1) then return false, ('Needs %d perk point%s.'):format(node.cost or 1, (node.cost or 1) == 1 and '' or 's') end
    owned[key] = true
    MySQL.prepare('INSERT IGNORE INTO `zro_perks` (`citizenid`, `skill`, `perk`) VALUES (?, ?, ?)', { cid, skill, key })
    pushUpdate(src, cid, skill, getXP(cid, skill), 0, false, nil)
    TriggerEvent('zro-progression:server:perkUnlocked', src, cid, skill, key)
    log(('%s unlocked %s/%s'):format(cid, skill, key))
    return true
end

local function resetPerks(target, skill)
    local cid, src = resolve(target)
    if not cid then return 0 end
    local owned = perkSet(cid, skill)
    local refunded = spentPoints(skill, owned)
    PerkCache[cid][skill] = {}
    MySQL.prepare('DELETE FROM `zro_perks` WHERE `citizenid` = ? AND `skill` = ?', { cid, skill })
    pushUpdate(src, cid, skill, getXP(cid, skill), 0, false, nil)
    return refunded
end

---------------------------------------------------------------------------------------------------
-- Player lifecycle
---------------------------------------------------------------------------------------------------

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local cid = player and player.PlayerData and player.PlayerData.citizenid
    if cid then CreateThread(function() load(cid) end) end
end)

local function forget(src)
    local player = playerOf(src)
    if not player then return end
    Cache[player.PlayerData.citizenid] = nil
    PerkCache[player.PlayerData.citizenid] = nil
end

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src) forget(src) end)
AddEventHandler('playerDropped', function() forget(source) end)

lib.callback.register('zro-progression:getAll', function(src)
    return { skills = getAll(src), categories = Config.Categories }
end)

lib.callback.register('zro-progression:unlockPerk', function(src, skill, perk)
    if type(skill) ~= 'string' or type(perk) ~= 'string' then return false, 'Unknown perk.' end
    return unlockPerk(src, skill, perk)
end)

---------------------------------------------------------------------------------------------------
-- Admin commands
---------------------------------------------------------------------------------------------------

local function reply(src, text, kind)
    if src == 0 then print(text) else QBCore.Functions.Notify(src, text, kind or 'primary', 6000) end
end

QBCore.Commands.Add('givexp', 'Give skill XP (negative takes it away)', {
    { name = 'id', help = 'Player id' }, { name = 'skill', help = 'Skill name, e.g. burglary' }, { name = 'amount', help = 'XP' },
}, true, function(src, args)
    local target, skill, amount = tonumber(args[1]), args[2], tonumber(args[3])
    if not playerOf(target) then return reply(src, 'Player not online.', 'error') end
    if not Skills[skill] then return reply(src, ('Unknown skill "%s".'):format(tostring(skill)), 'error') end
    addXP(target, skill, amount or 0, 'Admin')
    reply(src, ('%s now has %d %s XP (level %d).'):format(GetPlayerName(target), getXP(target, skill), skill, getLevel(target, skill)), 'success')
end, Config.AdminGroup)

QBCore.Commands.Add('setlevel', 'Set a skill level', {
    { name = 'id', help = 'Player id' }, { name = 'skill', help = 'Skill name' }, { name = 'level', help = 'Level' },
}, true, function(src, args)
    local target, skill, level = tonumber(args[1]), args[2], tonumber(args[3])
    if not playerOf(target) then return reply(src, 'Player not online.', 'error') end
    if not Skills[skill] then return reply(src, ('Unknown skill "%s".'):format(tostring(skill)), 'error') end
    level = math.max(1, math.min(math.floor(level or 1), maxLevel(skill)))
    setXP(target, skill, Levels.Total(level), 'Admin')
    reply(src, ('%s is now %s level %d.'):format(GetPlayerName(target), skill, level), 'success')
end, Config.AdminGroup)

QBCore.Commands.Add('resetskill', 'Reset a skill to 0 XP', {
    { name = 'id', help = 'Player id' }, { name = 'skill', help = 'Skill name' },
}, true, function(src, args)
    local target, skill = tonumber(args[1]), args[2]
    if not playerOf(target) then return reply(src, 'Player not online.', 'error') end
    if not Skills[skill] then return reply(src, ('Unknown skill "%s".'):format(tostring(skill)), 'error') end
    setXP(target, skill, 0, 'Admin')
    reply(src, ('%s %s reset.'):format(GetPlayerName(target), skill), 'success')
end, Config.AdminGroup)

QBCore.Commands.Add('resetperks', 'Refund every perk in a skill', {
    { name = 'id', help = 'Player id' }, { name = 'skill', help = 'Skill name' },
}, true, function(src, args)
    local target, skill = tonumber(args[1]), args[2]
    if not playerOf(target) then return reply(src, 'Player not online.', 'error') end
    if not Perks[skill] then return reply(src, ('"%s" has no perks.'):format(tostring(skill)), 'error') end
    local refunded = resetPerks(target, skill)
    reply(src, ('%s: %s perks reset, %d points back.'):format(GetPlayerName(target), skill, refunded), 'success')
end, Config.AdminGroup)

---------------------------------------------------------------------------------------------------
-- Exports
---------------------------------------------------------------------------------------------------

-- target = server id or citizenid (citizenid works for offline characters)
exports('GetXP', getXP)
exports('GetLevel', getLevel)
exports('HasLevel', function(target, skill, level) return getLevel(target, skill) >= (level or 1) end)
exports('AddXP', addXP)                         -- returns ok, newLevel, leveledUp
exports('RemoveXP', function(target, skill, amount, reason) return addXP(target, skill, -math.abs(tonumber(amount) or 0), reason) end)
exports('SetXP', setXP)
exports('SetLevel', function(target, skill, level, reason) return setXP(target, skill, Levels.Total(level), reason) end)
exports('GetSkills', getAll)
exports('GetSkillInfo', function(target, skill)
    local cid = resolve(target)
    return describe(skill, getXP(target, skill), cid and perkSet(cid, skill) or nil)
end)
exports('XPForLevel', function(level) return Levels.Total(level) end)

-- perks
exports('HasPerk', hasPerk)
exports('GetPerks', function(target, skill)
    local cid = resolve(target)
    local copy = {}
    if cid then for key in pairs(perkSet(cid, skill)) do copy[key] = true end end
    return copy
end)
exports('GetPerkPoints', function(target, skill) -- total, spent, free
    local cid = resolve(target)
    if not cid then return 0, 0, 0 end
    local total = pointsTotal(skill, getLevel(cid, skill))
    local spent = spentPoints(skill, perkSet(cid, skill))
    return total, spent, math.max(0, total - spent)
end)
exports('UnlockPerk', unlockPerk)               -- returns ok, error
exports('ResetPerks', resetPerks)               -- returns points refunded

-- Lockpicking: the chance a pick snaps, after the player's level and the Steady Hands perk.
-- Level 5 = about 10% less, 15 = about a third less, 20 = half (see the unlock text in config.lua).
exports('PickBreakChance', function(target, base)
    base = tonumber(base) or 0
    local level = getLevel(target, 'lockpicking')
    local mult = 1.0 - math.min(0.5, (level - 1) * 0.026)
    if hasPerk(target, 'burglary', 'steady_hands') then mult = mult * 0.5 end
    return base * mult
end)

-- def = { label, category = 'crime'|'civilian', icon, maxLevel, description, unlocks = { [level] = text }, hidden }
exports('RegisterSkill', function(name, def)
    if type(name) ~= 'string' or type(def) ~= 'table' then return false end
    def.label = def.label or name
    def.category = def.category or 'civilian'
    def.maxLevel = def.maxLevel or 20
    Skills[name] = def
    return true
end)

-- def = { pointsFrom, branches = { { key, label, blurb, nodes = { { key, label, cost, text, requires, capstone } } } } }
exports('RegisterPerks', function(skill, def)
    if type(skill) ~= 'string' or type(def) ~= 'table' then return false end
    Perks[skill] = def
    return true
end)
