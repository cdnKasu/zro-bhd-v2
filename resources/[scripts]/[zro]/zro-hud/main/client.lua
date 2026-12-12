local speedBuffer, velBuffer, pauseActive, isCarHud, stress, speedMultiplier, PlayerData, SpeedType, PlayerData = {0.0,0.0}, {}, false, false, 0, nil, nil, nil
Framework = nil
Framework = GetFramework()
Citizen.CreateThread(function()
   while Framework == nil do Citizen.Wait(750) end
   Citizen.Wait(2500)
end)
Callback = Config.Framework == "ESX" or Config.Framework == "NewESX" and Framework.TriggerServerCallback or Framework.Functions.TriggerCallback

-- Natives
local AddReplaceTexture = AddReplaceTexture
local SetMinimapComponentPosition = SetMinimapComponentPosition
local IsPedInAnyVehicle = IsPedInAnyVehicle
local GetEntitySpeed = GetEntitySpeed
local GetVehiclePedIsIn = GetVehiclePedIsIn
local NetworkIsPlayerTalking = NetworkIsPlayerTalking
local SendNUIMessage = SendNUIMessage
local GetEntityCoords = GetEntityCoords
local GetStreetNameAtCoord = GetStreetNameAtCoord
local GetLabelText = GetLabelText
local GetNameOfZone = GetNameOfZone
local GetStreetNameFromHashKey = GetStreetNameFromHashKey
local GetHashKey = joaat
local IsPedArmed = IsPedArmed
local GetAmmoInClip = GetAmmoInClip
local GetAmmoInPedWeapon = GetAmmoInPedWeapon
local IsControlPressed = IsControlPressed
local GetEntityHeading = GetEntityHeading
local GetVehicleClass = GetVehicleClass
local GetVehiclePedIsUsing = GetVehiclePedIsUsing
local DisableControlAction = DisableControlAction
local GetEntityVelocity = GetEntityVelocity
local GetEntitySpeedVector = GetEntitySpeedVector
local SetEntityVelocity = SetEntityVelocity
local IsPauseMenuActive = IsPauseMenuActive
local GetVehicleLightsState = GetVehicleLightsState
local GetVehicleCurrentRpm = GetVehicleCurrentRpm
local GetVehicleEngineHealth = GetVehicleEngineHealth
local GetVehicleCurrentGear = GetVehicleCurrentGear
local DisplayRadar = DisplayRadar
local SetRadarBigmapEnabled = SetRadarBigmapEnabled
local SetRadarZoom = SetRadarZoom
local GetGameTimer = GetGameTimer
local GetEntityHealth = GetEntityHealth
local GetEntityModel = GetEntityModel
local GetPlayerSprintStaminaRemaining = GetPlayerSprintStaminaRemaining
local GetPlayerUnderwaterTimeRemaining = GetPlayerUnderwaterTimeRemaining
local IsEntityInWater = IsEntityInWater
local GetActiveScreenResolution = GetActiveScreenResolution
local RequestStreamedTextureDict = RequestStreamedTextureDict
local HasStreamedTextureDictLoaded = HasStreamedTextureDictLoaded
local SetMinimapClipType = SetMinimapClipType
local SetBlipAlpha = SetBlipAlpha
local GetNorthRadarBlip = GetNorthRadarBlip

-- Imports
_resourceName = GetCurrentResourceName() ---@diagnostic disable-line
library = exports['library']:LoadModule({"DebugPrint", "LoadAnimDict"}) ---@diagnostic disable-line

-- Variables
---@diagnostic disable-next-line
_playerPed = PlayerPedId() -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("ped", function(key)
   _playerPed = key ---@diagnostic disable-line
end)

local seatbeltOn = false

---@diagnostic disable-next-line
_playerCurVeh = GetVehiclePedIsIn(_playerPed) or nil -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("vehicle", function(key)
   _playerCurVeh = key ---@diagnostic disable-line
   if not DoesEntityExist(key) then
      seatbeltOn = false
      library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
         "Set Player Seatbelt State ^7(%s^7)"):format("^1Off"
      ))
      library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
         "Caching Player Vehicle ^7(^2%s^7)"):format((tostring(key) or "Nil")
      ))
   else
      library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
         "Caching Player Vehicle ^7(^2%s^7)"):format((tostring(key) or "Nil")
      ))
   end
end)

-- ZIRØ HUD: settings the page needs (stress gem on/off, speed unit). The page asks for them once it has
-- loaded, since a message sent before then is lost.
local lastVoice, lastBigmap = {}, false   -- last pma-voice range / expanded-radar state sent to the page

local function sendHudConfig()
   SendNUIMessage({
      data = 'CONFIG',
      useStress = Config.UseStress == true,
      unit = (Config.Percentage or 2.23694) > 3 and 'KM/H' or 'MPH',
   })
end

RegisterNUICallback('hudReady', function(_, cb)
   lastVoice = {}   -- resend the voice range to the freshly loaded page
   sendHudConfig()
   cb('ok')
end)

sendHudConfig()

SendNUIMessage({
   data = 'STRESS',
   stress = 0,
})

-- stress updates from server.lua (hud:server:GainStress / RelieveStress / SetStress)
local function updateStress(newStress)
   SendNUIMessage({ data = 'STRESS', stress = tonumber(newStress) or 0 })
end
RegisterNetEvent('hud:client:UpdateStress', updateStress)
RegisterNetEvent('UpdateStress', updateStress)

-- Citizen.CreateThread(function()
--    while true do
--       Citizen.Wait(150)

--    end
-- end)


local hunger, thirst = 0, 0

local function handleStatus()
    SendNUIMessage({data = "STATUS", hunger = math.floor(hunger), thirst = math.floor(thirst)})
end

local function updateStatus(name, value)
   if name == "hunger" then
      hunger = math.floor(value / 10000)
   elseif name == "thirst" then
      thirst = math.floor(value / 10000)
   end
   handleStatus() 
end

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job) 
   SendNUIMessage({ data = "JOB",  label = job }) 
end)

RegisterNetEvent('esx:setAccountMoney', function(account)
   local accountType = (account.name == 'money' and 'CASH') or (account.name == 'bank' and 'BANK')
   if accountType then 
       SendNUIMessage({ data = 'ACCOUNT', type = accountType, amount = account.money })
   end
end)

local accountTypes = { 'CRYPTO', 'CASH', 'BANK' }

RegisterNetEvent("QBCore:Player:SetPlayerData")
AddEventHandler("QBCore:Player:SetPlayerData", function(data)
    local md = data.metadata
    if md then hudDowned = md.inlaststand or md.isdead or false end
    for _, accountType in ipairs(accountTypes) do
        local amount = data.money[accountType:lower()]  
        if amount then
            SendNUIMessage({ data = 'QBSET_' .. accountType, amount = amount })
        end
    end
end)


RegisterNetEvent("QBCore:Client:OnJobUpdate")
AddEventHandler("QBCore:Client:OnJobUpdate", function(data)
   SendNUIMessage({ data = "JOB",  label = data }) 
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
   PlayerData = getPlayerData()
end)

AddEventHandler('onResourceStart', function(resourceName)
   if (GetCurrentResourceName() ~= resourceName) then return end
   PlayerData = getPlayerData()
end)


function getPlayerData()
   local framework = Config.Framework
   if framework == "ESX" or framework == "NewESX" then
       return Framework.GetPlayerData()
   else
       return Framework.Functions.GetPlayerData()
   end
end


-- Citizen.CreateThread(function()
--    -- -- if Config.Framework == "ESX" or Config.Framework == "NewESX" then     
--    --    while true do
--    --       Citizen.Wait(1)
--    --       HideHudComponentThisFrame(6) -- VEHICLE_NAME
--    --       HideHudComponentThisFrame(7) -- AREA_NAME
--    --       HideHudComponentThisFrame(8) -- VEHICLE_CLASS
--    --       HideHudComponentThisFrame(9) -- STREET_NAME
--    --       HideHudComponentThisFrame(3) -- CASH
--    --       HideHudComponentThisFrame(4) -- MP_CASH
--    --       DisplayAmmoThisFrame(false)
--    --    end
--    -- -- end
-- end)

if Config.Framework == "ESX" or Config.Framework == "NewESX" then

    RegisterNetEvent("esx_status:onTick")
    AddEventHandler("esx_status:onTick", function(data)
        for _, v in pairs(data) do
            updateStatus(v.name, v.val)
        end
    end)

    RegisterNetEvent('HudPlayerLoad')
    AddEventHandler('HudPlayerLoad', function(source)
        TriggerEvent('esx_status:getStatus', 'hunger', function(status) 
            updateStatus('hunger', status.val)
        end)

        Callback('EYES', function(data) 
         SendNUIMessage({data = "PLAYER", player = data})
       end) 
      
        TriggerEvent('esx_status:getStatus', 'thirst', function(status) 
            updateStatus('thirst', status.val)
        end)
    end)





elseif Config.Framework == 'QBCore' or Config.Framework == 'OLDQBCore' then

      RegisterNetEvent('HudPlayerLoad')
      AddEventHandler('HudPlayerLoad', function(source)
         Callback('EYES', function(data) 
            SendNUIMessage({data = "PLAYER", player = data})
         end) 
         Citizen.Wait(4000)
             local hunger = math.ceil(PlayerData.metadata["hunger"])
             local thirst = math.ceil(PlayerData.metadata["thirst"])
             SendNUIMessage({data = "STATUS", hunger = hunger, thirst = thirst})
         end)

         RegisterNetEvent('hud:client:UpdateNeeds', function(newHunger, newThirst)
            SendNUIMessage({data = "STATUS", hunger = newHunger, thirst = newThirst})
         end)
         
end


Citizen.CreateThread(function()
   local LastStreetName1, LastStreetName2 = nil, nil
   while true do
      Citizen.Wait(2000)
     local Coords = GetEntityCoords(_playerPed)
     local Street1, Street2 = GetStreetNameAtCoord(Coords.x, Coords.y, Coords.z, Citizen.ResultAsInteger(), Citizen.ResultAsInteger())
     local StreetName1 = GetLabelText(GetNameOfZone(Coords.x, Coords.y, Coords.z))
     local StreetName2 = GetStreetNameFromHashKey(Street1)

     if StreetName1 ~= LastStreetName1 or StreetName2 ~= LastStreetName2 then
       if StreetName1 ~= nil and StreetName1 ~= "" and StreetName2 ~= nil and StreetName2 ~= "" then
         SendNUIMessage({
           data = 'STREET',
           StreetName1 = StreetName1,
           StreetName2 = StreetName2,
         })
         LastStreetName1, LastStreetName2 = StreetName1, StreetName2
       end
     end
     local wait = IsPedInAnyVehicle(_playerPed) and 500 or 2000
     Citizen.Wait(wait)
   end
end)


local weapons = {
--Melee
{ label = "Dagger", name = "dagger", hash = "0x92A27487" },
{ label = "Bat", name = "bat", hash = "0x958A4A8F" },
{ label = "Bottle", name = "bottle", hash = "0xF9E6AA4B" },
{ label = "Crowbar", name = "crowbar", hash = "0x84BD7BFD" },
{ label = "Unarmed", name = "unarmed", hash = "0xA2719263" },
{ label = "Flashlight", name = "flashlight", hash = "0x8BB05FD7" },
{ label = "Golfclub", name = "golfclub", hash = "0x440E4788" },
{ label = "Hammer", name = "hammer", hash = "0x4E875F73" },
{ label = "Hatchet", name = "hatchet", hash = "0xF9DCBF2D" },
{ label = "Knuckle", name = "knuckle", hash = "0xD8DF3C3C" },
{ label = "Knife", name = "knife", hash = "0x99B507EA" },
{ label = "Machete", name = "machete", hash = "0xDD5DF8D9" },
{ label = "Switchblade", name = "switchblade", hash = "0xDFE37640" },
{ label = "Nightstick", name = "nightstick", hash = "0x678B81B1" },
{ label = "Wrench", name = "wrench", hash = "0x19044EE0" },
{ label = "Battleaxe", name = "battleaxe", hash = "0xCD274149" },
{ label = "Poolcue", name = "poolcue", hash = "0x94117305" },
{ label = "Stone Hatchet", name = "stone_hatchet", hash = "0x3813FC08" },

-- Pistols
{ label = "Pistol", name = "pistol", hash = "0x1B06D571" },
{ label = "Pistol MK2", name = "pistol_mk2", hash = "0xBFE256D4" },
{ label = "Combat Pistol", name = "combatpistol", hash = "0x5EF9FEC4" },
{ label = "AP Pistol", name = "appistol", hash = "0x22D8FE39" },
{ label = "Stun Gun", name = "stungun", hash = "0x3656C8C1" },
{ label = "Pistol .50", name = "pistol50", hash = "0x99AEEB3B" },
{ label = "SNS Pistol", name = "snspistol", hash = "0xBFD21232" },
{ label = "SNS Pistol MK2", name = "snspistol_mk2", hash = "0x88374054" },
{ label = "Heavy Pistol", name = "heavypistol", hash = "0xD205520E" },
{ label = "Vintage Pistol", name = "vintagepistol", hash = "0x83839C4" },
{ label = "Flare Gun", name = "flaregun", hash = "0x47757124" },
{ label = "Marksman Pistol", name = "marksmanpistol", hash = "0xDC4DB296" },
{ label = "Revolver", name = "revolver", hash = "0xC1B3C3D1" },
{ label = "Revolver MK2", name = "revolver_mk2", hash = "0xCB96392F" },
{ label = "Double Action", name = "doubleaction", hash = "0x97EA20B8" },
{ label = "Ray Pistol", name = "raypistol", hash = "0xAF3696A1" },
{ label = "Ceramic Pistol", name = "ceramicpistol", hash = "0x2B5EF5EC" },
{ label = "Navy Revolver", name = "navyrevolver", hash = "0x917F6C8C" },   
{ label = "Perico Pistol", name = "gadgetpistol", hash = "0x57A4368C" },   

--SMGs   
{ label = "Micro SMG", name = "microsmg", hash = "0x13532244" },   
{ label = "SMG", name = "smg", hash = "0x2BE6766B" },
{ label = "SMG Mk II", name = "smg_mk2", hash = "0x78A97CD0" },
{ label = "Assault SMG", name = "assaultsmg", hash = "0xEFE7E2DF" },
{ label = "Combat PDW", name = "combatpdw", hash = "0x0A3D4D34" },
{ label = "Machine Pistol", name = "machinepistol", hash = "0xDB1AA450" },
{ label = "Mini SMG", name = "minismg", hash = "0xBD248B55" },
{ label = "Unholy Hellbringer", name = "raycarbine", hash = "0x476BF155" },

--Shotguns
{ label = "Pump Shotgun", name = "pumpshotgun", hash = "0x1D073A89" },
{ label = "Pump Shotgun Mk II", name = "pumpshotgun_mk2", hash = "0x555AF99A" },
{ label = "Sawed-Off Shotgun", name = "sawnoffshotgun", hash = "0x7846A318" },
{ label = "Assault Shotgun", name = "assaultshotgun", hash = "0xE284C527" },
{ label = "Bullpup Shotgun", name = "bullpupshotgun", hash = "0x9D61E50F" },
{ label = "Musket", name = "musket", hash = "0xA89CB99E" },
{ label = "Heavy Shotgun", name = "heavyshotgun", hash = "0x3AABBBAA" },
{ label = "Double Barrel Shotgun", name = "dbshotgun", hash = "0xEF951FBB" },
{ label = "Sweeper Shotgun", name = "autoshotgun", hash = "0x12E82D3D" },
{ label = "Combat Shotgun", name = "combatshotgun", hash = "0x5A96BA4" },

--Rifles   
{ label = "Assault Rifle", name = "assaultrifle", hash = "0xBFEFFF6D" },
{ label = "Assault RiflE", name = "assaultrifle_mk2", hash = "0x394F415C" },
{ label = "Carbine Rifle", name = "carbinerifle", hash = "0x83BF0278" },
{ label = "Carbine Rifle", name = "carbinerifle_mk2", hash = "0xFAD1F1C9" },
{ label = "Advanced Rifle", name = "advancedrifle", hash = "0xAF113F99" },
{ label = "Special Carbine", name = "specialcarbine", hash = "0xC0A3098D" },   
{ label = "Special Carbine Mk II", name = "specialcarbine_mk2", hash = "0x969C3D67" },
{ label = "Bullpup Rifle", name = "bullpuprifle", hash = "0x7F229F94" },
{ label = "Bullpup Rifle Mk II", name = "bullpuprifle_mk2", hash = "0x84D6FAFD" },
{ label = "Compact Rifle", name = "compactrifle", hash = "0x624FE830" },
{ label = "Military Rifle", name = "militaryrifle", hash = "0x9D1F17E6" },
{ label = "Heavy Rifle", name = "heavyrifle", hash = "0xC78D71B4" },
{ label = "Tactical Rifle", name = "tacticalrifle", hash = "0xD1D5F52B" },

--LMGs   
{ label = "MG", name = "mg", hash = "0x9D07F764" },
{ label = "Combat MG", name = "combatmg", hash = "0x7FD62962" },
{ label = "Combat MG Mk II", name = "combatmg_mk2", hash = "0xDBBD7280" },
{ label = "Gusenberg Sweeper", name = "gusenberg", hash = "0x61012683" },

--Snipers
{ label = "Sniper Rifle", name = "sniperrifle", hash = "0x05FC3C11" },
{ label = "Heavy Sniper", name = "heavysniper", hash = "0x0C472FE2" },
{ label = "Heavy Sniper Mk II", name = "heavysniper_mk2", hash = "0xA914799" },
{ label = "Marksman Rifle", name = "marksmanrifle", hash = "0xC734385A" },
{ label = "Marksman Rifle Mk II", name = "marksmanrifle_mk2", hash = "0x6A6C02E0" },
{ label = "Precision Rifle", name = "precisionrifle", hash = "0x6E7DDDEC" },

--Heavy Weapons
{ label = "RPG", name = "rpg", hash = "0xB1CA77B1" },
{ label = "Grenade Launcher", name = "grenadelauncher", hash = "0xA284510B" },
{ label = "Grenade Launcher Smoke", name = "grenadelauncher_smoke", hash = "0x4DD2DC56" },
{ label = "Minigun", name = "minigun", hash = "0x42BF8A85" },
{ label = "Firework Launcher", name = "firework", hash = "0x7F7497E5" },
{ label = "Railgun", name = "railgun", hash = "0x6D544C99" },
{ label = "Homing Launcher", name = "hominglauncher", hash = "0x63AB0442" },
{ label = "Compact Grenade Launcher", name = "compactlauncher", hash = "0x0781FE4A" },
{ label = "Widowmaker", name = "rayminigun", hash = "0xB62D1F67" },
{ label = "Compact EMP Launcher", name = "emplauncher", hash = "0xDB26713A" },

--Throwables
{ label = "Grenade", name = "grenade", hash = "0x93E220BD" },
{ label = "BZ Gas", name = "bzgas", hash = "0xA0973D5E" },
{ label = "Molotov Cocktail", name = "molotov", hash = "0x24B17070" },
{ label = "Sticky Bomb", name = "stickybomb", hash = "0x2C3731D9" },
{ label = "Proximity Mines", name = "proxmine", hash = "0xAB564B93" },
{ label = "Snowballs", name = "snowball", hash = "0x787F0BB" },
{ label = "Pipe Bombs", name = "pipebomb", hash = "0xBA45E8B8" },
{ label = "Baseball", name = "ball", hash = "0x23C9F95C" },
{ label = "Tear Gas", name = "smokegrenade", hash = "0xFDBC8A50" },
{ label = "Flare", name = "flare", hash = "0x497FACC3" },

--Miscellaneous
{ label = "Jerry Can", name = "petrolcan", hash = "0x34A67B97" },
{ label = "Parachute", name = "parachute", hash = "0xFBAB5776" },
{ label = "Fire Extinguisher", name = "fireextinguisher", hash = "0x060EC506" },
{ label = "Hazardous Jerry Can", name = "hazardcan", hash = "0xBA536372" },
{ label = "Fertilizer Can", name = "fertilizercan", hash = "0x184140A1" },
}


local function getWeaponNameFromHash(hash)
   for _, weapon in ipairs(weapons) do
      if hash == GetHashKey('weapon_' .. weapon.name) then
         return weapon.name
      end
   end
   return ""
end


-- Citizen.CreateThread(function()
--    local lastAmmo = nil
--    local lastMaxAmmo = nil
--    local displayAmmo = false
--    while true do
--        Citizen.Wait(200)
--        local playerPed = _playerPed
--        local _, weaponHash = GetCurrentPedWeapon(playerPed)
--        local currentWeaponName = getWeaponNameFromHash(weaponHash) 
--        if IsPedArmed(playerPed, 7) then
--            SendNUIMessage({
--                data = 'WEAPON',
--                weapon = currentWeaponName,
--                stats = true
--            })
           
--            local _, ammoClip = GetAmmoInClip(playerPed, weaponHash)
--            local ammoTotal = GetAmmoInPedWeapon(playerPed, weaponHash)
--            local ammoRemaining = ammoTotal - ammoClip
--            if not displayAmmo then
--                displayAmmo = true
--            end
--            if IsControlPressed(0, 24) or lastAmmo ~= ammoClip or lastMaxAmmo ~= ammoTotal then
--                SendNUIMessage({
--                    data = 'AMMO',
--                    ammo = ammoClip,
--                    clip = ammoRemaining
--                })
--                lastAmmo = ammoClip
--                lastMaxAmmo = ammoTotal
--                Citizen.Wait(100)
--            end
--        else
--            SendNUIMessage({
--                data = 'WEAPON',
--                weapon = currentWeaponName,
--                stats = false
--            })
--            displayAmmo = false
--        end
--    end
-- end)

-- Seatbelt


local speedBuffer = {nil, nil}
local velBuffer = {nil, nil}

function Fwv(entity)
  local hr = GetEntityHeading(entity) + 90.0
  if hr < 0.0 then hr = 360.0 + hr end
  hr = hr * 0.0174533
  return { x = math.cos(hr) * 2.0, y = math.sin(hr) * 2.0 }
end

-- RegisterKeyMapping('seatbelt', 'Toggle Seatbelt', 'keyboard', )

RegisterCommand("+seatbelt_toggle", function (s, args)
   if IsPedInAnyVehicle(_playerPed, false) then
      local class = GetVehicleClass(GetVehiclePedIsUsing(_playerPed))
      if not Config.Seatbelt.ClassRestrictions[class] then
         if seatbeltOn then
            -- If you want, you can put a notification belt removed information:
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "carunbuckle", 0.25)
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "^2Playing ^6`Unbuckle`^2 Sound")
         else
            TriggerServerEvent("InteractSound_SV:PlayOnSource", "carbuckle", 0.25)
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "^2Playing ^6`Buckle`^2 Sound")
            -- If you want, you can put a notification belt buckled information:
         end
         seatbeltOn = not seatbeltOn
         library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("Set Player Seatbelt State ^7(%s^7)"):format(seatbeltOn and "^2On^7" or "^1Off"))
      end
   end
end, false)

exports['zro-keybinds']:InitKeybind('+seatbelt_toggle', 'Vehicle | Toggle Seatbelt', 'keyboard', Config.Seatbelt.Button)


Citizen.CreateThread(function()
  while true do
     local Veh = GetVehiclePedIsIn(_playerPed, false)
     local isCarHud = true 

      if isCarHud then
         if seatbeltOn then DisableControlAction(0, 75) end
         speedBuffer[2] = speedBuffer[1]
         speedBuffer[1] = GetEntitySpeed(Veh)

         velBuffer[2] = velBuffer[1]
         velBuffer[1] = GetEntityVelocity(Veh)

         if speedBuffer[2] and GetEntitySpeedVector(Veh, true).y > 1.0  and speedBuffer[1] > 15 and (speedBuffer[2] - speedBuffer[1]) > (speedBuffer[1] * 0.255) then
            if not seatbeltOn then
               library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("Ejecting Ped From Vehicle! Seatbelt State: ^7(%s^7)"):format(seatbeltOn and "^2Equipped" or "^1Unequipped"))
               local co = GetEntityCoords(_playerPed)
               local fw = Fwv(_playerPed)
               SetEntityCoords(_playerPed, co.x + fw.x, co.y + fw.y, co.z - 0.47, true, true, true)
               SetEntityVelocity(_playerPed, velBuffer[2].x, velBuffer[2].y, velBuffer[2].z)
               Wait(500)
               SetPedToRagdoll(_playerPed, 1000, 1000, 0, 0, 0, 0)
               seatbeltOn = false
            end
         end
      else
         Wait(3000)
      end
      Wait(0)
  end
end)

-- Seatbelt 

local LastData = {
   Speed = 0,
   Rpm = 0,
   Fuel = 0,
   Engine = false,
   Light = false,
   Seatbelt = false,
}

Citizen.CreateThread(function()
   while true do
      Citizen.Wait(50)
      local vehicle = GetVehiclePedIsIn(_playerPed, false)
      if IsPedInVehicle(_playerPed, vehicle, true) and not pauseActive then
         SendNUIMessage({ data = 'MAP', type = Config.Map})
         local bigmap = IsBigmapActive()
         if bigmap ~= lastBigmap then
            lastBigmap = bigmap
            SendNUIMessage({ data = 'BIGMAP', active = bigmap })
         end
         local _, LightLights, LightHighlights = GetVehicleLightsState(vehicle)
         local Light = LightLights == 1 or LightHighlights == 1
         local Speed, Rpm, Fuel, Engine, Seatbelt, Gear = GetEntitySpeed(vehicle), GetVehicleCurrentRpm(vehicle), getFuelLevel(vehicle), GetVehicleEngineHealth(vehicle), seatbeltOn, GetVehicleCurrentGear(vehicle)
         DisplayRadar(true)
         if LastData.Speed ~= Speed or LastData.Gear ~= Gear or LastData.Rpm ~= Rpm or LastData.Fuel ~= Fuel or LastData.Engine ~= Engine or LastData.Light ~= Light or LastData.Seatbelt ~= Seatbelt then
            if Engine < 500 then 
               Engine = false 
            else
               Engine = true 
            end
            SendNUIMessage({
               data = 'CAR',
               speed = math.floor(Speed * Config.Percentage),
               rpm = math.ceil(Rpm * 510),
               fuel = Fuel,
               gear = Gear,
               engine = Engine,
               state = Light,
               seatbelt = Seatbelt,
            })
            LastData.Speed, LastData.Rpm, LastData.Fuel, LastData.Engine, LastData.Light, LastData.Seatbelt, LastData.Gear = Speed, Rpm, Fuel, Engine, Light, Seatbelt, Gear
         end
      else
         SendNUIMessage({data = 'CIVIL'})
         DisplayRadar(false)
         SetRadarBigmapEnabled(false, false)
         SetRadarZoom(1000)
         Citizen.Wait(500)
      end
   end
end)


local lastFuelUpdate = 0
function getFuelLevel(vehicle)
   local updateTick = GetGameTimer()
   if (updateTick - lastFuelUpdate) > 2000 then
      lastFuelUpdate = updateTick
      LastFuel = math.floor(Config.GetVehFuel(vehicle))
   end
   return LastFuel
end


hudDowned = false
function calculateHealth(ped)
    if hudDowned then return 0 end -- zro-medical keeps the ped alive while downed/dead; show it as 0
    local healthBase = GetEntityHealth(ped) - 100
    return GetEntityModel(ped) == `mp_f_freemode_01` and (healthBase + 25) or healthBase
 end
 
function sendPlayerStats(ped)
    SendNUIMessage({ data = 'HEALTH', health = calculateHealth(ped) })
    SendNUIMessage({ data = 'ARMOR',  armor = GetPedArmour(ped) })
 end

Citizen.CreateThread(function()
   local lastAmmo = nil
   local lastMaxAmmo = nil
   local displayAmmo = false

   while true do
      Citizen.Wait(200)
      -- Update Health / Armor And Send To UI
      sendPlayerStats(_playerPed)

      -- Handle Pause Menu Logic
      if IsPauseMenuActive() and not pauseActive then
         pauseActive = true
         SendNUIMessage({
            data = 'EXIT',
            args = false
         })
      end
      if not IsPauseMenuActive() and pauseActive then
         pauseActive = false
         SendNUIMessage({
            data = 'EXIT',
            args = true
         })
      end

      local _, weaponHash = GetCurrentPedWeapon(_playerPed)
      local currentWeaponName = getWeaponNameFromHash(weaponHash) 
      if IsPedArmed(_playerPed, 7) then
         SendNUIMessage({
               data = 'WEAPON',
               weapon = currentWeaponName,
               stats = true
         })
         
         local _, ammoClip = GetAmmoInClip(_playerPed, weaponHash)
         local ammoTotal = GetAmmoInPedWeapon(_playerPed, weaponHash)
         local ammoRemaining = ammoTotal - ammoClip
         if not displayAmmo then
               displayAmmo = true
         end
         if IsControlPressed(0, 24) or lastAmmo ~= ammoClip or lastMaxAmmo ~= ammoTotal then
               SendNUIMessage({
                  data = 'AMMO',
                  ammo = ammoClip,
                  clip = ammoRemaining
               })
               lastAmmo = ammoClip
               lastMaxAmmo = ammoTotal
               Citizen.Wait(100)
         end
      else
         SendNUIMessage({
               data = 'WEAPON',
               weapon = currentWeaponName,
               stats = false
         })
         displayAmmo = false
      end

      local microphone = NetworkIsPlayerTalking(PlayerId()) 
      SendNUIMessage({
         data = "MICROPHONE",
         variable = microphone and true or false 
      })

      -- pma-voice range: whisper / normal / shouting (or custom when a script overrides it)
      local prox = LocalPlayer.state.proximity
      if prox and (prox.index ~= lastVoice.index or prox.mode ~= lastVoice.mode) then
         lastVoice = { index = prox.index, mode = prox.mode }
         SendNUIMessage({ data = 'VOICE', index = prox.index, mode = prox.mode })
      end
   end
end)


Citizen.CreateThread(function()
   local wait, LastOxygen
   while true do
      local Player = PlayerId()
      local newoxygen = GetPlayerSprintStaminaRemaining(Player)

      if IsPedInAnyVehicle(_playerPed) then 
         wait = 2100
      else
         if LastOxygen ~= newoxygen then
            wait = 125
            if IsEntityInWater(_playerPed) then 
               oxygen = GetPlayerUnderwaterTimeRemaining(Player) * 10
            else
               oxygen = 100 - newoxygen 
            end
            LastOxygen = newoxygen
            SendNUIMessage({
               data = 'OXYGEN',
               oxygen = math.ceil(oxygen),
            })
         else
            wait = 1850
         end
      end
      Citizen.Wait(wait)
   end
end)


Citizen.CreateThread(function()
   Citizen.Wait(100)
   if Config.Map == 'rounded' then 
      local defaultAspectRatio = 1920/1080 -- Sabit oran
      local resolutionX, resolutionY = GetActiveScreenResolution()
      local aspectRatio = resolutionX/resolutionY
      local minimapOffset = 0
      
      if aspectRatio > defaultAspectRatio then
            minimapOffset = ((defaultAspectRatio-aspectRatio)/3.6)-0.008
      end
   
      RequestStreamedTextureDict("circlemap", false)
      while not HasStreamedTextureDictLoaded("circlemap") do
         Wait(150)
      end
      SetMinimapClipType(1)
      AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "circlemap", "radarmasksm")
      AddReplaceTexture("platform:/textures/graphics", "radarmask1g", "circlemap", "radarmasksm")
      SetMinimapComponentPosition("minimap", "L", "B", 0.00999 + minimapOffset, -0.085 - minimapOffset - 0.01, 0.15, 0.170); 
      SetMinimapComponentPosition("minimap_mask", "L", "B", 0.2125 + minimapOffset, -0.045 - minimapOffset - 0.01, 0.065, 0.20); 
      SetMinimapComponentPosition('minimap_blur', 'L', 'B', 0.024 + minimapOffset, 0.009 - minimapOffset - 0.060, 0.185, 0.290); 
      SetBlipAlpha(GetNorthRadarBlip(), 0)
      SetMinimapClipType(1)
      SetRadarBigmapEnabled(true, false)
      Wait(0)
      SetRadarBigmapEnabled(false, false)
      
   else
      local defaultAspectRatio = 1920/1080 -- Don't change this.
      local resolutionX, resolutionY = GetActiveScreenResolution()
      local aspectRatio = resolutionX/resolutionY
      local minimapOffset = 0
      if aspectRatio > defaultAspectRatio then
         minimapOffset = ((defaultAspectRatio-aspectRatio)/3.6)-0.008
      end
      RequestStreamedTextureDict("squaremap", false)
      while not HasStreamedTextureDictLoaded("squaremap") do
         Wait(150)
      end
   
      SetMinimapClipType(0)
      AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "squaremap", "radarmasksm")
      AddReplaceTexture("platform:/textures/graphics", "radarmask1g", "squaremap", "radarmasksm")
      SetMinimapComponentPosition("minimap", "L", "B", 0.0 + minimapOffset, -0.099, 0.1638, 0.183) -- Burada -0.047'den -0.027'ye artırıldı
      -- zro: the mask decides where blips get clipped and where off-screen blips park. At 0.02 it sat
      -- below the map, so radius circles and edge icons hung out under the frame. 0.0 lines it up.
      SetMinimapComponentPosition("minimap_mask", "L", "B", 0.0 + minimapOffset, 0.0, 0.128, 0.20)
      SetMinimapComponentPosition('minimap_blur', 'L', 'B', -0 + minimapOffset, -0.055, 0.245, 0.300) -- Burada 0.025'ten 0.045'e artırıldı

   
      SetBlipAlpha(GetNorthRadarBlip(), 0)
      SetRadarBigmapEnabled(true, false)
      SetMinimapClipType(0)
      Wait(0)
      SetRadarBigmapEnabled(false, false)
   end
end)

