--[[
    ZIRØ custom crosshair (ported from fh_ui, restyled to the zro look in assets/css/crosshair.css).

    /crosshair                 open / close the editor
    /crosshair toggle          custom crosshair on / off
    /crosshair export          copy your crosshair code
    /crosshair import <code>   use someone's code
    /crosshair reset           back to the default

    Saved per player on their own PC (KVP), with up to Crosshair.maxProfiles named crosshairs.
    The page side is assets/js/crosshair.js.
]]

local Crosshair = {
    command = 'crosshair',
    defaultKey = '',          -- '' = no default key; players can bind it in Settings > Key Bindings > FiveM
    maxProfiles = 10,
    hideNativeReticle = true, -- hide GTA's dot while the custom one is up
    onlyWhenArmed = true,     -- players can still pick "Always" in the editor
    excludedWeapons = {       -- keep the game's own scope on these
        'WEAPON_SNIPERRIFLE', 'WEAPON_HEAVYSNIPER', 'WEAPON_HEAVYSNIPER_MK2',
        'WEAPON_MARKSMANRIFLE', 'WEAPON_MARKSMANRIFLE_MK2',
    },
}

local KVP_SETTINGS = 'zro_crosshair:settings'
local KVP_PROFILES = 'zro_crosshair:profiles'
local UNARMED = joaat('WEAPON_UNARMED')
local VALID_MODES = { always = true, aim = true, on = true } -- armed / aiming only / always on

local xh = { code = nil, enabled = true, mode = 'always' }
local profiles = {}
local editorOpen = false
local lastVisible = false
local ready = false

local excluded = {}
for i = 1, #Crosshair.excludedWeapons do
    excluded[joaat(Crosshair.excludedWeapons[i])] = true
end

local function send(action, data)
    SendNUIMessage({ action = action, data = data })
end

local function notify(text, kind)
    TriggerEvent('QBCore:Notify', text, kind or 'primary', 4000)
end

---------------------------------------------------------------------------------------------------
-- Saving
---------------------------------------------------------------------------------------------------

local function readJson(key, fallback)
    local raw = GetResourceKvpString(key)
    if not raw then return fallback end
    local ok, data = pcall(json.decode, raw)
    if ok and type(data) == 'table' then return data end
    return fallback
end

local function persist()
    SetResourceKvp(KVP_SETTINGS, json.encode(xh))
end

do
    local saved = readJson(KVP_SETTINGS, {})
    if type(saved.code) == 'string' then xh.code = saved.code end
    if type(saved.enabled) == 'boolean' then xh.enabled = saved.enabled end
    if VALID_MODES[saved.mode] then xh.mode = saved.mode end
    profiles = readJson(KVP_PROFILES, {})
end

local function setEditor(open)
    if open == editorOpen then return end
    editorOpen = open
    SetNuiFocus(open, open)
    send('crosshair:editor', open)
end

---------------------------------------------------------------------------------------------------
-- From the page
---------------------------------------------------------------------------------------------------

RegisterNUICallback('crosshair:ready', function(_, cb)
    cb(1)
    send('crosshair:init', {
        code = xh.code,
        enabled = xh.enabled,
        mode = xh.mode,
        profiles = profiles,
        maxProfiles = Crosshair.maxProfiles,
    })
    ready = true
end)

RegisterNUICallback('crosshair:close', function(_, cb)
    cb(1)
    setEditor(false)
end)

RegisterNUICallback('crosshair:save', function(data, cb)
    cb(1)
    if type(data) ~= 'table' then return end
    if type(data.code) == 'string' and #data.code <= 256 then xh.code = data.code end
    if type(data.enabled) == 'boolean' then xh.enabled = data.enabled end
    if VALID_MODES[data.mode] then xh.mode = data.mode end
    persist()
end)

RegisterNUICallback('crosshair:profiles', function(data, cb)
    cb(1)
    if type(data) ~= 'table' or type(data.profiles) ~= 'table' then return end
    local clean = {}
    for i = 1, math.min(#data.profiles, Crosshair.maxProfiles) do
        local p = data.profiles[i]
        if type(p) == 'table' and type(p.name) == 'string' and type(p.code) == 'string'
            and #p.name <= 24 and #p.code <= 256 then
            clean[#clean + 1] = { name = p.name, code = p.code }
        end
    end
    profiles = clean
    SetResourceKvp(KVP_PROFILES, json.encode(profiles))
end)

RegisterNUICallback('crosshair:copy', function(data, cb)
    cb(1)
    if type(data) == 'table' and type(data.text) == 'string' and #data.text <= 256 then
        lib.setClipboard(data.text)
        notify('Crosshair code copied.', 'success')
    end
end)

RegisterNUICallback('crosshair:notify', function(data, cb)
    cb(1)
    if type(data) ~= 'table' or type(data.message) ~= 'string' then return end
    local kind = (data.type == 'success' or data.type == 'error') and data.type or 'primary'
    notify(data.message:sub(1, 120), kind)
end)

---------------------------------------------------------------------------------------------------
-- Command
---------------------------------------------------------------------------------------------------

RegisterCommand(Crosshair.command, function(_, args)
    local sub = args[1] and args[1]:lower() or nil
    if not sub then
        setEditor(not editorOpen)
    elseif sub == 'toggle' then
        xh.enabled = not xh.enabled
        persist()
        send('crosshair:setEnabled', xh.enabled)
        notify(xh.enabled and 'Custom crosshair on.' or 'Custom crosshair off.')
    elseif sub == 'export' then
        send('crosshair:export', true)
    elseif sub == 'import' then
        if not args[2] then return notify('Usage: /' .. Crosshair.command .. ' import <code>', 'error') end
        send('crosshair:import', args[2])
    elseif sub == 'reset' then
        send('crosshair:reset', true)
        notify('Crosshair reset to default.', 'success')
    else
        notify('Try: /crosshair, toggle, export, import <code>, reset.', 'error')
    end
end, false)

RegisterKeyMapping(Crosshair.command, 'Open the crosshair editor', 'keyboard', Crosshair.defaultKey)

---------------------------------------------------------------------------------------------------
-- When it shows. Cheap: unarmed 4x a second, armed 20x, per frame only while aiming (to hide
-- the game's own reticle).
---------------------------------------------------------------------------------------------------

local function setVisible(show)
    if show == lastVisible then return end
    lastVisible = show
    send('crosshair:visible', show)
end

CreateThread(function()
    while true do
        if not ready then
            Wait(500)
        else
            local ped = PlayerPedId()
            local weapon = GetSelectedPedWeapon(ped)
            local active = xh.enabled
                and not excluded[weapon]
                and (xh.mode == 'on' or not Crosshair.onlyWhenArmed or weapon ~= UNARMED)
                and not IsEntityDead(ped)
            local aiming = active and IsPlayerFreeAiming(PlayerId())

            local show = editorOpen -- live preview in the world while editing
            if not show and active and not IsPauseMenuActive() then
                show = xh.mode ~= 'aim' or aiming
            end
            setVisible(show)

            if aiming and Crosshair.hideNativeReticle then
                local frames = 0
                while xh.enabled and IsPlayerFreeAiming(PlayerId()) do
                    HideHudComponentThisFrame(14) -- HUD_RETICLE
                    frames = frames + 1
                    if frames % 15 == 0 and (excluded[GetSelectedPedWeapon(PlayerPedId())] or IsPauseMenuActive()) then
                        break
                    end
                    Wait(0)
                end
            else
                Wait(active and 50 or 250)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and editorOpen then
        SetNuiFocus(false, false)
    end
end)
