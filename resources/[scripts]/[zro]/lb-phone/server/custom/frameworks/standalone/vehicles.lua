if Config.Framework ~= "standalone" then
    return
end

---@param source number
---@return VehicleData[] vehicles # An array of vehicles that the player owns. You can view the data in lb-phone/server/apps/framework/garage.lua
function GetPlayerVehicles(source)
    return {}
end

---@param _source number
---@param _plate string
---@return boolean
function DoesPlayerOwnVehicle(_source, _plate)
    return false
end

---@param source number
---@param plate string
---@return table? vehicleData
function GetVehicle(source, plate)
    return nil
end
