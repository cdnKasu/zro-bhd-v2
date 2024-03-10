Config = {}
Config.MaxWidth = 5.0
Config.MaxHeight = 5.0
Config.MaxLength = 5.0
Config.DamageNeeded = 100.0
Config.IdleCamera = true
Config.EnableProne = true
Config.JointEffectTime = 60
Config.RemoveWeaponDrops = true
Config.RemoveWeaponDropsTimer = 25
Config.DefaultPrice = 20 -- Default price for the carwash
Config.DirtLevel = 0.1 -- Threshold for the dirt level to be counted as dirty
Config.DisableAmbience = false -- Disabled distance sirens, distance car alarms, etc

Config.Disable = {
    disableHudComponents = {1, 2, 3, 4, 7, 9, 13, 14, 19, 20, 21, 22}, -- Hud Components: https://docs.fivem.net/natives/?_0x6806C51AD12B83B8
    disableControls = {37}, -- Controls: https://docs.fivem.net/docs/game-references/controls/
    displayAmmo = true -- false disables ammo display
}

ConsumablesEat = {
    ["sandwich"] = math.random(35, 54),
    ["tosti"] = math.random(40, 50),
    ["twerks_candy"] = math.random(35, 54),
    ["snikkel_candy"] = math.random(40, 50),
}

ConsumablesDrink = {
    ["water_bottle"] = math.random(35, 54),
    ["kurkakola"] = math.random(35, 54),
    ["coffee"] = math.random(40, 50),
}

ConsumablesAlcohol = {
    ["whiskey"] = math.random(20, 30),
    ["beer"] = math.random(30, 40),
    ["vodka"] = math.random(20, 40),
}

ConsumablesFireworks = {
    "firework1",
    "firework2",
    "firework3",
    "firework4"
}

Config.BlacklistedScenarios = {
    ['TYPES'] = {
        "WORLD_VEHICLE_MILITARY_PLANES_SMALL",
        "WORLD_VEHICLE_MILITARY_PLANES_BIG",
        "WORLD_VEHICLE_AMBULANCE",
        "WORLD_VEHICLE_POLICE_NEXT_TO_CAR",
        "WORLD_VEHICLE_POLICE_CAR",
        "WORLD_VEHICLE_POLICE_BIKE",
    },
    ['GROUPS'] = {
        2017590552,
        2141866469,
        1409640232,
        `ng_planes`,
    }
}

Config.BlacklistedVehs = {
    [`SHAMAL`] = true,
    [`LUXOR`] = true,
    [`LUXOR2`] = true,
    [`JET`] = true,
    [`LAZER`] = true,
    [`BUZZARD`] = true,
    [`BUZZARD2`] = true,
    [`ANNIHILATOR`] = true,
    [`SAVAGE`] = true,
    [`TITAN`] = true,
    [`RHINO`] = true,
    [`FIRETRUK`] = true,
    [`MULE`] = true,
    [`MAVERICK`] = true,
    [`BLIMP`] = true,
    [`AIRTUG`] = true,
    [`CAMPER`] = true,
    [`HYDRA`] = true,
    [`OPPRESSOR`] = true,
    [`technical3`] = true,
    [`insurgent3`] = true,
    [`apc`] = true,
    [`tampa3`] = true,
    [`trailersmall2`] = true,
    [`halftrack`] = true,
    [`hunter`] = true,
    [`vigilante`] = true,
    [`akula`] = true,
    [`barrage`] = true,
    [`khanjali`] = true,
    [`caracara`] = true,
    [`blimp3`] = true,
    [`menacer`] = true,
    [`oppressor2`] = true,
    [`scramjet`] = true,
    [`strikeforce`] = true,
    [`cerberus`] = true,
    [`cerberus2`] = true,
    [`cerberus3`] = true,
    [`scarab`] = true,
    [`scarab2`] = true,
    [`scarab3`] = true,
    [`rrocket`] = true,
    [`ruiner2`] = true,
    [`deluxo`] = true,
}

Config.BlacklistedPeds = {
    [`s_m_y_ranger_01`] = true,
    [`s_m_y_sheriff_01`] = true,
    [`s_m_y_cop_01`] = true,
    [`s_f_y_sheriff_01`] = true,
    [`s_f_y_cop_01`] = true,
    [`s_m_y_hwaycop_01`] = true,
}

Config.Teleports = {
    --Elevator @ labs
    [1] = {
        [1] = {
            coords = vector4(3540.74, 3675.59, 20.99, 167.5),
            ["AllowVehicle"] = false,
            drawText = '[E] Take Elevator Up'
        },
        [2] = {
            coords = vector4(3540.74, 3675.59, 28.11, 172.5),
            ["AllowVehicle"] = false,
            drawText = '[E] Take Elevator Down'
        },

    },
    --Coke Processing Enter/Exit
    [2] = {
        [1] = {
            coords = vector4(909.49, -1589.22, 30.51, 92.24),
            ["AllowVehicle"] = false,
            drawText = '[E] Enter Coke Processing'
        },
        [2] = {
            coords = vector4(1088.81, -3187.57, -38.99, 181.7),
            ["AllowVehicle"] = false,
            drawText = '[E] Leave'
        },
    },
}

Config.CarWash = { -- carwash
    [1] = {
        ["label"] = "Hands Free Carwash",
        ["coords"] = vector3(25.29, -1391.96, 29.33),
    },
    [2] = {
        ["label"] = "Hands Free Carwash",
        ["coords"] = vector3(174.18, -1736.66, 29.35),
    },
    [3] = {
        ["label"] = "Hands Free Carwash",
        ["coords"] = vector3(-74.56, 6427.87, 31.44),
    },
    [4] = {
        ["label"] = "Hands Free Carwash",
        ["coords"] = vector3(1363.22, 3592.7, 34.92),
    },
    [5] = {
        ["label"] = "Hands Free Carwash",
        ["coords"] = vector3(-699.62, -932.7, 19.01),
    }
}

Config.RentalPeds = {
    [1] = {
        pedmodel = "U_M_Y_Ushi",
        interactionlabel = "Malik Johnson",
        pedcoords = {
            x = 138.89,
            y = -702.03,
            z = 32.12,
            h = 190.97,
        },
        spawnpoint = vector4(133.98, -703.87, 32.12, 159.08),
        menutype = "vehicle",
        licensetype = "driver",
    },
    [2] = {
        pedmodel = "IG_Paper",
        interactionlabel = "John Crane",
        pedcoords = {
            x = 188.75,
            y = 6637.14,
            z = 30.63,
            h = 188.03,
        },
        spawnpoint = vector4(187.72, 6632.47, 31.55, 182.74),
        menutype = "vehicle",
        licensetype = "driver",
    },
    [3] = {
        pedmodel = "IG_Josh",
        interactionlabel = "Joshua Martin",
        pedcoords = {
            x = -877.04,
            y = -1459.41,
            z = 0.6,
            h = 112.1,
        },
        spawnpoint = vector4(-874.24, -1459.3, 0.02, 17.74),
        menutype = "boat",
    },
}

Config.Vehicles = {
    land = {
        [1] = {
            model = 'futo',
            money = 600,
        },
        [2] = {
            model = 'bison',
            money = 800,
        },
        [3] = {
            model = 'sanchez',
            money = 750,
        },
    },
    sea = {
        [1] = {
            model = 'seashark3',
            money = 5000,
        },
        [2] = {
            model = 'dinghy3',
            money = 7500,
        },
        [3] = {
            model = 'longfin',
            money = 11000,
        },
    }
}

Config.RentalSpawnLocations = {
    vehicle = {
        coords = vector4(109.9739, -1088.61, 28.302, 345.64),
        spawnpoint = vector4(133.98, -703.87, 32.12, 159.08),
    },

    -- boat = {
    --     coords = vector4(-753.5, -1512.27, 4.02, 25.61),
    --     spawnpoint = vector4(-794.95, -1506.27, 1.08, 107.79),
    -- },
}

Config.WalkStyles = {
    ["1"] = {
        label = 'Arrogant',
        value = 'move_f@arrogant@a'
    },
    ["2"] = {
        label = 'Casual',
        value = 'move_m@casual@a'
    },
    ["3"] = {
        label = 'Casual 2',
        value = 'move_m@casual@b'
    },
    ["4"] = {
        label = 'Casual 3',
        value = 'move_m@casual@c'
    },
    ["5"] = {
        label = 'Casual 4',
        value = 'move_m@casual@d'
    },
    ["6"] = {
        label = 'Casual 5',
        value = 'move_m@casual@e'
    },
    ["7"] = {
        label = 'Casual 6',
        value = 'move_m@casual@f'
    },
    ["8"] = {
        label = 'Confident',
        value = 'move_m@confident'
    },
    ["9"] = {
        label = 'Business',
        value = 'move_m@business@a'
    },
    ["10"] = {
        label = 'Business 2',
        value = 'move_m@business@b'
    },
    ["11"] = {
        label = 'Business 3',
        value = 'move_m@business@c'
    },
    ["12"] = {
        label = 'Femme',
        value = 'move_f@femme@'
    },
    ["13"] = {
        label = 'Flee',
        value = 'move_f@flee@a'
    },
    ["14"] = {
        label = 'Gangster',
        value = 'move_m@gangster@generic'
    },
    ["15"] = {
        label = 'Gangster 2',
        value = 'move_m@gangster@ng'
    },
    ["16"] = {
        label = 'Gangster 3',
        value = 'move_m@gangster@var_e'
    },
    ["17"] = {
        label = 'Gangster 4',
        value = 'move_m@gangster@var_f'
    },
    ["18"] = {
        label = 'Gangster 5',
        value = 'move_m@gangster@var_i'
    },
    ["19"] = {
        label = 'Heels',
        value = 'move_f@heels@c'
    },
    ["20"] = {
        label = 'Heels 2',
        value = 'move_f@heels@d'
    },
    ["21"] = {
        label = 'Hiking',
        value = 'move_m@hiking'
    },
    ["22"] = {
        label = 'Muscle',
        value = 'move_m@muscle@a'
    },
    ["23"] = {
        label = 'Quick',
        value = 'move_m@quick'
    },
    ["24"] = {
        label = 'Wide',
        value = 'move_m@bag'
    },
    ["25"] = {
        label = 'Scared',
        value = 'move_f@scared'
    },
    ["26"] = {
        label = 'Brave',
        value = 'move_m@brave'
    },
    ["27"] = {
        label = 'Tipsy',
        value = 'move_m@drunk@slightlydrunk'
    },
    ["28"] = {
        label = 'Injured',
        value = 'move_m@injured'
    },
    ["29"] = {
        label = 'Tough',
        value = 'move_m@tough_guy@'
    },
    ["30"] = {
        label = 'Sassy',
        value = 'move_m@sassy'
    },
    ["31"] = {
        label = 'Sad',
        value = 'move_m@sad@a'
    },
    ["32"] = {
        label = 'Posh',
        value = 'move_m@posh@'
    },
    ["33"] = {
        label = 'Alien',
        value = 'move_m@alien'
    },
    ["34"] = {
        label = 'Nonchalant',
        value = 'move_m@non_chalant'
    },
    ["35"] = {
        label = 'Hobo',
        value = 'move_m@hobo@a'
    },
    ["36"] = {
        label = 'Money',
        value = 'move_m@money'
    },
    ["37"] = {
        label = 'Swagger',
        value = 'move_m@swagger'
    },
    ["38"] = {
        label = 'Shady',
        value = 'move_m@shadyped@a'
    },
    ["39"] = {
        label = 'Man Eater',
        value = 'move_f@maneater'
    },
    ["40"] = {
        label = 'ChiChi',
        value = 'move_f@chichi'
    },
    ["41"] = {
        label = 'Default',
        value = 'default'
    },
}