Modules = {}

--- Export function that loads a specific requested module or the entire "library".
---@param moduleName string or table | "If table, it gets all modules requested, if string, it only returns that specific module, if nothing, it returns all modules."
---@return function "Returns the request module, or all modules."

function LoadModule(moduleName)
    if not moduleName then
        return Modules
    else
        if type(moduleName) == "table" then
            local toReturn = {}
            for i = 1, #moduleName, 1 do
                local key = moduleName[i]
                if Modules[key] then
                    toReturn[key] = Modules[key]
                end
            end
            return toReturn
        else
            return Modules[moduleName] or false
        end
    end
end

exports("LoadModule", LoadModule)

-- exports("LoadModule", function(moduleName)
--     if not moduleName then
--         if not Modules[moduleName] then
--             return false
--         else
--             return Modules
--         end
--     else
--         return Modules[moduleName]
--     end
-- end)


-- Once Loaded:
TriggerEvent("lib:client:loaded")