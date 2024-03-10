local QBCore = exports['zro-core']:GetCoreObject()
return {
	['testburger'] = {
		label = 'Test Burger',
		weight = 220,
		degrade = 1,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			export = 'ox_inventory_examples.testburger'
		},
		server = {
			export = 'ox_inventory_examples.testburger',
			test = 'what an amazingly delicious burger, amirite?'
		},
		buttons = {
			{
				label = 'Lick it',
				action = function(slot)
					print('You licked the burger')
				end
			},
			{
				label = 'Squeeze it',
				action = function(slot)
					print('You squeezed the burger :(')
				end
			},
			{
				label = 'What do you call a vegan burger?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('A misteak.')
				end
			},
			{
				label = 'What do frogs like to eat with their hamburgers?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('French flies.')
				end
			},
			{
				label = 'Why were the burger and fries running?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('Because they\'re fast food.')
				end
			}
		},
		consume = 0.3
	},

	['bandage'] = {
		label = 'Bandage',
		weight = 115,
		client = {
			anim = { dict = 'missheistdockssetup1clipboard@idle_a', clip = 'idle_a', flag = 49 },
			prop = { model = `prop_rolled_sock_02`, pos = vec3(-0.14, -0.14, -0.08), rot = vec3(-50.0, -50.0, 0.0) },
			disable = { move = true, car = true, combat = true },
			usetime = 2500,
		}
	},

	['black_money'] = {
		label = 'Dirty Money',
	},

	['burger'] = {
		label = 'Burger',
		weight = 220,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'You ate a delicious burger'
		},
	},

	['cola'] = {
		label = 'eCola',
		weight = 350,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'You quenched your thirst with cola'
		}
	},

	['parachute'] = {
		label = 'Parachute',
		weight = 8000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 1500
		}
	},

	['garbage'] = {
		label = 'Garbage',
	},

	['paperbag'] = {
		label = 'Paper Bag',
		weight = 1,
		stack = false,
		close = false,
		consume = 0
	},

	['identification'] = {
		label = 'Identification',
	},

	['panties'] = {
		label = 'Knickers',
		weight = 10,
		consume = 0,
		client = {
			status = { thirst = -100000, stress = -25000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
			usetime = 2500,
		}
	},

	['lockpick'] = {
		label = 'Lockpick',
		weight = 160,
		description = "Something a lawyer would use to get into locks.",
		degrade = (60*24) * 30,
		client = {
			event = "zro-items:client:lockpickused"
		},
	},

	['phone'] = {
		label = 'Phone',
		weight = 190,
		stack = false,
		consume = 0,
		client = {
			add = function(total)
				if total > 0 then
					pcall(function() return exports.npwd:setPhoneDisabled(false) end)
				end
			end,

			remove = function(total)
				if total < 1 then
					pcall(function() return exports.npwd:setPhoneDisabled(true) end)
				end
			end
		}
	},

	['money'] = {
		label = 'Money',
	},

	['mustard'] = {
		label = 'Mustard',
		weight = 500,
		client = {
			status = { hunger = 25000, thirst = 25000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_mustard`, pos = vec3(0.01, 0.0, -0.07), rot = vec3(1.0, 1.0, -1.5) },
			usetime = 2500,
			notification = 'You.. drank mustard'
		}
	},

	['water'] = {
		label = 'Water',
		weight = 500,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 2500,
			cancel = true,
			notification = 'You drank some refreshing water'
		}
	},

	['radio'] = {
		label = 'Radio',
		weight = 1000,
		stack = false,
		allowArmed = true
	},

	['armour'] = {
		label = 'Bulletproof Vest',
		weight = 3000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 3500
		}
	},

	['clothing'] = {
		label = 'Clothing',
		consume = 0,
	},

	['mastercard'] = {
		label = 'Mastercard',
		stack = false,
		weight = 10,
	},

	['scrapmetal'] = {
		label = 'Scrap Metal',
		weight = 80,
	},

	-- Fishing Items --
	['fishing_rod'] = {
		label = 'Fishing Rod',
		stack = true,
		weight = 500,
		description = "A fishing rod, made to catch fish believe it or not.",
		client = {
			export = 'zro-jobs.fishing_rod_used'
		},
		buttons = {
			{
				label = 'Attach Bait',
				action = function(slot)
					local itemInfo = exports.ox_inventory:GetPlayerItems()[slot]

					if itemInfo then
						local itemMeta = itemInfo.metadata
						if itemMeta then
							if itemMeta.baitType ~= "No Bait Attached." then
								QBCore.Functions.Notify("There is already bait attached to this rod!", 'error', 7500)
							else
								-- Check different baits the player currently has.
								TriggerEvent('zro-jobs:client:fishing:displaybaits', slot)
							end
							-- QBCore.Functions.Notify("There is no bait attached to this rod!", 'error', 7500)
						else
							print("Item doesn't have metadata!")
						end
					else
						QBCore.Functions.Notify('Error!', 'error', 7500)
					end
				end,
			},
			{
				label = 'Remove Bait',
				action = function(slot)
					local itemInfo = exports.ox_inventory:GetPlayerItems()[slot]

					if itemInfo then
						local itemMeta = itemInfo.metadata
						print(json.encode(itemMeta))
						if itemMeta then
							if not itemMeta.baitType or itemMeta.baitType == "No Bait Attached." then
								QBCore.Functions.Notify("There is no bait attached to this rod!", 'error', 7500)
							else
								-- Remove Bait Currently On Rod.
								exports.ox_inventory:closeInventory()
								Wait(50)
								TriggerServerEvent('zro-jobs:server:fishing:removeBait', itemInfo, slot, itemMeta.baitType)
							end
						else
							print("Error: Item Metadata is invalid!")
						end
					else
						QBCore.Functions.Notify('Error!', 'error', 7500)
					end
				end,
			},
		},
		degrade = (60*24)*30, -- 1 Month
		allowArmed = false,
	},

	['deep_sea_fishing_rod'] = {
		label = 'Deep Sea Fishing Rod',
		stack = false,
		weight = 750,
		description = "A fishing rod, made to catch fish, but deeper in the ocean.",
		degrade = (60*24)*7, -- 1 Week
	},

	['fish_bluegill'] = {
		label = 'Bluegill',
		stack = false,
		weight = 1000,
		description = "A small, colorful freshwater fish known for its distinctive blue markings.",
		degrade = (60*24)*2 -- 2 Days
	},
	
	['fish_carp'] = {
		label = 'Carp',
		stack = false,
		weight = 0,
		description = "A large, hardy fish found in freshwater bodies, often considered a common species.",
		degrade = (60*24)*2, -- 2 Days
		buttons = {
			{
				label = 'Test',
				action = function(slot)
					local itemInfo = exports.ox_inventory:GetPlayerItems()[slot]

					if itemInfo then
						local itemMeta = itemInfo.metadata
						if itemMeta then
							print(json.encode(itemMeta))
						else
							print("Item doesn't have metadata!")
						end
					else
						QBCore.Functions.Notify('Error!', 'error', 7500)
					end
				end,
			},
		},
	},
	
	['fish_steelhead_trout'] = {
		label = 'Steelhead Trout',
		stack = false,
		weight = 0,
		description = "An anadromous trout species, known for its migratory behavior between freshwater and saltwater.",
		degrade = (60*24)*2, -- 2 Days
	},
	
	['fish_lake_trout'] = {
		label = 'Lake Trout',
		stack = false,
		weight = 0,
		description = "A predatory freshwater trout inhabiting cold lakes, recognized for its large size.",
		degrade = (60*24)*2, -- 2 Days
	},
	
	['fish_rainbow_trout'] = {
		label = 'Rainbow Trout',
		stack = false,
		weight = 0,
		description = "A colorful trout species prized by anglers for its vibrant appearance and taste.",
		degrade = (60*24)*2, -- 2 Days
	},
	
	['fish_largemouth_bass'] = {
		label = 'Largemouth Bass',
		stack = false,
		weight = 0,
		description = "A popular freshwater game fish characterized by its large mouth and strong fighting behavior.",
		degrade = (60*24)*2, -- 2 Days
	},

	['fire_craw_bait'] = {
		label = 'Fire Craw Bait',
		stack = true,
		weight = 50,
		description = "Premium hand-tied silicone bait.",
	},

	['black_blue_bait'] = {
		label = 'Black Blue Bait',
		stack = true,
		weight = 50,
		description = "Premium hand-tied silicone bait.",
	},

	-- End Fishing --

	['cooler'] = {
		label = 'Cooler',
		description = "Keep various foods and beverages warm, because this has no ice.",
		weight = 500,
		stack = false,
		close = false,
	},

	['goldpan'] = {
		label = 'Goldpan',
		description = "A goldpan, aka the grinder bowl.",
		weight = 500,
		stack = false,
		close = true,
	},

	['rental_papers'] = {
		label = 'Rental Papers',
		description = "Rental Papers, issued by Cedar Rentals.",
		weight = 250,
		stack = false,
		close = true,
		consume = 0,
		server = {
			export = "zro-smallresources.rentalpapers:givekeys"
		},
	},

	['trowel'] = {
		label = 'Trowel',
		description = "Wow. A shovel.",
		weight = 250,
		stack = false,
		close = true,
		client = {
			export = 'ox_inventory.dirt_trowel_used'
		},
	},

	['dirt'] = {
		label = 'Dirt',
		description = "Who doesn't love loose dirt in their pockets?",
		weight = 250,
		stack = true,
		close = true,
	},

	['deer_bait_bag'] = {
		label = 'Deer Bait (Corn)',
		stack = false,
		weight = 5000,
		description = "Just the smell of this bait will attract many of deer wherever placed.",
		degrade = (60*24)*3, -- 3 Days
		client = {
			export = 'zro-jobs.hunting_use_deer_corn_bait'
		},
	},
}