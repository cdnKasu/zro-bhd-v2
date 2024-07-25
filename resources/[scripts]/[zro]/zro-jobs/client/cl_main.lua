local RavenSlaughterhouseManagerMenu = {} -- Declare A Menu

local function InitMenus()
    -- Raven Slaughterhouse Manager Menu --
    RavenSlaughterhouseManagerMenu[#RavenSlaughterhouseManagerMenu + 1] = {
        isMenuHeader = true,
        header = "Raven Slaughterhouse Manager",
        txt = "Talking to Raven Slaughterhouse Manager",
    }

    RavenSlaughterhouseManagerMenu[#RavenSlaughterhouseManagerMenu + 1] = {
        header = "Get Fishing Job",
        txt = "I want to get to fishing!",
        params = {
            event = "zro-jobs:client:fishing:getJob",
        },
        icon = "fas fa-fish",
    }

    
    RavenSlaughterhouseManagerMenu[#RavenSlaughterhouseManagerMenu + 1] = {
        header = "Sell Fish",
        txt = "I want to sell my fish!",
        params = {
            event = "zro-jobs:client:fishing:sellFish",
        },
        icon = "fas fa-fish",
    }

    RavenSlaughterhouseManagerMenu[#RavenSlaughterhouseManagerMenu + 1] = {
        header = "Close Menu",
        txt = "I actually don't need to anything right now.",
        params = {
            event = "qb-menu:closeMenu",
        },
        icon = "fas fa-circle-xmark",
    }
    -- End Raven Menu --
end


RegisterNetEvent('zro-jobs:client:talkToRavenManager', function(entity)
    -- exports['zro-menus']:openMenu(RavenSlaughterhouseManagerMenu)
    local dialogData = {
        asker = "Raven Slaughterhouse Manager",
        question = "What can I do for you?",
        options = {
            [1] = "I need to get a job!",
            [2] = "I need to sell some meat!",
            [3] = "Actually, nevermind.",
        },
    }


    StopCurrentPlayingAmbientSpeech(entity --[[ Ped ]])

    local possibleDialogs = {
        "SHOP_GREET", 
        "SHOP_GREET_SPECIAL",
        "SHOP_GREET_UNUSUAL",
    }
    local ran = math.random(#possibleDialogs)
    PlayPedAmbientSpeechWithVoiceNative(
        entity,
        possibleDialogs[ran],
        "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01",
        "SPEECH_PARAMS_FORCE",
        1
    )

    local selectedOption = Citizen.Await(exports['zro-dialog']:ShowDialog(dialogData, entity))

    if selectedOption == 1 then
        print("I need to get a job!")
        TriggerEvent("zro-jobs:client:fishing:getJob")
    elseif selectedOption == 2 then
        print("option 2")
        TriggerEvent("zro-jobs:client:fishing:sellFish:menu")
    elseif selectedOption == 3 or selectedOption == "none" then
        StopCurrentPlayingAmbientSpeech(entity --[[ Ped ]])
        PlayPedAmbientSpeechNative(
            entity --[[ Ped ]],
            "Apology_No_Trouble" --[[ string ]], 
            "Speech_Params_Force" --[[ string ]]
        )
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function(data)
    InitMenus()
    -- SpawnFishingPeds()
    -- SpawnTaxiPeds()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function(data)
    DeleteFishingPeds()
    DeleteTaxiPeds()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        if LocalPlayer.state['isLoggedIn'] then
            InitMenus()
            -- SpawnFishingPeds()
            -- SpawnTaxiPeds()
        end
    end
end)

RegisterCommand("printstate", function ()
    local job = LocalPlayer.state['job']

    print(json.encode(job))

    local onDuty = LocalPlayer.state.onDuty

    print(onDuty)
end, false)