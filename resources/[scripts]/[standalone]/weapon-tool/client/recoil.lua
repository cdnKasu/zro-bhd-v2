local showBulletHits = true
local bulletHits = {}

CreateThread(function()
    while true do
        Wait(0)
        local playerPed = PlayerPedId()

        if IsControlPressed(0, 24) then
            local _, hitCoords = GetPedLastWeaponImpactCoord(playerPed)

            if showBulletHits and hitCoords then
                local hitData = {
                    coords = hitCoords,
                    timer = GetGameTimer() + 10000,
                }

                table.insert(bulletHits, hitData)
            end
        end

        for i = #bulletHits, 1, -1 do
            local hitData = bulletHits[i]

            if showBulletHits and hitData.timer > GetGameTimer() then
                DrawMarker(28, hitData.coords.x, hitData.coords.y, hitData.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.05, 0.05, 255, 0, 0, 200, false, false, 2, false, nil, nil, false)
            else
                table.remove(bulletHits, i)
            end
        end
    end
end)

-- Toggle the bullet hits display
RegisterCommand("togglebullethits", function()
    showBulletHits = not showBulletHits
    local status = showBulletHits and "enabled" or "disabled"
    TriggerEvent("chatMessage", "SYSTEM", {255, 0, 0}, "Bullet hits display " .. status)
end, false)
