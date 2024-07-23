Shared = Shared or {}

Shared.Debug = true

Shared.Zones = {
    AIRP = "Los Santos International Airport",
    ALAMO = "Alamo Sea",
    ALTA = "Alta",
    ARMYB = "Fort Zancudo",
    BANHAMC = "Banham Canyon Dr",
    BANNING = "Banning",
    BEACH = "Vespucci Beach",
    BHAMCA = "Banham Canyon",
    BRADP = "Braddock Pass",
    BRADT = "Braddock Tunnel",
    BURTON = "Burton",
    CALAFB = "Calafia Bridge",
    CANNY = "Raton Canyon",
    CCREAK = "Cassidy Creek",
    CHAMH = "Chamberlain Hills",
    CHIL = "Vinewood Hills",
    CHU = "Chumash",
    CMSW = "Chiliad Mountain State Wilderness",
    CYPRE = "Cypress Flats",
    DAVIS = "Davis",
    DELBE = "Del Perro Beach",
    DELPE = "Del Perro",
    DELSOL = "La Puerta",
    DESRT = "Grand Senora Desert",
    DOWNT = "Downtown",
    DTVINE = "Downtown Vinewood",
    EAST_V = "East Vinewood",
    EBURO = "El Burro Heights",
    ELGORL = "El Gordo Lighthouse",
    ELYSIAN = "Elysian Island",
    GALFISH = "Galilee",
    GOLF = "GWC and Golfing Society",
    GRAPES = "Grapeseed",
    GREATC = "Great Chaparral",
    HARMO = "Harmony",
    HAWICK = "Hawick",
    HORS = "Vinewood Racetrack",
    HUMLAB = "Humane Labs and Research",
    JAIL = "Bolingbroke Penitentiary",
    KOREAT = "Little Seoul",
    LACT = "Land Act Reservoir",
    LAGO = "Lago Zancudo",
    LDAM = "Land Act Dam",
    LEGSQU = "Legion Square",
    LMESA = "La Mesa",
    LOSPUER = "La Puerta",
    MIRR = "Mirror Park",
    MORN = "Morningwood",
    MOVIE = "Richards Majestic",
    MTCHIL = "Mount Chiliad",
    MTGORDO = "Mount Gordo",
    MTJOSE = "Mount Josiah",
    MURRI = "Murrieta Heights",
    NCHU = "North Chumash",
    NOOSE = "N.O.O.S.E",
    OCEANA = "Pacific Ocean",
    PALCOV = "Paleto Cove",
    PALETO = "Paleto Bay",
    PALFOR = "Paleto Forest",
    PALHIGH = "Palomino Highlands",
    PALMPOW = "Palmer-Taylor Power Station",
    PBLUFF = "Pacific Bluffs",
    PBOX = "Pillbox Hill",
    PROCOB = "Procopio Beach",
    RANCHO = "Rancho",
    RGLEN = "Richman Glen",
    RICHM = "Richman",
    ROCKF = "Rockford Hills",
    RTRAK = "Redwood Lights Track",
    SANAND = "San Andreas",
    SANCHIA = "San Chianski Mountain Range",
    SANDY = "Sandy Shores",
    SKID = "Mission Row",
    SLAB = "Stab City",
    STAD = "Maze Bank Arena",
    STRAW = "Strawberry",
    TATAMO = "Tataviam Mountains",
    TERMINA = "Terminal",
    TEXTI = "Textile City",
    TONGVAH = "Tongva Hills",
    TONGVAV = "Tongva Valley",
    VCANA = "Vespucci Canals",
    VESP = "Vespucci",
    VINE = "Vinewood",
    WINDF = "Ron Alternates Wind Farm",
    WVINE = "West Vinewood",
    ZANCUDO = "Zancudo River",
    ZP_ORT = "Port of South Los Santos",
    ZQ_UAR = "Davis Quartz",
}


Config = Config or {}



-- Config.Debug = {
--     target = true,
--     print = true,
-- }

-- -- Debug Print Function while in debug mode!
-- function DebugPrint(toPrint)
--     if Config.Debug['print'] then
--         print(toPrint)
--     end
-- end

-- -- Get if the end of a number should be th, rd or nd!
-- function GetOrdinalIndicator(num)
--     local lastDigit = num % 10
--     if lastDigit == 1 and num ~= 11 then
--       return "st"
--     elseif lastDigit == 2 and num ~= 12 then
--       return "nd"
--     elseif lastDigit == 3 and num ~= 13 then
--       return "rd"
--     else
--       return "th"
--     end
-- end

-- -- Remove the .0 from the end of a number if applicable
-- function TrimTrailingDecimal(num)
--     local str = tostring(num)
--     local trimmedStr = string.gsub(str, "%.0+$", "")
--     return tonumber(trimmedStr)
-- end


-- Config.Fishing = {
--     Props = {
--         fishing_rod_model = "prop_fishing_rod_01",
--         fishing_rod_hash = `prop_fishing_rod_01`,
--     },
--     Peds = {
--         [1] = {
--             pedmodel = "a_m_m_indian_01",
--             pedcoords = vector4(961.09, -2186.18, 29.53, 91.8),
--             options = {
--                 {
--                     type = "client",
--                     label = "Talk to Manager",
--                     interactionLabel = "Raven Slaughterhouse Manager",
--                     icon = "fas fa-person",
--                     action = function(entity)
--                         TriggerEvent("zro-jobs:client:talkToRavenManager", entity)
--                     end,
--                 },
--             },
--         },
--     },
--     -- Available Fishing Locations --
--     Locations = {
--         [1] = {
--             Label = "Tatavium Dam",
--             PolyZone = {
--                 coords = {
--                     vector2(1672.34, 45.37),
--                     vector2(1673.1, 33.65),
--                     vector2(1702.87, 36.12),
--                     vector2(1724.02, 38.35),
--                     vector2(1759.63, 72.47),
--                     vector2(1792.94, 87.63),
--                     vector2(1825.08, 100.18),
--                     vector2(1861.41, 127.19),
--                     vector2(1888.86, 158.75),
--                     vector2(1895.42, 207.8),
--                     vector2(1869.58, 225.79),
--                     vector2(1905.24, 242.8),
--                     vector2(1916.45, 266.19),
--                     vector2(1932.79, 296.32),
--                     vector2(1927.33, 327.71),
--                     vector2(1929.51, 367.43),
--                     vector2(1952.35, 425.63),
--                     vector2(1958.79, 459.68),
--                     vector2(1966.66, 498.13),
--                     vector2(1942.91, 510.91),
--                     vector2(1947.68, 482.23),
--                     vector2(1932.04, 448.87),
--                     vector2(1925.11, 422.37),
--                     vector2(1920.82, 396.78),
--                     vector2(1913.05, 388.0),
--                     vector2(1890.33, 361.38),
--                     vector2(1892.13, 339.6),
--                     vector2(1904.45, 324.23),
--                     vector2(1895.1, 286.35),
--                     vector2(1860.93, 243.48),
--                     vector2(1857.71, 247.94),
--                     vector2(1849.12, 228.58),
--                     vector2(1852.3, 213.42),
--                     vector2(1823.94, 123.48),
--                     vector2(1744.3, 98.82),
--                     vector2(1716.71, 68.66),
--                     vector2(1685.39, 62.64),
--                     vector2(1664.32, 49.06),
--                     vector2(1657.09, 43.41),
--                     vector2(1662.55, 37.91),
--                     vector2(1662.76, 23.32),
--                     vector2(1659.37, 18.02),
--                     vector2(1658.67, 10.71),
--                     vector2(1661.2, 6.93),
--                     vector2(1664.79, 6.41),
--                     vector2(1671.01, 40.62),
--                 },
--                 min = 155.0,
--                 max = 175.0,
--             },
--             Fish = {
--                 ["legendary"] = {
--                     [1] = {
--                         item = 'fish_largemouth_bass',
--                         notify = "largemouth bass",
--                         weight = { lower = 120, upper = 765 },
--                     },
--                     [2] = {
--                         item = 'fish_rainbow_trout',
--                         notify = "trout",
--                         weight = { lower = 180, upper = 675 },
--                     },
--                 },
--                 ["rare"] = {
--                     [1] = {
--                         item = 'fish_lake_trout',
--                         notify = "lake trout",
--                         weight = { lower = 810, upper = 1150 },
--                     },
--                     [2] = {
--                         item = 'fish_steelhead_trout',
--                         notify = "steelhead trout",
--                         weight = { lower = 810, upper = 1150 },
--                     },
--                 },
--                 ["common"] = {
--                     [1] = {
--                         item = "fish_bluegill",
--                         notify = "bluegill",
--                         weight = { lower = 100, upper = 275 },
--                     },
--                     [2] = {
--                         item = 'fish_carp',
--                         notify = "carp",
--                         weight = { lower = 552, upper = 1150 },
--                     },
--                 },
--             }
--         },
--     },
--     Fish = {
--         ["legendary"] = {
--             -- Extremely Rare Fish Types!
--             items = {
--                 [1] = "fish_largemouth_bass",
--                 [2] = "fish_rainbow_trout",
--             },
--             difficulty = math.random(14, 19),
--             circles = 3,
--         },
--         ["rare"] = {
--             -- Rare Fish!
--             items = {
--                 [1] = "fish_lake_trout",
--                 [2] = "fish_steelhead_trout",
--             },
--             difficulty = math.random(17, 21),
--             circles = 2,
--         },
--         ["common"] = {
--             -- The most common fish!
--             items = {
--                 [1] = "fish_bluegill",
--                 [2] = "fish_carp",
--             },
--             difficulty = math.random(21, 25),
--             circles = 2,
--         },
--     },
--     FishItems = {
--         [1] = {
--             item = "fish_lake_trout",
--             rarity = "rare",
--         },
--         [2] = {
--             item = "fish_steelhead_trout",
--             rarity = "rare",
--         },
--         [3] = {
--             item = "fish_carp",
--             rarity = "common",
--         },
--         [4] = {
--             item = "fish_bluegill",
--             rarity = "common",
--         },
--         [5] = {
--             item = "fish_rainbow_trout",
--             rarity = "legendary",
--         },
--         [6] = {
--             item = "fish_largemouth_bass",
--             rarity = "legendary",
--         },
--     },
--     BaitItems = {
--         ["fire_craw_bait"] = {
--             label = "Fire Craw",
--             item = "fire_craw_bait",
--             strength = 1,
--         },
--         ["black_blue_bait"] = {
--             label = "Black Blue",
--             item = "black_blue_bait",
--             strength = 1,
--         },
--     },
--     BaitLabels = {
--         ["Fire Craw"] = {
--             label = "Fire Craw",
--             item = "fire_craw_bait",
--             strength = 1,
--         },
--         ["Black Blue"] = {
--             label = "Black Blue",
--             item = "black_blue_bait",
--             strength = 1,
--         },
--     }
-- }

-- Config.Taxi = {
--     Locations = { 
--         [1] = {
--             pedmodel = "a_m_m_business_01",
--             pedcoords = vector4(895.06, -179.12, 73.7, 236.08),
--             car = {
--                 coords = vector4(907.46, -175.95, 73.74, 238.68),
--                 model = "taxi",
--             },
--         }
--     }
-- }


-- Config.GroundHashes = {
--     [0x19F81600] = true, -- Water
--     [0x2473B1BF] = true, -- VfxMetalWaterTower
--     [0x216FF3F0] = true, --ClaySoft
--     [0xE47A3E41] = true, -- GrassLong
--     [0x4F747B87] = true, -- Grass
--     [0xB34E900D] = true, -- GrassShort
--     [0xA0EBF7E4] = true, -- SandLoose
--     [0x1E6D775E] = true, -- SandCompact
--     [0x363CBCD5] = true, -- SandWet
--     [0x8E4D8AFF] = true, -- SandTrack
--     [0xBC4922A4] = true, -- SandUnderwater
--     [0x8C31B7EA] = true, -- MudHard
--     [0x129ECA2A] = true, -- MudPothole
--     [0x61826E7A] = true, -- MudSoft
--     [0xEFB2DF09] = true, -- MudUnderwater
--     [0x42251DC0] = true, -- MudDeep
--     [0xD4C07E2] = true, -- Marsh
--     [0x5E73A22E] = true, -- MarshDeep
--     [0xD63CCDDB] = true, -- Soil
--     [0x4434DFE7] = true, -- ClayHard
--     [0x38BBD00C] = true, -- GravelSmall
--     [0x7EDC5571] = true, --GravelLarge
--     [0xEABD174E] = true, --GravelDeep
--     [0x8F9CD58F] = true, --DirtTrack
-- }

-- Config.MapZones = {
--     ["AIRP"] = {
--         name = "Los Santos International Airport",
--         grade = 1,
--     },
--     ["ALAMO"] = {
--         name = "Alamo Sea",
--     },
--     ["ALTA"] = {
--         name = "Alta",
--     },
--     ["ARMYB"] = {
--         name = "Fort Zancudo",
--     },
--     ["BANHAMC"] = {
--         name = "Banham Canyon Dr",
--     },
--     ["BANNING"] = {
--         name = "Banning",
--     },
--     ["BEACH"] = {
--         name = "Vespucci Beach",
--     },
--     ["BHAMCA"] = {
--         name = "Banham Canyon",
--     },
--     ["BRADP"] = {
--         name = "Braddock Pass",
--     },
--     ["BRADT"] = {
--         name = "Braddock Tunnel",
--     },
--     ["BURTON"] = {
--         name = "Burton",
--     },
--     ["CALAFB"] = {
--         name = "Calafia Bridge",
--     },
--     ["CANNY"] = {
--         name = "Raton Canyon",
--     },
--     ["CCREAK"] = {
--         name = "Cassidy Creek",
--     },
--     ["CHAMH"] = {
--         name = "Chamberlain Hills",
--     },
--     ["CHIL"] = {
--         name = "Vinewood Hills",
--     },
--     ["CHU"] = {
--         name = "Chumash",
--     },
--     ["CMSW"] = {
--         name = "Chiliad Mountain State Wilderness",
--     },
--     ["CYPRE"] = {
--         name = "Cypress Flats",
--     },
--     ["DAVIS"] = {
--         name = "Davis",
--     },
--     ["DELBE"] = {
--         name = "Del Perro Beach",
--     },
--     ["DELPE"] = {
--         name = "Del Perro",
--     },
--     ["DELSOL"] = {
--         name = "La Puerta",
--     },
--     ["DESRT"] = {
--         name = "Grand Senora Desert",
--     },
--     ["DOWNT"] = {
--         name = "Downtown",
--     },
--     ["DTVINE"] = {
--         name = "Downtown Vinewood",
--     },
--     ["EAST_V"] = {
--         name = "East Vinewood",
--     },
--     ["EBURO"] = {
--         name = "El Burro Heights",
--     },
--     ["ELGORL"] = {
--         name = "El Gordo Lighthouse",
--     },
--     ["ELYSIAN"] = {
--         name = "Elysian Island",
--     },
--     ["GALFISH"] = {
--         name = "Galilee",
--     },
--     ["GALLI"] = {
--         name = "Vinewood Hills",
--     },
--     ["GOLF"] = {
--         name = "GWC and Golfing Society",
--     },
--     ["GRAPES"] = {
--         name = "Grapeseed",
--         grade = 3,
--     },
--     ["GREATC"] = {
--         name = "Great Chaparral",
--     },
--     ["HARMO"] = {
--         name = "Harmony",
--     },
--     ["HAWICK"] = {
--         name = "Hawick",
--     },
--     ["HORS"] = {
--         name = "Vinewood Racetrack",
--     },
--     ["HUMLAB"] = {
--         name = "Humane Labs and Research",
--     },
--     ["JAIL"] = {
--         name = "Bolingbroke Penitentiary",
--         grade = 1,
--     },
--     ["KOREAT"] = {
--         name = "Little Seoul",
--     },
--     ["LACT"] = {
--         name = "Land Act Reservoir",
--     },
--     ["LAGO"] = {
--         name = "Lago Zancudo",
--     },
--     ["LDAM"] = {
--         name = "Land Act Dam",
--     },
--     ["LEGSQU"] = {
--         name = "Legion Square",
--     },
--     ["LMESA"] = {
--         name = "La Mesa",
--     },
--     ["LOSPUER"] = {
--         name = "La Puerta",
--     },
--     ["MIRR"] = {
--         name = "Mirror Park",
--     },
--     ["MORN"] = {
--         name = "Morningwood",
--     },
--     ["MOVIE"] = {
--         name = "Richards Majestic",
--     },
--     ["MTCHIL"] = {
--         name = "Mount Chiliad",
--     },
--     ["MTGORDO"] = {
--         name = "Mount Gordo",
--     },
--     ["MTJOSE"] = {
--         name = "Mount Josiah",
--     },
--     ["MURRI"] = {
--         name = "Murrieta Heights",
--     },
--     ["NCHU"] = {
--         name = "North Chumash",
--     },
--     ["NOOSE"] = {
--         name = "N.O.O.S.E",
--     },
--     ["OCEANA"] = {
--         name = "Pacific Ocean",
--     },
--     ["PALCOV"] = {
--         name = "Paleto Cove",
--     },
--     ["PALETO"] = {
--         name = "Paleto Bay",
--     },
--     ["PALFOR"] = {
--         name = "Paleto Forest",
--     },
--     ["PALHIGH"] = {
--         name = "Palomino Highlands",
--     },
--     ["PALMPOW"] = {
--         name = "Palmer-Taylor Power Station",
--         grade = 1,
--     },
--     ["PBLUFF"] = {
--         name = "Pacific Bluffs",
--     },
--     ["PBOX"] = {
--         name = "Pillbox Hill",
--     },
--     ["PROCOB"] = {
--         name = "Procopio Beach",
--     },
--     ["RANCHO"] = {
--         name = "Rancho",
--     },
--     ["RGLEN"] = {
--         name = "Richman Glen",
--     },
--     ["RICHM"] = {
--         name = "Richman",
--     },
--     ["ROCKF"] = {
--         name = "Rockford Hills",
--     },
--     ["RTRAK"] = {
--         name = "Redwood Lights Track",
--     },
--     ["SANAND"] = {
--         name = "San Andreas",
--     },
--     ["SANCHIA"] = {
--         name = "San Chianski Mountain Range",
--     },
--     ["SANDY"] = {
--         name = "Sandy Shores",
--     },
--     ["SKID"] = {
--         name = "Mission Row",
--     },
--     ["SLAB"] = {
--         name = "Stab City",
--     },
--     ["STAD"] = {
--         name = "Maze Bank Arena",
--     },
--     ["STRAW"] = {
--         name = "Strawberry",
--     },
--     ["TATAMO"] = {
--         name = "Tataviam Mountains",
--     },
--     ["TERMINA"] = {
--         name = "Terminal",
--     },
--     ["TEXTI"] = {
--         name = "Textile City",
--     },
--     ["TONGVAH"] = {
--         name = "Tongva Hills",
--     },
--     ["TONGVAV"] = {
--         name = "Tongva Valley",
--     },
--     ["VCANA"] = {
--         name = "Vespucci Canals",
--     },
--     ["VESP"] = {
--         name = "Vespucci",
--     },
--     ["VINE"] = {
--         name = "Vinewood",
--     },
--     ["WINDF"] = {
--         name = "Ron Alternates Wind Farm",
--     },
--     ["WVINE"] = {
--         name = "West Vinewood",
--     },
--     ["ZANCUDO"] = {
--         name = "Zancudo River",
--     },
--     ["Z_GAL"] = {
--         name = "Vinewood Hills",
--     },
--     ["ZP_ORT"] = {
--         name = "Port of South Los Santos",
--     },
--     ["ZQ_UAR"] = {
--         name = "Davis Quartz",
--     },
-- }