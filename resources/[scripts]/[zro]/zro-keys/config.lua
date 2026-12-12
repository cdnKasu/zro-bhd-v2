Config = {}

-- NPC Vehicle Lock States
-- Rolled once per NPC vehicle on the server when it spawns (or the first time a player tries a door).
-- Only ambient/parked population vehicles are affected; player-owned and script-spawned cars are untouched.
Config.NPCLock = {
    Enabled = true,
    ParkedLockedChance = 0.95, -- 0.0-1.0 chance a parked NPC car is locked (0.95 = 5% left unlocked)
    DrivenLockedChance = 0.90, -- 0.0-1.0 chance an NPC-driven car is locked (doors locked while the NPC drives)
    RunningCarGivesKeys = true, -- Getting into the driver seat of an NPC car that already has its engine running gives keys
    LockState = 2, -- 2 = locked (players can't enter at all). 7 = locked but window can be smashed to get in (still needs keys to start)
}

-- Lockpick Settings
-- lockpick / advancedlockpick items (ox_inventory) call this resource:
--   outside a locked NPC car -> lockpick the door (unlocks it, no keys)
--   in the driver seat       -> lockpick the ignition (gives keys)
-- The cutter item ('hotwire') hotwires the ignition from the driver seat (progress bar + HotwireChance).
Config.RemoveLockpickNormal = 0.5 -- Chance to remove lockpick on fail
Config.RemoveLockpickAdvanced = 0.2 -- Chance to remove advanced lockpick on fail
Config.LockpickDoorDistance = 2.5 -- How close you must be to the car to pick the door
Config.LockPickDoorEvent = function(cb) -- Minigame; must call cb(true|false), or cb(nil) when cancelled
    TriggerEvent('zro-lockpick:client:openLockpick', cb)
end

-- Carjack / Holdup Settings
-- Aim a gun at an NPC driver: they brake, get out, put their hands up and beg.
-- Keep your gun on them for CarjackingTime and they throw the keys on the ground (pick them up with ox_target).
-- Look away for longer than HoldupAimGrace and they run off scared.
Config.CarJackEnable = true -- True allows for the ability to car jack peds.
Config.CarjackingTime = 6000 -- How long (ms) you must keep aiming at them before they throw the keys
Config.HoldupAimGrace = 1500 -- How long (ms) you can stop aiming at them before they bolt
Config.CarjackDistance = 8.0 -- Max distance to the NPC driver to start the holdup
Config.HoldupBreakDistance = 15.0 -- Walk further away than this and they run
Config.DelayBetweenCarjackings = 10000 -- Time before you can carjack again
Config.KeyProp = 'p_car_keys_01' -- Prop the NPC throws on the ground
Config.KeyDropLifetime = 5 * 60 * 1000 -- Thrown keys disappear after this long (ms) if nobody picks them up
Config.KeyItem = 'carkey' -- ox_inventory item given when picking up thrown keys (metadata: plate, vehicle, class)
-- Chance the NPC complies at all for each weapon group. If the roll fails they panic and run (or drive off) right away.
Config.CarjackChance = {
    ['2685387236'] = 0.0, -- melee
    ['416676503'] = 0.5, -- handguns
    ['-957766203'] = 0.75, -- SMG
    ['860033945'] = 0.90, -- shotgun
    ['970310034'] = 0.90, -- assault
    ['1159398588'] = 0.99, -- LMG
    ['3082541095'] = 0.99, -- sniper
    ['2725924767'] = 0.99, -- heavy
    ['1548507267'] = 0.0, -- throwable
    ['4257178988'] = 0.0, -- misc
}

-- Hotwire Settings
Config.HotwireChance = 0.5 -- Chance for successful hotwire or not
Config.TimeBetweenHotwires = 5000 -- Time in ms between hotwire attempts
Config.minHotwireTime = 20000 -- Minimum hotwire time in ms
Config.maxHotwireTime = 40000 --  Maximum hotwire time in ms

-- Police Alert Settings
Config.AlertCooldown = 10000 -- 10 seconds
Config.PoliceAlertChance = 0.75 -- Chance of alerting police during the day
Config.PoliceNightAlertChance = 0.50 -- Chance of alerting police at night (times:01-06)

-- Job Settings
Config.SharedKeys = { -- Share keys amongst employees. Employees can lock/unlock any job-listed vehicle
    ['police'] = { -- Job name
        requireOnduty = false,
        vehicles = {
	    'police', -- Vehicle model
	    'police2', -- Vehicle model
	}
    },

    ['mechanic'] = {
        requireOnduty = false,
        vehicles = {
            'towtruck',
	}
    }
}

-- These vehicles cannot be jacked
Config.ImmuneVehicles = {
    'stockade'
}

-- These vehicles will never lock
Config.NoLockVehicles = {}

-- These weapons cannot be used for carjacking
Config.NoCarjackWeapons = {
    "WEAPON_UNARMED",
    "WEAPON_Knife",
    "WEAPON_Nightstick",
    "WEAPON_HAMMER",
    "WEAPON_Bat",
    "WEAPON_Crowbar",
    "WEAPON_Golfclub",
    "WEAPON_Bottle",
    "WEAPON_Dagger",
    "WEAPON_Hatchet",
    "WEAPON_KnuckleDuster",
    "WEAPON_Machete",
    "WEAPON_Flashlight",
    "WEAPON_SwitchBlade",
    "WEAPON_Poolcue",
    "WEAPON_Wrench",
    "WEAPON_Battleaxe",
    "WEAPON_Grenade",
    "WEAPON_StickyBomb",
    "WEAPON_ProximityMine",
    "WEAPON_BZGas",
    "WEAPON_Molotov",
    "WEAPON_FireExtinguisher",
    "WEAPON_PetrolCan",
    "WEAPON_Flare",
    "WEAPON_Ball",
    "WEAPON_Snowball",
    "WEAPON_SmokeGrenade",
}
