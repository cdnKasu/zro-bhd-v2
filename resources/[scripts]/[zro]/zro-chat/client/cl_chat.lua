local chatReady = false
local IsChatVisible = false
local Modules = exports['library']:LoadModule({"DebugPrint"})

local function ToggleChatVisibility()
    IsChatVisible = not IsChatVisible
    SendNUIMessage({
        action = "toggleVisibility",
        newState = IsChatVisible,
    })
	SetNuiFocus(IsChatVisible, IsChatVisible)
end

RegisterNetEvent('zro-chat:client:updateCommandList', function(commandList)
  --  print("attempting to update command list with data: "..json.encode(commandList))

    SendNUIMessage({
        action = 'updateList',
        commandList = commandList,
    })
end)

-- -- NUI Callbacks
RegisterNUICallback('toggleVisibility', function(data, cb)
    if data.state then
        SetNuiFocus(true, true)
        IsChatVisible = true
    else
        SetNuiFocus(false, false)
        IsChatVisible = false
    end

    cb('ok')
end)

RegisterNUICallback('executeCommand', function(data, cb)
 --   print(json.encode(data))

    -- SetNuiFocus(hasFocus, hasCursor)

    local command = data.command

    if not command then
        -- Command Doesn't Exist!
        return
    end

    local args = data.args or {}

    -- lib.callback('zro-chat:server:callbacks:commandentered', false, function(hasPermission, executed)
    --     if not hasPermission then
    --         -- You don't have proper permissions!
    --         return
    --     end

    --     if executed then
    --         print(string.format("Command (%s) was properly executed with arguments %s", command, json.encode(args)))
    --     else
    --         print(string.format("Command (%s) was not properly executed."))
    --     end

    -- end, {
    --     command = command,
    --     args = args
    -- })

    -- args = stringJoin(args)

   -- print(json.encode(args), args:sub(2))

    ExecuteCommand(args)

    if IsChatVisible then
        ToggleChatVisibility()
    end

    cb('ok')
end)

lib.callback.register('zro-chat:client:callback:executecommand', function(command, args)
    if not command then
        return false, "Command Doesn't Exist!"
    end

   -- print("Attempt Execute Command: "..command, "with args: "..json.encode(args))
    
    ExecuteCommand(command, args or {})

    return true, "Successfully executed command."
end)

RegisterNUICallback('ui_ready', function(data, cb)
    -- TriggerServerEvent('chat:init')

    chatReady = true


    SendNUIMessage(json.encode({
        event = 'updateList',
        data = {commandList = data.commandList},
    }, {}))


    cb('ok')
end)

RegisterNetEvent('lib:client:loaded', function()
    Modules = exports['library']:LoadModule({"DebugPrint"})
end)

RegisterCommand("+open_text_chat", function ()
    if IsPauseMenuActive() then
        Modules["DebugPrint"](GetCurrentResourceName(), tostring(debug.getinfo(1, "l").currentline), "[CHAT] - Blocking Chat | Pause Menu Is Active")
        return
    end
    if not IsChatVisible then
        ToggleChatVisibility()
        Modules["DebugPrint"](GetCurrentResourceName(), tostring(debug.getinfo(1, "l").currentline), "[CHAT] - Opening Chat")
    end
end, false)

exports['zro-keybinds']:InitKeybind("+open_text_chat", "Hud | Use Text Chat", 'keyboard', 'T', "chat")

RegisterCommand("refreshcommands", function (source, args, raw)
    lib.callback('zro-chat:server:callbacks:refreshcommands', false, function()
      --  print("Refreshed Commands!")
    end)
end, false)

CreateThread(function()
    SetTextChatEnabled(false)
end)

local addSuggestion = function(name, help, params)
    -- SendNUIMessage({
    --     type = 'ON_SUGGESTION_ADD',
    --     suggestion = {
    --         name = name,
    --         help = help,
    --         params = params or nil
    --     }
    -- })
    SendNUIMessage({
        action = 'ON_SUGGESTION_ADD',
        commandData = {
            name = name,
            help = help,
            params = params or nil
        },
    }, {})
end
exports('addSuggestion', addSuggestion)
RegisterNetEvent("chat:addSuggestion")
AddEventHandler('chat:addSuggestion', addSuggestion)

RegisterNetEvent("chat:addSuggestions")
AddEventHandler('chat:addSuggestions', function(suggestions)
    for _, suggestion in ipairs(suggestions) do
        SendNUIMessage({
            action = 'ON_SUGGESTION_ADD',
            commandData = suggestion,
        })
    end
end)

AddEventHandler('chat:removeSuggestion', function(name)
--   SendNUIMessage({
--     type = 'ON_SUGGESTION_REMOVE',
--     name = name
--   })
  SendNUIMessage({
    action = 'ON_SUGGESTION_REMOVE',
    commandData = {
        ["name"] = name
    },
}, {})
end)