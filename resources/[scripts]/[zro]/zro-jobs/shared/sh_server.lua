Config = {}


-- Config.Jobs = {
--     Fishing = {
--         Fish = {
--             -- salePrice = "price / lb (number)"
--             ["fish_largemouth_bass"] = {
--                 salePrice = 1
--             },
--             ["fish_rainbow_trout"] = {
--                 salePrice = 2
--             },
--             ["fish_lake_trout"] = {
--                 salePrice = 3
--             },
--             ["fish_steelhead_trout"] = {
--                 salePrice = 4
--             },
--             ["fish_bluegill"] = {
--                 salePrice = 5
--             },
--             ["fish_carp"] = {
--                 salePrice = 6
--             },
--         },
--     },
-- }

Config.Jobs = {
    ["up-n-atom"] = {
        isTemp = false,
        isGovernment = false,
        levels = {
            [1] = {
                id = "owner",
                label = "Owner",
                payment_per_cycle = 500,
            },
            [2] = {
                id = "owner2",
                label = "Owner2",
                payment_per_cycle = 500,
            },
            [3] = {
                id = "owner3",
                label = "Owner3",
                payment_per_cycle = 500,
            },
        }
    }
}