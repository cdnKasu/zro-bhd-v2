Config = Config or {}

Config.Debug = {
    target = true,
    print = true,
}

-- Debug Print Function while in debug mode!
function DebugPrint(toPrint)
    if Config.Debug['print'] then
        print(toPrint)
    end
end

Config.Vangelico = {
    ElectricBoxes = {
        [1] = {
            ['prop'] = 'prop_codine_electric_box_1',
            ['prop_coords'] = vector3(-721.2067260742188, -286.8492736816406, 36.00767517089844),
            ['prop_heading'] = 121.91,
        },
        [2] = {
            ['prop'] = 'prop_codine_electric_box_2',
            ['prop_coords'] = vector3(-669.7469482421875, -165.7169647216797, 36.76278305053711),
            ['prop_heading'] = 210.25,
        },
        [3] = {
            ['prop'] = 'prop_codine_electric_box_3',
            ['prop_coords'] = vector3(-787.86, -202.43, 36.28),
            ['prop_heading'] = 29.55,
        },
        -- vector4(-572.83, -319.6, 35.07, 219.24)
        [4] = {
            ['prop'] = 'prop_codine_electric_box_4',
            ['prop_coords'] = vector3(-572.83, -319.6, 34.07),
            ['prop_heading'] = 210.24,
        },
        -- vector4(-641.17, -141.94, 37.85, 299.48)
        [5] = {
            ['prop'] = 'prop_codine_electric_box_5',
            ['prop_coords'] = vector3(-641.17, -141.94, 36.85),
            ['prop_heading'] = 300.0,
        },
        -- vector4(-1033.34, -241.2, 37.82, 27.69)
        [6] = {
            ['prop'] = 'prop_codine_electric_box_6',
            ['prop_coords'] = vector3(-1033.34, -241.2, 36.82),
            ['prop_heading'] = 26.73,
        },
        -- vector4(-753.87, -334.79, 36.41, 73.33)
        [7] = {
            ['prop'] = 'prop_codine_electric_box_7',
            ['prop_coords'] = vector3(-753.90, -334.59, 35.41),
            ['prop_heading'] = 68.73,
        },
        -- vector4(-873.68, -205.67, 39.29, 168.57)
        [8] = {
            ['prop'] = 'prop_codine_electric_box_8',
            ['prop_coords'] = vector3(-873.68, -205.67, 38.29),
            ['prop_heading'] = 171.80,
        },
        -- vector4(-526.87, -320.26, 35.14, 121.48)
        [9] = {
            ['prop'] = 'prop_codine_electric_box_9',
            ['prop_coords'] = vector3(-526.87, -320.26, 34.14),
            ['prop_heading'] = 119.80,
        },
        -- vector4(-747.13, -146.23, 37.49, 30.23)
        [10] = {
            ['prop'] = 'prop_codine_electric_box_10',
            ['prop_coords'] = vector3(-747.03, -146.23, 36.49),
            ['prop_heading'] = 30.23,
        },
    }
}

Config.StorePeds = {
    [1] = {
        pedmodel = "mp_m_shopkeep_01",
        pedcoords = {
            x = -46.55, 
            y = -1758.07,
            z = 29.42,
            h = 48.44,
        },
    },
}


Config.HideoutGuards = {
    [1] = {
        pedmodel = "U_M_M_JewelSec_01",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -78.99, 
            y = -806.74,
            z = 165.09,
            h = 167.3,
        },
        isProtected = true,
    },
    [2] = {
        pedmodel = "U_F_M_CasinoShop_01",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -83.73, 
            y = -826.09,
            z = 168.89,
            h = 85.21,
        },
        isProtected = true,
    },
    [3] = {
        pedmodel = "S_M_M_HighSec_03",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -78.74, 
            y = -822.13,
            z = 168.89,
            h = 349.85,
        },
        isProtected = true,
    },
    [4] = {
        pedmodel = "CSB_Security_A",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -85.09, 
            y = -807.2,
            z = 168.89,
            h = 81.46,
        },
        isProtected = true,
    },
    [5] = {
        pedmodel = "S_M_M_HighSec_01",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -81.26, 
            y = -812.12,
            z = 168.89,
            h = 168.16,
        },
        isProtected = true,
    },
    [6] = {
        pedmodel = "U_F_M_ProMourn_01",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -83.7, 
            y = -810.76,
            z = 168.89,
            h = 314.69,
        },
        isProtected = true,
    },
    [7] = {
        pedmodel = "U_F_M_Debbie_01",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -71.97, 
            y = -804.46,
            z = 168.89,
            h = 75.66,
        },
        isProtected = true,
    },
    [8] = {
        pedmodel = "S_M_M_HighSec_04",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -82.03, 
            y = -820.46,
            z = 165.09,
            h = 51.6,
        },
        isProtected = true,
    },
    [9] = {
        pedmodel = "S_M_M_HighSec_02",
        weapon = GetHashKey("WEAPON_ASSAULTRIFLE"),
        pedcoords = {
            x = -70.05, 
            y = -811.38,
            z = 173.69,
            h = 165.54,
        },
        isProtected = true,
    },
}

Config.Chop = {
    jobped = {
        pedmodel = "S_M_Y_XMech_02",
        pedcoords = {
            x = -512.19,
            y = -1698.82,
            z = 18.36,
            h =  160.61,
        },
    },
    robnpc = {
        [1] = { pedmodel = "S_M_Y_Robber_01" },
        [2] = { pedmodel = "A_M_Y_BreakDance_01" },
        [3] = { pedmodel = "A_M_Y_CarClub_01" },
        [4] = { pedmodel = "A_M_Y_Salton_01" },
        [5] = { pedmodel = "cs_ashley" },
        [6] = { pedmodel = "CS_Brad" },
        [7] = { pedmodel = "CS_Josef" },
        [8] = { pedmodel = "G_M_M_Fooliganz_01" },
        [9] = { pedmodel = "G_M_M_Goons_01" },
        [10] = { pedmodel = "G_M_M_GenThug_01" },
        [11] = { pedmodel = "G_M_Y_MexGang_01" },
        [12] = { pedmodel = "G_M_Y_StrPunk_01" },
        [13] = { pedmodel = "G_M_Y_StrPunk_02" },
        [14] = { pedmodel = "IG_Chef_03" },
        [15] = { pedmodel = "IG_ClayPain" },
        [16] = { pedmodel = "IG_DJTalAurelia" },
        [17] = { pedmodel = "IG_Entourage_B" },
        [18] = { pedmodel = "IG_Fooliganz_01" },
    },
    choptask = {
        ['D'] = {
            location = {
                [1] = {
                    car = vector4(-730.7, -1063.85, 11.81, 212.4),
                    npc = {
                        vector3(-752.05, -1057.71, 11.95),
                        vector3(-717.21, -1055.87, 14.64),
                        vector3(-731.46, -1035.71, 12.72)
                    }
                },
                [2] = {
                    car = vector4(-849.44, -1274.81, 4.48, 120.21),
                    npc = {
                        vector3(-876.71, -1237.54, 5.66),
                        vector3(-812.99, -1257.95, 5.59),
                        vector3(-849.05, -1308.51, 5.0)
                    }
                },
            },
            cars = {
                'emperor',
                'sultan',
                'panto',
                'futo'
            },
            materialmin = 5,
            materialmax = 10,
            spawnnpc = true,
            npcweapon = true
        },
    },
}
