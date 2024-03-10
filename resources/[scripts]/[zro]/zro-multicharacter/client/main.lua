local cam = nil
local charPed = nil
local QBCore = exports['zro-core']:GetCoreObject()
local profList = {
    "4r5e",
    "5h1t",
    "5hit",
    "a55",
    "anal",
    "anus",
    "ar5e",
    "arrse",
    "arse",
    "ass",
    "ass-fucker",
    "asses",
    "assfucker",
    "assfukka",
    "asshole",
    "assholes",
    "asswhole",
    "a_s_s",
    "b!tch",
    "b00bs",
    "b17ch",
    "b1tch",
    "ballbag",
    "balls",
    "ballsack",
    "bastard",
    "beastial",
    "beastiality",
    "bellend",
    "bestial",
    "bestiality",
    "bi+ch",
    "biatch",
    "bitch",
    "bitcher",
    "bitchers",
    "bitches",
    "bitchin",
    "bitching",
    "bloody",
    "blow job",
    "blowjob",
    "blowjobs",
    "boiolas",
    "bollock",
    "bollok",
    "boner",
    "boob",
    "boobs",
    "booobs",
    "boooobs",
    "booooobs",
    "booooooobs",
    "breasts",
    "buceta",
    "bugger",
    "bum",
    "bunny fucker",
    "butt",
    "butthole",
    "buttmuch",
    "buttplug",
    "c0ck",
    "c0cksucker",
    "carpet muncher",
    "cawk",
    "chink",
    "cipa",
    "cl1t",
    "clit",
    "clitoris",
    "clits",
    "cnut",
    "cock",
    "cock-sucker",
    "cockface",
    "cockhead",
    "cockmunch",
    "cockmuncher",
    "cocks",
    "cocksuck",
    "cocksucked",
    "cocksucker",
    "cocksucking",
    "cocksucks",
    "cocksuka",
    "cocksukka",
    "cok",
    "cokmuncher",
    "coksucka",
    "coon",
    "cox",
    "crap",
    "cum",
    "cummer",
    "cumming",
    "cums",
    "cumshot",
    "cunilingus",
    "cunillingus",
    "cunnilingus",
    "cunt",
    "cuntlick",
    "cuntlicker",
    "cuntlicking",
    "cunts",
    "cyalis",
    "cyberfuc",
    "cyberfuck",
    "cyberfucked",
    "cyberfucker",
    "cyberfuckers",
    "cyberfucking",
    "d1ck",
    "damn",
    "dick",
    "dickhead",
    "dildo",
    "dildos",
    "dink",
    "dinks",
    "dirsa",
    "dlck",
    "dog-fucker",
    "doggin",
    "dogging",
    "donkeyribber",
    "doosh",
    "duche",
    "dyke",
    "ejaculate",
    "ejaculated",
    "ejaculates",
    "ejaculating",
    "ejaculatings",
    "ejaculation",
    "ejakulate",
    "f u c k",
    "f u c k e r",
    "f4nny",
    "fag",
    "fagging",
    "faggitt",
    "faggot",
    "faggs",
    "fagot",
    "fagots",
    "fags",
    "fanny",
    "fannyflaps",
    "fannyfucker",
    "fanyy",
    "fatass",
    "fcuk",
    "fcuker",
    "fcuking",
    "feck",
    "fecker",
    "felching",
    "fellate",
    "fellatio",
    "fingerfuck",
    "fingerfucked",
    "fingerfucker",
    "fingerfuckers",
    "fingerfucking",
    "fingerfucks",
    "fistfuck",
    "fistfucked",
    "fistfucker",
    "fistfuckers",
    "fistfucking",
    "fistfuckings",
    "fistfucks",
    "flange",
    "fook",
    "fooker",
    "fuck",
    "fucka",
    "fucked",
    "fucker",
    "fuckers",
    "fuckhead",
    "fuckheads",
    "fuckin",
    "fucking",
    "fuckings",
    "fuckingshitmotherfucker",
    "fuckme",
    "fucks",
    "fuckwhit",
    "fuckwit",
    "fudge packer",
    "fudgepacker",
    "fuk",
    "fuker",
    "fukker",
    "fukkin",
    "fuks",
    "fukwhit",
    "fukwit",
    "fux",
    "fux0r",
    "f_u_c_k",
    "gangbang",
    "gangbanged",
    "gangbangs",
    "gaylord",
    "gaysex",
    "goatse",
    "God",
    "god-dam",
    "god-damned",
    "goddamn",
    "goddamned",
    "hardcoresex",
    "hell",
    "heshe",
    "hoar",
    "hoare",
    "hoer",
    "homo",
    "hore",
    "horniest",
    "horny",
    "hotsex",
    "jack-off",
    "jackoff",
    "jap",
    "jerk-off",
    "jism",
    "jiz",
    "jizm",
    "jizz",
    "kawk",
    "knob",
    "knobead",
    "knobed",
    "knobend",
    "knobhead",
    "knobjocky",
    "knobjokey",
    "kock",
    "kondum",
    "kondums",
    "kum",
    "kummer",
    "kumming",
    "kums",
    "kunilingus",
    "l3i+ch",
    "l3itch",
    "labia",
    "lust",
    "lusting",
    "m0f0",
    "m0fo",
    "m45terbate",
    "ma5terb8",
    "ma5terbate",
    "masochist",
    "master-bate",
    "masterb8",
    "masterbat*",
    "masterbat3",
    "masterbate",
    "masterbation",
    "masterbations",
    "masturbate",
    "mo-fo",
    "mof0",
    "mofo",
    "mothafuck",
    "mothafucka",
    "mothafuckas",
    "mothafuckaz",
    "mothafucked",
    "mothafucker",
    "mothafuckers",
    "mothafuckin",
    "mothafucking",
    "mothafuckings",
    "mothafucks",
    "mother fucker",
    "motherfuck",
    "motherfucked",
    "motherfucker",
    "motherfuckers",
    "motherfuckin",
    "motherfucking",
    "motherfuckings",
    "motherfuckka",
    "motherfucks",
    "muff",
    "mutha",
    "muthafecker",
    "muthafuckker",
    "muther",
    "mutherfucker",
    "n1gga",
    "n1gger",
    "nazi",
    "nigg3r",
    "nigg4h",
    "nigga",
    "niggah",
    "niggas",
    "niggaz",
    "nigger",
    "niggers",
    "nob",
    "nob jokey",
    "nobhead",
    "nobjocky",
    "nobjokey",
    "numbnuts",
    "nutsack",
    "orgasim",
    "orgasims",
    "orgasm",
    "orgasms",
    "p0rn",
    "pawn",
    "pecker",
    "penis",
    "penisfucker",
    "phonesex",
    "phuck",
    "phuk",
    "phuked",
    "phuking",
    "phukked",
    "phukking",
    "phuks",
    "phuq",
    "pigfucker",
    "pimpis",
    "piss",
    "pissed",
    "pisser",
    "pissers",
    "pisses",
    "pissflaps",
    "pissin",
    "pissing",
    "pissoff",
    "poop",
    "porn",
    "porno",
    "pornography",
    "pornos",
    "prick",
    "pricks",
    "pron",
    "pube",
    "pusse",
    "pussi",
    "pussies",
    "pussy",
    "pussys",
    "rectum",
    "retard",
    "rimjaw",
    "rimming",
    "s hit",
    "s.o.b.",
    "sadist",
    "schlong",
    "screwing",
    "scroat",
    "scrote",
    "scrotum",
    "semen",
    "sex",
    "sh!+",
    "sh!t",
    "sh1t",
    "shag",
    "shagger",
    "shaggin",
    "shagging",
    "shemale",
    "shi+",
    "shit",
    "shitdick",
    "shite",
    "shited",
    "shitey",
    "shitfuck",
    "shitfull",
    "shithead",
    "shiting",
    "shitings",
    "shits",
    "shitted",
    "shitter",
    "shitters",
    "shitting",
    "shittings",
    "shitty",
    "skank",
    "slut",
    "sluts",
    "smegma",
    "smut",
    "snatch",
    "son-of-a-bitch",
    "spac",
    "spunk",
    "s_h_i_t",
    "t1tt1e5",
    "t1tties",
    "teets",
    "teez",
    "testical",
    "testicle",
    "tit",
    "titfuck",
    "tits",
    "titt",
    "tittie5",
    "tittiefucker",
    "titties",
    "tittyfuck",
    "tittywank",
    "titwank",
    "tosser",
    "turd",
    "tw4t",
    "twat",
    "twathead",
    "twatty",
    "twunt",
    "twunter",
    "v14gra",
    "v1gra",
    "vagina",
    "viagra",
    "vulva",
    "w00se",
    "wang",
    "wank",
    "wanker",
    "wanky",
    "whoar",
    "whore",
    "willies",
    "willy",
    "xrated",
    "xxx",
}


-- Main Thread

AddEventHandler('onResourceStart', function(resource)
   if resource == GetCurrentResourceName() then
        Wait(1)
        DoScreenFadeOut(1)
   end
end)

CreateThread(function()
	while true do
		Wait(0)
		if NetworkIsSessionStarted() then
			TriggerEvent('zro-multicharacter:client:chooseChar')
			return
		end
	end
end)

-- Functions

local function skyCam(bool)
    -- TriggerEvent('zro-weather:client:DisableSync')
    if bool then
        DoScreenFadeIn(1000)
        SetTimecycleModifier('hud_def_blur')
        SetTimecycleModifierStrength(1.0)
        FreezeEntityPosition(PlayerPedId(), false)
        cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", Config.CamCoords.x, Config.CamCoords.y, Config.CamCoords.z, 0.0 ,0.0, Config.CamCoords.w, 60.00, false, 0)
        SetCamActive(cam, true)
        RenderScriptCams(true, false, 1, true, true)
    else
        SetTimecycleModifier('default')
        SetCamActive(cam, false)
        DestroyCam(cam, true)
        RenderScriptCams(false, false, 1, true, true)
        FreezeEntityPosition(PlayerPedId(), false)
    end
end

local function openCharMenu(bool)
    QBCore.Functions.TriggerCallback("zro-multicharacter:server:GetNumberOfCharacters", function(result)
        SetNuiFocus(bool, bool)
        SendNUIMessage({
            action = "ui",
            toggle = bool,
            nChar = result,
            enableDeleteButton = Config.EnableDeleteButton,
        })
        skyCam(bool)
    end)
end

-- Events

RegisterNetEvent('zro-multicharacter:client:closeNUIdefault', function() -- This event is only for no starting apartments
    DeleteEntity(charPed)
    SetNuiFocus(false, false)
    DoScreenFadeOut(500)
    Wait(2000)
    SetEntityCoords(PlayerPedId(), Config.DefaultSpawn.x, Config.DefaultSpawn.y, Config.DefaultSpawn.z)
    -- TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    -- TriggerEvent('QBCore:Client:OnPlayerLoaded')
    TriggerServerEvent('qb-houses:server:SetInsideMeta', 0, false)
    TriggerServerEvent('zro-apartments:server:SetInsideMeta', 0, 0, false)
    Wait(500)
    SetEntityVisible(PlayerPedId(), true)
    Wait(500)
    DoScreenFadeIn(250)
    TriggerEvent('zro-weather:client:EnableSync')
    exports['zro-spawn']:SetDisplay(false)
    -- TriggerEvent('qb-clothes:client:CreateFirstCharacter')
end)

RegisterNetEvent('zro-multicharacter:client:closeNUI', function()
    DeleteEntity(charPed)
    SetNuiFocus(false, false)
end)

RegisterNetEvent('zro-multicharacter:client:logOut', function()
    SendNUIMessage({
        action = "logout",
    })
end)

RegisterNetEvent('zro-multicharacter:client:chooseChar', function()
    SetNuiFocus(false, false)
    DoScreenFadeOut(10)

    TriggerEvent('zro-weather:client:EnableSync')
    
    Wait(1000)
    local interior = GetInteriorAtCoords(Config.Interior.x, Config.Interior.y, Config.Interior.z - 18.9)
    LoadInterior(interior)
    while not IsInteriorReady(interior) do
        Wait(1000)
    end
    FreezeEntityPosition(PlayerPedId(), true)
    SetEntityCoords(PlayerPedId(), Config.HiddenCoords.x, Config.HiddenCoords.y, Config.HiddenCoords.z)
    Wait(1500)
    -- ShutdownLoadingScreen()
    -- ShutdownLoadingScreenNui()
    openCharMenu(true)
end)

-- NUI Callbacks
local function isInteger(str)
    return not (str == "" or str:find("%D"))  -- str:match("%D") also works
end

local function hasWhiteSpace(s)
    return string.match(s, "%s") ~= nil
end

RegisterNUICallback('InvalidInformation', function(data, cb)
    FirstName = tostring(data.firstname)
    LastName = tostring(data.lastname)
    BirthDate = data.birthdate
    BirthYear = data.BirthYear
    BirthMonth = data.BirthMonth
    BirthDay = data.BirthDay
    Gender = data.gender

    TriggerEvent('zro-debug:print', GetCurrentResourceName(), json.encode(data))

    if FirstName == "" then
       QBCore.Functions.Notify('You have to have a first name.', 'error', 7500) cb("ok") return
    elseif LastName == "" then
        QBCore.Functions.Notify('You have to have a last name.', 'error', 7500) cb("ok") return
    end

    if hasWhiteSpace(FirstName) then
        QBCore.Functions.Notify("You cannot have spaces in your first name!")
    end

    if profList[FirstName] then
        QBCore.Functions.Notify('Profanity has been included in your first name! This will not be tolerated.', 'error', 7500) cb("ok")
    elseif profList[LastName] then 
        QBCore.Functions.Notify('Profanity has been included in your first name! This will not be tolerated.', 'error', 7500) cb("ok")
    elseif FirstName == nil or GetLengthOfString(FirstName) <= 1 then
        QBCore.Functions.Notify('Your first name must be longer than 1 character!', 'error', 7500) cb("ok")
    elseif LastName == nil or GetLengthOfString(LastName) <= 1 then
        QBCore.Functions.Notify('Your last name must be longer than 1 character!', 'error', 7500) cb("ok")
    elseif isInteger(FirstName) then
        QBCore.Functions.Notify('Your first name cannot have numbers.', 'error', 7500) cb("ok")
    elseif isInteger(LastName) then
        QBCore.Functions.Notify('Your last name cannot have numbers.', 'error', 7500) cb("ok")
    elseif BirthDate == nil or BirthDate == "" then
        QBCore.Functions.Notify('You have to enter a birthdate!', 'error', 7500) cb("ok")
    elseif tonumber(BirthDay) < 1 or tonumber(BirthMonth) < 1 then
        QBCore.Functions.Notify('Month / Day cannot be below 0!', 'error', 7500) cb("ok")
    elseif BirthMonth == "02" and tonumber(BirthDay) > 29 then    
        QBCore.Functions.Notify("Your birth day doesn't exist!", 'error', 7500) cb("ok")
    elseif BirthMonth == "04" or BirthMonth == "06" or BirthMonth == "09" or BirthMonth == "11" and tonumber(BirthDay) > 30 then    
        QBCore.Functions.Notify("Your birth day doesn't exist!", 'error', 7500)cb("ok") 
    elseif BirthMonth == "01" or BirthMonth == "03" or BirthMonth == "05" or BirthMonth == "08" or BirthMonth == "10" or BirthMonth == "12" and tonumber(BirthDay) > 31 then    
        QBCore.Functions.Notify("Your birth day doesn't exist!", 'error', 7500)cb("ok")
    elseif BirthYear > 2005 then
        QBCore.Functions.Notify("Your character would be too young!", 'error', 7500)cb("ok")
    elseif BirthYear < 1920 then
        QBCore.Functions.Notify("Your character would be too old!", 'error', 7500)cb("ok")
    else
        QBCore.Functions.Notify("An unexpected error has occured, there is invalid data!", 'error', 7500)cb("ok")
    end
    cb("ok")
end)

RegisterNUICallback('closeUI', function(_, cb)
    openCharMenu(false)
    cb("ok")
end)

RegisterNUICallback('disconnectButton', function(_, cb)
    SetEntityAsMissionEntity(charPed, true, true)
    DeleteEntity(charPed)
    TriggerServerEvent('zro-multicharacter:server:disconnect')
    cb("ok")
end)

RegisterNUICallback('selectCharacter', function(data, cb)
    local cData = data.cData
    DoScreenFadeOut(10)
    TriggerServerEvent('zro-multicharacter:server:loadUserData', cData)
    openCharMenu(false)
    SetEntityAsMissionEntity(charPed, true, true)
    DeleteEntity(charPed)
    Wait(2000)
    -- TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    -- TriggerEvent('QBCore:Client:OnPlayerLoaded')
    cb("ok")
end)

RegisterNUICallback('cDataPed', function(data, cb)
    local cData = data.cData  
    SetEntityAsMissionEntity(charPed, true, true)
    DeleteEntity(charPed)
    if cData ~= nil then
        QBCore.Functions.TriggerCallback('zro-multicharacter:server:getSkin', function(data, gender)
            model = gender
            if model ~= nil then
                Citizen.CreateThread(function()
                    RequestModel(model)
                    while not HasModelLoaded(model) do
                        Citizen.Wait(0)
                    end
                    charPed = CreatePed(2, model, Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, Config.PedCoords.w, false, true)

                    local RandomAnims = { --- A bunch of random shit!
                        "WORLD_HUMAN_JOG_STANDING",
                        "WORLD_HUMAN_DRINKING_CASINO_TERRACE",
                        "WORLD_HUMAN_DRINKING_FACILITY",
                        "WORLD_HUMAN_CHEERING",
                        "WORLD_HUMAN_CAR_PARK_ATTENDANT",
                        "WORLD_HUMAN_BUM_STANDING",
                        "WORLD_HUMAN_AA_COFFEE",
                        "WORLD_HUMAN_HANG_OUT_STREET", 
                        "WORLD_HUMAN_STAND_IMPATIENT", 
                        "WORLD_HUMAN_STAND_MOBILE", 
                        "WORLD_HUMAN_SMOKING_POT", 
                        "WORLD_HUMAN_LEANING", 
                        "WORLD_HUMAN_DRUG_DEALER_HARD", 
                        "WORLD_HUMAN_SUPERHERO", 
                        "WORLD_HUMAN_TOURIST_MAP", 
                        "WORLD_HUMAN_YOGA", 
                        "WORLD_HUMAN_BINOCULARS", 
                        "WORLD HUMAN_BUM_WASH", 
                        "WORLD_HUMAN_CONST_DRILL", 
                        "WORLD_HUMAN_MOBILE_FILM_SHOCKING", 
                        "WORLD HUMAN_MUSCLE_FLEX", 
                        "WORLD_HUMAN_MUSICIAN", 
                        "WORLD_HUMAN_PARTYING",
                    }

                    SetPedComponentVariation(charPed, 0, 0, 0, 2)
                    FreezeEntityPosition(charPed, false)
                    SetEntityInvincible(charPed, true)
                    PlaceObjectOnGroundProperly(charPed)
                    SetBlockingOfNonTemporaryEvents(charPed, true)
                    data = json.decode(data)
                    exports['fivem-appearance']:setPedAppearance(charPed, data)

                    -- TaskGoToCoordAnyMeans(
                    --     charPed --[[ Ped ]], 
                    --     Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, 
                    --     1.0 --[[ number ]], 
                    --     0, 0, 786603, 0xbf80000
                    -- )

                    -- TaskGoStraightToCoord(charPed --[[ Ped ]], Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, 
                    -- 1.0, -1, Config.PedCoords.w, 10.0)
                    
                    -- TaskPedSlideToCoord(
                    --     charPed --[[ Ped ]], Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, 
                    --     Config.PedCoords.w,
                    --     5000--[[ number ]]
                    -- )
                    

                    local PlayAnim = RandomAnims[math.random(#RandomAnims)] 
                    SetPedCanPlayAmbientAnims(charPed, true) 
                    TaskStartScenarioInPlace(charPed, PlayAnim, 0, true)
                end)
            else
                Citizen.CreateThread(function()
                    local randommodels = {
                        "mp_m_freemode_01",
                        "mp_f_freemode_01",
                    }
                    local model = GetHashKey(randommodels[math.random(1, #randommodels)])
                    RequestModel(model)
                    while not HasModelLoaded(model) do
                        Citizen.Wait(0)
                    end
                    charPed = CreatePed(2, model, Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, Config.PedCoords.w, false, true)
                    SetEntityAlpha(charPed, 200, false)
                    SetPedComponentVariation(charPed, 0, 0, 0, 2)
                    FreezeEntityPosition(charPed, false)
                    SetEntityInvincible(charPed, true)
                    PlaceObjectOnGroundProperly(charPed)
                    SetBlockingOfNonTemporaryEvents(charPed, true)
                end)
            end
        end, cData.citizenid)
    else
        Citizen.CreateThread(function()
            local randommodels = {
                "mp_m_freemode_01",
                "mp_f_freemode_01",
            }
            local model = GetHashKey(randommodels[math.random(1, #randommodels)])
            RequestModel(model)
            while not HasModelLoaded(model) do
                Citizen.Wait(0)
            end
            charPed = CreatePed(2, model, Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, Config.PedCoords.w, false, true)
            SetEntityAlpha(charPed, 200, false)
            SetPedComponentVariation(charPed, 0, 0, 0, 2)
            FreezeEntityPosition(charPed, false)
            SetEntityInvincible(charPed, true)
            PlaceObjectOnGroundProperly(charPed)
            SetBlockingOfNonTemporaryEvents(charPed, true)
        end)
    end
end)

RegisterNUICallback('setupCharacters', function(_, cb)
    QBCore.Functions.TriggerCallback("zro-multicharacter:server:setupCharacters", function(result)
        SendNUIMessage({
            action = "setupCharacters",
            characters = result
        })
        cb("ok")
    end)
end)

RegisterNUICallback('removeBlur', function(_, cb)
    SetTimecycleModifier('default')
    cb("ok")
end)

RegisterNUICallback('createNewCharacter', function(data, cb)
    local cData = data
    -- DoScreenFadeOut(150)
    if cData.gender == "Male" then
        cData.gender = 0
    elseif cData.gender == "Female" then
        cData.gender = 1
    end
    DeleteEntity(charPed)
    SetNuiFocus(false, false)
    DoScreenFadeOut(500)
    NewLoadSceneStartSphere(Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98, 1000, 0)
    Wait(2000)
    SetEntityCoords(PlayerPedId(),Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z - 0.98)
    SetEntityHeading(PlayerPedId(), Config.PedCoords.w)
    Wait(500)
    SetEntityVisible(PlayerPedId(), true)
    Wait(500)
    DoScreenFadeIn(250)
    TriggerEvent('zro-weather:client:EnableSync')
    TriggerServerEvent('zro-multicharacter:server:createCharacter', cData)
    Wait(500)
    cb("ok")
end)

RegisterNUICallback('removeCharacter', function(data, cb)
    -- Get Rid of Ped --
    if charPed then
        DeleteEntity(charPed)
    end
    TriggerServerEvent('zro-multicharacter:server:deleteCharacter', data.citizenid)
    TriggerEvent('zro-multicharacter:client:chooseChar')
    cb("ok")
end)