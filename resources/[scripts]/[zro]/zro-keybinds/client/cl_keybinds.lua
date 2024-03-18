local function IsCommandValid(commandString)
    local registeredCommands = GetRegisteredCommands()
    local NumberOfCommands = #registeredCommands
    for i = 1, NumberOfCommands, 1 do
        if registeredCommands[i].name == commandString then
            return true
        end
        if i == NumberOfCommands then
            return false
        end
    end
end
-- Exports
exports('IsCommandValid', IsCommandValid)

-- Initialize a Keybind.
--- Creates a keybind for players, if they already don't have this keybind.
---@param command string // function reference
---@param description string
---@param mapper string
---@param key string
---@return boolean
local function InitKeybind(command, description, mapper, key, isFuncLabel)
    if not command or not key or not description then
        return false
    else
        local isCommandFunc = type(command) == "function"
        local isValid = isCommandFunc or IsCommandValid(command)
        if not isValid then
            return false
        end

        if mapper == nil then
            mapper = 'keyboard'
        end

        if isCommandFunc then
            local registeredCommands = GetRegisteredCommands()
            local NumberOfCommands = #registeredCommands
            isFuncLabel = isFuncLabel or math.random(999999)
            RegisterCommand(string.format("+zro-keybinds_%s_%s_%s_%s", NumberOfCommands, mapper, key, isFuncLabel), function(source, args, raw)
                command(source, args, raw)
            end, false)
        end

        RegisterKeyMapping(
            command --[[ string ]], 
            description --[[ string ]], 
            mapper --[[ string ]], 
            key --[[ string ]]
        )

        local keymapData = {
            commandString = command_name,
            description = description,
            mapper = mapper,
            key = key,
        }

        print("Success! Keymapping Registered:")
        print(json.encode(keymapData))
    end
end

exports('InitKeybind', InitKeybind)