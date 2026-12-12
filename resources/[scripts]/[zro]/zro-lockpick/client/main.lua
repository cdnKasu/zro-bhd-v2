local lockpickCallback = nil

AddEventHandler('zro-lockpick:client:openLockpick', function(callback)
    lockpickCallback = callback
    openLockpick(true)
end)

RegisterNUICallback('callback', function(data, cb)
    openLockpick(false)
    local callback = lockpickCallback
    lockpickCallback = nil
    if callback then
        callback(data.success)
    end
    cb('ok')
end)

-- Cancelled (ESC): callback(nil) so the caller can stop its animation without counting a fail.
RegisterNUICallback('exit', function(_, cb)
    openLockpick(false)
    local callback = lockpickCallback
    lockpickCallback = nil
    if callback then
        callback(nil)
    end
    cb('ok')
end)

openLockpick = function(bool)
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        action = "ui",
        toggle = bool,
    })
    SetCursorLocation(0.5, 0.2)
    lockpicking = bool
end