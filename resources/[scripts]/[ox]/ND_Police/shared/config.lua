Config = Config or {}

Config.Debug = false

Config.Target = {
    Armory = {
        [1] = {
        name = "MRPD_Armory", -- Name
        coords = vec3(424.25, -976.75, 22.0), -- Coords
        size = vec3(0.7, 4.8, 3.25), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
        [2] = {
        name = "LM_Armory", -- Name
        coords = vec3(835.95, -1287.2, 28.4), -- Coords
        size = vec3(0.4, 3.3, 2.4), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "La Mesa",
        },
        [3] = {
        name = "R68_Armory", -- Name
        coords = vec3(1066.25, 2724.0, 38.8), -- Coords
        size = vec3(2.9, 0.55, 2.3), -- Width, Depth, Height
        rotation = 358.5, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "Harmony",
        },
    },
    Lockers = {
        [1] = {
        name = "MRPD_Lockers", -- Name
        coords = vec3(430.25, -976.8, 22.2), -- Coords
        size = vec3(0.5, 4.75, 3.2), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
        [2] = {
        name = "LM_Lockers", -- Name
        coords = vec3(853.4, -1314.61, 28.3), -- Coords
        size = vec3(2.05, 0.5, 2.1), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "La Mesa",
        },
        [3] = {
        name = "R68_Lockers", -- Name
        coords = vec3(1065.15, 2732.4, 38.7), -- Coords
        size = vec3(0.65, 1.5, 2.1), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "Harmony",
        },
    },
    Evidence = {
        [1] = {
        name = "MRPD_Evidence", -- Name
        coords = vec3(434.7, -977.6, 21.8), -- Coords
        size = vec3(1.2, 6.15, 2.35), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
        [2] = {
        name = "LM_Evidence", -- Name
        coords = vec3(848.5, -1313.45, 28.6), -- Coords
        size = vec3(5.7, 0.25, 2.7), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "La Mesa",
        },
        [3] = {
        name = "R68_Evidence", -- Name
        coords = vec3(1068.45, 2724.15, 38.8), -- Coords
        size = vec3(1.4, 0.15, 2.3), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "Harmony",
        },
    },
    Laboratory = { -- ONLY LAB FOR FORENSICS IS AT MRPD
        [1] = {
        name = "MRPD_Laboratory", -- Name
        coords = vec3(448.8, -1009.15, 36.0), -- Coords
        size = vec3(0.75, 1.55, 2.25), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
    },
    Duty = {
        [1] = {
        name = "MRPD_Duty", -- Name
        coords = vec3(436.5, -984.05, 31.25), -- Coords
        size = vec3(0.6, 0.15, 0.45), -- Width, Depth, Height
        rotation = 356.75, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
        [2] = {
        name = "LM_Duty", -- Name
        coords = vec3(837.7, -1289.35, 28.3), -- Coords
        size = vec3(0.5, 0.4, 0.1), -- Width, Depth, Height
        rotation = 345.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "La Mesa",
        },
        [3] = {
        name = "R68_Duty", -- Name
        coords = vec3(1068.2, 2727.9, 38.55), -- Coords
        size = vec3(0.6, 0.4, 0.15), -- Width, Depth, Height
        rotation = 357.75, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "Harmony",
        },
    },
    Wardrobe = {
        [1] = {
        name = "MRPD_Wardrobe", -- Name
        coords = vec3(418.7, -980.0, 21.85), -- Coords
        size = vec3(1.75, 8.65, 2.6), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "MRPD",
        },
        [2] = {
        name = "LM_Wardrobe", -- Name
        coords = vec3(852.4, -1312.35, 28.3), -- Coords
        size = vec3(0.25, 4.2, 2.15), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "La Mesa",
        },
        [3] = {
        name = "R68_Wardrobe", -- Name
        coords = vec3(1067.1, 2735.75, 38.7), -- Coords
        size = vec3(3.55, 0.6, 2.15), -- Width, Depth, Height
        rotation = 0.0, -- Heading
        drawSprite = true, -- Dot Shows Up?
        location = "Harmony",
        },
    }
}

Config.PoliceGroups = {
    ["police"] = { id = "police" },
    ["lspd"] = { id = "lspd" },
    ["bcso"] = { id = "bcso" },
    ["sast"] = { id = "sast" },
    ["usms"] = { id = "usms" }
}

Config.ClearGSR = 15 -- time in minutes
Config.ClearGSRInWater = 1 -- minutes

Config.MinImpoundPrice = 100
Config.MaxImpoundPrice = 500
Config.DefaultImpoundPrice = 200 -- this should be within max an min range.