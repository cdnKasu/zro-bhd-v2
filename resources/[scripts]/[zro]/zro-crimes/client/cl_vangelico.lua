local ElectricBoxZones = {}
local ElectricalBoxes = {}

local function BoltCutterAnimation(electricBoxObj)
    local scene
    local playerped = PlayerPedId()
    local animDict = "anim@scripted@heist@ig4_bolt_cutters@male@"

    LoadAnimDict(animDict)
    local cutter = GetHashKey("h4_prop_h4_bolt_cutter_01a")
    LoadModel(cutter)

    local isPedFacingObj = IsPedFacingEntity(playerped, electricBoxObj, 35.0)
    print(isPedFacingObj)

    if not isPedFacingObj then
        TaskTurnPedToFaceEntity(playerped, electricBoxObj, 1500)
        Wait(1500)
    end

    QBCore.Functions.Progressbar('opening_electrical_box', 'Popping the lock!', 5780, false, false, { -- Name | Label | Time | useWhileDead | canCancel
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, {}, {}, {}, function() end, function() end)
    local playercoords, pedRotation = GetEntityCoords(playerped), GetEntityRotation(playerped)
    local offset = GetOffsetFromEntityInWorldCoords(playerped, 0.0, 0.6, 0.0)
    local scenePos = vector3(offset.x, offset.y, offset.z + 0.2)
    local sceneRot = pedRotation
    cutter = CreateObject(cutter, playercoords, 1, 1, 0)
    scene = NetworkCreateSynchronisedScene(scenePos, sceneRot, 2, true, false, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(playerped, scene, animDict, "action_male", 4.0, -4.0, 1033, 0, 1000.0, 0)
    NetworkAddEntityToSynchronisedScene(cutter, scene, animDict, "action_cutter", 1.0, -1.0, 1148846080)
    NetworkStartSynchronisedScene(scene)
    Wait(450)
    TriggerEvent('zro-inventory:attached:hidespecificitem', 'bolt_cutters', 5100)
    Wait(5350)
    NetworkStopSynchronisedScene(scene)
    DeleteEntity(cutter)
end

local function GetInteractionLabel(boxId)
    if ElectricalBoxes[boxId] and ElectricalBoxes[boxId].opened then
        if ElectricalBoxes[boxId].itemOpenedWith == "thermite_charge" then
            return "Burnt Electrical Box"
        end
        return "Opened Electrical Box"
    else
        return "Electrical Box"
    end
end

local function CreateElectricalBoxObjects()
    for curIndex = 1, #Config.Vangelico.ElectricBoxes, 1 do
        local cur = Config.Vangelico.ElectricBoxes[curIndex]
        local objToSpawn = joaat(cur['prop'])
        local objCoords = cur['prop_coords']
        local objHeading = cur['prop_heading']
        local tableKey = #ElectricalBoxes+1
        local GeneratedName = "vangelico_electric_box_"..tableKey
        LoadModel(objToSpawn)
        ElectricalBoxes[tableKey] = {}
        ElectricalBoxes[tableKey].obj = CreateObject(objToSpawn, objCoords, false, 1, 0)
        if ElectricalBoxes[tableKey].obj then
            SetEntityHeading(ElectricalBoxes[tableKey].obj, objHeading)
            SetEntityAsMissionEntity(ElectricalBoxes[tableKey].obj, 0, 0)
            -- PlaceObjectOnGroundProperly(ElectricalBoxes.obj)
            FreezeEntityPosition(ElectricalBoxes[tableKey].obj, true)
            exports['zro-target']:AddTargetEntity(ElectricalBoxes[tableKey].obj, {
                options = {
                    {
                        type = "client",
                        action = function()
                            if Config.Debug['print'] then
                                print("Triggered Target Function @ PZ: "..GeneratedName.." ")
                            end
                            QBCore.Functions.Notify('dick', 'error', 7500)
                            TriggerServerEvent('zro-crimes:server:vangelico:openelectricalbox', tableKey, 'thermite_charge')
                        end,
                        icon = "fas fa-fire-flame-curved",
                        label = 'Burn Lock',
                        interactionLabel = GetInteractionLabel(tableKey),
                        canInteract = function()
                            if not ElectricalBoxes[tableKey] or not ElectricalBoxes[tableKey].opened then
                                return exports['zro-inventory']:HasItem("thermite_charge", 1)
                            else
                                return false
                            end
                        end,
                    },
                    {
                        type = "client",
                        action = function()
                            if Config.Debug['print'] then
                                print("Triggered Target Function @ PZ: "..GeneratedName.." ")
                            end

                            local itemInfo = exports['zro-inventory']:getItemInfoFromItemListById("bolt_cutters");
                            local clientItemInfo = exports['zro-inventory']:GetInfoForFirstItemOfName("bolt_cutters");

                            local Item = {
                                id = clientItemInfo.id,
                                quality = clientItemInfo.quality,
                                decayrate = itemInfo.decayrate,
                            }

                            if Item.quality > 0 then
                                QBCore.Functions.TriggerCallback('zro-inventory:server:hasItem', function(result)
                                    if result then
                                        BoltCutterAnimation(ElectricalBoxes[tableKey].obj)
                                        --Stuff goes here
                                        QBCore.Functions.Notify('Popped the lock!', 'success')
                                        TriggerServerEvent('zro-crimes:server:vangelico:openelectricalbox', tableKey, 'bolt_cutters', Item)
                                        ClearPedTasks(PlayerPedId())
                                    else
                                        print("They do not have the bolt cutters!")
                                    end
                                end, "bolt_cutters", 1)
                            else
                                QBCore.Functions.Notify("My bolt cutters are damaged!", 'error')
                            end
                        end,
                        icon = "fas fa-cut",
                        label = 'Cut Lock',
                        interactionLabel = GetInteractionLabel(tableKey),
                        canInteract = function()
                            -- return true
                            if not ElectricalBoxes[tableKey] or not ElectricalBoxes[tableKey].opened then
                                return exports['zro-inventory']:HasItem("bolt_cutters", 1)    
                            else
                                return false
                            end
                        end,
                    },
                    {
                        type = "client",
                        action = function()
                            if Config.Debug['print'] then
                                print("Triggered Target Function @ PZ: "..GeneratedName.." ")
                                print("User is interacting with electronics!")
                            end

                            if not exports['zro-inventory']:HasItem("electronic_relay", 1) then
                                QBCore.Functions.Notify("I don't have anything to connect to this!", 'error')
                                return
                            else
                                local untangle = exports['untangle']:StartUntangleGame()
                                local ped = PlayerPedId()
                                if untangle then
                                    QBCore.Functions.Notify('I got it!', 'success', 7500)
                                    
                                else
                                    SetPedToRagdoll(ped, 5500, 5500, 0, false, false, false)
                                end
                            end 
                        end,
                        icon = "fas fa-bolt",
                        label = 'Tamper with Electronics',
                        interactionLabel = "Opened Electrical Box",
                        canInteract = function()
                            -- print(CurrentBox, ElectricalBoxes[CurrentBox].opened)
                            if ElectricalBoxes[tableKey] and ElectricalBoxes[tableKey].opened then
                                return true
                            else
                                return false
                            end
                        end,
                    },
                },
                distance = 1.5
            })
        else
            print("An error occured: "..GeneratedName.." was not correctly spawned.")
        end
  
    end
end

-- RegisterNetEvent('zro-crime:client:vangelico:initialize', function(data)
    
-- end)

RegisterNetEvent('zro-crimes:client:vangelico:showcard', function(data)
    if data then
        local letter_one = data.letter_one
        local letter_two = data.letter_two
        if letter_one and letter_two then
            print("Showing Card with Data: "..json.encode(data))
            SendNUIMessage({action = "showcard", letter_one = letter_one, letter_two = letter_two})
            SetNuiFocus(true, true)
        else
            QBCore.Functions.Notify('This card is too damaged to read.', 'error', 7500)
        end
    else
        print("data invalid.")
    end
end)


RegisterNetEvent('zro-crimes:client:vangelico:updateelectricalboxes', function(data, boxId)
    if not data then return end
    if not boxId then return end
    if ElectricalBoxes[boxId] then
        if data.itemOpenedWith ~= nil then
            ElectricalBoxes[boxId].itemOpenedWith = data.itemOpenedWith
        end

        if data.opened ~= nil then
            ElectricalBoxes[boxId].opened = data.opened
        end

        if data.hacked ~= nil then
            ElectricalBoxes[boxId].hacked = data.hacked
        end

        DebugPrint("New Data: "..json.encode(data))
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    CreateElectricalBoxObjects()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    for i = 1, #ElectricalBoxes, 1 do
        DeleteObject(ElectricalBoxes[i].obj)
    end
end)

RegisterCommand('givecard', function ()
    TriggerServerEvent('zro-crimes:server:vangelico:givewrittencard')
end, false)