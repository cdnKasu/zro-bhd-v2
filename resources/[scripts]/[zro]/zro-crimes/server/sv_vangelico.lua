-- Variables
local ElectricalBoxes = {}
local handDrawnLetters = {
    ['0'] = "0",
    ['1'] = "1",
    ['2'] = "2",
    ['3'] = "3",
    ['4'] = "4",
    ['5'] = "5",
    ['6'] = "6",
    ['7'] = "7",
    ['8'] = "8",
    ['9'] = "9",
    ['<'] = "less_than",
    [':'] = "colon",
    [';'] = "semi_colon",
    ['>'] = "greater_than",
}
local possibleLetters = {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "<", ":", ";", ">"}
local CorrectBoxes = {

}

-- Functions
local function GenerateRandomSymbol()
    local numPossibleLetters = #possibleLetters
    local randomIndex = math.random(numPossibleLetters)
    return possibleLetters[randomIndex]
end

local function PickLocationsForUse()
    local numLocations = #Server_Shared.Vangelico.ElectricBoxes
    local location_1 = math.random(numLocations)
    local location_2 = math.random(numLocations)
    if location_1 == location_2 then
        while location_1 == location_2 do 
            Wait(5)
            location_2 = math.random(numLocations)
            if not location_1 == location_2 then
                break
            end
        end
    end

    CorrectBoxes = {
        [1] = {
            ['location'] = location_1,
            ['hacked'] = false,
        },
        [2] = {
            ['location'] = location_2,
            ['hacked'] = false,
        }
    }

    DebugPrint("CorrectBoxes Generated for Vangies: "..json.encode(CorrectBoxes))
end

-- Events
RegisterNetEvent('zro-crimes:server:vangelico:openelectricalbox', function(boxId, item, itemInfo)
    if not boxId or not item or ElectricalBoxes[boxId].opened then return end
    local src = source
    local HasItem = false
    local PlayerData = QBCore.Functions.GetPlayer(src).PlayerData
    local plyCitizenId = PlayerData.citizenid

    local plyCoords = GetEntityCoords(GetPlayerPed(src))
    local boxCoords = Server_Shared.Vangelico.ElectricBoxes[boxId].prop_coords
    local dist = #(plyCoords - boxCoords)
    if dist > 2.5 then
        QBCore.Functions.Notify(src, 'You are not close enough to this box!', 'error')
        return
    end

    -- Handle Item Checks
    if item then
        local itemQuantity = exports['zro-inventory']:getQuantity(src, item);
        DebugPrint("Player has "..itemQuantity.." of item: "..item)
        if itemQuantity >= 1 then
            HasItem = true
        else
            HasItem = false
        end
    end

    if HasItem then
        if item == 'bolt_cutters' and itemInfo then
            if (itemInfo.id and itemInfo.decayrate) then
                DebugPrint("Removing 15 Quality from Item: "..itemInfo.id.." in inventory: ply-"..plyCitizenId.." with a decay rate of: "..itemInfo.decayrate)
                TriggerEvent('zro-inventory:server:removequality', itemInfo.id, 15, 'ply-'..plyCitizenId, itemInfo.decayrate) 
            else
                DebugPrint("Something went wrong in sv_vangelico. User itemInfo.id / itemInfo.decayrate not valid!")
            end
        else
            exports['zro-inventory']:RemoveItem(item, amount)
        end
    else
        QBCore.Functions.Notify(src, "I don't have what I need to open this!", 'error')
    end

    ElectricalBoxes[boxId].opened = true
    ElectricalBoxes[boxId].itemOpenedWith = item

    TriggerClientEvent('zro-crimes:client:vangelico:updateelectricalboxes', -1, ElectricalBoxes[boxId], boxId)
end)

RegisterNetEvent('zro-crimes:server:vangleico:electricalboxhacked', function(boxId)
    if boxId then
        if ElectricalBoxes[boxId] then
            if ElectricalBoxes[boxId].opened then
                if CorrectBoxes[boxId] then
                    ElectricalBoxes[boxId].hacked = true
                    TriggerClientEvent('zro-crimes:client:vangelico:updateelectricalboxes', -1, ElectricalBoxes[boxId], boxId)
                end
            else
                QBCore.Functions.Notify("I couldn't crack it, because it isn't open!", 'error', 7500)
            end
        end
    end
end)

RegisterNetEvent('zro-crimes:server:vangelico:requestupdate', function(type, boxId)
    local src = source
    if type == 'electricboxes' then
        if boxId then
            TriggerClientEvent('zro-crimes:client:vangelico:updateelectricalboxes', src, ElectricalBoxes[boxId], boxId) 
        end
    else
        DebugPrint("User requested an update that is not valid: "..type)
    end
end)

RegisterNetEvent('zro-crimes:server:vangelico:givewrittencard', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src).PlayerData
    local plyCid = Player.citizenid

    if plyCid then
        local symbols = Server_Shared.Vangelico.ElectricBoxes[CorrectBoxes[1].location]['symbols']
        local letter_one = symbols[1]
        local letter_two = symbols[2]
        print("Giving Card for Location One.")
        local itemdata = {['letter_one'] = letter_one, ['letter_two'] = letter_two}

        symbols = Server_Shared.Vangelico.ElectricBoxes[CorrectBoxes[2].location]['symbols']
        letter_one = symbols[1]
        letter_two = symbols[2]
        local itemdata2 = {['letter_one'] = letter_one, ['letter_two'] = letter_two}
        
        if itemdata and itemdata2 then
            TriggerEvent("zro-inventory:server:giveitem", plyCid, "crime_card_vangies", nil, 1, nil, json.encode(itemdata), nil, src, true)
            Wait(50)
            TriggerEvent("zro-inventory:server:giveitem", plyCid, "crime_card_vangies", nil, 1, nil, json.encode(itemdata2), nil, src, true)
        end
    end
end)


RegisterNetEvent('zro-crimes:server:vangelico:usewrittencard', function(source, id)
    local src = source
    local cardInfo = MySQL.query.await('SELECT * FROM player_inventory WHERE id = ?', {id})
    cardInfo = cardInfo[1]
    local metadata = json.decode(cardInfo.metadata)
    local data = {
        ['letter_one'] = metadata.letter_one,
        ['letter_two'] = metadata.letter_two,
    }
    TriggerClientEvent("zro-crimes:client:vangelico:showcard", src, data)
end)




AddEventHandler('onResourceStart', function(resource)
   if resource == GetCurrentResourceName() then
        local ElecBoxes = Config.Vangelico.ElectricBoxes
        for i = 1, #ElecBoxes, 1 do
            ElectricalBoxes[#ElectricalBoxes+1] = {
                opened = false,
                coords = ElecBoxes[i].prop_coords,
                itemOpenedWith = "none",
            }
        end
        Wait(1000)
        PickLocationsForUse()
    end
end)