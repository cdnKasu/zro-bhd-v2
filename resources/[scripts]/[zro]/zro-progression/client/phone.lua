--[[
    The "Skills" app for lb-phone. The page lives in ui/ and asks for data with fetchNui('getSkills').
]]

local APP = 'zro-skills'
local resource = GetCurrentResourceName()
local appAdded = false

local function payload()
    local list = {}
    for _, info in pairs(Skills) do list[#list + 1] = info end
    table.sort(list, function(a, b) return a.label < b.label end)
    return { skills = list, categories = SkillCategories }
end

local function send(action, data)
    if not appAdded then return end
    exports['lb-phone']:SendCustomAppMessage(APP, { action = action, data = data })
end

-- called from main.lua whenever skills change
function PhoneSkillsChanged()
    send('skills', payload())
end

local function addApp()
    local ok, added, err = pcall(function()
        return exports['lb-phone']:AddCustomApp({
            identifier = APP,
            name = 'Skills',
            description = 'Your levels and what they unlock',
            developer = 'ZIRØ',
            defaultApp = true,
            size = 4096,
            ui = resource .. '/ui/index.html',
            icon = ('https://cfx-nui-%s/ui/icon.svg'):format(resource),
            fixBlur = true,
            onUse = function()
                CreateThread(function()
                    RefreshSkills()
                    send('skills', payload())
                end)
            end,
        })
    end)
    if not ok then
        print(('^1[zro-progression] could not add the Skills app: %s^7'):format(added))
    elseif not added then
        print(('^1[zro-progression] could not add the Skills app: %s^7'):format(err))
    else
        appAdded = true
    end
end

RegisterNUICallback('getSkills', function(_, cb)
    if not next(Skills) then RefreshSkills() end
    cb(payload())
end)

-- the Perks screen: buy a perk, answer with the fresh skill list (or the reason it failed)
RegisterNUICallback('unlockPerk', function(data, cb)
    local skill, perk = data and data.skill, data and data.perk
    if type(skill) ~= 'string' or type(perk) ~= 'string' then return cb({ ok = false, error = 'Unknown perk.' }) end
    local ok, err = lib.callback.await('zro-progression:unlockPerk', false, skill, perk)
    if ok then
        PlaySoundFrontend(-1, 'PURCHASE', 'HUD_LIQUOR_STORE_SOUNDSET', true)
        RefreshSkills()
    end
    cb({ ok = ok == true, error = err, data = payload() })
end)

CreateThread(function()
    while GetResourceState('lb-phone') ~= 'started' do Wait(1000) end
    addApp()
end)

AddEventHandler('onResourceStart', function(res)
    if res == 'lb-phone' then
        appAdded = false
        Wait(1000)
        addApp()
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == resource and appAdded then
        pcall(function() exports['lb-phone']:RemoveCustomApp(APP) end)
    end
end)
