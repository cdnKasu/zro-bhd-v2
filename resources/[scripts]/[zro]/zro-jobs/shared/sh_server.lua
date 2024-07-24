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
    },
    ["police"] = {
        isTemp = false,
        isGovernment = true,
        department = {
            ["lspd"] = {
                grade = {
                    [1] = {
                        id = "chief",
                        label = "Chief",
                        payment_per_cycle = 10,
                    },
                    [2] = {
                        id = "deputychief",
                        label = "Deputy Chief",
                        payment_per_cycle = 10,
                    },
                    [3] = {
                        id = "lieutenant",
                        label = "Lieutenant",
                        payment_per_cycle = 10,
                    },
                    [4] = {
                        id = "sergeant",
                        label = "Sergeant",
                        payment_per_cycle = 10,
                    },
                    [5] = {
                        id = "corporal",
                        label = "Corporal",
                        payment_per_cycle = 10,
                    },
                    [6] = {
                        id = "seniorofficer",
                        label = "Senior Officer",
                        payment_per_cycle = 10,
                    },
                    [7] = {
                        id = "officer",
                        label = "Officer",
                        payment_per_cycle = 10,
                    },
                    [8] = {
                        id = "cadet",
                        label = "Cadet",
                        payment_per_cycle = 10,
                    },
                }
            },
            ["bcso"] = {
                grade = {
                    [1] = {
                        id = "sheriff",
                        label = "Sheriff",
                        payment_per_cycle = 10,
                    },
                    [2] = {
                        id = "undersheriff",
                        label = "Under Sheriff",
                        payment_per_cycle = 10,
                    },
                    [3] = {
                        id = "lieutenant",
                        label = "Lieutenant",
                        payment_per_cycle = 10,
                    },
                    [4] = {
                        id = "sergeant",
                        label = "Sergeant",
                        payment_per_cycle = 10,
                    },
                    [5] = {
                        id = "corporal",
                        label = "Corporal",
                        payment_per_cycle = 10,
                    },
                    [6] = {
                        id = "seniordeputy",
                        label = "Senior deputy",
                        payment_per_cycle = 10,
                    },
                    [7] = {
                        id = "deputy",
                        label = "Deputy",
                        payment_per_cycle = 10,
                    },
                    [8] = {
                        id = "cadet",
                        label = "Cadet",
                        payment_per_cycle = 10,
                    },
                }
            },
            ["sast"] = {
                [1] = {
                    id = "commissioner",
                    label = "Commissioner",
                    payment_per_cycle = 10,
                },
                [2] = {
                    id = "deputycommissioner",
                    label = "Deputy Commissioner",
                    payment_per_cycle = 10,
                },
                [3] = {
                    id = "lieutenant",
                    label = "Lieutenant",
                    payment_per_cycle = 10,
                },
                [4] = {
                    id = "sergeant",
                    label = "Sergeant",
                    payment_per_cycle = 10,
                },
                [5] = {
                    id = "corporal",
                    label = "Corporal",
                    payment_per_cycle = 10,
                },
                [6] = {
                    id = "seniortrooper",
                    label = "Senior Trooper",
                    payment_per_cycle = 10,
                },
                [7] = {
                    id = "trooper",
                    label = "Trooper",
                    payment_per_cycle = 10,
                },
                [8] = {
                    id = "cadet",
                    label = "Cadet",
                    payment_per_cycle = 10,
                },
            },
        },
    },
}