-- local currentActiveFishingLocation = {id = nil, PolyZone = nil}
-- local PeopleActivelyFishing = {
--     -- [example : src] = {
--     --     src = source,
--     --     timeStarted = os.time(),
--     --     location = their fishing location
--     -- }
-- }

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
--         for i = 1, #Config.Fishing.BaitItems, 1 do
--             local curBait = Config.Fishing.BaitItems[i]
--             local curLabel = curBait.label
--             print(json.encode(curBait), curLabel, i)
--             if string.lower(baitLabel) == string.lower(curLabel) then
--                 return curLabel
--             end
--         end
--         print("baitLabel: "..baitLabel.." was not found.")
--     else
--         print("Error, passed baitLabel is invalid!");
--     end

--     return false
-- end exports("GetBaitItemByLabel", GetBaitItemByLabel)

-- function SetupFishing()
--     if currentActiveFishingLocation.id == nil then
--         currentActiveFishingLocation = math.random(1, #Config.Fishing.Locations)
--     end
-- end

-- RegisterNetEvent('zro-jobs:server:debug:givefish', function(fish_item_id, fishWeight)
--     local src = source

--     local info = {
--         weight = TrimTrailingDecimal(fishWeight*1000)
--     }

--     print("giveFish() -- Player: "..src.." has recieved a fish item: "..fish_item_id.." | Weight: "..fishWeight.."lbs", "Meta Weight: "..info.weight)
--     exports.ox_inventory:AddItem(src, fish_item_id, 1, info)
-- end)

-- ---@param fish_item_id string -- Item ID.
-- ---@param location number -- Location where fish was caught.
-- ---@param fishWeight number -- The weight of the fish.
-- RegisterNetEvent('zro-jobs:server:fishing:givefish', function(fish_item_id, location, fishWeight)
--     if fish_item_id then
--         local src = source
--         local Player = QBCore.Functions.GetPlayer(src).PlayerData
--         local plyCid = Player.citizenid

--         if not location == currentActiveFishingLocation then
--             DebugPrint("Exploiter: Citizen ID: "..plyCid.." | Attempting to catch fish at another location than active!")
--             return
--         else
--             DebugPrint("Exploiter: Citizen ID: "..plyCid.." | Attempting to catch fish at another location than active!")
--             -- Add Fish Item --
--             local info = {
--                 weight = TrimTrailingDecimal(fishWeight*1000)
--             }

--             print("giveFish() -- Player: "..plyCid.." has recieved a fish item: "..fish_item_id.." | Weight: "..fishWeight.."lbs", "Meta Weight: "..info.weight)
--             exports.ox_inventory:AddItem(src, fish_item_id, 1, info) 
--         end
--     end
-- end)




-- local function isFishItem(item)
--     for i = 1, #Config.Fishing.FishItems, 1 do
--         local curItem = Config.Fishing.FishItems[i]
--         if curItem.item == item then
--             return true
--         end
--     end
--     return false
-- end

-- -- This is the event that will be triggered from the client, we will cross check the data from the client to the server and make sure the client has the amount of that fish specifically correct,
-- -- if not we will update that value and make sure it is the correct item name before selling and removing it.

-- ---comment
-- ---@param item string Item ID client is referring to.
-- ---@param amount number (Amount the client says it has.)
-- RegisterNetEvent("zro-jobs:server:fishing:sellfish", function(item, amount, weight, meta, slot)
--     local src = source
--     local player = QBCore.Functions.GetPlayer(src)
--     print("Attempting to sell fish: "..item)
--     if not item or not amount then
--         print("zro-jobs:server:fishing:sellfish | Cancelled sell fish event because item or amount was invalid.")
--         return
--     else
--         if not isFishItem(item) then
--             print("passed through item is not a fish!")
--             return
--         end

--         local data = {
--             itemName = item,
--             itemCount = exports.ox_inventory:GetItemCount(src, item)
--         }

--         if data.itemCount ~= amount then
--             amount = data.itemCount
--         end

--         local fishPrice = TrimTrailingDecimal(tonumber(SV_Shared.Jobs.Fishing.Fish[item].salePrice))
--         local itemName = item
--         print(fishPrice)
--         if fishPrice then
--             print("fish price is valid!")
--             if amount > 0 then
--                 print("amount is greater than 0.")
--                 local salePrice = fishPrice * TrimTrailingDecimal(tonumber(weight/1000))
--                 if salePrice then
--                     print("Attempting to sell a Fish for $"..fishPrice.." / LB")
--                     if player.Functions.AddMoney("bank", math.ceil(salePrice), "(Raven Slaughterhouse Sale) Sold a Fish for $"..fishPrice.." / LB") then
--                         exports.ox_inventory:RemoveItem(src, itemName, 1, nil, slot)
--                     end
--                 end
--             end
--         end
--     end
-- end)

-- RegisterNetEvent('zro-jobs:server:fishing:buyFishingRod', function()
--     local src = source
--     local info = {
--         baitType = "No Bait Attached."
--     }
--     exports.ox_inventory:AddItem(src, "fishing_rod", 1, info)
-- end)

-- RegisterNetEvent('zro-jobs:server:fishing:attachBait', function(rodSlot, rodData, baitData)
--     local src = source
--     local slot = rodData.slot or rodSlot

--     if not slot then
--         print("Slot is invalid!")
--     end

--     if not rodData then
--         print("rodData is invalid!")
--     end

--     if not baitData then
--         print('baitData is invalid!')
--     end

--     if not rodData.metadata then
--         print("Rod has no metadata.")
--     end

--     local oldMeta = rodData.metadata
--     local newMeta = {}
--     newMeta = oldMeta
--     newMeta.baitType = baitData.label
--     newMeta.weight = 50

--     local baitItem = baitData.itemName
--     print("Attempting to remove item: "..baitItem.." from "..src)
--     exports.ox_inventory:RemoveItem(src, baitItem, 1)
--     print("Attempting to set metadata for item in slot: "..slot.." to "..json.encode(newMeta))
--     exports.ox_inventory:SetMetadata(src, slot, newMeta)
-- end)

-- RegisterNetEvent('zro-jobs:server:fishing:removeBait', function(fromItem, itemSlot, baitItem)
--     local src = source
--     local oldMeta = fromItem.metadata
--     print(json.encode(oldMeta))
--     local baitItem = Config.Fishing.BaitLabels[baitItem].item
--     print("Attempting to add baitItem: "..tostring(baitItem))

--     exports.ox_inventory:AddItem(src, baitItem, 1, nil, nil, function(wasAdded)
--         -- Remove Bait From Rod:
--         print("Successfully added bait item.")
--         oldMeta.baitType = "No Bait Attached."
--         oldMeta.weight = 0
--         local newMeta = oldMeta
--         exports.ox_inventory:SetMetadata(src, itemSlot, newMeta)
--     end)
-- end)



-- RegisterNetEvent('zro-jobs:server:fishing:clientRequestingJob', function()
--     local src = source
--     if PeopleActivelyFishing[src] then
--         QBCore.Functions.Notify(src, 'You already have a fishing job active!', 'error')
--         return
--     else
--         -- TriggerClientEvent('zro-jobs:client:fishing:jobAccepted', playerId, ...)
--         QBCore.Functions.Notify(src, 'Okay! Give me a second to find you a spot!', 'success')
--         PeopleActivelyFishing[src] = {}
--         PeopleActivelyFishing[src].src = src
--         local ranWait = math.random(30,60) * 1000 -- 30s-60s
--         Wait(1000) -- 30-60 seconds 
--         QBCore.Functions.Notify(src, 'We found a location!', 'success', 3500)
--         PeopleActivelyFishing[src].timeStarted = os.time();
--         print(PeopleActivelyFishing[src].timeStarted)
--         TriggerClientEvent('zro-jobs:client:fishing:recievedJob', src, currentActiveFishingLocation, 5)
--     end
-- end)

-- RegisterNetEvent('zro-jobs:server:fishing:clientStoppedFishing', function()
--     local src = source
--     if src then
--         if PeopleActivelyFishing[src] then
--             -- Clear Users Data from PeopleActivelyFishing Table.
--             PeopleActivelyFishing[src] = nil
--         end
--     end
-- end)

-- AddEventHandler('onResourceStart', function(resource)
--     if resource == GetCurrentResourceName() then
--         SetupFishing()
--     end
-- end)