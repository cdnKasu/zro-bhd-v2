Modules["LoadModel"] = function (model)
    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(5)
        if HasModelLoaded(model) then
            return true
        end
    end
end