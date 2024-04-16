local _resourceName = GetCurrentResourceName()
local library = exports['library']:LoadModule({
    "DebugPrint"
})

local ourSelection = {
    -- These will be the upgrades we want to install
    -- ["Armour"] = "Armor Upgrade 100%",
    ["Engine"] = "EMS Upgrade, Level 4",
    ["Transmission"] = "Race Transmission",
    ["Suspension"] = "Competition Suspension",
    ["Horns"] = "Sadtrombone Horn",
    ["Brakes"] = "Race Brakes",
    ["Lights"] = "Xenon Lights",
    ["Turbo"] = "Turbo Tuning",
    -- ["Wheels"] = "Sport/Endo V.1"
}

local function ApplyVehicleMod(vehicle, modType, mod)
    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, ("^7[^5Dev^7 - ^2Applying Mod^7] Mod Type #: ^2%s^7 || ^2Mod: %s^7 || ^2Type of Mod: %s^7"):format(modType, mod, type(mod)))

    if type(mod) == "boolean" then
        ToggleVehicleMod(vehicle, modType, mod)
    else
        SetVehicleMod(vehicle, modType, mod, false)
    end
end

local function PimpMyRide(reset)
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)

    if veh and veh ~= 0 then
        SetVehicleModKit(veh, 0)

        local color = (not reset) and colors.chrome or colors.matte["Black"]

        if not reset then
            for k, v in pairs(ourSelection) do
                local modType = upgrades[k].type
                local mod = upgrades[k].types[v].index
                ApplyVehicleMod(veh, modType, mod)
            end
            local wheelNum = 10
            -- Wheels --
            ApplyVehicleMod(veh, 23, wheelNum)
            SetVehicleColours(veh, color, color)
            ToggleVehicleMod(veh, upgrades["Lights"].type, true)
            SetVehicleXenonLightsColour(veh, upgrades["Lights"].xenonHeadlightColors["Red"].index)
            SetVehicleNumberPlateTextIndex(veh, 5) -- Yankton
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "Added Modifications To Car: "..GetEntityModel(veh))
            return true
        else
            SetVehicleColours(veh, color, color)
            ToggleVehicleMod(veh, upgrades["Lights"].type, false)
            SetVehicleXenonLightsColour(veh, upgrades["Lights"].xenonHeadlightColors["Default"].index)
            for k, v in pairs(ourSelection) do
                local modType = upgrades[k].type
                local mod = upgrades[k].types[v].index

                if type(mod) == "number" then
                    mod = -1
                end

                if type(mod) == "boolean" then
                    mod = false
                end

                ApplyVehicleMod(veh, modType, mod)
            end
            -- Wheels --
            ApplyVehicleMod(veh, 23, -1) 
            SetVehicleNumberPlateTextIndex(veh, -1) -- Default Plate
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "^2Reset Modifications To Car: ^5"..GetEntityModel(veh))
            return true
        end

    end

    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "Failed to Add Modifications As You Are Not Inside Of A Vehicle!")
end


RegisterCommand("addcarmods", function (source, args)
    print(json.encode(args))
    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "Add Car Mods: \n"..json.encode(args[1] or "No Args Provided, Default Adding Modifications"))
    PimpMyRide(args[1] == "reset" and true or false)

end, false)

RegisterCommand("resetcarmods", function (source, args)
    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, "Reset Car Mods Command Triggered!")
    PimpMyRide(true)
end, false)

exports['zro-keybinds']:InitKeybind('addcarmods', "Dev | Add Modifications To Car", 'keyboard', 'U') -- [
exports['zro-keybinds']:InitKeybind('resetcarmods', "Dev | Reset Modifications To Car", 'keyboard', 'RBRACKET') -- ]