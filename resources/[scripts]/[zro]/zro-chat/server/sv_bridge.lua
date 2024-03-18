-- Bridge Base FiveM Commands into our custom chat.
RegisterServerEvent('__cfx_internal:commandFallback')
AddEventHandler('__cfx_internal:commandFallback', function(command)
    -- local name = GetPlayerName(source)

    -- TriggerEvent('chatMessage', source, name, '/' .. command)

    -- if not WasEventCanceled() then
    --     TriggerClientEvent('chatMessage', -1, name, { 255, 255, 255 }, '/' .. command) 
    -- end

    -- CancelEvent()

    print(command)

    if not WasEventCanceled() then
        -- TriggerClientEvent('chatMessage', -1, name, { 255, 255, 255 }, '/' .. command) 
        print("Not cancelled.")
    end

    CancelEvent()
end)