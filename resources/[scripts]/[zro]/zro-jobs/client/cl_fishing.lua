-- local SpawnedPeds = {};
-- local ActivelyFishing = false;
-- local FishingRodObject = nil
-- local FishingZoneData = {
--     CurrentFishingZone = 0,
--     InsideFishingZone = false,
--     ActiveJob = false,
--     JobCompleted = false,
--     CaughtFishAmount = 0,
--     MaxFishAmount = 5,
-- }
-- local FishingPolyZones = {}
-- local PedsSpawned = false

-- --- called: exports['zro-jobs']:GetBaitLabelByItem(baitItem)
-- ---@param baitItem string -- The itemId of the bait.
-- ---@return string -- The label of the bait.
-- function GetBaitLabelByItem(baitItem)
--     if baitItem then
--         if Config.Fishing.BaitItems[baitItem] then
--             local label = Config.Fishing.BaitItems[baitItem].label
--             if label then
--                 return label
--             end
--         end
--     else
--         print("Error, passed baitItem is invalid!");
--     end

--     return false
-- end exports("GetBaitLabelByItem", GetBaitLabelByItem)

-- --- called: exports['zro-jobs']:GetBaitItemByLabel(baitLabel)
-- ---@param baitLabel string -- The Label of the Bait.
-- ---@return string -- Returns the itemId of the bait.
-- function GetBaitItemByLabel(baitLabel)
--     if baitLabel then
--         print(#Config.Fishing.BaitItems)
--         print(json.encode(Config.Fishing.BaitItems))
--         for i = 1, #Config.Fishing.BaitItems, 1 do
--             local curBait = Config.Fishing.BaitItems[i]
--             local curLabel = curBait.label
--             print(i, baitLabel, curLabel, tostring(baitLabel == curLabel))
--             if baitLabel == curLabel then
--                 return curLabel
--             end
--         end
--         print("baitLabel: "..baitLabel.." was not found.")
--     else
--         print("Error, passed baitLabel is invalid!");
--     end

--     return false
-- end exports("GetBaitItemByLabel", GetBaitItemByLabel)

-- function CompleteFishingJob()
    
-- end

-- function FishingGetIsJobCompleted()
--     return (FishingZoneData.ActiveJob == true and FishingZoneData.JobCompleted == true and FishingZoneData.CaughtFishAmount == FishingZoneData.MaxFishAmount)
-- end

-- function SpawnFishingPeds()
--     if not Config.Fishing.Peds or not next(Config.Fishing.Peds) or PedsSpawned then return end
--     for i = 1, #Config.Fishing.Peds do
--         local current = Config.Fishing.Peds[i]
--         current.pedmodel = type(current.pedmodel) == 'string' and joaat(current.pedmodel) or current.pedmodel
--         RequestModel(current.pedmodel)
--         while not HasModelLoaded(current.pedmodel) do
--             Wait(0)
--         end
--         local ped = CreatePed(0, current.pedmodel, current.pedcoords[1], current.pedcoords[2], current.pedcoords[3], current.pedcoords[4], false, false)
--         FreezeEntityPosition(ped, true)
--         SetEntityInvincible(ped, true)
--         SetBlockingOfNonTemporaryEvents(ped, true)
--         exports['zro-target']:AddTargetEntity(ped, {
--             options = current.options,
--             distance = 2.0
--         })
--         SpawnedPeds[#SpawnedPeds+1] = ped
--     end
--     PedsSpawned = true
-- end

-- local function RemovePolyZoneForFishingLocation(location)
--     if FishingPolyZones and FishingPolyZones[location] then
--         exports['zro-target']:RemoveZone(FishingPolyZones[location].PolyZone)
--     end
-- end

-- local function CatchFish(location)
--     if FishingZoneData.CurrentFishingZone == location then
--         if FishingZoneData.ActiveJob then
--             local ped = PlayerPedId()
--             local FishIsOnHook = false
--             local fishChance = math.random(1, 100)
--             -- Figure out balancing the legendary / rare and common fishes.
--             local fishType = 'common'

--             if fishChance < 5 then
--                 fishType = 'legendary'
--             elseif fishChance > 5 and fishChance < 20 then
--                 fishType = 'rare'
--             end

--             FishIsOnHook = true

--             local fishingGameData = {
--                 time = 15,
--                 difficulty = 1.2,
--             }

--             local success = StartMinigame("fishing", fishingGameData)
--             local PossibleFishToCatch = Config.Fishing.Locations[location].Fish[fishType]

--             DebugPrint(location.." "..fishType.." ")
--             DebugPrint(json.encode(PossibleFishToCatch))

--             local fishCatchChance = math.random(#PossibleFishToCatch)
--             local FishToCatch = PossibleFishToCatch[fishCatchChance].item
--             local FishWeightTable =  PossibleFishToCatch[fishCatchChance].weight
--             local FishWeight = (math.random(FishWeightTable.lower, FishWeightTable.upper) / 100)
--             local FishLabel = PossibleFishToCatch[fishCatchChance].notify

--             DebugPrint("Fishing Job Is Requesting to Print: | Fish Difficulty: "..fishType.." | Fish Being Caught: "..FishToCatch.. " | Fish Weight: "..FishWeight.." | Fish Name: "..FishLabel)
--             if success then
--                 TriggerServerEvent('zro-jobs:server:fishing:givefish', FishToCatch, location, FishWeight)
--                 FishingZoneData.CaughtFishAmount = FishingZoneData.CaughtFishAmount + 1
--                 local fishCaught = FishingZoneData.CaughtFishAmount
--                 QBCore.Functions.Notify("You've caught your "..fishCaught..""..GetOrdinalIndicator(fishCaught).." fish! A "..FishWeight.." pound "..FishLabel.."!")
--                 if FishingZoneData.CaughtFishAmount == FishingZoneData.MaxFishAmount then
--                     QBCore.Functions.Notify('You can now return to the Raven Slaughterhouse to sell your fish!', 'error')
--                     FishingZoneData.JobCompleted = true
--                 end
--             else
--                 QBCore.Functions.Notify('Fish escaped!', 'error')
--             end

--             if not FishIsOnHook then
--                 return
--             end

--             if FishingRodObject ~= nil then
--                 DeleteObject(FishingRodObject)
--                 FishingRodObject = nil
--             end

--             ClearPedTasks(ped)
--         end
--     end
-- end

-- local function QuickExitFishing(reason)
--     if ActivelyFishing then
--         local ped = PlayerPedId()
--         ActivelyFishing = false
--         if FishingRodObject ~= nil then
--             DeleteObject(FishingRodObject)
--             FishingRodObject = nil
--         end
--         QBCore.Functions.Notify(reason, 'error')
--         DebugPrint("Client exited fishing PolyZone so we are now exiting the fishing loop.")
--         ClearPedTasks(ped)
--     end
-- end

-- local function BeginFishing(location)
--     if FishingZoneData.CurrentFishingZone == location then
--         if FishingZoneData.ActiveJob then
--             if ActivelyFishing then
--                 QBCore.Functions.Notify('Your rod has already been casted!', 'error')
--                 return 
--             end

--             ActivelyFishing = true

--             local rodModel = Config.Fishing.Props.fishing_rod_model
--             local rodHash = Config.Fishing.Props.fishing_rod_hash

--             LoadAnimDict("amb@world_human_stand_fishing@idle_a")
--             RequestModel(rodModel)
--             while not HasModelLoaded(rodModel) do
--                 Wait(0)
--             end

--             local ped = PlayerPedId()

--             SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"))
--             local bone = GetPedBoneIndex(ped, 60309)

--             if FishingRodObject ~= nil then
--                 DeleteObject(FishingRodObject)
--                 FishingRodObject = nil
--             end

--             FishingRodObject = CreateObject(rodHash, 1.0, 1.0, 1.0, 1, 1, 0)
--             SetEntityAsMissionEntity(FishingRodObject, 0, 0)

--             ClearPedTasksImmediately(ped)

--             AttachEntityToEntity(FishingRodObject, ped, bone, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 2, 1)
--             Wait(0)
--             -- Later, I would like to make a custom casting animation, where the user actually casts the rod! That would be very cool!
--             TaskPlayAnim(ped, "amb@world_human_stand_fishing@idle_a", "idle_c", 20.0, -8, -1, 49, 0, 0, 0, 0)

--             local timeFishing = 0
--             CreateThread(function()
--                 while ActivelyFishing do
--                     Wait(5000)
--                     timeFishing = timeFishing + 5
--                     local chance = math.random() * 100
--                     if chance + timeFishing > 100 then
--                         ActivelyFishing = false
--                         CatchFish(location)
--                     end
--                 end
--             end)

--             CreateThread(function()
--                 while ActivelyFishing do
--                     local ped = PlayerPedId()
--                     if not IsEntityPlayingAnim(ped, "amb@world_human_stand_fishing@idle_a", "idle_c", 3) then
--                         TaskPlayAnim(ped, "amb@world_human_stand_fishing@idle_a", "idle_c", 20.0, -8, -1, 49, 0, 0, 0, 0)
--                     end
--                     if IsPedSwimming(ped) then
--                         QuickExitFishing("You cannot fish in the water!")
--                     end
--                     Wait(250)
--                 end
--             end)
--         end
--     end
-- end

-- local function CreatePolyZoneForFishingLocation(location)
--     FishingPolyZones[location] = {} -- Make a new table inside of the Vehicle Pullout Zones representing this zone.

--     -- Generate a new name for the zone (so we can delete it later)
--     local GeneratedName = "pz_fishing_zone_"..location


--     -- Get Coords for Zone from Config.
--     FishingPolyZones[location].zoneCoords = Config.Fishing.Locations[location].PolyZone.coords


--     -- Grab MinZ & MaxZ from Config.
--     local minimumZ, maximumZ = Config.Fishing.Locations[location].PolyZone.min, Config.Fishing.Locations[location].PolyZone.max

--     -- Create Zone
--     FishingPolyZones[location].PolyZone = PolyZone:Create(FishingPolyZones[location].zoneCoords, {
--         name = GeneratedName,
--         minZ = minimumZ,
--         maxZ = maximumZ,
--         debugPoly = Config.Debug['target']
--     })

--     -- Setup onPlayerInOut Events for zone that is created.
--     FishingPolyZones[location].PolyZone:onPlayerInOut(function(isPointInside)
--         if isPointInside then
--             -- Add Radial Menu Option to pull out vehicle.
--             DebugPrint("Player is now inside of the FishingPolyZone for Location: "..location)
--             FishingZoneData.InsideFishingZone = true
--         else
--             -- Remove Radial menu Option
--             DebugPrint("Player left the FishingPolyZone for Location: "..location)
--             FishingZoneData.InsideFishingZone = false
--             QuickExitFishing("Your line snapped because you went too far!")
--         end
--     end)

--     FishingPolyZones[location].name = GeneratedName -- Add the name to a table of all names, in order to delete after script restart.

--     DebugPrint("Created Fishing PolyZone for Location: "..location.." with generated name: "..GeneratedName)
-- end


-- RegisterNetEvent('zro-jobs:client:fishing:recievedJob', function(location, MaxFishAmount, type)
--     if Config.Fishing.Locations[location] then
--         FishingZoneData.CurrentFishingZone = location
--         FishingZoneData.ActiveJob = true
--         FishingZoneData.MaxFishAmount = MaxFishAmount
--         CreatePolyZoneForFishingLocation(location)
--     else
--         QBCore.Functions.Notify('Try again!', 'error')
--         return
--     end
-- end)

-- RegisterNetEvent('zro-jobs:client:fishing:getJob', function(data)
--     if FishingZoneData.ActiveJob then QBCore.Functions.Notify('You are already on an active job!', 'error') return end
--     TriggerServerEvent('zro-jobs:server:fishing:clientRequestingJob')
-- end)

-- RegisterNetEvent('zro-jobs:client:fishing:sellAllFish', function(data)
--     local amountOfFish = {}
--     for i = 1, #Config.Fishing.FishItems, 1 do
--         local itemName = Config.Fishing.FishItems[i].item
--         amountOfFish[#amountOfFish+1] = {
--             itemName = itemName,
--             amountOfItem = exports.ox_inventory:GetItemCount(itemName)
--         }
--     end

--     Wait(50)

--     for i = 1, #amountOfFish, 1 do
--         local itemAm = amountOfFish[i].amountOfItem
--         if itemAm > 0 then
--             local itemName = amountOfFish[i].itemName
--             print(itemAm.." of "..itemName)
--             print("Player Has More than 0 of: "..itemName)
--             local plyItems = exports.ox_inventory:GetPlayerItems()

--             print(json.encode(plyItems))

--             local loopIterator = #plyItems 
--             for i = 1, loopIterator, 1 do
--                 print(plyItems[i]?.name, itemName)
--                 if plyItems[i]?.name == itemName then
--                     local itemMeta = plyItems[i].metadata
--                     local slot = plyItems[i].slot
--                     local w = plyItems[i].weight
--                     -- Since player has more than one of the specific item, we will sell this item:
--                     TriggerServerEvent('zro-jobs:server:fishing:sellfish', itemName, 1, w, itemMeta, slot)
--                 end
--             end

--         end
--     end
-- end)

-- RegisterNetEvent('zro-jobs:client:fishing:sellFishOfSpecificType', function(fishItemId)

-- end)

-- RegisterCommand('givefish', function(source, args)
--     local fish = args[1]
--     local weight = args[2]
--     if fish and weight then
--         TriggerServerEvent("zro-jobs:server:debug:givefish", fish, weight)
--     end
-- end, restricted)

-- RegisterNetEvent('zro-jobs:client:fishing:sellFish:menu', function()
--     local AmountOfFish = {}
--     for i = 1, #Config.Fishing.FishItems, 1 do
--         local itemName = Config.Fishing.FishItems[i].item
--         if not AmountOfFish[Config.Fishing.FishItems[i].rarity] then
--             AmountOfFish[Config.Fishing.FishItems[i].rarity] = {}
--         end
--         AmountOfFish[Config.Fishing.FishItems[i].rarity][#AmountOfFish[Config.Fishing.FishItems[i].rarity]+1] = {
--             itemName = itemName,
--             amountOfItem = exports.ox_inventory:GetItemCount(itemName)
--         }
--     end

--     if AmountOfFish then
--         local SellFishMenu = {}
--         SellFishMenu[#SellFishMenu + 1] = {
--             isMenuHeader = true,
--             header = "Raven Slaughterhouse Manager",
--             txt = "Sale of Fish",
--         }
--         if AmountOfFish.common then     
--             SellFishMenu[#SellFishMenu+1] = {
--                 header = "Common Fish",
--                 isMenuHeader = true, -- Set to true to make a nonclickable title
--             }

--             for i = 1, #AmountOfFish.common, 1 do
--                 print(json.encode(AmountOfFish.common))
--                 if AmountOfFish.common[i] then
--                     local itemName = AmountOfFish.common[i].itemName
--                     local amountOfItem = AmountOfFish.common[i].amountOfItem
--                     if amountOfItem >= 1 then
--                         if itemName == "fish_carp" then
--                             SellFishMenu[#SellFishMenu+1] = {
--                                 header = "Carp",
--                                 txt = "I want to sell just my ("..amountOfItem..") Carp @ ($3/lb)",
--                                 params = {
--                                     event = "zro-jobs:client:fishing:sellFishOfSpecificType",
--                                     args = {itemId = "fish_carp"},
--                                 },
--                                 icon = "fas fa-fish",
--                             }
--                         elseif itemName == "fish_bluegill" then
--                             SellFishMenu[#SellFishMenu+1] = {
--                                 header = "Bluegill",
--                                 txt = "I want to sell just my ("..amountOfItem..") Bluegill @ ($4/lb)",
--                                 params = {
--                                     event = "zro-jobs:client:fishing:sellFishOfSpecificType",
--                                     args = {itemId = "fish_bluegill"},
--                                 },
--                                 icon = "fas fa-fish",
--                             }
--                         end

--                     end
--                 end
--             end
--         end

--         -- SellFishMenu[#SellFishMenu+1] = {
--         --     header = "Rare Fish",
--         --     isMenuHeader = true, -- Set to true to make a nonclickable title
--         -- }


--         -- SellFishMenu[#SellFishMenu+1] = {
--         --     header = "Legendary Fish",
--         --     isMenuHeader = true, -- Set to true to make a nonclickable title
--         -- }


--         SellFishMenu[#SellFishMenu+1] = {
--             header = "All Fish",
--             isMenuHeader = true, -- Set to true to make a nonclickable title
--         }

--         SellFishMenu[#SellFishMenu + 1] = {
--             header = "Sell Fish",
--             txt = "I want to sell all of my fish!",
--             params = {
--                 event = "zro-jobs:client:fishing:sellAllFish",
--                 args = {AmountOfFish = AmountOfFish},
--             },
--             icon = "fas fa-dollar-sign",
--         }
    
--         SellFishMenu[#SellFishMenu + 1] = {
--             header = "Close Menu",
--             txt = "I actually don't want to sell any fish right now!",
--             params = {
--                 event = "zro-menus:closeMenu",
--             },
--             icon = "fas fa-circle-xmark",
--         }

--         exports['zro-menus']:openMenu(SellFishMenu)
--     end
-- end)

-- RegisterNetEvent('zro-jobs:client:fishing:use:fishingrod', function(itemInfo)
--     TriggerEvent('ox_inventory:itemNotify', { itemInfo, 'ui_use', 1})
--     if not FishingZoneData.InsideFishingZone then QBCore.Functions.Notify('No suitable water to fish at!', 'error') return end
--     if FishingZoneData.InsideFishingZone and Config.Fishing.Locations[FishingZoneData.CurrentFishingZone] then
--         if not FishingZoneData.ActiveJob == true then
--             QBCore.Functions.Notify('You are not on an active job!', 'error')
--             return
--         end

--         if FishingZoneData.CaughtFishAmount == FishingZoneData.MaxFishAmount then
--             QBCore.Functions.Notify('You have already reached your fish quota!', 'error')
--             return
--         end
--         if not IsPedSwimming(PlayerPedId()) then
--             BeginFishing(FishingZoneData.CurrentFishingZone)
--         else
--             QBCore.Functions.Notify("I can't fish in the water!", 'error')
--         end
--     end
-- end)

-- function DeleteFishingPeds()
--     for i = 1, #SpawnedPeds, 1 do
--         DeletePed(SpawnedPeds[i])
--         for i = 1, #FishingPolyZones, 1 do
--             RemovePolyZoneForFishingLocation(i)
--         end
--     end
-- end

-- AddEventHandler('onResourceStop', function(resource)
--     if resource == GetCurrentResourceName() then
--         DeleteFishingPeds()
--     end
-- end)

-- CreateThread(function()
--     if LocalPlayer.state['isLoggedIn'] then
--         exports.ox_inventory:displayMetadata({
--             baitType = "Bait",
--         })
--     end
-- end)

-- AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
--     if GetResourceState('ox_inventory'):match("start") then
--         exports.ox_inventory:displayMetadata({
--             baitType = "Bait",
--         })
--     end
-- end)

-- RegisterCommand('giveRod', function ()
--     TriggerServerEvent('zro-jobs:server:fishing:buyFishingRod')
-- end, false)

-- RegisterNetEvent('zro-jobs:client:fishing:attachBait', function(args)
--     local slot = args.slot or nil
--     local baitToAttach = args.baitToAttach
--     if not slot then
--         QBCore.Functions.Notify('You forgot where your rod was!', 'error', 3000)
--         return
--     end

--     if not baitToAttach then
--         QBCore.Functions.Notify('What bait was I attaching again?', 'error', 3000)
--         return
--     end

--     local fishingRod = exports.ox_inventory:GetPlayerItems()[slot]

--     if fishingRod then
--         local itemMeta = fishingRod.metadata
--         if itemMeta then
--             print(json.encode(fishingRod))
--             if fishingRod.name == "fishing_rod" or fishingRod.name == "deep_sea_fishing_rod" then
--                 print(json.encode(itemMeta))
--                 if fishingRod.slot ~= slot then
--                     QBCore.Functions.Notify('I moved the fishing rod and forgot where it was!', 'error', 7500)
--                 end
--                 if itemMeta.baitType ~= "No Bait Attached." then
--                     QBCore.Functions.Notify("There is already bait attached to this rod!", 'error', 7500)
--                 else
--                     -- Check different baits the player currently has.
--                     -- print("Attempting to attach bait.")
--                     local baitItem = exports.ox_inventory:Search('slots', baitToAttach)
--                     if not baitItem then
--                         QBCore.Functions.Notify("I forgot where the bait was at!", 'error', 3500)
--                         return
--                     end
--                     local baitItemName = baitToAttach
--                     local baitItemLabel = GetBaitLabelByItem(baitToAttach)
--                     if baitItemName and baitItemLabel then
--                         baitToAttach = {}
--                         baitToAttach.itemName = baitItemName
--                         baitToAttach.label = baitItemLabel
--                         TriggerServerEvent('zro-jobs:server:fishing:attachBait', slot, fishingRod, baitToAttach)
--                     else
--                         QBCore.Functions.Notify('This bait cannot be attached to the rod!', 'error', 7500)
--                     end
--                 end
--             else
--                 QBCore.Functions.Notify('I moved the fishing rod and forgot where it was!', 'error', 7500)
--             end
--         end
--     end
-- end)

-- RegisterNetEvent('zro-jobs:client:fishing:displaybaits', function(rodSlot)
--     local baitItems = {'fire_craw_bait', 'black_blue_bait'}
--     local inventory = exports.ox_inventory:Search('count', baitItems)

--     if not rodSlot then
--         QBCore.Functions.Notify("You forgot where your rod was.", 'error', 3000)
--         return
--     end

--     if inventory then
--         local baits = {}

--         for name, count in pairs(inventory) do
--             if count > 0 then
--                 baits[#baits+1] = {
--                     name = name,
--                     amount = count,
--                 }
--             end
--         end

--         if #baits > 1 then      
--             local baitMenu = {}

--             baitMenu[#baitMenu+1] = {
--                 header = "Attach Bait",
--                 isMenuHeader = true, -- Set to true to make a nonclickable title
--             }

--             for i = 1, #baits, 1 do
--                 local baitLabel = GetBaitLabelByItem(baits[i].name)
--                 baitMenu[#baitMenu + 1] = {
--                     header = "Attach "..baitLabel.." Bait",
--                     txt = "I want to attach some "..baitLabel.." Bait!",
--                     params = {
--                         event = "zro-jobs:client:fishing:attachBait",
--                         args = {
--                             slot = rodSlot,
--                             baitToAttach = baits[i].name,
--                         }
--                     },
--                     icon = "fas fa-link",
--                 }
--             end

--             baitMenu[#baitMenu + 1] = {
--                 header = "Close Menu",
--                 txt = "I actually don't want to attach any bait right now!",
--                 params = {
--                     event = "zro-menus:closeMenu",
--                 },
--                 icon = "fas fa-circle-xmark",
--             }

--             exports.ox_inventory:closeInventory()

--             exports['zro-menus']:openMenu(baitMenu)
--         else
--             local args = {
--                 slot = rodSlot,
--                 baitToAttach = baits[1].name,
--             }
--             TriggerEvent("zro-jobs:client:fishing:attachBait", args)
--         end
--     end
-- end)


-- exports('fishing_rod_used', function(data, slot)
--     TriggerEvent('zro-jobs:client:fishing:use:fishingrod', data)
-- end)