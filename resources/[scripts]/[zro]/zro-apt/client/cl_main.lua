-- Natives
local DoScreenFadeIn = DoScreenFadeIn
local DoScreenFadeOut = DoScreenFadeOut
local IsScreenFadedOut = IsScreenFadedOut
local TaskPlayAnim = TaskPlayAnim
local ClearPedTasks = ClearPedTasks

-- Variables
local playerApartments = {}
_resourceName = GetCurrentResourceName() ---@diagnostic disable-line

---@diagnostic disable-next-line
_playerPed = PlayerPedId() -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("ped", function(key)
    _playerPed = key ---@diagnostic disable-line
end)

QBCore = exports['zro-core']:GetCoreObject()
library = exports['library']:LoadModule({"DebugPrint", "LoadModel", "LoadAnimDict"}) ---@diagnostic disable-line
local ox_target = exports.ox_target

local _createdInsideTargets = {}

-- Functions
local function openHouseAnim()
    library.LoadAnimDict("anim@heists@keycard@")
    TaskPlayAnim(_playerPed, "anim@heists@keycard@", "exit", 5.0, 1.0, -1, 16, 0, 0, 0, 0 )
    Wait(400)
    ClearPedTasks(_playerPed)
end

local function openApartmentMenu(menuId)
    local aptMenu = {}

    if menuId == "enterApt" then
        aptMenu = {}

        aptMenu[#aptMenu+1] = {
            header = "Cedar Apartments Elevator",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "Lobby",
            txt = "You are currently here.",
            icon = "fas fa-right-from-bracket",
            disabled = true,
        }


        aptMenu[#aptMenu+1] = {
            header = "Floors 11-30 - Studio/Maidenless Apartments",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "(11) Studio Apartment #312",
            txt = "Enter your Apartment!",
            params = {
                event = "zro-apt:client:enterApartment",
            },
            icon = "fas fa-arrow-up-wide-short",
        }

        aptMenu[#aptMenu+1] = {
            header = "Floors 31-40",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "(32) Medium Apartment #322",
            txt = "Update your Apartment to enter here!",
            params = {
                -- event = "zro-jobs:client:fishing:sellAllFish",
            },
            icon = "fas fa-arrow-up-wide-short",
            disabled = true,
        }

        aptMenu[#aptMenu+1] = {
            header = "Roof Access",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "Roof",
            txt = "Access the rooftop!",
            params = {},
            icon = "fas fa-arrow-up-wide-short",
            disabled = true,
        }

        aptMenu[#aptMenu+1] = {
            header = "Exit",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "Cancel",
            txt = "I actually don't want to use the elevator right now!",
            params = {
                event = "zro-menus:client:cancel",
            },
            icon = "fas fa-circle-xmark",
        }
    end

    if menuId == "exitApt" then
        aptMenu[#aptMenu+1] = {
            header = "Cedar Apartments Elevator",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "Lobby",
            txt = "Exit to the main lobby.",
            params = {
                event = "zro-apt:client:exitApartment",
            },
            icon = "fas fa-right-from-bracket",
        }

        aptMenu[#aptMenu+1] = {
            header = "Cancel",
            isMenuHeader = true, -- Set to true to make a nonclickable title
        }

        aptMenu[#aptMenu + 1] = {
            header = "Cancel",
            txt = "I actually don't want to exit right now!",
            params = {
                event = "qb-menu:closeMenu",
            },
            icon = "fas fa-circle-xmark",
        }
    end

    if id == "wardrobe" then
        TriggerServerEvent("InteractSound_CL:PlayOnOne", "Clothes1", 0.1)
        TriggerEvent('zro-clothing:client:openOutfitMenu')
        return
    end

    exports['zro-menus']:openMenu(aptMenu)
end

local function openStash()
    local PlayerData = QBCore.Functions.GetPlayerData()

    local i = 0

    while not PlayerData do
        Wait(1)
        i = i + 1
        if i >= 250 then
            library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, "^2Attempt to Open Stash ^1Failed ^7|^5 PlayerData ^2Failed ^5To Load In Time ^7(^2250ms^7)")
            return false
        end
    end

    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("^7[^5openStash^7]^2 Loaded PlayerData In ^7(^2%sms^7/^2250ms^7)"):format(i))
    end

    lib.callback('zro-apt:server:openStash', false, function(canOpen, id, owner)
        if canOpen then
            local openedInventory = exports.ox_inventory:openInventory('stash', {id=id, owner=owner})
            if Shared.Debug then
                library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("^7[^5openStash^7]^2 Attempted Opened Stash ^7(^5%s^7) ^5With Owner ^7(^5%s^7) |^5 Was Success? ^7(%s^7)"):format(id, owner, openedInventory and "^2Success" or "^1Failed"))
            end
            return true
        else
            QBCore.Functions.Notify("Couldn't Open Stash!", 'error', 4000)
        end
    end)


    return false
end

local function EnterApartment(type, id, onEnter, spawnedInside)
    -- Sound & Animation
    TriggerServerEvent("InteractSound_CL:PlayOnOne", "houses_door_open", 0.1)
    if not spawnedInside then
        openHouseAnim()
    end

    -- Fade Out Screen
    DoScreenFadeOut(1500)
    while not IsScreenFadedOut() do
        Wait(10)
    end

    -- Enter Apartment
    lib.callback('zro-apt:server:enterOwnedApartment', false, function(entered, statusCode, enteredId, aptType)
        if entered then
            Wait(2500)
            DoScreenFadeIn(1500)
            if Shared.Debug then
                library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("Entered Apartment (%s) | Status Code: (%s^5)"):format(enteredId, entered and "^2"..statusCode or "^1"..statusCode))
            end

            onEnter(enteredId)

            return true
        end

        Wait(2500)
        DoScreenFadeIn(1500)
    end, id, spawnedInside)
end

local function ExitApartment(id, onExit)
    -- Sound & Animation
    TriggerServerEvent("InteractSound_CL:PlayOnOne", "houses_door_close", 0.1)
    openHouseAnim()

    -- Fade Out Screen
    DoScreenFadeOut(1500)
    while not IsScreenFadedOut() do
        Wait(10)
    end

    -- Exit Apartment
    lib.callback('zro-apt:server:exitApartment', false, function(exited, statusCode, aptId)
        if exited then
            Wait(2500)
            DoScreenFadeIn(1500)
            if Shared.Debug then
                library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("Exited Apartment (%s) | Status Code: (%s^5)"):format(aptId, exited and "^2"..statusCode or "^1"..statusCode))
            end

            onExit(aptId)

            return true
        end

        Wait(2500)
        DoScreenFadeIn(1500)
    end, id)
end

local function ValidateApartmentData(data)
    if not data then
        return false
    end

    for _, apt in pairs(data) do
        if not apt.id then
            return false
        end

        if not apt.type then
            return false
        end

        if not apt.name then
            return false
        end

        if not apt.owner then
            return false
        end
    end

    return true
end

-- Events
RegisterNetEvent("zro-apt:client:setApartments", function(aptData)
    print("setApartments: \n"..json.encode(aptData))

    -- Validate Data --
    local validatedData = ValidateApartmentData(aptData)
    if not validatedData then
        return
    end

    -- Cache Locally --
    playerApartments = aptData

    -- Create Target For Entry
    for k, options in pairs(Shared.Target.Enter) do
        ox_target:addBoxZone({
            name = options.name..k,
            coords = options.coords,
            size = options.size,
            rotation = options.rotation,
            debug = Shared.Debug,
            drawSprite = options.drawSprite,
            options = options.type == "enterApt" and {
                {
                    name = 'apt-keypad-option',
                    icon = 'fa-solid fa-elevator',
                    label = "Elevator Keypad",
                    onSelect = function (data)
                        openApartmentMenu("enterApt")
                    end,
                },
            } or {
                {
                    name = 'apt-exit-option',
                    icon = 'fa-solid fa-door',
                    label = "Apartment Door",
                    onSelect = function (data)
                        openApartmentMenu("exitApt")
                    end,
                }
            },
        })
    end
end)

RegisterNetEvent("zro-apt:client:enterApartment", function(spawnedInside)
    local apartmentToEnter = playerApartments[1]
    if not apartmentToEnter or not apartmentToEnter.id then
        library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, "[^2onEnter^7] - ^2Player Doesn't Have An Apartment!")
        return
    end
    local enterApt = EnterApartment(aptType, apartmentToEnter.id, function(aptId, spawnedInside) -- On Enter Function
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("[^2onEnter^7] - ^5Entered Apartment ^7(^2%s^7)"):format(aptId))
        end
        -- Handle Inside Target --
        _createdInsideTargets = {}

        for k, options in pairs(Shared.Target.Inside) do
            local opts = {}

            if options.type == "exitApt" then
                opts[#opts+1] = {
                    name = 'apt-exit-option',
                    icon = 'fa-solid fa-door-closed',
                    label = "Apartment Door",
                    onSelect = function (data)
                        openApartmentMenu("exitApt")
                    end,
                    distance = 3.0
                }
            end

            if options.type == "wardrobe" then
                opts[#opts+1] = {
                    name = 'apt-wardrobe-option',
                    icon = 'fa-solid fa-shirt',
                    label = "Wardrobe",
                    onSelect = function (data)
                        openApartmentMenu("wardrobe")
                    end,
                    distance = 3.0
                }
            end

            if options.type == "stash" then
                opts[#opts+1] = {
                    name = 'apt-stash-option',
                    icon = 'fa-solid fa-box',
                    label = "Open Stash",
                    onSelect = function (data)
                        openStash()
                    end,
                    distance = 3.0
                }
            end

            if options.type == "bed" then
                opts[#opts+1] = {
                    name = 'apt-bed-option',
                    icon = 'fa-solid fa-bed',
                    label = "Switch Characters",
                    onSelect = function()
                        lib.callback('zro-apt:server:logout', false, function(wasSuccess)
                            if not wasSuccess then
                                library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("^7[^1Error^7] Logout From Apartment Failed!"))
                            end
                        end)
                    end,
                    distance = 3.0
                }
            end

            ox_target:addBoxZone({
                name = options.name,
                coords = options.coords,
                size = options.size,
                rotation = options.rotation,
                debug = Shared.Debug,
                drawSprite = options.drawSprite,
                options = opts,
            })

            _createdInsideTargets[#_createdInsideTargets+1] = options.name
        end
    end, spawnedInside == true)
end)

RegisterNetEvent("zro-apt:client:exitApartment", function()
    ExitApartment(LocalPlayer.state.inApartment, function (aptId)
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("[^2onExit^7] - ^5Exited Apartment ^7(^2%s^7)"):format(aptId))
        end
        -- Remove Target Inside etc. --
        for _, targetId in pairs(_createdInsideTargets) do
            ox_target:removeZone(targetId)
        end
    end)
end)

RegisterNetEvent("zro-apt:client:setupUi", function (cData)
    TriggerEvent('zro-spawn:client:setupSpawns', cData, false, nil)
    TriggerEvent('zro-spawn:client:openUI', true)
end)

RegisterNetEvent("QBCore:Client:OnPlayerLoaded", function()
    lib.callback('zro-apt:server:requestSync', false, function(synced)
        library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("^7[^2Core:OnPlayerLoaded^7] %s Player Apartments!"):format(synced and "^2Successfully Synced" or "^1Failed To Sync"))
    end)
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == _resourceName then
        if LocalPlayer.state['isLoggedIn'] then
            Wait(10000)
            lib.callback('zro-apt:server:requestSync', false, function(synced)
                library.DebugPrint(_resourceName, debug.getinfo(1, 'l').currentline, ("^7[^1Resource Restarted^7] %s Player Apartments!"):format(synced and "^2Successfully Synced" or "^1Failed To Sync"))
            end)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == _resourceName then
        -- Enter Apartment Targets
        for k, options in pairs(Shared.Target.Enter) do
            ox_target:removeZone(options.name..k)
        end

        -- Inside Targets
        for _, targetId in pairs(_createdInsideTargets) do
            ox_target:removeZone(targetId)
        end
    end
end)