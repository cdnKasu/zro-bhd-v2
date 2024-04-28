if not lib.checkDependency('ox_lib', '3.0.0', true) then return end

if not lib.checkDependency('ox_inventory', '2.28.4', true) then return end

lib.locale()

local _resourceName = GetCurrentResourceName()
local modulesToRequest = {"DebugPrint", "LoadModel", "LoadAnimDict"}
local library = exports['library']:LoadModule(modulesToRequest, false, function (errMsg)
    print("`library` encountered an issue while loading: "..errMsg)
end)

local fuelingCan = exports.ox_inventory:getCurrentWeapon()

AddEventHandler('ox_inventory:currentWeapon', function(currentWeapon)
	fuelingCan = currentWeapon?.name == 'WEAPON_PETROLCAN' and currentWeapon
end)

local bones = {
	'petrolcap',
	'petroltank',
	'petroltank_l',
	'hub_lr',
	'engine',
}

local function getVehiclePetrolCapBoneIndex(vehicle)
	for i = 1, #bones do
		local boneIndex = GetEntityBoneIndexByName(vehicle, bones[i])

		if boneIndex ~= -1 then
			-- print(boneIndex, bones[i])
			return boneIndex
		end
	end
end

local function setFuel(state, vehicle, fuel, replicate)
	if DoesEntityExist(vehicle) then
		if fuel < 0 then fuel = 0 end

		SetVehicleFuelLevel(vehicle, fuel)

		if not state.fuel then
			TriggerServerEvent('ox_fuel:createStatebag', NetworkGetNetworkIdFromEntity(vehicle), fuel)
		else
			state:set('fuel', fuel, replicate)
		end
	end
end

local isHoldingNozzle = false
local nozzleObj = nil
local noose = nil

local function GrabNozzle(hold, forced)
	if isHoldingNozzle or hold then
		isHoldingNozzle = false
		if not forced then
			TriggerServerEvent("InteractSound_SV:PlayOnSource", "putbacknozzle", 0.4)
			Wait(250)
		end
		DeleteObject(nozzleObj)
		return
	end
	library.LoadAnimDict("anim@am_hold_up@male")
	TaskPlayAnim(cache.ped, "anim@am_hold_up@male", "shoplift_high", 2.0, 8.0, -1, 50, 0, 0, 0, 0)
	TriggerServerEvent("InteractSound_SV:PlayOnSource", "pickupnozzle", 0.4)
	Wait(300)
	StopAnimTask(cache.ped, "anim@am_hold_up@male", "shoplift_high", 1.0)

	nozzleObj = CreateObject(`prop_cs_fuel_nozle`, 1.0, 1.0, 1.0, true, true, false)
	
	isHoldingNozzle = true

	local leftHandBone = GetPedBoneIndex(cache.ped, 18905)

	AttachEntityToEntity(nozzleObj, cache.ped, leftHandBone, 0.13, 0.04, 0.01, -42.0, -115.0, -63.42, 0, 1, 0, 1, 0, 1)

	local grabbedNozzleCoords = GetEntityCoords(cache.ped)

	SetTimeout(0, function()
		while isHoldingNozzle do
			local distFromPump = #(grabbedNozzleCoords - GetEntityCoords(cache.ped))

			if distFromPump > 12.5 then
				GrabNozzle(false, true)
				break
			end

			Wait(500)
		end
	end)
end

local function InsertNozzle()
	if not isHoldingNozzle then
		return false
	end


end exports("InsertNozzle", InsertNozzle)

local lastVehicle = cache.vehicle or GetPlayersLastVehicle()

lib.onCache('seat', function(seat)
	if cache.vehicle then
		lastVehicle = cache.vehicle
	end

	if not NetworkGetEntityIsNetworked(lastVehicle) then return end

	if seat == -1 then
		SetTimeout(0, function()
			local vehicle = cache.vehicle
			local multiplier = Config.classUsage[GetVehicleClass(vehicle)] or 1.0

			-- Vehicle doesn't use fuel
			if multiplier == 0.0 then return end

			local state = Entity(vehicle).state

			if not state.fuel then
				TriggerServerEvent('ox_fuel:createStatebag', NetworkGetNetworkIdFromEntity(vehicle), GetVehicleFuelLevel(vehicle))
				while not state.fuel do Wait(0) end
			end

			SetVehicleFuelLevel(vehicle, state.fuel)

			local fuelTick = 0

			while cache.seat == -1 do
				local fuel = tonumber(state.fuel)
				local newFuel = fuel or 0

				if fuel and type(fuel) == "number" and fuel > 0 then
					if GetIsVehicleEngineRunning(vehicle) then
						local usage = Config.rpmUsage[math.floor(GetVehicleCurrentRpm(vehicle) * 10) / 10]
						newFuel -= usage * multiplier
					end

					if GetVehiclePetrolTankHealth(vehicle) < 700 then
						newFuel -= math.random(10, 20) * 0.01
					end

					if fuel ~= newFuel then
						if fuelTick == 15 then
							fuelTick = 0
						end

						setFuel(state, vehicle, newFuel, fuelTick == 0)
						fuelTick += 1
					end
				end

				Wait(1000)
			end

			setFuel(state, vehicle, state.fuel, true)
		end)
	end
end)

local isFueling = false
local nearestPump

AddTextEntry('ox_fuel_station', locale('fuel_station_blip'))

local function createBlip(station)
	local blip = AddBlipForCoord(station.x, station.y, station.z)
	SetBlipSprite(blip, 361)
	SetBlipDisplay(blip, 4)
	SetBlipScale(blip, 0.8)
	SetBlipColour(blip, 6)
	SetBlipAsShortRange(blip, true)
	BeginTextCommandSetBlipName('ox_fuel_station')
	EndTextCommandSetBlipName(blip)

	return blip
end

CreateThread(function()
	local blip

	if Config.ox_target and Config.showBlips ~= 1 then return end

	while true do
		local playerCoords = GetEntityCoords(cache.ped)

		for station, pumps in pairs(stations) do
			local stationDistance = #(playerCoords - station)
			if stationDistance < 60 then
				if Config.showBlips == 1 and not blip then
					blip = createBlip(station)
				end

				if not Config.ox_target then
					repeat
						if stationDistance < 15 then
							local pumpDistance

							repeat
								playerCoords = GetEntityCoords(cache.ped)
								for i = 1, #pumps do
									local pump = pumps[i]
									pumpDistance = #(playerCoords - pump)

									if pumpDistance < 3 then
										nearestPump = pump

										while pumpDistance < 3 do
											if cache.vehicle then
												DisplayHelpTextThisFrame('fuelLeaveVehicleText', false)
											elseif not isFueling then
												local vehicleInRange = lastVehicle ~= 0 and #(GetEntityCoords(lastVehicle) - playerCoords) <= 3

												if vehicleInRange then
													DisplayHelpTextThisFrame('fuelHelpText', false)
												elseif Config.petrolCan.enabled then
													DisplayHelpTextThisFrame('petrolcanHelpText', false)
												end
											end

											pumpDistance = #(GetEntityCoords(cache.ped) - pump)
											Wait(0)
										end

										nearestPump = nil
									end
								end
								Wait(100)
							until pumpDistance > 15
							break
						end

						Wait(100)
						stationDistance = #(GetEntityCoords(cache.ped) - station)
					until stationDistance > 60
				end
			end
		end


		Wait(500)
		if blip then
			RemoveBlip(blip)
			blip = nil
		end
	end
end)

if Config.showBlips == 2 then
	for station in pairs(stations) do createBlip(station) end
end

local ox_inventory = exports.ox_inventory

---@return number
local function defaultMoneyCheck()
	return ox_inventory:Search('count', 'money')
end

local getMoneyAmount = defaultMoneyCheck

exports('setMoneyCheck', function(fn)
	getMoneyAmount = fn or defaultMoneyCheck
end)

-- fuelingMode = 1 - Pump
-- fuelingMode = 2 - Can
local function startFueling(vehicle, isPump)
	local Vehicle = Entity(vehicle).state
	local fuel = Vehicle.fuel or GetVehicleFuelLevel(vehicle)
	local duration = math.ceil((100 - fuel) / Config.refillValue) * Config.refillTick
	local price, moneyAmount
	local durability = 0

	if 100 - fuel < Config.refillValue then
		return lib.notify({type = 'error', description = locale('tank_full')})
	end

	if isPump then
		price = 0
		moneyAmount = getMoneyAmount()

		if Config.priceTick > moneyAmount then
			return lib.notify({
				type = 'error',
				description = locale('not_enough_money', Config.priceTick)
			})
		end
	elseif not fuelingCan then
		return lib.notify({type = 'error', description = locale('petrolcan_not_equipped')})
	elseif fuelingCan.metadata.ammo <= Config.durabilityTick then
		return lib.notify({
			type = 'error',
			description = locale('petrolcan_not_enough_fuel')
		})
	end

	isFueling = true

	local boneIndex = getVehiclePetrolCapBoneIndex(vehicle)
	local fuelcapPosition = boneIndex and GetWorldPositionOfEntityBone(vehicle, boneIndex)
	if not fuelcapPosition then
		fuelcapPosition = GetEntityCoords(vehicle)
	end

	TaskTurnPedToFaceCoord(cache.ped, fuelcapPosition.x, fuelcapPosition.y, fuelcapPosition.z, 1500)

	Wait(800)

	CreateThread(function()
		lib.progressCircle({
			duration = duration,
			useWhileDead = false,
			canCancel = true,
			disable = {
				move = true,
				car = true,
				combat = true,
			},
			anim = {
				dict = isPump and 'timetable@gardener@filling_can' or 'weapon@w_sp_jerrycan',
				clip = isPump and 'gar_ig_5_filling_can' or 'fire',
			},
		})

		isFueling = false
	end)

	while isFueling do
		if isPump then
			price += Config.priceTick

			if price + Config.priceTick >= moneyAmount then
				lib.cancelProgress()
			end

			if not isHoldingNozzle then
				lib.cancelProgress()
			end
		else
			durability += Config.durabilityTick

			if durability >= fuelingCan.metadata.ammo then
				lib.cancelProgress()
				durability = fuelingCan.metadata.ammo
				break
			end
		end

		fuel += Config.refillValue

		if fuel >= 100 then
			isFueling = false
			fuel = 100.0
		end

		Wait(Config.refillTick)
	end

	ClearPedTasks(cache.ped)

	if isPump then
		TriggerServerEvent('ox_fuel:pay', price, fuel, NetworkGetNetworkIdFromEntity(vehicle))
	else
		TriggerServerEvent('ox_fuel:updateFuelCan', durability, NetworkGetNetworkIdFromEntity(vehicle), fuel)
	end
end

local function getPetrolCan(pumpCoord, refuel)
	TaskTurnPedToFaceCoord(cache.ped, pumpCoord.x, pumpCoord.y, pumpCoord.z, Config.petrolCan.duration)
	Wait(500)

	if lib.progressCircle({
		duration = Config.petrolCan.duration,
		useWhileDead = false,
		canCancel = true,
		disable = {
			move = true,
			car = true,
			combat = true,
		},
		anim = {
			dict = 'timetable@gardener@filling_can',
			clip = 'gar_ig_5_filling_can',
			flags = 49,
		}
	}) then
		if refuel and ox_inventory:Search('count', 'WEAPON_PETROLCAN') then
			return TriggerServerEvent('ox_fuel:fuelCan', true, Config.petrolCan.refillPrice)
		end

		TriggerServerEvent('ox_fuel:fuelCan', false, Config.petrolCan.price)
	end

	ClearPedTasks(cache.ped)
end

-- Check Fuel Cap Position:
-- local boneIndex = getVehiclePetrolCapBoneIndex(vehicle)
-- local fuelcapPosition = boneIndex and GetWorldPositionOfEntityBone(vehicle, boneIndex)

-- if fuelcapPosition and #(playerCoords - fuelcapPosition) < 1.8 then
-- 	return startFueling(vehicle, false)
-- end

if Config.ox_target then
	if Config.petrolCan.enabled then
		exports.ox_target:addModel(Config.pumpModels, {
			{
				distance = 2,
				onSelect = function()
					if getMoneyAmount() >= Config.priceTick then
						GrabNozzle()
						-- startFueling(lastVehicle, 1)
					else
						lib.notify({type = 'error', description = locale('refuel_cannot_afford')})
					end
				end,
				icon = "fas fa-gas-pump",
				label = "Grab Nozzle",
				canInteract = function(entity)
					if isHoldingNozzle then
						return false
					end

					return true
				end
			},
			{
				distance = 2,
				onSelect = function()
					GrabNozzle()
				end,
				icon = "fas fa-gas-pump",
				label = "Return Nozzle",
				canInteract = function(entity)
					if (not isHoldingNozzle) or isFueling or cache.vehicle then
						return false
					end

					return true
				end
			},
			{
				distance = 2,
				onSelect = function(data)
					local petrolCan = Config.petrolCan.enabled and GetSelectedPedWeapon(cache.ped) == `WEAPON_PETROLCAN`
					local moneyAmount = getMoneyAmount()

					if moneyAmount < Config.petrolCan.price then
						return lib.notify({type = 'error', description = locale('petrolcan_cannot_afford')})
					end

					return getPetrolCan(data.coords, petrolCan)
				end,
				icon = "fas fa-faucet",
				label = locale('petrolcan_buy_or_refill'),
			},
		})

		exports.ox_target:addGlobalVehicle({
			{
				distance = 2,
				onSelect = function(data)
					if not isHoldingNozzle then
						return lib.notify({type = 'error', description = "You don't have the fuel nozzle!"})
					end

					startFueling(data.entity, true)
				end,
				icon = "fas fa-gas-pump",
				label = "Insert Nozzle",
				canInteract = function(entity)
					if isFueling or (not entity) then
						return false
					end
					
					return isHoldingNozzle
				end
			}
		})
	else
		exports.ox_target:addModel(Config.pumpModels, {
			{
				distance = 2,
				onSelect = function()
					if getMoneyAmount() >= Config.priceTick then
						if GetVehicleFuelLevel(lastVehicle) >= 100 then
							return lib.notify({type = 'error', description = locale('vehicle_full')})
						end
						GrabNozzle()
						-- startFueling(lastVehicle, 1)
					else
						lib.notify({type = 'error', description = locale('refuel_cannot_afford')})
					end
				end,
				icon = "fas fa-gas-pump",
				label = "Grab Nozzle",
				canInteract = function(entity)
					if isFueling or cache.vehicle then
						return false
					end

					return lastVehicle and #(GetEntityCoords(lastVehicle) - GetEntityCoords(cache.ped)) <= 3
				end
			},
		})
	end
	if Config.petrolCan.enabled then
		exports.ox_target:addGlobalVehicle({
			{
				distance = 2,
				onSelect = function(data)
					if not fuelingCan then
						return lib.notify({type = 'error', description = locale('petrolcan_not_equipped')})
					end

					if fuelingCan.metadata.ammo <= Config.durabilityTick then
						return lib.notify({
							type = 'error',
							description = locale('petrolcan_not_enough_fuel')
						})
					end

					startFueling(data.entity)
				end,
				icon = "fas fa-gas-pump",
				label = locale('start_fueling'),
				canInteract = function(entity)
					if isFueling or cache.vehicle or lib.progressActive() then
						return false
					end
					return fuelingCan and Config.petrolCan.enabled
				end
			}
		})
	end
end

local function GetFuel(veh)
	if veh and veh ~= 0 then
		local vehState = Entity(veh).state
		return vehState and (vehState.fuel or false)
	end
end exports("GetFuel", GetFuel)

RegisterNetEvent("library:client:loaded", function(s)
    library = exports['library']:LoadModule(modulesToRequest, false, function (errMsg)
        print("`library` encountered an issue while loading: "..errMsg)
    end)
end)

RegisterCommand("adminsetfuel", function (source, args)
	if not cache.vehicle then
		return lib.notify({type = 'error', description = "Not in a vehicle dumbass!"})
	end
	
	local newLevel = args[1] or 50
	local state = Entity(cache.vehicle).state

	setFuel(state, cache.vehicle, tonumber(newLevel), true)
end, false)