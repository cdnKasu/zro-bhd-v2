Loops = {
    -- [id] = {
        -- thread = CreateThread(function()
        --     while Loops[id].active do
        --         Wait(loopTime)
        --         func()
        --     end
        -- end)
        -- active = true,
        -- executeFunc = function(...)
        --     func(... or nil)
        -- end,
        -- destroy = function(shouldCache)
        --     Loops[id].active = false
        --     if not shouldCache then
        --         Loops[id] = nil
        --     end
        -- end,
        -- activate = function(id)
        --     if Loops[id] then

        --     end
        -- end
    -- },
}

Modules["Looper"] = function(id, loopTime, func, ...)
    if not id then
        id = #Loops + 1
    end

    if func then
        local arguments = ...

        if not loopTime then
            loopTime = 1000
        end

        Loops[id] = {}
        Loops[id].active = true
        Loops[id].executeFunc = function()
           func(arguments)
        end
        Loops[id].thread = CreateThread(function()
            while Loops[id].active do
                Wait(loopTime)
                func(arguments)
            end
        end)
        Loops[id].destroy = function(shouldCache)
            Loops[id].active = false
            if not shouldCache then
                Loops[id] = nil
            end
        end
        Loops[id].activate = function()
            if not Loops[id].active then
                Loops[id].active = true
                Loops[id].thread = CreateThread(function()
                    while Loops[id].active do
                        Wait(loopTime)
                        func(arguments)
                    end
                end)
            end
        end

        -- Return the table with loop.
        return Loops[id]
    end
end