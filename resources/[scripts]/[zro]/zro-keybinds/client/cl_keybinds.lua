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
---@param commandString string
---@param description string
---@param mapper string
---@param key string
---@return boolean
local function InitKeybind(commandString, description, mapper, key)
    if not commandString or not key or not description then
        return false
    else
        local isValid = IsCommandValid(commandString)
        if not isValid then
            return false
        end
        
        if mapper == nil then
            mapper = 'keyboard'
        end

        RegisterKeyMapping(
            commandString --[[ string ]], 
            description --[[ string ]], 
            mapper --[[ string ]], 
            key --[[ string ]]
        )

        local keymapData = {
            commandString = commandString,
            description = description,
            mapper = mapper,
            key = key,
        }

        print("Success! Keymapping Registered:")
        print(json.encode(keymapData))
    end
end

exports('InitKeybind', InitKeybind)