Apartments = {}
Apartments.Starting = true
Apartments.SpawnOffset = 30
Apartments.Locations = {
    ["apartment1"] = {
        name = "apartment1",
        label = "Eclipse Towers Apartments",
        coords = {
            enter = vector4(136.86, -764.17, 45.75, 162.38)
        },
        objects = {
            leftdoor = 'apa_prop_ss1_mpint_door_l',
            rightdoor = 'apa_prop_ss1_mpint_door_r',
        },
        polyzoneBoxData = {
            heading = 162.38,
            minZ = 43.5,
            maxZ = 47.5,
            debug = false,
            length = 5,
            width = 6,
            distance = 3.0,
            created = false
        }
    },
}


Config = {}

Config.MaxWeight = 300000
Config.Slots = 40
Config.RoutingBucketChecker = false


-- Cutscene Stuff: 
Config.Debug = true
Config.WeatherType = "EXTRASUNNY"
Config.RandomPassengersClothes = false

Config.Faces = { 
    [0] = 21, 
    [1] = 13, 
    [2] = 15, 
    [3] = 14, 
    [4] = 18, 
    [5] = 27, 
    [6] = 16 
}

Config.Masks = { 
    [0] = 0, 
    [1] = 0, 
    [2] = 0, 
    [3] = 0, 
    [4] = 0, 
    [5] = 0, 
    [6] = 0 
}

Config.Hairs = { 
    [0] = 9, 
    [1] = 5, 
    [2] = 1, 
    [3] = 5, 
    [4] = 15, 
    [5] = 7, 
    [6] = 15
}

Config.Torsos = {
    [0] = 1, 
    [1] = 1, 
    [2] = 1, 
    [3] = 3, 
    [4] = 15, 
    [5] = 11, 
    [6] = 3 
}

Config.Legs = {
    [0] = 9, 
    [1] = 10, 
    [2] = 0, 
    [3] = 1, 
    [4] = 2, 
    [5] = 4, 
    [6] = 5 
}

Config.ParachuteBags = { 
    [0] = 0, 
    [1] = 0, 
    [2] = 0, 
    [3] = 0, 
    [4] = 0, 
    [5] = 0, 
    [6] = 0 
}

Config.Shoes = {
    [0] = 4, 
    [1] = 10, 
    [2] = 1 ,
    [3] = 11, 
    [4] = 4, 
    [5] = 13, 
    [6] = 2 
}

Config.Accessories = {
    [0] = 0, 
    [1] = 11, 
    [2] = 0, 
    [3] = 0, 
    [4] = 4, 
    [5] = 5, 
    [6] = 0
}

Config.Undershirts = {
    [0] = 15, 
    [1] = 13, 
    [2] = 2, 
    [3] = 2, 
    [4] = 3, 
    [5] = 3, 
    [6] = 2 
}

Config.Kevlars = { 
    [0] = 0, 
    [1] = 0, 
    [2] = 0, 
    [3] = 0, 
    [4] = 0, 
    [5] = 0, 
    [6] = 0 
}

Config.Badges = { 
    [0] = 0, 
    [1] = 0, 
    [2] = 0, 
    [3] = 0, 
    [4] = 0, 
    [5] = 0, 
    [6] = 0 
}

Config.Torsos2s = { 
    [0] = 10, 
    [1] = 10, 
    [2] = 6, 
    [3] = 3, 
    [4] = 4, 
    [5] = 2, 
    [6] = 3
}

Config.CutscenePossiblePeds = {
    [1] = "a_f_m_bevhills_01",
    [2] = "a_m_m_afriamer_01",
    [3] = "a_m_y_genstreet_02",
    [4] = "a_m_y_vinewood_04",
    [5] = "a_f_m_prolhost_01",
    [6] = "a_f_o_soucent_01",
    [7] = "a_f_y_hipster_01",
    [8] = "a_f_y_vinewood_02",
    [9] = "cs_bankman",
    [10] = "a_m_m_genfat_02",
    [11] = "a_m_y_gay_02",
    [12] = "a_m_y_vindouche_01",
    [13] = "csb_dix",
    [14] = "s_f_m_fembarber",
}