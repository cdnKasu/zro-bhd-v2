QBCore = exports['zro-core']:GetCoreObject()
local ox_target = exports.ox_target

_createdInsideTargets = {}

local function openPersonalLocker(location)
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    if not Config.PoliceGroups[PlayerJob.name] then
        QBCore.Functions.Notify('You do not have a key to a locker here!', 'error', 7500)
        return
    end
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "LockerOpen", 0.4)
    TriggerServerEvent('qb-police:server:CreateLocker', location)
    local stashid = 'PoliceLocker_'..location..'_'..PlayerData.citizenid
    exports.ox_inventory:openInventory('stash', {id=stashid, owner=PlayerData.citizenid})
end

local function openArmory(armoryID)
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    if not Config.PoliceGroups[PlayerJob.name] then
        QBCore.Functions.Notify('You do not have a key to a locker here!', 'error', 7500)
        return
    end
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "LockerOpen", 0.4)
    exports.ox_inventory:openInventory('shop', { type = 'PoliceArmoury', id = armoryID })
end


local function openEvidenceLocker()
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    if not Config.PoliceGroups[PlayerJob.name] then
        QBCore.Functions.Notify('You do not have a key to the evidence locker!', 'error', 7500)
        return
    end
    local input = lib.inputDialog('Evidence Locker', {
        {type = 'number', label = 'Locker Number', description = 'Enter the report ID for the locker you would like to access', icon = 'hashtag'},
    })

    if not input then return end
    print(json.encode(input), input[1])
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "LockerOpen", 0.4)
    TriggerServerEvent('qb-police:server:CreateEvidenceLocker', input[1])
    local stashid = 'PoliceEvidenceLocker_'..input[1]
    print(stashid)
    exports.ox_inventory:openInventory('stash', {id=stashid})
end

local function openLaboratoryStorage()
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    if not Config.PoliceGroups[PlayerJob.name] then
        QBCore.Functions.Notify('You do not have a key to the laboratory storage!', 'error', 7500)
        return
    end
    local input = lib.inputDialog('Laboratory Storage', {
        {type = 'number', label = 'Locker Number', description = 'Enter the report ID for the lab storage you would like to access', icon = 'hashtag'},
    })

    if not input then return end
    print(json.encode(input), input[1])
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "fridge_opening", 0.8)
    TriggerServerEvent('qb-police:server:CreateLaboratoryLocker', input[1])
    local stashid = 'PoliceLaboratoryLocker_'..input[1]
    print(stashid)
    exports.ox_inventory:openInventory('stash', {id=stashid})
end

local function changeOutfit()
    local PlayerData = QBCore.Functions.GetPlayerData()
    PlayerJob = PlayerData.job
    if not Config.PoliceGroups[PlayerJob.name] then
        QBCore.Functions.Notify('You do not have clothes here!', 'error', 7500)
        return
    end
    TriggerServerEvent("InteractSound_SV:PlayOnSource", "LockerOpen", 0.4)
    TriggerEvent('zro-clothing:client:openOutfitMenu')
end

for targetType, targets in pairs(Config.Target) do
    for _, options in ipairs(targets) do
        local opts = {}

        if targetType == "Armory" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "Open Armory",
                onSelect = function (data)
                    openArmory(_)
                end,
                distance = 2.0
            }
        elseif targetType == "Lockers" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "Open Lockers",
                onSelect = function (data)
                    openPersonalLocker(options.location)
                end,
                distance = 2.0
            }
        elseif targetType == "Evidence" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "Open Evidence Lockers",
                onSelect = function (data)
                    openEvidenceLocker()
                end,
                distance = 2.0
            }
        elseif targetType == "Laboratory" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "Open Lab Storage",
                onSelect = function (data)
                    openLaboratoryStorage()
                end,
                distance = 2.0
            }
        elseif targetType == "Duty" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "On Duty",
                onSelect = function (data)
                end,
                canInteract = function()
                    return true
                end,
                distance = 2.0
            }
            opts[#opts+1] = {
                name = options.name .. "-option2",
                icon = 'fa-solid fa-box',
                label = "Off Duty",
                onSelect = function (data)
                end,
                canInteract = function()
                    return true
                end,
                distance = 2.0
            }
        elseif targetType == "Wardrobe" then
            opts[#opts+1] = {
                name = options.name .. "-option",
                icon = 'fa-solid fa-box',
                label = "Change Outfit",
                onSelect = function (data)
                    changeOutfit()
                end,
                distance = 2.0
            }
        end

        ox_target:addBoxZone({
            name = options.name,
            coords = options.coords,
            size = options.size,
            rotation = options.rotation,
            debug = Config.Debug,
            drawSprite = options.drawSprite,
            options = opts,
        })

        _createdInsideTargets[#_createdInsideTargets+1] = options.name
    end
end
