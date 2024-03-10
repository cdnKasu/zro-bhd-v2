local QBCore = exports['zro-core']:GetCoreObject() -- Prolly Not Needed but this is just in case.

CreateThread(function()
    while true do
        Wait(100)
        SafeCodes = {
            [1] = Config.Alta1Code, -- Alta 1
            [2] = Config.Alta2Code, -- Alta 2
        }
    end
end)
QBCore.Functions.CreateCallback('elevators:isCombinationRight', function(_, cb, currentApartment)
    cb(SafeCodes[currentApartment])
end)