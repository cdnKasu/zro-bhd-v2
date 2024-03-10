local robbing = false
local fear = 0
local shooting = false
local isClose = false
local peds = {
}

--------------------------------- VOICE LINES

-- kinda scared: SHOP_THREATENED
-- actually getting robbed: SHOP_SCARED
-- IM HURRYING: SHOP_HURRYING1
-- I swear I gave you everything: SHOP_GAVE_YOU_EVERYTHING

-- stealing from tills: SHOP_STEAL

-- bro finna fight back: SHOP_BRAVE

-- Just clocked in: SHOP_SCARED_START, SHOP_NO_COPS_START
-- About to clock out: SHOP_SCARED_END, SHOP_NO_COPS_END

-- high level: SHOP_RECOGNISE





-- Spawning PEDs
CreateThread(function()
    for i = 1, #Config.StorePeds, 1 do
        local model = Config.StorePeds[i].pedmodel
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end
        peds[i] = {}
        local coords = Config.StorePeds[i].pedcoords
        peds[i].ped = CreatePed(0, model, coords.x, coords.y, coords.z-1, coords.h, true, false)
        FreezeEntityPosition(peds[i].ped, true)
        SetEntityInvincible(peds[i].ped, true)
        SetBlockingOfNonTemporaryEvents(peds[i].ped, true)
        if Config.Debug == true then
            print(i)
            print(peds[i].ped)
        end
    end
end)


-- Functions
function LoadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

-- Rob PED
CreateThread(function()
    while true do
        Wait(10)
        local player = PlayerPedId()
        for i = 1, #Config.StorePeds, 1 do
            local dist = #(GetEntityCoords(PlayerPedId()) - vector3(Config.StorePeds[i].pedcoords.x, Config.StorePeds[i].pedcoords.y, Config.StorePeds[i].pedcoords.z))
            if dist < 6 then 
                isClose = true
                break
            end
            if i == #Config.StorePeds then Wait(3000) end
        end
            if isClose then
            if IsPedArmed(player, 4) then
                if IsPlayerFreeAiming(PlayerId()) or IsPedShooting(player) then
                    for i = 1, #Config.StorePeds, 1 do
                        if HasEntityClearLosToEntityInFront(player, peds[i].ped) and not IsPedDeadOrDying(peds[i].ped) and GetDistanceBetweenCoords(GetEntityCoords(player), GetEntityCoords(peds[i].ped), true) <= 5.0 and (IsPlayerFreeAiming(PlayerId()) or IsPedShooting(player)) then
                            if not robbing then
                                robbing = true
                                CreateThread(function()
                                    while true do
                                        local playingAnim = IsEntityPlayingAnim(peds[i].ped, "mp_am_hold_up", "holdup_victim_20s", 3)
                                        Wait(50)
                                        if HasEntityClearLosToEntityInFront(player, peds[i].ped) and not IsPedDeadOrDying(peds[i].ped) and GetDistanceBetweenCoords(GetEntityCoords(player), GetEntityCoords(peds[i].ped), true) <= 5.0 and (IsPlayerFreeAiming(PlayerId()) or IsPedShooting(player)) then
                                            fear = fear + 1
                                        else
                                            if fear >= 1 then
                                                Wait(200)
                                                fear = fear - 1
                                                if fear == 0 then
                                                    StopAnimTask(peds[i].ped, "missminuteman_1ig_2", "handsup_base", 1.0)
                                                end
                                            end
                                        end
                                        if IsPedArmed(player, 4) and IsPedShooting(player) then -- THIS IS WHERE IT SCARES HIM WHEN YOU SHOOT AT HIM
                                            shooting = true
                                            fear = fear + 1
                                            print("SHOOTING!")
                                            PlayPedAmbientSpeechWithVoiceNative(peds[i].ped, "SHOP_HURRYING", "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01", "SPEECH_PARAMS_FORCE", 1)
                                        else shooting = false
                                        end
                                        if fear == 1 then  -- THIS IS WHERE HE STARTS GETTING SCARED WHEN YOU FREE AIM
                                            LoadAnimDict('missminuteman_1ig_2')
                                            TaskPlayAnim(peds[i].ped, "missminuteman_1ig_2", "handsup_base", 8.0, -8.0, -1, 1, 0, false, false, false)
                                            Wait(550)
                                            if not playingAnim then PlayPedAmbientSpeechWithVoiceNative(peds[i].ped, "SHOP_THREATENED", "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01", "SPEECH_PARAMS_FORCE", 1) end
                                            CreateThread(function()
                                                while true do
                                                Wait(7500)
                                                if not playingAnim then PlayPedAmbientSpeechWithVoiceNative(peds[i].ped, "SHOP_THREATENED", "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01", "SPEECH_PARAMS_FORCE", 1) end
                                                if fear == 0 then break end
                                                if fear >= 400 then break end
                                                end
                                            end)
                                        elseif fear == 500 then -- THIS IS WHERE HE REALIZES HIS AH GETTIN ROBBED
                                            LoadAnimDict('missheist_agency2ahands_up')
                                            TaskPlayAnim(peds[i].ped, "missheist_agency2ahands_up", "handsup_anxious", 8.0, -8.0, -1, 1, 0, false, false, false)
                                            if not playingAnim then PlayPedAmbientSpeechWithVoiceNative(peds[i].ped, "SHOP_SCARED", "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01", "SPEECH_PARAMS_FORCE", 1)end
                                            CreateThread(function()
                                                while true do
                                                Wait(7500)
                                                if not playingAnim then PlayPedAmbientSpeechWithVoiceNative(peds[i].ped, "SHOP_SCARED", "MP_M_SHOPKEEP_01_PAKISTANI_MINI_01", "SPEECH_PARAMS_FORCE", 1)end
                                                if fear == 0 then break end
                                                if fear >= 1000 then break end
                                                end
                                            end)
                                        end
                                        -- print("Ravi's fear is ".. fear)
                                        if fear == 0 then robbing = false break end
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end
end)