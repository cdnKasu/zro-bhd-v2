-- Bleeding feedback.
--  * Screen: a red wash that hits on each bleed tick (when the damage lands) and fades out,
--    leaving a faint tint that gets heavier with the bleed level. No pulse, shake or blur.
--  * Ground: blood drips, more often the worse the bleed.
-- Reads the global `isBleeding` (0-4) set in main.lua / wounding.lua.
-- Idle cost: one check every 500 ms while not bleeding.

local WASH = {
    timecycle = 'damage',                 -- red edge look; on the "extra" slot so it never fights other timecycles
    peak      = { 0.30, 0.42, 0.55, 0.70 }, -- strength right as the tick hits, per bleed level
    rest      = { 0.00, 0.04, 0.09, 0.15 }, -- tint left between ticks
    rise      = 150,                       -- ms to reach the peak
    hold      = 200,                       -- ms at the peak
    fade      = { 1800, 2200, 2600, 3000 }, -- ms back down to the resting tint
}

local washOn, hitAt, hitLevel = false, 0, 0

local function washOff()
    if washOn then
        ClearExtraTimecycleModifier()
        washOn = false
    end
end

local function setWash(strength)
    if strength <= 0.001 then return washOff() end
    if not washOn then
        SetExtraTimecycleModifier(WASH.timecycle)
        washOn = true
    end
    SetExtraTimecycleModifierStrength(math.min(strength, 1.0))
end

AddEventHandler('zro-medical:client:bleedTick', function(lvl)
    lvl = math.max(1, math.min(4, math.floor(tonumber(lvl) or 1)))
    hitAt, hitLevel = GetGameTimer(), lvl
end)

-- strength for this frame: rest tint plus the tick hit easing in and out
local function washStrength(lvl, now)
    local rest = WASH.rest[lvl]
    if hitAt == 0 then return rest, false end
    local t = now - hitAt
    local peak = math.max(WASH.peak[hitLevel], rest)
    local fade = WASH.fade[hitLevel]
    if t < WASH.rise then
        local k = t / WASH.rise
        return rest + (peak - rest) * (k * k * (3 - 2 * k)), true
    elseif t < WASH.rise + WASH.hold then
        return peak, true
    elseif t < WASH.rise + WASH.hold + fade then
        local k = 1 - (t - WASH.rise - WASH.hold) / fade
        return rest + (peak - rest) * (k * k), true
    end
    hitAt = 0
    return rest, false
end

local FX = {
    dripDist = { 7.0, 4.5, 2.8, 1.6 },       -- metres walked per drip
    dripIdle = { 0, 9000, 5500, 3000 },      -- ms between drips while standing still (0 = none)
    dripSize = { 0.22, 0.32, 0.42, 0.58 },
    dripLife = 45.0,                         -- seconds a drip stays on the ground
}

local lastDripPos, lastDripTime = nil, 0

local function level()
    local l = tonumber(isBleeding) or 0
    if l < 0 then return 0 elseif l > 4 then return 4 end
    return math.floor(l)
end

local function dropBlood(ped, lvl)
    local c = GetEntityCoords(ped)
    local x = c.x + (math.random() - 0.5) * 0.5
    local y = c.y + (math.random() - 0.5) * 0.5
    local found, gz = GetGroundZFor_3dCoord(x, y, c.z + 0.5, false)
    local z = found and gz or (c.z - 0.95)
    local size = FX.dripSize[lvl] * (0.75 + math.random() * 0.5)
    local rot = math.random() * 6.2831
    AddDecal(1010, x, y, z, 0.0, 0.0, -1.0, math.cos(rot), math.sin(rot), 0.0,
        size, size, 0.45, 0.0, 0.0, 1.0, FX.dripLife, false, false, false)
end

CreateThread(function()
    while true do
        local lvl = level()
        if lvl == 0 or isDead or isInHospitalBed then
            washOff()
            hitAt = 0
            lastDripPos = nil
            Wait(500)
        else
            local ped = PlayerPedId()
            local now = GetGameTimer()

            local strength, animating = washStrength(lvl, now)
            if onPainKillers and not animating then strength = 0 end
            setWash(strength)

            if IsPedOnFoot(ped) and not IsPedSwimming(ped) then
                local pos = GetEntityCoords(ped)
                if not lastDripPos then lastDripPos = pos end
                local idle = FX.dripIdle[lvl]
                if #(pos - lastDripPos) >= FX.dripDist[lvl] or (idle > 0 and now - lastDripTime >= idle) then
                    dropBlood(ped, lvl)
                    lastDripPos, lastDripTime = pos, now
                end
            end
            Wait(animating and 0 or 250)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then washOff() end
end)
