local activeRun = false
local runData = {}

local function getZone()
    
end

local key = "TRASH"

local function jobStarted(data)
    
end

AddEventHandler(("zro-jobs:client:%s:jobStarted"):format(key), function (data)
    jobStarted(data)
end)