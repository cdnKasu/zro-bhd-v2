ResourceName = GetCurrentResourceName()

Modules = exports['library']:LoadModule({"DebugPrint"})

RegisterNetEvent('zro-items:client:lockpickused', function(data, slot)
    Modules.DebugPrint(ResourceName, tostring(debug.getinfo(1, "l").currentline), "[Item Used] Lockpick Used: ".. json.encode(slot))
    TriggerEvent('ox_inventory:itemNotify', { data, 'ui_use', 1})
end)