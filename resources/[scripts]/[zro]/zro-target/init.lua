function Load(name)
	local resourceName = GetCurrentResourceName()
	local chunk = LoadResourceFile(resourceName, ('data/%s.lua'):format(name))
	if chunk then
		local err
		chunk, err = load(chunk, ('@@%s/data/%s.lua'):format(resourceName, name), 't')
		if err then
			error(('\n^1 %s'):format(err), 0)
		end
		return chunk()
	end
end
-------------------
---  Variables  ---
-------------------

local Allowrefuel = false
local allowseating = false -- Default False, determining whether or not someone can seat people in the vehicle!


-------------------------------------------------------------------------------
-- Settings
-------------------------------------------------------------------------------

Config = {}

-- It's possible to interact with entities through walls so this should be low
Config.MaxDistance = 7.0

-- Enable debug options
Config.Debug = false

-- Supported values: true, false
Config.Standalone = false

-- Enable outlines around the entity you're looking at
Config.EnableOutline = false

-- Whether to have the target as a toggle or not
Config.Toggle = false

-- Draw a Sprite on the center of a PolyZone to hint where it's located
Config.DrawSprite = true

-- The default distance to draw the Sprite
Config.DrawDistance = 6.0

-- The color of the sprite in rgb, the first value is red, the second value is green, the third value is blue and the last value is alpha (opacity). Here is a link to a color picker to get these values: https://htmlcolorcodes.com/color-picker/
Config.DrawColor = {255, 255, 255, 155}

-- The color of the sprite in rgb when the PolyZone is targeted, the first value is red, the second value is green, the third value is blue and the last value is alpha (opacity). Here is a link to a color picker to get these values: https://htmlcolorcodes.com/color-picker/
Config.SuccessDrawColor = {128, 235, 128, 192}

-- The color of the outline in rgb, the first value is red, the second value is green, the third value is blue and the last value is alpha (opacity). Here is a link to a color picker to get these values: https://htmlcolorcodes.com/color-picker/
Config.OutlineColor = {255, 255, 255, 255}

-- Enable default options (Toggling vehicle doors)
Config.EnableDefaultOptions = true

-- Disable the target eye whilst being in a vehicle
Config.DisableInVehicle = false

-- Key to open the target eye, here you can find all the names: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
Config.OpenKey = 'LMENU' -- Left Alt

-- Control for key press detection on the context menu, it's the Right Mouse Button by default, controls are found here https://docs.fivem.net/docs/game-references/controls/
Config.MenuControlKey = 238

-------------------------------------------------------------------------------
-- Target Configs
-------------------------------------------------------------------------------

-- These are all empty for you to fill in, refer to the .md files for help in filling these in

Config.CircleZones = {

}

Config.BoxZones = {

}

Config.PolyZones = {

}

Config.TargetBones = {
	["trunk"] = {
        bones = {
            "boot"
        },
        options = {
            {
                type = "client", 
                event = "qb-trunk:client:GetIn", 
                icon = 'fas fa-circle',
                label = 'Get in trunk',
				interactionLabel = "Vehicle",
            },
            {
				type = "client",
				event = "zro-fuel:client:RefuelMenu",
				icon = "fas fa-gas-pump",
				label = "Insert Nozzle",
				interactionLabel = "Vehicle",
				canInteract = function() return Allowrefuel end
            },
        },
        distance = 3.0
    },
}

Config.TargetModels = {

}

Config.GlobalPedOptions = {

}

Config.GlobalVehicleOptions = {
    options = {
        {
            type = "client",
            event = "zro-flipcar",
            icon = "fas fa-chevron-circle-left",
            label = "Flip Vehicle",
			interactionLabel = "Vehicle",
            canInteract = function(Entity)
                return not IsVehicleOnAllWheels(Entity)
            end
        },
		{
			type = "client",
			event = "police:client:PutPlayerInVehicle",
			icon = "fas fa-car",
			label = "Seat in Vehicle",
			interactionLabel = "Vehicle",
			canInteract = function()
				return allowseating
			end
		},
        {
			type = "client",
			event = "police:client:SetPlayerOutVehicle",
			icon = "fas fa-car",
			label = "Unseat from Vehicle",
			interactionLabel = "Vehicle",
			canInteract = function()
				return allowseating
			end
		}
    },
    distance = 1.8,

}

Config.GlobalObjectOptions = {

}

Config.GlobalPlayerOptions = {

}

Config.Peds = {

}

-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------
local function JobCheck() return true end
local function GangCheck() return true end
local function ItemCheck() return true end
local function CitizenCheck() return true end

local function AllowRefuel(state) 
    if state then
        Allowrefuel = true
    else
        Allowrefuel = false
    end
end exports('AllowRefuel', AllowRefuel)

CreateThread(function()
	local state = GetResourceState('zro-core')
	if state ~= 'missing' then
		local timeout = 0
		while state ~= 'started' and timeout <= 100 do
			timeout += 1
			state = GetResourceState('zro-core')
			Wait(0)
		end
		Config.Standalone = false
	end
	if Config.Standalone then
		local firstSpawn = false
		local event = AddEventHandler('playerSpawned', function()
			SpawnPeds()
			firstSpawn = true
		end)
		-- Remove event after it has been triggered
		while true do
			if firstSpawn then
				RemoveEventHandler(event)
				break
			end
			Wait(1000)
		end
	else
		local QBCore = exports['zro-core']:GetCoreObject()
		local PlayerData = QBCore.Functions.GetPlayerData()

		ItemCheck = function(item_id)
			local hasItem = exports.ox_inventory:Search('slots', item_id)
			local count = 0
			
			for _, v in pairs(hasItem) do
				-- print(v.slot..' contains '..v.count..' water '..json.encode(v.metadata))
				count = count + v.count
				if count > 0 then
					break
				end
			end

			if count > 0 then
				return true
			else
				return false
			end
		end
		JobCheck = function(job)
			if type(job) == 'table' then
				job = job[PlayerData.job.name]
				if job and PlayerData.job.grade.level >= job then
					return true
				end
			elseif job == 'all' or job == PlayerData.job.name then
				return true
			end
			return false
		end

		GangCheck = function(gang)
			if type(gang) == 'table' then
				gang = gang[PlayerData.gang.name]
				if gang and PlayerData.gang.grade.level >= gang then
					return true
				end
			elseif gang == 'all' or gang == PlayerData.gang.name then
				return true
			end
			return false
		end

		CitizenCheck = function(citizenid)
			return citizenid == PlayerData.citizenid or citizenid[PlayerData.citizenid]
		end

		RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
			PlayerData = QBCore.Functions.GetPlayerData()
			SpawnPeds()
		end)

		RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
			PlayerData = {}
			DeletePeds()
		end)

		RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
			PlayerData.job = JobInfo
		end)

		RegisterNetEvent('QBCore:Client:OnGangUpdate', function(GangInfo)
			PlayerData.gang = GangInfo
		end)

		RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
			PlayerData = val
		end)
	end
end)

function CheckOptions(data, entity, distance)
	if distance and data.distance and distance > data.distance then return false end
	if data.job and not JobCheck(data.job) then return false end
	if data.gang and not GangCheck(data.gang) then return false end
	if data.item and not ItemCheck(data.item) then return false end
	if data.citizenid and not CitizenCheck(data.citizenid) then return false end
	if data.canInteract and not data.canInteract(entity, distance, data) then return false end
	return true
end

local QBCore = exports['zro-core']:GetCoreObject()

CreateThread(function()
	while true do
		Wait(1000) -- 1000ms wait to reduce usage. This thread is used to maintain variables that will allow for targeting options on the vehicle, to prevent bugs with the target eye when doing target entities!
		local playerped = PlayerPedId()
        local playercoords = GetEntityCoords(playerped)
        local carmodel = QBCore.Functions.GetClosestVehicle()
        local carcoords = GetEntityCoords(carmodel)
        local cardist = #(playercoords - carcoords)
		local coords = GetEntityCoords(PlayerPedId())
		local closestPlayer, distance = QBCore.Functions.GetClosestPlayer(coords)
		-- print(closestPlayer, distance) Debug Print for distance
        if closestPlayer ~= -1 and distance < 2.5 then
            allowseating = true
        else
            allowseating = false
        end
	end
end)