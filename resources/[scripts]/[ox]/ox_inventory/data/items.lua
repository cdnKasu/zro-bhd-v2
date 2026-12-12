return {
	['testburger'] = {
		label = 'Test Burger',
		weight = 220,
		degrade = 60,
		client = {
			image = 'burger_chicken.png',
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

	['sprunk'] = {
		label = 'Sprunk',
		weight = 350,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'You quenched your thirst with a sprunk'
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
		client = {
			image = 'card_id.png'
		}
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
		label = 'Fleeca Card',
		stack = false,
		weight = 10,
		client = {
			image = 'card_bank.png'
		}
	},

	['scrapmetal'] = {
		label = 'Scrap Metal',
		weight = 80,
	},
    ["shield"] = {
        label = "Police shield",
        weight = 8000,
        stack = false,
        consume = 0,
        client = {
            export = "ND_Police.useShield",
            add = function(total)
                if total > 0 then
                        pcall(function() return exports["ND_Police"]:hasShield(true) end)
                    end
                end,
            remove = function(total)
                if total < 1 then
                    pcall(function() return exports["ND_Police"]:hasShield(false) end)
                end
            end
        }
    },
    ["spikestrip"] = {
        label = "Spikestrip",
        weight = 500,
        client = {
            export = "ND_Police.deploySpikestrip"
        }
    },
    ["cuffs"] = {
        label = "Handcuffs",
        weight = 150,
        client = {
            export = "ND_Police.cuff"
        }
    },
    ["zipties"] = {
        label = "Zipties",
        weight = 10,
        client = {
            image = "ziptie.png",
            export = "ND_Police.ziptie"
        }
    },
    ["tools"] = {
	label = "Tools",
        description = "Can be used to hotwire vehicles.",
	weight = 800,
	consume = 1,
        stack = true,
        close = true,
		client = {
            event = "ND_Police:unziptie"
		}
	},
	["nitrous"] = {
		label = "Nitrous",
			description = "Blake's fucking dream.",
			weight = 8000,
			consume = 1,
			stack = false,
			close = true,
			-- client = {
			-- 	event = "ND_Police:unziptie"
			-- }
		},
    ["handcuffkey"] = {
        label = "Handcuff key",
        weight = 10,
        client = {
            export = "ND_Police.uncuff"
        }
    },
    ["casing"] = {
        label = "Bullet Casing"
    },
    ["projectile"] = {
        label = "Projectile"
    },
	['carkey'] = {
		label = 'Car Keys',
		weight = 20,
		stack = false,
		close = true,
		description = 'Keys to a vehicle.',
		client = {
			image = 'carkey.png',
			export = 'zro-keys.carkey'
		}
	},
	
	['lockpick'] = {
		label = 'Lockpick',
		weight = 160,
		decay = true,
		consume = 0,
		client = {
			export = 'zro-keys.lockpick'
		}
	},

	['advancedlockpick'] = {
		label = 'Advanced Lockpick',
		weight = 200,
		consume = 0,
		description = 'Less likely to break than a regular lockpick.',
		client = {
			image = 'advlockpick.png',
			export = 'zro-keys.advancedlockpick'
		}
	},
	
	['hotwire'] = {
		label = 'Cutter',
		weight = 160,
		consume = 0,
		client = {
			export = 'zro-keys.hotwire'
		}
	},
	
	['fakeplate'] = {
		label = 'Fake Plate',
		consume = 0,
		server = {
			export = 'mVehicle.fakeplate'
		}
	},

	['filled_evidence_bag'] = {
		consume = 0.0,
		label = 'Collected Evidence',
		weight = 0,
		stack = false,
		description = 'This is police evidence.',
		server = {export = 'r14-evidence.filled_evidence_bag'},
	},


	['empty_evidence_bag'] = {
		consume = 0.0,
		label = 'Empty Evidence Bag',
		weight = 0,
		stack = true,
		description = 'This is an evidence bag.',
	},

	['nikon'] = {
		consume = 0.0,
		label = 'Nikoff G600',
		weight = 500,
		stack = false,
		description = 'Caught in 4k',
		server = {export = 'r14-evidence.nikon'},
	},

	['sdcard'] = {
		consume = 0.0,
		label = 'SD Card',
		weight = 100,
		stack = false,
		description = 'People still use these??',
		server = {export = 'r14-evidence.sdcard'},
	},

	['gsrtestkit'] = {
		consume = 0.0,
		label = 'GSR Field Test Kit',
		weight = 100,
		stack = true,
		close = true,
		description = "A field GSR test kit containing several test strips",
		server = {export = 'r14-evidence.gsrtestkit'},
	},

	['dnatestkit'] = {
		consume = 0.0,
		label = 'DNA Field Swab Kit',
		weight = 100,
		stack = true,
		close = true,
		description = "A field DNA swab kit containing several vials and swabs",
		server = {export = 'r14-evidence.dnatestkit'},
	},


	['drugtestkit'] = {
		consume = 0.0,
		label = 'DNA Field Swab Kit',
		weight = 100,
		stack = true,
		description = 'A multipanel oral drug test kit like the one your lame dad or boss buys... but for cops.',
		server = {export = 'r14-evidence.drugtestkit'},
	},

	['breathalyzer'] = {
		consume = 0.0,
		label = 'Breathalyzer',
		weight = 200,
		stack = true,
		close = true,
		description = "A vintage 2000's WiWang breathalyzer engraved Property of LSPD",
		server = {export = 'r14-evidence.breathalyzer'},
	},

	['fingerprintreader'] = {
		consume = 0.0,
		label = 'Pro Tech XFR8001',
		weight = 200,
		stack = false,
		close = true,
		description = "A Pro Tech mobile fingerprint reader that looks like it's seen better days, currently stuck in french.",
		server = {export = 'r14-evidence.fingerprintreader'},
	},

	['accesstool'] = {
		consume = 0.0,
		label = 'Access Tool',
		weight = 200,
		stack = false,
		description = 'Snap into an access tool.',
		server = {export = 'r14-evidence.accesstool'},
	},

	['fingerprintkit'] = {
		consume = 0.0,
		label = 'Fingerprint Kit',
		weight = 1000,
		stack = true,
		close = true,
		description = "A small kit that includes fingerprint dust, chemicals, and a brush for developing fingerprints",
	},

	['mikrosil'] = {
		consume = 0.0,
		label = 'Mikrosil',
		weight = 200,
		stack = true,
		close = true,
		description = "Two tubes of silicon casting material used to lift fingerprints from irregular surfaces",
	},

	['fingerprinttape'] = {
		consume = 0.0,
		label = 'Fingerprint Tape',
		weight = 200,
		stack = true,
		close = true,
		description = "Extra clear tape used to lift fingerprints from smooth, nonporous surfaces",
	},

	['blox'] = {
		consume = 0.0,
		label = 'Blox Multisurface',
		weight = 200,
		stack = true,
		close = true,
		description = 'Kills everything!',
	},

	['microfibercloth'] = {
		consume = 0.0,
		label = 'Microfiber Cloth',
		weight = 200,
		stack = true,
		description = 'Polyester, but fluffy',
		server = {export = 'r14-evidence.microfibercloth'},
		allowArmed = true,
	},

	-- chop shop materials (zro-crimes)
	['steel'] = {
		label = 'Steel',
		weight = 150,
		stack = true,
		description = 'Cut steel plate off a car body.',
	},

	['aluminum'] = {
		label = 'Aluminum',
		weight = 100,
		stack = true,
		description = 'Light alloy from rims and engine blocks.',
	},

	['rubber'] = {
		label = 'Rubber',
		weight = 100,
		stack = true,
		description = 'Strips of tire rubber.',
	},

	['plastic'] = {
		label = 'Plastic',
		weight = 50,
		stack = true,
		description = 'Trim panels and housings, cut down.',
	},

	['glass'] = {
		label = 'Glass',
		weight = 100,
		stack = true,
		description = 'Window glass, still in one piece. Mostly.',
	},

	['copper'] = {
		label = 'Copper',
		weight = 100,
		stack = true,
		description = 'Copper wire stripped out of a harness.',
	},

	['electronics'] = {
		label = 'Electronics',
		weight = 150,
		stack = true,
		description = 'Circuit boards and car audio parts.',
	},

	['screws'] = {
		label = 'Screws',
		weight = 10,
		stack = true,
		description = 'A handful of bolts and screws.',
	},

	-- House robberies (zro-crimes)

	['house_document'] = {
		label = 'Mail',
		weight = 10,
		stack = false,
		close = true,
		client = {
			export = 'zro-crimes.readHouseDocument'
		}
	},

	['screwdriverset'] = {
		label = 'Screwdriver Set',
		weight = 600,
		stack = false,
		description = 'Opens windows and alarm panels.',
	},

	['goldchain'] = {
		label = 'Gold Chain',
		weight = 120,
		stack = true,
		description = 'Heavy. Probably real.',
	},

	['rolex'] = {
		label = 'Luxury Watch',
		weight = 150,
		stack = true,
		description = 'Still ticking.',
	},

	['diamond_ring'] = {
		label = 'Diamond Ring',
		weight = 30,
		stack = true,
		description = 'Someone is going to miss this.',
	},

	['pearl_necklace'] = {
		label = 'Pearl Necklace',
		weight = 80,
		stack = true,
		description = 'A string of pearls.',
	},

	['perfume'] = {
		label = 'Designer Perfume',
		weight = 300,
		stack = true,
		description = 'Smells expensive.',
	},

	['phone_stolen'] = {
		label = 'Stolen Phone',
		weight = 200,
		stack = true,
		description = 'Locked. Worth something to the right person.',
	},

	['tablet_stolen'] = {
		label = 'Stolen Tablet',
		weight = 500,
		stack = true,
		description = 'Locked. Worth something to the right person.',
	},

	['laptop'] = {
		label = 'Laptop',
		weight = 2000,
		stack = true,
		description = 'Locked. Worth something to the right person.',
	},

	['gameconsole'] = {
		label = 'Game Console',
		weight = 2500,
		stack = true,
		description = 'Controllers not included.',
	},

	['camera_stolen'] = {
		label = 'DSLR Camera',
		weight = 1200,
		stack = true,
		description = 'A nice camera.',
	},

	['goldbar'] = {
		label = 'Gold Bar',
		weight = 1000,
		stack = true,
		description = 'Very heavy for its size.',
	},

	['statue'] = {
		label = 'Statue',
		weight = 3000,
		stack = true,
		description = 'A heavy little ornament off somebody\'s shelf. Dee might want it.',
	},

	['flatscreen_tv'] = {
		label = 'Flatscreen TV',
		weight = 20000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	['painting'] = {
		label = 'Painting',
		weight = 8000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	['speaker_stolen'] = {
		label = 'Speaker',
		weight = 12000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	-- House robberies v2: tools

	['binoculars'] = {
		label = 'Binoculars',
		weight = 800,
		stack = false,
		close = true,
		description = 'Case a house from across the street: who is home, alarms, dogs, cameras.',
		client = {
			export = 'zro-crimes.useBinoculars'
		}
	},

	['bumpkey'] = {
		label = 'Bump Key',
		weight = 50,
		stack = true,
		description = 'Quiet way through a cheap lock. Useless on the good ones.',
	},

	['glasscutter'] = {
		label = 'Glass Cutter',
		weight = 300,
		stack = false,
		description = 'Cuts a hole in a window without a sound. Works on the expensive houses.',
	},

	['alarm_bypass'] = {
		label = 'Alarm Bypass Kit',
		weight = 400,
		stack = false,
		description = 'Clips onto an alarm panel. Needs a steady hand and a bit of Hacking.',
	},

	['wirecutters'] = {
		label = 'Wire Cutters',
		weight = 500,
		stack = false,
		description = 'Cut the power at the fuse box. Lights, cameras and alarm go dark.',
	},

	['stethoscope'] = {
		label = 'Stethoscope',
		weight = 300,
		stack = false,
		description = 'Listen to a safe dial click.',
	},

	['safe_drill'] = {
		label = 'Safe Drill',
		weight = 4000,
		stack = false,
		description = 'Opens any safe. Loud, slow, and the bit jams.',
	},

	['dog_treat'] = {
		label = 'Dog Treats',
		weight = 100,
		stack = true,
		description = 'Make friends fast.',
	},

	['spray_can'] = {
		label = 'Spray Paint',
		weight = 350,
		stack = true,
		description = 'Blind a security camera.',
	},

	['burglar_bag'] = {
		label = 'Duffel Bag',
		weight = 900,
		stack = false,
		close = false,
		description = 'Holds what you take. 12 slots, 30 kg.',
	},

	-- House robberies v2: intel

	['house_key'] = {
		label = 'Spare Key',
		weight = 20,
		stack = false,
		description = 'Somebody left this under a mat.',
	},

	['safe_note'] = {
		label = 'Scribbled Note',
		weight = 5,
		stack = false,
		description = 'Four numbers in a hurry.',
	},

	['alarm_code'] = {
		label = 'Alarm Code',
		weight = 5,
		stack = false,
		description = 'Someone wrote their alarm code down. Of course they did.',
	},

	-- House robberies v2: loot

	['pills_rx'] = {
		label = 'Prescription Pills',
		weight = 50,
		stack = true,
		description = 'Not your name on the bottle.',
	},

	['vinyl_record'] = {
		label = 'Vinyl Record',
		weight = 250,
		stack = true,
		description = 'First pressing, apparently.',
	},

	['coin_collection'] = {
		label = 'Coin Collection',
		weight = 600,
		stack = true,
		description = 'Someone spent years on this.',
	},

	['designer_bag'] = {
		label = 'Designer Handbag',
		weight = 700,
		stack = true,
		description = 'The real thing. Probably.',
	},

	['whiskey_rare'] = {
		label = 'Rare Whiskey',
		weight = 1200,
		stack = true,
		description = 'Older than you.',
	},

	['drone_stolen'] = {
		label = 'Drone',
		weight = 1500,
		stack = true,
		description = 'Camera drone, barely flown.',
	},

	['cufflinks'] = {
		label = 'Gold Cufflinks',
		weight = 40,
		stack = true,
		description = 'Engraved initials.',
	},

	['gold_record'] = {
		label = 'Gold Record',
		weight = 2500,
		stack = true,
		description = 'Framed. Somebody sold a lot of records.',
	},

	['jeweled_egg'] = {
		label = 'Jeweled Egg',
		weight = 900,
		stack = true,
		description = 'Gold and gems. The kind of thing collectors kill for.',
	},

	['bearer_bonds'] = {
		label = 'Bearer Bonds',
		weight = 100,
		stack = true,
		description = 'Whoever holds them owns them.',
	},

	['crypto_usb'] = {
		label = 'Cold Wallet',
		weight = 30,
		stack = false,
		close = true,
		description = 'A crypto wallet on a stick. Crack it with a laptop.',
		client = {
			export = 'zro-crimes.useCryptoUsb'
		}
	},

	['blackmail_photos'] = {
		label = 'Envelope of Photos',
		weight = 100,
		stack = true,
		description = 'Somebody would pay to keep these quiet.',
	},

	['deposit_key'] = {
		label = 'Deposit Box Key',
		weight = 20,
		stack = false,
		description = 'A numbered key. Dee knows a guy at the bank.',
	},

	['microwave'] = {
		label = 'Microwave',
		weight = 9000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	['golf_clubs'] = {
		label = 'Golf Clubs',
		weight = 14000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	['signed_guitar'] = {
		label = 'Signed Guitar',
		weight = 4000,
		stack = false,
		description = 'Carry it with both hands. Put it in a trunk.',
	},

	['small_safe'] = {
		label = 'Small Safe',
		weight = 25000,
		stack = false,
		close = true,
		description = 'Still locked. Crack the dial somewhere quiet (no clock), or pay Dee to open it.',
		client = {
			export = 'zro-crimes.useSmallSafe'
		}
	},

}
