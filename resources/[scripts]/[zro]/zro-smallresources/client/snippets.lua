local QBCore = exports['zro-core']:GetCoreObject()

-- Imports
_resourceName = GetCurrentResourceName() ---@diagnostic disable-line
library = exports['library']:LoadModule({"DebugPrint", "LoadAnimDict"}) ---@diagnostic disable-line

-- Variables
---@diagnostic disable-next-line
_playerPed = PlayerPedId() -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("ped", function(key)
   _playerPed = key ---@diagnostic disable-line
end)

---@diagnostic disable-next-line
_playerVeh = 0 -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("vehicle", function(key)
    _playerVeh = key ---@diagnostic disable-line
end)
---@diagnostic disable-next-line
_playerSeat = nil -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("seat", function(key)
    _playerSeat = key ---@diagnostic disable-line
end)

local density = {
    ['parked'] = 0.8,
    ['vehicle'] = 0.8,
    ['multiplier'] = 0.8,
    ['peds'] = 0.8,
    ['scenario'] = 0.8,
}

local function DecorSet(Type, Value)
    if Type == 'parked' then
        density['parked'] = Value
    elseif Type == 'vehicle' then
        density['vehicle'] = Value
    elseif Type == 'multiplier' then
        density['multiplier'] = Value
    elseif Type == 'peds' then
        density['peds'] = Value
    elseif Type == 'scenario' then
        density['scenario'] = Value
    end
end

exports('DecorSet', DecorSet)


-- Hud Components
local disableHudComponents = {1, 2, 3, 4, 6, 7, 8, 9, 13, 14, 19, 20, 21, 22}
local disableControls = {37, 99}
local displayAmmo = false

-- Speed Limiter:

local vehicleClasses = {
    [0] = true,
    [1] = true,
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = true,
    [7] = true,
    [8] = true,
    [9] = true,
    [10] = true,
    [11] = true,
    [12] = true,
    [13] = false,
    [14] = false,
    [15] = false,
    [16] = false,
    [17] = true,
    [18] = true,
    [19] = true,
    [20] = true,
    [21] = false
}

local function TransformToMph(speed)
    return math.floor(speed * 2.2369 + 0.5)
end

local limiting = false

local function SpeedLimiter()
    local Vehicle = GetVehiclePedIsIn(_playerPed, false)
    local speed = GetEntitySpeed(Vehicle)
    if limiting then
        limiting = false
        QBCore.Functions.Notify("Speed limiter disabled", "primary")
        SetVehicleMaxSpeed(Vehicle, 0.0)
    else
        if TransformToMph(speed) >= 15 then
            limiting = true
            SetVehicleMaxSpeed(Vehicle, speed)
            QBCore.Functions.Notify("Speed limiter enabled: "..TransformToMph(speed)..' MPH', "primary")
            CreateThread(function()
                while limiting do
                    if not GetPedInVehicleSeat(GetVehiclePedIsIn(_playerPed, false), -1) == _playerPed then
                        QBCore.Functions.Notify("Speed limiter disabled", "primary")
                        SetVehicleMaxSpeed(Vehicle, 0.0)
                        limiting = false
                        return
                    end
                    Wait(1000)
                end
            end)
        else
            QBCore.Functions.Notify("Speed limiter minimum: 15MPH", "primary")
        end
    end
end

RegisterCommand('speedlimiter', function()
    local veh = GetVehiclePedIsIn(_playerPed)
    local vehClass = GetVehicleClass(veh)
    if GetPedInVehicleSeat(GetVehiclePedIsIn(_playerPed, false), -1) == _playerPed then
        if vehicleClasses[vehClass] then
            SpeedLimiter()
        else
            QBCore.Functions.Notify("Speed limiter unavailable", "error")
        end
    end
end, false)
exports['zro-keybinds']:InitKeybind('speedlimiter', 'Vehicle | Speed Limiter', 'keyboard', 'RMENU')

-- End Speed Limiter --^

---- Vehicle Flipping ----

local VehicleData = nil
local vehicletimetoflip = 10
RegisterNetEvent('zro-flipcar')
AddEventHandler('zro-flipcar', function()
    local inside = IsPedInAnyVehicle(_playerPed, true)
    if inside then
        QBCore.Functions.Notify('You cannot flip the car from inside!', 'error', 7500)
    else
        local pedcoords = GetEntityCoords(_playerPed)
        VehicleData = QBCore.Functions.GetClosestVehicle()
        local dist = #(pedcoords - GetEntityCoords(VehicleData))
        local cancelled = false
        local flipping = false
        if dist <= 2.5 then
            RequestAnimDict('missfinale_c2ig_11')
            while not HasAnimDictLoaded("missfinale_c2ig_11") do
                Wait(10)
            end
            TaskPlayAnim(_playerPed, 'missfinale_c2ig_11', 'pushcar_offcliff_m', 2.0, -8.0, -1, 35, 0, 0, 0, 0)
            flipping = true
            QBCore.Functions.Progressbar("flipping_car", "Flipping Car", (vehicletimetoflip*1000), false, true, {
                disableMovement = true,
                disableCarMovement = true,
                disableMouse = false,
                disableCombat = true,
            }, {}, {}, {}, 
            function() -- Done
                if dist <= 2.5  then
                    local carCoords = GetEntityRotation(VehicleData, 2)
                    SetEntityRotation(VehicleData, carCoords[1], 0, carCoords[3], 2, true)
                    SetVehicleOnGroundProperly(VehicleData)
                    -- QBCore.Functions.Notify('Flipped!', 'error', 7500
                    StopAnimTask(_playerPed, "missfinale_c2ig_11", "pushcar_offcliff_m", 3.0, 3.0, -1, 2, 0, 0, 0, 0)
                end
            end,     
            function() -- Cancel
                QBCore.Functions.Notify('Cancelled.', "error")
                StopAnimTask(_playerPed, "missfinale_c2ig_11", "pushcar_offcliff_m", 3.0, 3.0, -1, 2, 0, 0, 0, 0)
            end)
        else
            QBCore.Functions.Notify('Too far!', 'error', 7500)
        end
    end
end)
---- End Vehicle Flipping ----


-- RESET VOICE COMMAND
RegisterCommand('resetvoice', function() --  chat command, You can change it to your liking.
    NetworkClearVoiceChannel()
    NetworkSessionVoiceLeave()
    Wait(50)
    NetworkSetVoiceActive(false)
    MumbleClearVoiceTarget(2)
    Wait(1000)
    MumbleSetVoiceTarget(2)
    NetworkSetVoiceActive(true)
    QBCore.Functions.Notify("Voice chat has now been reset", "success")
end)

-- REMOVE ONE SHOT HEADHOT
CreateThread(function()
    SetPedSuffersCriticalHits(_playerPed, false)
end)


--- 0ms waits ---
local shot = false
local check = false
local check2 = false
local count = 0
local disableShuffle = true
local JustJumped = false
local DisableJumping = false
local CooldownActive = false

RegisterNetEvent('jumpcooldown', function()
    if not CooldownActive then
        CooldownActive = true
        Wait(4000)
        JustJumped = false
        DisableJumping = false
        CooldownActive = false
    end
end)

local GetVehiclePedIsIn = GetVehiclePedIsIn
local GetEntityModel = GetEntityModel
local GetSelectedPedWeapon = GetSelectedPedWeapon
local DisableControlAction = DisableControlAction
local EnableControlAction = EnableControlAction
local IsPedArmed = IsPedArmed
local IsPedBeingStunned = IsPedBeingStunned
local SetPedMinGroundTimeForStungun = SetPedMinGroundTimeForStungun
local GetPedInVehicleSeat = GetPedInVehicleSeat
local GetIsTaskActive = GetIsTaskActive
local SetPedIntoVehicle = SetPedIntoVehicle
local SetPedConfigFlag = SetPedConfigFlag
local IsPedInAnyVehicle = IsPedInAnyVehicle
local IsControlPressed = IsControlPressed
local GetIsVehicleEngineRunning = GetIsVehicleEngineRunning
local IsEntityDead = IsEntityDead
local TaskLeaveVehicle = TaskLeaveVehicle
local SetVehicleEngineOn = SetVehicleEngineOn
local DoesEntityExist = DoesEntityExist
local IsThisModelABoat = IsThisModelABoat
local IsThisModelAHeli = IsThisModelAHeli
local IsThisModelAPlane = IsThisModelAPlane
local IsThisModelAQuadbike = IsThisModelAQuadbike
local IsEntityInAir = IsEntityInAir
local GetVehicleClass = GetVehicleClass
local GetEntityRoll = GetEntityRoll
local GetEntitySpeed = GetEntitySpeed
local IsPedInVehicle = IsPedInVehicle
local IsPlayerFreeAiming = IsPlayerFreeAiming
local GetFollowPedCamViewMode = GetFollowPedCamViewMode
local IsPedOnAnyBike = IsPedOnAnyBike
local SetCamViewModeForContext = SetCamViewModeForContext
local SetFollowVehicleCamViewMode = SetFollowVehicleCamViewMode
local GetFollowVehicleCamViewMode = GetFollowVehicleCamViewMode
local IsPedShooting = IsPedShooting
local IsPedJumping = IsPedJumping
local IsPedClimbing = IsPedClimbing
local HideHudComponentThisFrame = HideHudComponentThisFrame
local DisplayAmmoThisFrame = DisplayAmmoThisFrame
local SetParkedVehicleDensityMultiplierThisFrame = SetParkedVehicleDensityMultiplierThisFrame
local SetVehicleDensityMultiplierThisFrame = SetVehicleDensityMultiplierThisFrame
local SetRandomVehicleDensityMultiplierThisFrame = SetRandomVehicleDensityMultiplierThisFrame
local SetPedDensityMultiplierThisFrame = SetPedDensityMultiplierThisFrame
local SetScenarioPedDensityMultiplierThisFrame = SetScenarioPedDensityMultiplierThisFrame

CreateThread(function()
    -- Death Base Events --
    local isDead = false
    local hasBeenDead = false
    local diedAt
    local function GetPlayerByEntityID(id)
        for i=0,32 do
            if(NetworkIsPlayerActive(i) and GetPlayerPed(i) == id) then return i end
        end
        return nil
    end
    local function GetPedVehicleSeat(_playerPed)
        local vehicle = GetVehiclePedIsIn(_playerPed, false)
        for i=-2,GetVehicleMaxNumberOfPassengers(vehicle) do
            if(GetPedInVehicleSeat(vehicle, i) == _playerPed) then return i end
        end
        return -2
    end

    -- Vehicle Base Events --
    local isInVehicle = false
    local isEnteringVehicle = false
    local currentVehicle = 0
    local currentSeat = 0

    while true do
        Wait(0)
        local plyId = PlayerId()

        local vehModel = GetEntityModel(_playerVeh)
        -- Weapons

        -- Stop Weapon Attacks If You Are Holding a weapon.
        local weapon = GetSelectedPedWeapon(_playerPed)
		if weapon ~= `WEAPON_UNARMED` then
			if IsPedArmed(_playerPed, 6) then
				DisableControlAction(1, 140, true)
				DisableControlAction(1, 141, true)
				DisableControlAction(1, 142, true)
			end
		end

        -- Stun Gun Length
		if IsPedBeingStunned(_playerPed, 0) then
			SetPedMinGroundTimeForStungun(_playerPed, math.random(4000, 7000))
		end



        -- Vehicles ---

        if _playerVeh then
            if _playerVeh and _playerVeh ~= 0 and disableShuffle then
                if GetPedInVehicleSeat(_playerVeh, 0) == _playerPed then
                    if GetIsTaskActive(_playerPed, 165) then
                        SetPedIntoVehicle(_playerPed, _playerVeh, 0)
                        SetPedConfigFlag(_playerPed, 184, true)
                    end
                end
            end
    
            -- Leave Vehicle Running --
            if IsPedInAnyVehicle(_playerPed, false) and IsControlPressed(2, 75) and GetIsVehicleEngineRunning(GetVehiclePedIsIn(_playerPed, true)) and not IsEntityDead(_playerPed) then
                TaskLeaveVehicle(_playerPed, _playerVeh, 0)
                CreateThread(function()
                    Wait(500)
                    SetVehicleEngineOn(_playerVeh, true, true, false)
                end)
            end
    
            --- Vehicle Control In Air
            if DoesEntityExist(_playerVeh) and not IsEntityDead(_playerVeh) then
                -- If it's not a boat, plane or helicopter, and the vehilce is off the ground with ALL wheels, then block steering/leaning left/right/up/down.
                if not IsThisModelABoat(vehModel) and not IsThisModelAHeli(vehModel) and not IsThisModelAPlane(vehModel) and IsEntityInAir(_playerVeh) then
                    local vehclass = GetVehicleClass(_playerVeh)
                    if vehclass ~= '8' or vehclass ~= '13' then
                        DisableControlAction(0, 59) -- leaning left/right
                        DisableControlAction(0, 60) -- leaning up/down
                    end
                end
            end
    
            -- Disable vehicle roll
            local roll = GetEntityRoll(_playerVeh)
            if (roll > 75.0 or roll < -75.0) and GetEntitySpeed(_playerVeh) < 2 then
                DisableControlAction(2,59,true) -- Disable left/right
                DisableControlAction(2,60,true) -- Disable up/down
            end
    
            -- Remove Motorcycle Helmet on Bike Entry
            SetPedConfigFlag(_playerPed, 35, false)
    
            -- Disable vehicle turning on when pressing W while the car is off.
            local engineRunning = GetIsVehicleEngineRunning(_playerVeh)
            if IsPedInVehicle(_playerPed, _playerVeh, false) then
                if not engineRunning then
                    DisableControlAction(0, 71, true)
                else
                    EnableControlAction(0, 71, true)
                end
            end
    


            --- Remove First Person Shooting In Cars
            if IsPlayerFreeAiming(plyId) then
                if GetFollowPedCamViewMode() == 4 and not check then
                    check = false
                else
                    local isBike = IsPedOnAnyBike(_playerPed) or IsThisModelAQuadbike(vehModel)
                    if isBike then
                        SetCamViewModeForContext(2, 4)
                    else
                        SetFollowVehicleCamViewMode(4)
                    end
                    check = true
                end
            else
                if check == true then
                    SetFollowVehicleCamViewMode(1)
                    check = false
                end
            end
    
            -- Figre out what this shit is:

            if IsPedShooting(_playerPed) and shot == false and GetFollowPedCamViewMode() ~= 4 then
                check2 = true
                shot = true
                SetFollowVehicleCamViewMode(4)
            end
    
            if IsPedShooting(_playerPed) and shot == true and GetFollowPedCamViewMode() == 4 then
                count = 0
            end
    
            if not IsPedShooting(_playerPed) and shot == true then
                count = count + 1
            end
    
            if not IsPedShooting(_playerPed) and shot == true then
                if not IsPedShooting(_playerPed) and shot == true and count > 20 then
                    if check2 == true then
                        check2 = false
                        shot = false
                        SetFollowVehicleCamViewMode(1)
                    end
                end
            end
    
            -- Remove Last View Mode From Vehicle Camera
            local VehicleCurrentCamViewMode = GetFollowVehicleCamViewMode(_playerPed)
    
            if VehicleCurrentCamViewMode == 2 then
                SetFollowVehicleCamViewMode(4)
            end
        end

        -- End Vehicles --


        -- Remove Last View Mode From Player Camera
        local CurrentCamViewMode = GetFollowPedCamViewMode(_playerPed)
        if CurrentCamViewMode == 2 then
            SetFollowPedCamViewMode(4)
        end

        -- if IsPedOnFoot(_playerPed) then 
        --     SetRadarZoom(1100)
        -- elseif IsPedInAnyVehicle(_playerPed, true) then
        --     SetRadarZoom(1100)
        -- end

        if IsControlJustReleased(0, 22) then
            if IsPedJumping(_playerPed) or IsPedClimbing(_playerPed) then
                if JustJumped then
                    DisableJumping = true
                end
                JustJumped = true
                TriggerEvent('jumpcooldown')
            end
        end

        if DisableJumping then
            DisableControlAction(0, 22, true)
        end

        -- Hud Components 

        for i = 1, #disableHudComponents do
			HideHudComponentThisFrame(disableHudComponents[i])
		end

		for i = 1, #disableControls do
			DisableControlAction(2, disableControls[i], true)
		end

		DisplayAmmoThisFrame(false)

        -- Density
        SetParkedVehicleDensityMultiplierThisFrame(density['parked'])
		SetVehicleDensityMultiplierThisFrame(density['vehicle'])
		SetRandomVehicleDensityMultiplierThisFrame(density['multiplier'])
		SetPedDensityMultiplierThisFrame(density['peds'])
		SetScenarioPedDensityMultiplierThisFrame(density['scenario'], density['scenario']) -- Walking NPC Density


        -- -- Base Events

        -- -- Death Base Events --

        -- if NetworkIsPlayerActive(plyId) then
        --     if IsPedFatallyInjured(_playerPed) and not isDead then
        --         isDead = true
        --         if not diedAt then
        --         	diedAt = GetGameTimer()
        --         end

        --         local killer, killerweapon = NetworkGetEntityKillerOfPlayer(plyId)
		-- 		local killerentitytype = GetEntityType(killer)
		-- 		local killertype = -1
		-- 		local killerinvehicle = false
		-- 		local killervehiclename = ''
        --         local killervehicleseat = 0
		-- 		if killerentitytype == 1 then
		-- 			killertype = GetPedType(killer)
		-- 			if IsPedInAnyVehicle(killer, false) == 1 then
		-- 				killerinvehicle = true
		-- 				killervehiclename = GetDisplayNameFromVehicleModel(GetEntityModel(GetVehiclePedIsUsing(killer)))
        --                 killervehicleseat = GetPedVehicleSeat(killer)
		-- 			else killerinvehicle = false
		-- 			end
		-- 		end

		-- 		local killerid = GetPlayerByEntityID(killer)
		-- 		if killer ~= _playerPed and killerid ~= nil and NetworkIsPlayerActive(killerid) then
        --             killerid = GetPlayerServerId(killerid)
		-- 		else
        --             killerid = -1
		-- 		end

        --         if killer == _playerPed or killer == -1 then
        --             TriggerEvent('baseevents:onPlayerDied', killertype, { table.unpack(GetEntityCoords(_playerPed)) })
        --             TriggerServerEvent('baseevents:onPlayerDied', killertype, { table.unpack(GetEntityCoords(_playerPed)) })
        --             hasBeenDead = true
        --         else
        --             TriggerEvent('baseevents:onPlayerKilled', killerid, {killertype=killertype, weaponhash = killerweapon, killerinveh=killerinvehicle, killervehseat=killervehicleseat, killervehname=killervehiclename, killerpos={table.unpack(GetEntityCoords(_playerPed))}})
        --             TriggerServerEvent('baseevents:onPlayerKilled', killerid, {killertype=killertype, weaponhash = killerweapon, killerinveh=killerinvehicle, killervehseat=killervehicleseat, killervehname=killervehiclename, killerpos={table.unpack(GetEntityCoords(_playerPed))}})
        --             hasBeenDead = true
        --         end
        --     elseif not IsPedFatallyInjured(_playerPed) then
        --         isDead = false
        --         diedAt = nil
        --     end

        --     -- check if the player has to respawn in order to trigger an event
        --     if not hasBeenDead and diedAt ~= nil and diedAt > 0 then
        --         TriggerEvent('baseevents:onPlayerWasted', { table.unpack(GetEntityCoords(_playerPed)) })
        --         TriggerServerEvent('baseevents:onPlayerWasted', { table.unpack(GetEntityCoords(_playerPed)) })

        --         hasBeenDead = true
        --     elseif hasBeenDead and diedAt ~= nil and diedAt <= 0 then
        --         hasBeenDead = false
        --     end
        -- end

        -- -- Vehicle Base Events ---
        -- if not isInVehicle and not IsPlayerDead(PlayerId()) then
		-- 	if DoesEntityExist(GetVehiclePedIsTryingToEnter(_playerPed)) and not isEnteringVehicle then
		-- 		-- trying to enter a vehicle!
		-- 		local vehicle = GetVehiclePedIsTryingToEnter(_playerPed)
		-- 		local seat = GetSeatPedIsTryingToEnter(_playerPed)
		-- 		local netId = VehToNet(vehicle)
		-- 		isEnteringVehicle = true
		-- 		TriggerServerEvent('baseevents:enteringVehicle', vehicle, seat, GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)), netId)
		-- 	elseif not DoesEntityExist(GetVehiclePedIsTryingToEnter(_playerPed)) and not IsPedInAnyVehicle(_playerPed, true) and isEnteringVehicle then
		-- 		-- vehicle entering aborted
		-- 		TriggerServerEvent('baseevents:enteringAborted')
		-- 		isEnteringVehicle = false
		-- 	elseif IsPedInAnyVehicle(_playerPed, false) then
		-- 		-- suddenly appeared in a vehicle, possible teleport
		-- 		isEnteringVehicle = false
		-- 		isInVehicle = true
		-- 		currentVehicle = GetVehiclePedIsUsing(_playerPed)
		-- 		currentSeat = GetPedVehicleSeat(_playerPed)
		-- 		local model = GetEntityModel(currentVehicle)
		-- 		local name = GetDisplayNameFromVehicleModel()
		-- 		local netId = VehToNet(currentVehicle)
		-- 		TriggerServerEvent('baseevents:enteredVehicle', currentVehicle, currentSeat, GetDisplayNameFromVehicleModel(GetEntityModel(currentVehicle)), netId)
		-- 	end
		-- elseif isInVehicle then
		-- 	if not IsPedInAnyVehicle(_playerPed, false) or IsPlayerDead(PlayerId()) then
		-- 		-- bye, vehicle
		-- 		local model = GetEntityModel(currentVehicle)
		-- 		local name = GetDisplayNameFromVehicleModel()
		-- 		local netId = VehToNet(currentVehicle)
		-- 		TriggerServerEvent('baseevents:leftVehicle', currentVehicle, currentSeat, GetDisplayNameFromVehicleModel(GetEntityModel(currentVehicle)), netId)
		-- 		isInVehicle = false
		-- 		currentVehicle = 0
		-- 		currentSeat = 0
		-- 	end
		-- end
    end
end)

-- SetRadarZoom(11000)

-- 1000ms waits
CreateThread(function()

    while true do
        Wait(1000)

        -- Disable Bulletproof Helmets
        SetPedConfigFlag(_playerPed, 438, true)

        --- Female _playerPed Health Fix
        if GetEntityMaxHealth(_playerPed) ~= 200 then
            SetEntityMaxHealth(_playerPed, 200)
            SetEntityHealth(_playerPed, 200)
        end

        -- Action Aim Remove
		if IsPedUsingActionMode(_playerPed) then
			SetPedUsingActionMode(_playerPed, false, -1, 'DEFAULT_ACTION')
			SetPedUsingActionMode(_playerPed, -1, -1, 1)
		end

        -- Set Fire Extenguisher Unlimited.
        if weapon == `WEAPON_FIREEXTINGUISHER` then
            if IsPedShooting(_playerPed) then
                SetPedInfiniteAmmo(_playerPed, true, `WEAPON_FIREEXTINGUISHER`)
            end
        end
    end
end)

-- Camera --
RegisterCommand('resetcam', function ()
    SetFollowPedCamViewMode(1)
end, false)


-- Seat Shuffle
RegisterNetEvent('SeatShuffle', function()
	if IsPedInAnyVehicle(_playerPed, false) then
		disableShuffle = false
        SetPedConfigFlag(_playerPed, 184, false)
        Wait(3000)
        disableShuffle = true
	else
		CancelEvent()
	end
end)

RegisterCommand("shuff", function()
    TriggerEvent("SeatShuffle")
end, false)




-- Hud Components --

exports('addDisableHudComponents', function(hudComponents)
	local hudComponentsType = type(hudComponents)
	if hudComponentsType == 'number' then
		disableHudComponents[#disableHudComponents+1] = hudComponents
	elseif hudComponentsType == 'table' and table.type(hudComponents) == "array" then
		for i = 1, #hudComponents do
			disableHudComponents[#disableHudComponents+1] = hudComponents[i]
		end
	end
end)

exports('removeDisableHudComponents', function(hudComponents)
	local hudComponentsType = type(hudComponents)
	if hudComponentsType == 'number' then
		for i = 1, #disableHudComponents do
			if disableHudComponents[i] == hudComponents then
				table.remove(disableHudComponents, i)
				break
			end
		end
	elseif hudComponentsType == 'table' and table.type(hudComponents) == "array" then
		for i = 1, #disableHudComponents do
			for i2 = 1, #hudComponents do
				if disableHudComponents[i] == hudComponents[i2] then
					table.remove(disableHudComponents, i)
				end
			end
		end
	end
end)

exports('getDisableHudComponents', function() return disableHudComponents end)

exports('addDisableControls', function(controls)
	local controlsType = type(controls)
	if controlsType == 'number' then
		disableControls[#disableControls+1] = controls
	elseif controlsType == 'table' and table.type(controls) == "array" then
		for i = 1, #controls do
			disableControls[#disableControls+1] = controls[i]
		end
	end
end)

exports('removeDisableControls', function(controls)
	local controlsType = type(controls)
	if controlsType == 'number' then
		for i = 1, #disableControls do
			if disableControls[i] == controls then
				table.remove(disableControls, i)
				break
			end
		end
	elseif controlsType == 'table' and table.type(controls) == "array" then
		for i = 1, #disableControls do
			for i2 = 1, #controls do
				if disableControls[i] == controls[i2] then
					table.remove(disableControls, i)
				end
			end
		end
	end
end)

exports('getDisableControls', function() return disableControls end)

exports('setDisplayAmmo', function(bool) displayAmmo = bool end)

exports('getDisplayAmmo', function() return displayAmmo end)