lib.locale()
Config = {}
Config.LBPhone = true -- Does your server use lb-phone?
Config.TargetSystem = "ox_target" -- Change to your target script like ox_target, qb-target, Or use devyn's interact.

Config.Currency = {
    lang = "en", -- da-DK
    currency = "USD", -- DKK
}

Config.BankLocations = {
    Coords = {
        vector3(147.53, -1043.41, 29.37), -- LEGION LANE 1
        vector3(311.73, -281.78, 54.16), -- HAWICK EAST SIDE LANE 1
        vector3(-353.21, -52.72, 49.04), -- HAWICK WEST SIDE LANE 1
        vector3(-1212.23, -334.27, 37.78), -- BLVD DEL PERRO LANE 1
        vector3(-2959.32, 481.54, 15.7), -- WEST GREAT OCEAN HWY LANE 1
        vector3(1176.35, 2710.12, 38.09), -- ROUTE 68 LANE 1
        vector3(247.65, 223.87, 106.29), -- VAULT
        vector3(-111.98, 6470.56, 31.63), -- PALETO BANK
        vector3(926.87, -1977.07, 30.27), -- ORCHARDVILLE AVE BANK
    },
    Blips = {
        name = "Bank",
        sprite = 108,
        color = 2,
        scale = 0.55,
    },
}

-- ATM stuff
Config.PresetATM_Amounts = { -- The preset amounts
    Amounts = {
        2000,
        5000,
        10000,
    },
    Grid = 3, -- How many there should be on each
}

Config.ATM_Animation = { -- Anim when opening ATM
    dict = "anim@amb@prop_human_atm@interior@male@enter",
    name = "enter",
    flag = 49,
}

Config.ATM_Models = {
    "prop_atm_01",
    "prop_atm_02",
    "prop_atm_03",
    "prop_fleeca_atm",
}
