local QBCore = exports['zro-core']:GetCoreObject()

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



---- Debug Tool ----
local debugmode = false

RegisterCommand('debugmode', function()
    if debugmode then
        debugmode = false
        print('^6Debug mode has been^7 ^2disabled!')
    else
        debugmode = true
        print('^6Debug mode has been^7 ^2enabled!')
        -- ^2 = Green
        -- ^5 = Blue
        -- ^6 = Purple
        -- ^7 = Default ? Reset
    end
end, false)

RegisterNetEvent('zro-debug:print', function(resourcename, message)
    if debugmode then
       print("^2"..resourcename.."^7 ^6is requesting to print:^7 ^5" ..message) 
    end
end)

RegisterCommand('debugPrintTest', function ()
    local resourcename = GetCurrentResourceName()
    TriggerEvent('zro-debug:print', resourcename, "This is a test debug print for the client!")
end, false)

AddEventHandler('pefcl:open:atm', function ()
    local playerPed = PlayerPedId()
    RequestAnimDict('amb@prop_human_atm@male@enter')
    while not HasAnimDictLoaded('amb@prop_human_atm@male@enter') do
        Wait(0)
    end
    TaskPlayAnim(playerPed, 'amb@prop_human_atm@male@enter', "enter", 1.0,-1.0, 3000, 1, 1, true, true, true)
end)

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
local function IsDriver()
    local ped = PlayerPedId()
    return GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) == ped
end

---comment
---@param speed integer "Value from GetEntitySpeed() function"
---@return integer "Returned in MPH format."

local function TransformToMph(speed) 
    return math.floor(speed * 2.2369 + 0.5) 
end

local limiting = false

local function SpeedLimiter()
    local ped = PlayerPedId()
    local Vehicle = GetVehiclePedIsIn(ped, false)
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
                    if not IsDriver() then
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
    local veh = GetVehiclePedIsIn(PlayerPedId())
    local vehClass = GetVehicleClass(veh)
    if IsDriver() then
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
    local ped = PlayerPedId()
    local inside = IsPedInAnyVehicle(ped, true)
    if inside then
        QBCore.Functions.Notify('You cannot flip the car from inside!', 'error', 7500)
    else
        local pedcoords = GetEntityCoords(ped)
        VehicleData = QBCore.Functions.GetClosestVehicle()
        local dist = #(pedcoords - GetEntityCoords(VehicleData))
        local cancelled = false
        local flipping = false
        if dist <= 2.5 then
            RequestAnimDict('missfinale_c2ig_11')
            while not HasAnimDictLoaded("missfinale_c2ig_11") do
                Wait(10)
            end
            TaskPlayAnim(ped, 'missfinale_c2ig_11', 'pushcar_offcliff_m', 2.0, -8.0, -1, 35, 0, 0, 0, 0)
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
                    StopAnimTask(ped, "missfinale_c2ig_11", "pushcar_offcliff_m", 3.0, 3.0, -1, 2, 0, 0, 0, 0)
                end
            end,     
            function() -- Cancel
                QBCore.Functions.Notify('Cancelled.', "error")
                StopAnimTask(ped, "missfinale_c2ig_11", "pushcar_offcliff_m", 3.0, 3.0, -1, 2, 0, 0, 0, 0)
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
    SetPedSuffersCriticalHits(PlayerPedId(), false)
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
    local function GetPedVehicleSeat(ped)
        local vehicle = GetVehiclePedIsIn(ped, false)
        for i=-2,GetVehicleMaxNumberOfPassengers(vehicle) do
            if(GetPedInVehicleSeat(vehicle, i) == ped) then return i end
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
        local ped = PlayerPedId()
        local plyId = PlayerId()
        local vehPedIsIn = GetVehiclePedIsIn(ped, false)
        local vehPedWasIn = GetVehiclePedIsIn(ped, true)
        local vehModel = GetEntityModel(vehPedIsIn)
        -- Weapons

        -- Stop Weapon Attacks If You Are Holding a weapon.
        local weapon = GetSelectedPedWeapon(ped)
		if weapon ~= GetHashKey("WEAPON_UNARMED") then
			if IsPedArmed(ped, 6) then
				DisableControlAction(1, 140, true)
				DisableControlAction(1, 141, true)
				DisableControlAction(1, 142, true)
			end
		end

        -- Stun Gun Length
		if IsPedBeingStunned(ped, 0) then
			SetPedMinGroundTimeForStungun(ped, math.random(4000, 7000))
		end

        if IsPedInAnyVehicle(ped, false) and disableShuffle then
            if GetPedInVehicleSeat(vehPedIsIn, 0) == ped then
                if GetIsTaskActive(ped, 165) then
                    SetPedIntoVehicle(ped, vehPedIsIn, 0)
                    SetPedConfigFlag(ped, 184, true)
                end
            end
        end

        -- Vehicles ---

        -- Leave Vehicle Running --
        if IsPedInAnyVehicle(ped, false) and IsControlPressed(2, 75) and GetIsVehicleEngineRunning(vehPedWasIn) and not IsEntityDead(ped) then
            TaskLeaveVehicle(ped, vehPedIsIn, 0)
            Wait(500)
            SetVehicleEngineOn(vehPedIsIn, true, true, false)
        end

        --- Vehicle Control In Air
        if DoesEntityExist(vehPedIsIn) and not IsEntityDead(vehPedIsIn) then
            -- If it's not a boat, plane or helicopter, and the vehilce is off the ground with ALL wheels, then block steering/leaning left/right/up/down.
            if not IsThisModelABoat(vehModel) and not IsThisModelAHeli(vehModel) and not IsThisModelAPlane(vehModel) and IsEntityInAir(vehPedIsIn) then
                local vehclass = GetVehicleClass(vehPedIsIn)
                if vehclass ~= '8' or vehclass ~= '13' then
                    DisableControlAction(0, 59) -- leaning left/right
                    DisableControlAction(0, 60) -- leaning up/down
                end
            end
        end

        -- Disable vehicle roll
        local roll = GetEntityRoll(vehPedIsIn)
        if (roll > 75.0 or roll < -75.0) and GetEntitySpeed(vehPedIsIn) < 2 then
            DisableControlAction(2,59,true) -- Disable left/right
            DisableControlAction(2,60,true) -- Disable up/down
        end

        -- Remove Motorcycle Helmet on Bike Entry
        SetPedConfigFlag(ped, 35, false)

        -- Disable vehicle turning on when pressing W while the car is off.
        local engineRunning = GetIsVehicleEngineRunning(vehPedIsIn)
        if IsPedInVehicle(ped, vehPedIsIn, false) then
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
                local isBike = IsPedOnAnyBike(ped) or IsThisModelAQuadbike(vehModel)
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

        if IsPedShooting(ped) and shot == false and GetFollowPedCamViewMode() ~= 4 then
            check2 = true
            shot = true
            SetFollowVehicleCamViewMode(4)
        end

        if IsPedShooting(ped) and shot == true and GetFollowPedCamViewMode() == 4 then
            count = 0
        end

        if not IsPedShooting(ped) and shot == true then
            count = count + 1
        end

        if not IsPedShooting(ped) and shot == true then
            if not IsPedShooting(ped) and shot == true and count > 20 then
                if check2 == true then
                    check2 = false
                    shot = false
                    SetFollowVehicleCamViewMode(1)
                end
            end
        end

        -- Remove Last View Mode From Vehicle Camera
        local VehicleCurrentCamViewMode = GetFollowVehicleCamViewMode(ped)

        if VehicleCurrentCamViewMode == 2 then
            TriggerEvent('zro-debug:print', GetCurrentResourceName(), 'Current Vehicle Cam View mode: '..VehicleCurrentCamViewMode..'. Setting to first person!')
            SetFollowVehicleCamViewMode(4)
        end

        -- End Vehicles --


        -- Remove Last View Mode From Player Camera
        local CurrentCamViewMode = GetFollowPedCamViewMode(ped)
        if CurrentCamViewMode == 2 then
            TriggerEvent('zro-debug:print', GetCurrentResourceName(), 'Current Player Cam View mode: '..CurrentCamViewMode..'. Setting to first person!')
            SetFollowPedCamViewMode(4)
        end

        -- if IsPedOnFoot(ped) then 
        --     SetRadarZoom(1100)
        -- elseif IsPedInAnyVehicle(ped, true) then
        --     SetRadarZoom(1100)
        -- end

        if IsControlJustReleased(0, 22) then
            if IsPedJumping(ped) or IsPedClimbing(ped) then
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

		DisplayAmmoThisFrame(displayAmmo)

        -- Density
        SetParkedVehicleDensityMultiplierThisFrame(density['parked'])
		SetVehicleDensityMultiplierThisFrame(density['vehicle'])
		SetRandomVehicleDensityMultiplierThisFrame(density['multiplier'])
		SetPedDensityMultiplierThisFrame(density['peds'])
		SetScenarioPedDensityMultiplierThisFrame(density['scenario'], density['scenario']) -- Walking NPC Density



        -- Base Events

        -- Death Base Events --

        if NetworkIsPlayerActive(plyId) then
            if IsPedFatallyInjured(ped) and not isDead then
                isDead = true
                if not diedAt then
                	diedAt = GetGameTimer()
                end

                local killer, killerweapon = NetworkGetEntityKillerOfPlayer(plyId)
				local killerentitytype = GetEntityType(killer)
				local killertype = -1
				local killerinvehicle = false
				local killervehiclename = ''
                local killervehicleseat = 0
				if killerentitytype == 1 then
					killertype = GetPedType(killer)
					if IsPedInAnyVehicle(killer, false) == 1 then
						killerinvehicle = true
						killervehiclename = GetDisplayNameFromVehicleModel(GetEntityModel(GetVehiclePedIsUsing(killer)))
                        killervehicleseat = GetPedVehicleSeat(killer)
					else killerinvehicle = false
					end
				end

				local killerid = GetPlayerByEntityID(killer)
				if killer ~= ped and killerid ~= nil and NetworkIsPlayerActive(killerid) then
                    killerid = GetPlayerServerId(killerid)
				else
                    killerid = -1
				end

                if killer == ped or killer == -1 then
                    TriggerEvent('baseevents:onPlayerDied', killertype, { table.unpack(GetEntityCoords(ped)) })
                    TriggerServerEvent('baseevents:onPlayerDied', killertype, { table.unpack(GetEntityCoords(ped)) })
                    hasBeenDead = true
                else
                    TriggerEvent('baseevents:onPlayerKilled', killerid, {killertype=killertype, weaponhash = killerweapon, killerinveh=killerinvehicle, killervehseat=killervehicleseat, killervehname=killervehiclename, killerpos={table.unpack(GetEntityCoords(ped))}})
                    TriggerServerEvent('baseevents:onPlayerKilled', killerid, {killertype=killertype, weaponhash = killerweapon, killerinveh=killerinvehicle, killervehseat=killervehicleseat, killervehname=killervehiclename, killerpos={table.unpack(GetEntityCoords(ped))}})
                    hasBeenDead = true
                end
            elseif not IsPedFatallyInjured(ped) then
                isDead = false
                diedAt = nil
            end

            -- check if the player has to respawn in order to trigger an event
            if not hasBeenDead and diedAt ~= nil and diedAt > 0 then
                TriggerEvent('baseevents:onPlayerWasted', { table.unpack(GetEntityCoords(ped)) })
                TriggerServerEvent('baseevents:onPlayerWasted', { table.unpack(GetEntityCoords(ped)) })

                hasBeenDead = true
            elseif hasBeenDead and diedAt ~= nil and diedAt <= 0 then
                hasBeenDead = false
            end
        end

        -- Vehicle Base Events ---
        if not isInVehicle and not IsPlayerDead(PlayerId()) then
			if DoesEntityExist(GetVehiclePedIsTryingToEnter(ped)) and not isEnteringVehicle then
				-- trying to enter a vehicle!
				local vehicle = GetVehiclePedIsTryingToEnter(ped)
				local seat = GetSeatPedIsTryingToEnter(ped)
				local netId = VehToNet(vehicle)
				isEnteringVehicle = true
				TriggerServerEvent('baseevents:enteringVehicle', vehicle, seat, GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)), netId)
			elseif not DoesEntityExist(GetVehiclePedIsTryingToEnter(ped)) and not IsPedInAnyVehicle(ped, true) and isEnteringVehicle then
				-- vehicle entering aborted
				TriggerServerEvent('baseevents:enteringAborted')
				isEnteringVehicle = false
			elseif IsPedInAnyVehicle(ped, false) then
				-- suddenly appeared in a vehicle, possible teleport
				isEnteringVehicle = false
				isInVehicle = true
				currentVehicle = GetVehiclePedIsUsing(ped)
				currentSeat = GetPedVehicleSeat(ped)
				local model = GetEntityModel(currentVehicle)
				local name = GetDisplayNameFromVehicleModel()
				local netId = VehToNet(currentVehicle)
				TriggerServerEvent('baseevents:enteredVehicle', currentVehicle, currentSeat, GetDisplayNameFromVehicleModel(GetEntityModel(currentVehicle)), netId)
			end
		elseif isInVehicle then
			if not IsPedInAnyVehicle(ped, false) or IsPlayerDead(PlayerId()) then
				-- bye, vehicle
				local model = GetEntityModel(currentVehicle)
				local name = GetDisplayNameFromVehicleModel()
				local netId = VehToNet(currentVehicle)
				TriggerServerEvent('baseevents:leftVehicle', currentVehicle, currentSeat, GetDisplayNameFromVehicleModel(GetEntityModel(currentVehicle)), netId)
				isInVehicle = false
				currentVehicle = 0
				currentSeat = 0
			end
		end
    end
end)

-- SetRadarZoom(11000)

-- 1000ms waits
CreateThread(function()

    while true do
        Wait(1000)
        local ped = PlayerPedId()

        -- Store Ped in State Bag
        LocalPlayer.state.ped = ped

        -- Disable Bulletproof Helmets
        SetPedConfigFlag(ped, 438, true)

        --- Female Ped Health Fix
        if GetEntityMaxHealth(ped) ~= 200 then 
            SetEntityMaxHealth(ped, 200)
            SetEntityHealth(ped, 200)
        end
        -- Action Aim Remove
		if IsPedUsingActionMode(ped) then
			SetPedUsingActionMode(ped, false, -1, 'DEFAULT_ACTION')
			SetPedUsingActionMode(ped, -1, -1, 1)
		end

        -- Set Fire Extenguisher Unlimited.
        if weapon == GetHashKey("WEAPON_FIREEXTINGUISHER")then
            if IsPedShooting(ped) then
                SetPedInfiniteAmmo(ped, true, GetHashKey("WEAPON_FIREEXTINGUISHER"))
            end
        end

        -- Removed for now to find a better solution to vehicle keys:

        local isInVeh = IsPedInAnyVehicle(ped, false)
        local veh

        if isInVeh then
            veh = GetVehiclePedIsIn(ped, false)
        end

        -- Store Vehicle Ped is in, in a State Bag
        if veh then
            LocalPlayer.state.vehicle = {veh = veh, net = NetworkGetNetworkIdFromEntity(veh)}
        else
            LocalPlayer.state.vehicle = nil
        end

        -- if isInVeh and veh and not HasKeys(GetVehicleNumberPlateText(veh)) then
        --     -- BringVehicleToHalt(
        --     --     veh --[[ Vehicle ]], 
        --     --     25.0 --[[ number ]], 
        --     --     5000 --[[ integer ]], 
        --     --     false --[[ boolean ]]
        --     -- )
        --     print("stopping vehicle")
        --     SetVehicleEngineOn(veh, false, true, false)
        -- end
    end
end)

-- Camera --
RegisterCommand('resetcam', function ()
    SetFollowPedCamViewMode(1)
end, false)


-- Seat Shuffle
RegisterNetEvent('SeatShuffle', function()
    local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped, false) then
		disableShuffle = false
        SetPedConfigFlag(ped, 184, false)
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