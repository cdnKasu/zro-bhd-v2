-- This is where data that can / should be read by both client & server should be stored.

Shared = Shared or {}

Shared.Debug = true

Shared.ApartmentTypes = {
    ["standard"] = {
        stash = {
            slots = 20,
            weight = 50000,
        },
        spawns = {
            exit = vector4(135.28, -764.25, 45.75, 126.16),
            enter = vector4(135.06, -761.01, 109.52, 258.57),
            bed = vector4(143.15, -758.7, 109.49, 250.66),
        },
        target = {
            stash = {

            },
        },
    },
}

Shared.Target = {
    Enter = {
        [1] = {
            name = "apt_keypad_",
            coords = vec3(136.595, -763.51, 45.92),
            size = vec3(0.35, 0.35, 0.865),
            rotation = 339,
            drawSprite = true,
            type = "enterApt",
        },
        [2] = {
            name = "apt_keypad_",
            coords = vector3(139.43, -764.51, 45.91),
            size = vec3(0.35, 0.35, 0.865),
            rotation = 339,
            drawSprite = true,
            type = "enterApt",
        },
    },
    Inside = {
        ["exit_door"] = {
            name = "apt_exit_door",
            coords = vec3(134.48, -760.83, 109.52),
            size = vec3(1.25, 0.3, 2.5),
            rotation = 250.57,
            drawSprite = true,
            type = "exitApt",
        },
        ["wardrobe"] = {
            name = "apt_wardrobe_zone",
            coords = vec3(144.38, -757.87, 109.95),
            size = vec3(1.95, 0.75, 2.0),
            rotation = 160,
            drawSprite = true,
            type = "wardrobe",
        },
        ["stash"] = {
            name = "apt_stash_zone",
            coords = vec3(138.03, -762.24, 108.75),
            size = vec3(2, 1.0, 0.95),
            rotation = 20.5,
            drawSprite = true,
            type = "stash",
        },
        ["bed"] = {
            name = "apt_bed_zone",
            coords = vec3(142.01, -758.6, 109.0),
            size = vec3(2.0, 3.25, 1.0),
            rotation = 341.13,
            drawSprite = true,
            type = "bed",
        },
    },
}