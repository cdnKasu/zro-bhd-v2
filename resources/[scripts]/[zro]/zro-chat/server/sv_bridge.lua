AddEventHandler('__cfx_internal:commandFallback', function(command)
    local name = GetPlayerName(source)

    TriggerEvent('chatMessage', source, name, '/' .. command)

    if not WasEventCanceled() then
        TriggerClientEvent('chatMessage', -1, name, { 255, 255, 255 }, '/' .. command) 
    end

    CancelEvent()
end)


-- Command Data:
local commandHelp = {
    ["commandName"] = {
        help = "This command is an example command!",
        params = {
            ["argument_1"] = {help = "this is argument 1", required = true},
            ["argument_2"] = {help = "this is argument 2"},
            -- etc...
        }
    }
}

-- command suggestions for clients

local function refreshCommands(player)
    if GetRegisteredCommands then
        local registeredCommands = GetRegisteredCommands()
        local suggestions = {}

        for _, command in ipairs(registeredCommands) do
            if IsPlayerAceAllowed(player, ('command.%s'):format(command.name)) then
                local help = {}
                if commandHelp[command.name] then
                    help = commandHelp[command.name]
                end

                table.insert(suggestions, {
                    name = command.name,
                    help = help.help or '',
                    params = help.params and help.params or false,
                })
            end
        end

        TriggerClientEvent('chat:addSuggestions', player, suggestions)
    end
end

local function AddCommandData(commandName, help, params)
    if not commandName or not help then
        return false, "ARGS_NOT_FILLED"
    end

    if commandHelp[commandName] then
        return false, "ALREADY_REGISTERED"
    end

    local data = {
        help = tostring(help) or "No Description Provided.",
        params = {},
    }

    if params then
        for k, v in pairs(params) do
            if v.help then
                if not data.params[k] then
                    data.params[k] = {
                        name = v.name,
                        help = v.help,
                        required = v.required and true or false
                    }
                else
                    print(("Command Parameter (%s) is already registered!"):format(k))
                end
            end
        end
    end

    commandHelp[commandName] = data
end exports("AddCommandData", AddCommandData)

AddEventHandler('chat:init', function()
    Wait(5000)
    refreshCommands(source)
end)

AddEventHandler('onServerResourceStart', function(resName)
    Wait(500)

    for _, player in ipairs(GetPlayers()) do
        refreshCommands(player)
        print("refreshCommands for player: "..player)
    end
end)