Config = Config or {}

Config.Spawns = {
    -- [1] = {
    --     coords = vector3(-74.46, -820.94, 326.18),
    --     spawnCoords = vector4(1.0, 1.0, 1.0, 1.0),
    --     label = "Maze Bank Tower",
    --     isApartment = false,
    -- },
    [1] = {
        coords = vector3(118.53, -751.95, 45.75),
        spawnCoords = vector4(1.0, 1.0, 1.0, 1.0),
        label = "Cedar Gardens Apartments",
        isApartment = true,
    },
    [2] = {
        coords = vector3(-218.9, 6174.85, 31.26),
        spawnCoords = {vector4(-218.34, 6175.4, 31.24, 42.9), vector4(-218.9, 6174.85, 31.26, 45.56), vector4(-219.44, 6174.31, 31.29, 44.31)},
        label = "Paleto Bus Stop",
        isAnimation = true,
        animation = "sitchair",
        actionsAfterSpawn = function ()
            print("player spawned with animations");
        end
    },
    [3] = {
        coords = vector3(-1045.81, -2751.48, 21.36),
        spawnCoords = vector4(-1045.81, -2751.48, 20.36, 327.52),
        label = "LSIA Arrivals",
        isAnimation = false,
        -- animation = "sitchair",
        actionsAfterSpawn = function ()
            -- TriggerServerEvent('zro-emotes:server:walkstyles', 'get')
            -- Wait(50)
            -- CreateThread(function()
            --     Wait(1500)
            --     local ped = PlayerPedId()
            --     local hasReachedCoord = false
            --     local coordToReach = vector3(-1042.1, -2744.81, 21.36)
            --     FreezeEntityPosition(PlayerPedId(), false)
            --     TaskGoStraightToCoord( -- vector4(470.0, -800.98, 42.52, 270.67)
            --         PlayerPedId() --[[ Ped ]], -1042.1, -2744.81, 21.36, 2 --[[ number ]], 
            --         5000 --[[ integer ]], 
            --         331.67 --[[ number ]], -- heading
            --         0.0 --[[ number ]]
            --     )
            --     Wait(50)
            --     while not hasReachedCoord do
            --         Wait(0)
            --         print("Player hasn't reached coordinate!")
            --         local ped = PlayerPedId()
            --         local dist = #(GetEntityCoords(ped) - coordToReach)
            --         DisableAllControlActions(2)
            --         if dist < 1.2 then
            --             hasReachedCoord = true
            --         end
            --     end
            -- end)
        end
    },
}

Shared = {}

Shared.Debug = true