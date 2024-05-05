-- local QBCore = exports['zro-core']:GetCoreObject()

-- local Chat = {
--     SendSystemMessage = function (source, label, message)
--         if not label then
--             label = "System"
--         end

--         if not message then
--             return false, "No message provided."
--         end

--         TriggerClientEvent("zro-chat:client:sendchatmessage", source, label, message)

--         return true, string.format("Succesfully triggered system message (%s) with the label (%s) for player (%s)", message, label, source)
--     end,
-- }

-- local function PlayerHasPermissionForCommand(command, src)
--     -- Get is Admin etc.
--     if IsPlayerAceAllowed(src, ('command.%s'):format(command)) then
--         return true
--     end

--     return true
-- end

-- ---comment
-- ---@param command string; The name of the command (admin, etc.)
-- ---@param data table; Table with a description and a permissionLevel for that command
-- ---@return boolean
-- ---@return string
-- local RegisteredCommands = {}

-- local Commands = {
--     RegisterCommand = function(command, func, args, data)
--         if not command then
--             return
--         end

--         print(command)

--         print(tostring(func))

--         print(json.encode(args or {}))

--         print(json.encode(data or {}))

--         if not func then
--             print(string.format("Attempt to register command (%s) was unsuccessful, as there is no function reference.", command))
--             return
--         end

--         if not data then
--             print(string.format("Attempt to register command (%s) was unsuccessful, as there is no command data.", command))
--             return
--         end

--         if not data.description then
--             data.description = "No description."
--         end

--         RegisterCommand(command, function(source, args, raw)
--             if not PlayerHasPermissionForCommand(command, source) then
--                 return
--             end
--             func(source, args or -1, raw)
--         end)

--         RegisteredCommands[command] = {
--             command = command,
--             description = data.description,
--             args = args or {},
--             func = true,
--             permissionLevel = data.permissionLevel or false,
--         }

--         return true, string.format("Successfully Registered Command: (Name: %s) | (Function Reference: %s) | (Description: %s) | (Permission Level: %s)", command, json.encode(func), data.description, data.permissionLevel)
--     end,

-- }

-- local function RegisterNewCommand(command, func, args, data)
--     Commands.RegisterCommand(command, func, args, data)
-- end

-- exports("RegisterNewCommand", RegisterNewCommand)

-- local function GetCommandsForPlayer(src)
--     local commandsList = {}

--     for k, command in pairs(RegisteredCommands) do

--         print("Command #"..k.." of "..#RegisteredCommands)
--         print(json.encode(command))

--         if command.permissionLevel then
--             if not PlayerHasPermissionForCommand(command.name, src) then
--                 return false
--             end
--         end

--         commandsList[#commandsList+1] = command
--     end

--     return commandsList or {}
-- end

-- local function refreshCommandsForPlayer(src)
--     local commands = GetCommandsForPlayer(src)
    
--     print("refreshCommandsForPlayer("..source..")")
--     print(json.encode(commands))

--     TriggerClientEvent("zro-chat:client:updateCommandList", src, commands)

--     return true
-- end

-- lib.callback.register('zro-chat:server:callbacks:commandentered', function(source, data)
--     print(source.." is attempting to execute a command with data: "..json.encode(data))

--     local commandToExecute = data.command

--     if not RegisteredCommands[commandToExecute] then
--         Chat.SendSystemMessage(source, "System", string.format("Couldn't find command (%s)!", commandToExecute))
--         return
--     end

--     if not PlayerHasPermissionForCommand(commandToExecute, source) then
--         -- Log Player Attempt Execute Command Without Permission
--         return false, false
--     end

--     local wasExecuted, message = lib.callback.await('zro-chat:client:callback:executecommand', source, commandToExecute, data.args or {})

--     return wasExecuted, message
-- end)

-- lib.callback.register('zro-chat:server:callbacks:refreshcommands', function(source)
--     refreshCommandsForPlayer(source)
-- end)

-- RegisterNewCommand("testcommand", function(source, args, raw)
--     print(string.format("%s Executed A Command: testcommand with the args: %s", source, json.encode(args)))

--     print("Dick and Balls")
-- end, {
--     {
--         label = "Lorem",
--         description = "Lorem Ipsum Of.",
--     },
-- }, {
--     description = "A test command.",
-- })

-- RegisterNewCommand("listCommands", function (source, args, raw)
--     for num, command in pairs(RegisteredCommands) do
--         print(string.format("Command (%s): %s"), num, json.encode(command))
--     end
-- end, nil, {
--     description = "Lists all registered commands in the zro-chat/server/sv_chat.lua",
-- })
