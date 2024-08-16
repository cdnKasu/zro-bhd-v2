---@diagnostic disable-next-line
_resourceName = GetCurrentResourceName()

-- Variables
---@diagnostic disable-next-line
_playerPed = PlayerPedId() -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("ped", function(key)
   _playerPed = key ---@diagnostic disable-line
end)

---@diagnostic disable-next-line
_playerVeh = 0 -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("vehicle", function(key)
    _playerVeh = key ---@diagnostic disable-line
end)
---@diagnostic disable-next-line
_playerSeat = nil -- This being global or local soley depends on the scope of your script, if there is multiple client/*.lua(s) then make this global. 
lib.onCache("seat", function(key)
    _playerSeat = key ---@diagnostic disable-line
end)

Modules = {}

--- Loads a specified / multiple modules. 
---@param moduleName string|table | "If table, it gets all modules requested, if string, it only returns that specific module, if nothing, it returns all modules."
---@return table|boolean "Returns the request module, or all modules."
function LoadModule(moduleName, debugPrints, errCb)
    debugPrints = debugPrints and true or false

    if not moduleName then
        -- If we don't have specific modules requested, we will return all of them. For memory sake, let's try not to do this that often.
        return Modules
    else
        -- Check if we are requesting one modules, or multiple.
        if type(moduleName) == "table" then
            -- If it's multiple then we'll loop through them and add each module to a local table
            local toReturn = {}

            for i = 1, #moduleName, 1 do
                local key = moduleName[i]

                -- If that module exists, add it with the same name to the toReturn table.
                if Modules[key] then
                    toReturn[key] = Modules[key]

                    if Modules["DebugPrint"] and debugPrints then
                        Modules["DebugPrint"](
                            _resourceName, debug.getinfo(1, "l").currentline,
                            string.format(moduleExists and "^7[^5Library^7.^2LoadModule^7] - ^2Successfully Loaded Module ^7(^2%s^7)", moduleName) 
                            or
                            string.format("^7[^5Library^7.^2LoadModule^7] - ^1Failed to Load Module ^7(^5%s^7)", moduleName)
                        )
                    end
                end
            end

            -- Return all modules requested.
            return toReturn
        else
            local moduleExists = Modules[moduleName] and true or false

            if Modules["DebugPrint"] and debugPrints then
                Modules["DebugPrint"](
                    _resourceName, debug.getinfo(1, "l").currentline,
                    string.format(moduleExists and "^7[^5Library^7.^2LoadModule^7] - ^2Successfully Loaded Module ^7(^2%s^7)", moduleName) 
                    or
                    string.format("^7[^5Library^7.^2LoadModule^7] - ^1Failed to Load Module ^7(^5%s^7)", moduleName)
                )
            end

            local toReturn = moduleExists and Modules[moduleName] or false

            if not toReturn then
                errCb(string.format("^7[^5Library^7.^2LoadModule^7] - ^1Failed to Load Module ^7(^5%s^7)", moduleName))
            end

            -- If there is only one module requested, then return that one, if it doesn't exist, then return false.
            return toReturn
        end
    end
end

exports("LoadModule", LoadModule)

local function RefreshExports()
    for key, func in pairs(Modules) do
        local export = ('__cfx_export_'.._resourceName..'_%s'):format(key)
        AddEventHandler(export, function(cb)
            cb(function(...)
                return func(...)
            end)
        end)
        print("Created Export ("..export..") For Function: "..key)
    end
end

-- Once Loaded --
AddEventHandler('onResourceStart', function(resource)
    if resource == _resourceName then
        Wait(5000)
        RefreshExports()
        TriggerEvent("library:client:loaded")
    end
end)

