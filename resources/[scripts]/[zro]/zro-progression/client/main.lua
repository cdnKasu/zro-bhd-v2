--[[
    ZIRØ progression (client)
    Keeps a copy of your skills for the HUD/phone and shows XP and level-up notices.
    The server is the only one that changes XP; client exports are read-only.
]]

local QBCore = exports['zro-core']:GetCoreObject()

Skills = {} -- [name] = description from the server (level, xp, into, need, unlocks...)
SkillCategories = Config.Categories

local function notify(text, kind, length)
    QBCore.Functions.Notify(text, kind or 'primary', length or 4000)
end

function RefreshSkills()
    local data = lib.callback.await('zro-progression:getAll', false)
    if not data then return end
    Skills = {}
    for _, info in ipairs(data.skills or {}) do Skills[info.name] = info end
    SkillCategories = data.categories or SkillCategories
    if PhoneSkillsChanged then PhoneSkillsChanged() end
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    RefreshSkills()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    Skills = {}
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if LocalPlayer.state.isLoggedIn then CreateThread(RefreshSkills) end
end)

RegisterNetEvent('zro-progression:client:update', function(info, gained, leveledUp, reason)
    if type(info) ~= 'table' or not info.name then return end
    Skills[info.name] = info

    if leveledUp then
        local unlocked
        for _, unlock in ipairs(info.unlocks or {}) do
            if unlock.level == info.level then unlocked = unlock.text end
        end
        local point = info.perks and info.level >= (info.perks.pointsFrom or 2) and ' · +1 perk point (Skills app)' or ''
        PlaySoundFrontend(-1, 'RANK_UP', 'HUD_AWARDS', true)
        notify(('%s level %d%s%s'):format(info.label, info.level, unlocked and (' · Unlocked: ' .. unlocked) or '', point), 'success', 8000)
    elseif Config.XPToasts and gained and gained ~= 0 then
        notify(('%s%d %s XP'):format(gained > 0 and '+' or '', gained, info.label), gained > 0 and 'primary' or 'error', 3000)
    end

    if PhoneSkillsChanged then PhoneSkillsChanged() end
end)

-- read-only helpers for other client scripts
exports('GetLevel', function(skill) return Skills[skill] and Skills[skill].level or 1 end)
exports('GetXP', function(skill) return Skills[skill] and Skills[skill].xp or 0 end)
exports('GetSkill', function(skill) return Skills[skill] end)
exports('GetSkills', function() return Skills end)

-- perks (the server decides; this is the copy it last sent)
local function hasPerk(skill, perk)
    local perks = Skills[skill] and Skills[skill].perks
    if not perks then return false end
    for _, branch in ipairs(perks.branches or {}) do
        for _, node in ipairs(branch.nodes or {}) do
            if node.key == perk then return node.unlocked == true end
        end
    end
    return false
end
exports('HasPerk', hasPerk)
exports('GetPerkPoints', function(skill)
    local perks = Skills[skill] and Skills[skill].perks
    if not perks then return 0, 0, 0 end
    return perks.total or 0, perks.spent or 0, perks.free or 0
end)
