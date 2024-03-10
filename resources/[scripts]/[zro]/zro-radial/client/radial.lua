local QBCore = exports['zro-core']:GetCoreObject()

--- Radial Menu When Near Players

local escortnum = 9
local cuffnum = 10
local stealnum = 11

function ImpregnateRadialMenu() -- Make the radial menu have triplets
    Wait(1)
    exports['zro-radial']:AddOption({
            id = 'escort2',
            title = 'Escort',
            icon = 'user',
            type = 'client',
            event = 'police:client:EscortPlayer',
            shouldClose = true
    }, escortnum)

    exports['zro-radial']:AddOption({
        id = 'handcuff',
        title = 'Cuff',
        icon = 'user-lock',
        type = 'client',
        event = 'police:client:CuffPlayerSoft',
        shouldClose = true
    }, cuffnum)

    exports['zro-radial']:AddOption({
        id = 'stealplayer',
        title = 'Rob',
        icon = 'mask',
        type = 'client',
        event = 'police:client:RobPlayer',
        shouldClose = true
    }, stealnum)
end

function AbortRadialMenu() -- Abort Triplets 
    exports['zro-radial']:RemoveOption(escortnum)
    exports['zro-radial']:RemoveOption(cuffnum)
    exports['zro-radial']:RemoveOption(stealnum)
end

local created = false

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1500)
        local player, distance = QBCore.Functions.GetClosestPlayer()
        if player ~= -1 and distance < 1.75 then
            ImpregnateRadialMenu()
            created = true
        elseif created then
            AbortRadialMenu()
            created = false
        else
            Wait(500)
        end
    end
end)