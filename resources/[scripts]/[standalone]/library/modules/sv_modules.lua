Modules = {}

--- Export function that loads a specific requested module or the entire "library".
---@param moduleName string : the name of the requested module.
---@return function "Returns the request module, or all modules."

exports("LoadModule", function(moduleName)
    if not moduleName then
        if not Modules[moduleName] then
            return false
        else
            return Modules
        end
    else
        return Modules[moduleName]
    end
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        Wait(5000)
        Startup()
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
       Modules["Database"].ForceSave()
    end
end)