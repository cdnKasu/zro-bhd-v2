local function shutdownLoadScreen()
    print("Hiding Load Screen")
    SendLoadingScreenMessage(json.encode({
        eventName = "hideUi"
    }))
    Wait(1000)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
end

CreateThread(function ()
    DoScreenFadeOut(0)

    while not NetworkIsSessionStarted() do
        Wait(0)
    end

    Wait(1000)

    if NetworkIsSessionStarted() then
        shutdownLoadScreen()
        return
    end
end)