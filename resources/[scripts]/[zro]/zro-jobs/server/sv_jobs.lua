QBCore = exports['zro-core']:GetCoreObject()

local _resourceName = GetCurrentResourceName()
local modulesToRequest = {"DebugPrint", "JSON.Parse", "JSON.SQL.Convert"}
local library = exports['library']:LoadModule(modulesToRequest, false, function (errMsg)
    print("`library` encountered an issue while loading: "..errMsg)
end)

local PlayerJobs = {
    -- [cid] = {
    --     ["jobs"] = {
    --         ["up-n-atom"] = {
    --             onDuty = false,
    --             level = 1,
    --             label = "",
    --         }
    --     }
    -- }
}

local function GetJobData(jobId)
    if not jobId then
        return false, "JOB_ID_INVALID"
    end

    if not Config.Jobs[jobId] and not type(jobId) == "table" then
        return false, "JOB_DOESNT_EXIST"
    end

    local data

    if type(jobId) == "table" then
        data = {}

        for id, _ in pairs(jobId) do
            if Config.Jobs[id] then
                data[id] = Config.Jobs[id]
            end
        end

        return data
    end

    return Config.Jobs[jobId]
end exports("GetJobData", GetJobData)

local function GetPlayerJobs(plyCitizenId)
    if not plyCitizenId then
        return false, "INVALID_CITIZEN_ID"
    end

    if type(plyCitizenId) ~= "string" then
        local cid = tostring(plyCitizenId)
        if not cid then
            return false, "CITIZEN_ID_NOT_STRING"
        end
        plyCitizenId = cid
    end

    if not PlayerJobs[plyCitizenId] then
        return false, "PLAYER_DOESNT_EXIST"
    end

    return PlayerJobs[plyCitizenId]
end exports("GetPlayerJobs", GetPlayerJobs)

local function RequestSyncOnJobs(plyCitizenId)
    if not plyCitizenId or type(plyCitizenId) ~= "string" then
        return false, "INVALID_CITIZEN_ID"
    end

    plyCitizenId = tostring(plyCitizenId)
    if PlayerJobs[plyCitizenId] then
        if not PlayerJobs[plyCitizenId] then
            PlayerJobs[plyCitizenId] = {}
        end
    else
        PlayerJobs[plyCitizenId] = {}
        PlayerJobs[plyCitizenId] = {}
    end

    -- Fetch From SQL Data and Insert * into PlayerJobs Table
    local playerJobs = MySQL.query.await('SELECT `jobs` FROM `player_jobs` WHERE citizen_id = ?', {
        plyCitizenId,
    })

    if #playerJobs < 1 then
        MySQL.insert.await('INSERT INTO `player_jobs` (citizen_id, jobs) VALUES (?, ?)', {
            plyCitizenId, json.encode({})
        })
    end

    for k, job in pairs(playerJobs) do
        local jobId = k
        local lvl = tonumber(job.level)

        PlayerJobs[plyCitizenId] = {
            [jobId] = {
                level = lvl,
                label = Config.Jobs[jobId]["levels"][lvl].label,
                onDuty = false,
            },
        }

        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
                "^7[^4onResourceStart^7] - ^2Cached Job^7: (^2jobId^7:^5 %s ^7 | ^2citizenId^7:^5 %s ^7| ^2level^7:^5 %s ^7| ^2label^7:^5 %s^7)"):format(
                jobId, tostring(cid), lvl, Config.Jobs[jobId]["levels"][lvl].label
            ))
        end
    end

    -- Return the new jobs!
    return PlayerJobs[plyCitizenId]
end exports("RequestSyncOnJobs", RequestSyncOnJobs)

local function GetPlayerCurrentJob(plyCitizenId)
    local refreshed = false

    :: restart ::

    if PlayerJobs[plyCitizenId] then
        for _, job in pairs(PlayerJobs[plyCitizenId]) do
            if job.onDuty then
                return job
            end
        end

        return false, "NOT_ON_DUTY"
    else
        if refreshed then
            return false, "COULDNT_FETCH_JOB"
        end

        local promise = promise:new()

        promise:resolve(RequestSyncOnJobs(plyCitizenId))

        Citizen.Await(promise)

        refreshed = true

        if promise then
            goto restart
        end

        return false
    end
end exports("GetPlayerCurrentJob", GetPlayerCurrentJob)

local function PlayerHasJob(plySource, plyCitizenId, jobId)
    if (not plySource and not plyCitizenId) or not jobId then
        return false, "INVALID_ARGS"
    end

    if not plyCitizenId then
        local ply = QBCore.Functions.GetPlayer(plySource)
        if not ply then
            return false, "PLY_INVALID"
        end

        local cid = ply.PlayerData.citizenid
        if not cid then
            return false, "CITIZEN_ID_INVALID"
        end

        plyCitizenId = cid
    end

    local requestedSync = false

    :: restart_has_job ::

    if PlayerJobs[plyCitizenId] then
        if PlayerJobs[plyCitizenId][jobId] then
            return true, (PlayerJobs[plyCitizenId][jobId].onDuty or false)
        end
    elseif not requestedSync then
        local prom = promise:new()
        prom:resolve(RequestSyncOnJobs(plyCitizenId))
        Citizen.Await(prom)
        requestedSync = true
        goto restart_has_job
    end

    return false, "DOESNT_HAVE_JOB"
end exports("PlayerHasJob", PlayerHasJob)

local function SetDutyForJob(jobId, plySource, newDuty, isTemp)
    if not Config.Jobs[jobId] and not isTemp then
        return false, "JOB_DOESNT_EXIST"
    end

    local ply = QBCore.Functions.GetPlayer(plySource)
    if not ply then
        return false, "PLY_INVALID"
    end

    local cid = ply.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    local plyJobData

    if not isTemp then
        plyJobData = PlayerJobs[tostring(cid)][tostring(jobId)] or nil
    end

    print(json.encode(plyJobData))

    print(jobId or "no job id")

    if not plyJobData and not isTemp then
        return false, "DOESNT_HAVE_JOB"
    end

    print(json.encode(plyJobData))

    local plyState = Player(plySource).state

    if newDuty then
        plyState:set("onDuty", jobId, true)

        if not isTemp then
            if not plyJobData then
                return false, "DOESNT_HAVE_JOB"
            end
            plyState:set("job", {
                id = jobId,
                level = plyJobData.level,
                label = Config.Jobs[jobId]['levels'][plyJobData.level].label
            }, true)
            PlayerJobs[plyCitizenId][jobId].onDuty = true
        else
            plyState:set("job", {
                id = jobId,
                isTemp = true,
            }, true)
        end

        return true, "DUTY_SET"
    end

    plyState:set("job", false, true)
    plyState:set("onDuty", false, true)
    return true, "DUTY_SET"
end exports("SetDutyForJob", SetDutyForJob)

-- Do this retard @kylend
local function UpdatePlayerJobLevel(plySource, citizenId, jobId, newLevel, reason)
    if not plySource or not jobId or not newLevel then
        return false
    end

    local Ply

    if not citizenId then
        Ply = QBCore.Functions.GetPlayer(plySource)
        if not Ply then
            return false, "PLY_INVALID"
        end

        citizenId = Ply.PlayerData.citizenid
        if not citizenId then
            return false, "CITIZEN_ID_INVALID"
        end
    end

    if not PlayerJobs[citizenId][jobId] then
        return false, "DOESNT_HAVE_JOB"
    end

    local plyState = Player(plySource).state
    local plyJob
    local onDuty

    if plyState then
        if plyState.job then
            plyJob = plyState.job
            plyJob.level = newLevel
            plyState:set("job", plyJob, true)
        end

        onDuty = plyState.onDuty
    end

    local curLevel = PlayerJobs[citizenId][jobId].level or 1

    PlayerJobs[citizenId][jobId] = {
        onDuty = onDuty or false,
        level = newLevel or curLevel,
        label = Config.Jobs[jobId]["levels"][newLevel].label
    }

    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
            "^7[^4onResourceStart^7] - ^2Updated Job For Player ^7(^5%s^7): (^2jobId^7:^5 %s ^7| ^2level^7:^5 %s ^7| ^2label^7:^5 %s^7)"):format(
            tostring(citizenId), jobId, newLevel, Config.Jobs[jobId]["levels"][newLevel].label
        ))
    end

    local newJobs = json.encode(PlayerJobs[citizenId])

    -- Update In SQL:
    local affectedRows = MySQL.update.await('UPDATE player_jobs SET jobs = ? WHERE citizen_id = ?', {
        newJobs, citizenId
    })

    if affectedRows and #affectedRows > 0 then
        return true
    else
        return false
    end
end exports("UpdatePlayerJobLevel", UpdatePlayerJobLevel)

local function AddPlayerJob(plySource, jobId, level, reason)
    if not plySource or not jobId then
        return false, (not plySource and "PLY_SRC_INVALID" or "JOB_ID_INVALID")
    end

    local jobExists = Config.Jobs[jobId] and true or false
    if not jobExists then
        return false, "JOB_DOESNT_EXIST"
    end

    local Player = QBCore.Functions.GetPlayer(plySource)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    if not PlayerJobs[cid] then
        local p = promise:new()
        p:resolve(RequestSyncOnJobs(cid))
        Citizen.Await(p)
    end

    if not PlayerJobs[cid] then
        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
                "^7[^4onResourceStart^7] - ^2ERROR_CANNOT_GET_JOB^7 | ^5citizenId^7: (^2%s^7)"):format(
                tostring(cid)
            ))
        end
        return false, "ERROR_CANNOT_GET_JOB"
    end

    cid = tostring(cid)

    if PlayerJobs[cid] and PlayerJobs[cid][jobId] then
        return true, "ALREADY_HAS_JOB"
    end

    PlayerJobs[cid][jobId] = {
        onDuty = false,
        level = level,
        label = Config.Jobs[jobId]["levels"][level].label
    }

    if Shared.Debug then
        library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
            "^7[^4onResourceStart^7] - ^2Added Job For Player (^5%s^2) ^7: (^2jobId^7:^5 %s ^7| ^2level^7:^5 %s ^7| ^2label^7:^5 %s^7)"):format(
            tostring(cid), jobId, level, Config.Jobs[jobId]["levels"][level].label
        ))
    end

    local newJobs = json.encode(PlayerJobs[cid])

    -- Update In SQL:
    local affectedRows = MySQL.update.await('UPDATE player_jobs SET jobs = ? WHERE citizen_id = ?', {
        newJobs, cid
    })

    if affectedRows and #affectedRows > 0 then
        return true
    else
        return false
    end
end exports("AddPlayerJob", AddPlayerJob)

local function RemovePlayerJob(plySource, jobId, reason)
    if not plySource or not jobId then
        return false, (not plySource and "PLY_SRC_INVALID" or "JOB_ID_INVALID")
    end

    local jobExists = Config.Jobs[jobId] and true or false
    if not jobExists then
        return false, "JOB_DOESNT_EXIST"
    end

    local Player = QBCore.Functions.GetPlayer(plySource)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    cid = tostring(cid)

    local plyJobData = PlayerJobs[cid]

    if not plyJobData or not plyJobData[jobId] then
        return false, "DOESNT_HAVE_JOB"
    end

    if PlayerJobs[cid][jobId] then
        if PlayerJobs[cid][jobId].onDuty then
            local p = promise:new()
            promise:resolve(SetDutyForJob(jobId, plySource, false))
            Citizen.Await(p)
        end
    end

    PlayerJobs[cid][jobId] = nil

    local newJobs = json.encode(PlayerJobs[cid])

    -- Update In SQL:
    local affectedRows = MySQL.update.await('UPDATE player_jobs SET jobs = ? WHERE citizen_id = ?', {
        newJobs, cid
    })

    if affectedRows and #affectedRows > 0 then
        return true
    else
        return false
    end
end exports("RemovePlayerJob", RemovePlayerJob)

AddEventHandler('onResourceStart', function(resource)
    if resource == _resourceName then
        local playerJobs = MySQL.query.await('SELECT * FROM `player_jobs`')

        if Shared.Debug then
            library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
                "^7[^4onResourceStart^7] - Acquired SQL Data: \n%s"):format(
                json.encode(playerJobs)
            ))
        end

        for _, player in pairs(playerJobs) do
            local cid = player.citizen_id
            local plySQLJobs = library["JSON.SQL.Convert"](player.jobs)

            if not plySQLJobs then
                goto skip
            end

            plySQLJobs = json.decode(plySQLJobs)

            PlayerJobs[tostring(cid)] = {}

            for jobId, jobData in pairs(plySQLJobs) do
                local lvl = jobData.level

                PlayerJobs[tostring(cid)][jobId] = {
                    level = lvl,
                    label = Config.Jobs[jobId]["levels"][lvl].label,
                    onDuty = false,
                }

                if Shared.Debug then
                    library.DebugPrint(_resourceName, debug.getinfo(1, "l").currentline, (
                        "^7[^4onResourceStart^7] - ^2Cached Job^7: (^2jobId^7:^5 %s ^7 | ^2citizenId^7:^5 %s ^7| ^2level^7:^5 %s ^7| ^2label^7:^5 %s^7)"):format(
                        jobId, tostring(cid), lvl, Config.Jobs[jobId]["levels"][lvl].label
                    ))
                end
            end

            :: skip ::
        end
    end
end)

RegisterNetEvent("library:loaded", function(s)
    library = exports['library']:LoadModule(modulesToRequest, false, function (errMsg)
        print("`library` encountered an issue while loading: "..errMsg)
    end)
end)


-- Bunch of Test Commands

RegisterCommand("addjob", function (source, args)
    local jobId = args[1] or "up-n-atom"

    local success, err = AddPlayerJob(source, jobId, 1, "COMMAND")
    print(tostring(success), err and err or "Yay!")
end, false)

RegisterCommand("removejob", function (source, args)
    local jobId = args[1] or "up-n-atom"

    local success, err = RemovePlayerJob(source, jobId , "COMMAND")
    print(tostring(success), err and err or "Yay!")
end, false)


RegisterCommand("updatejob", function (source, args)
    local jobId = args[1] or "up-n-atom"
    
    local success, err = UpdatePlayerJobLevel(source, nil, jobId, 3, "COMMAND")

    print(tostring(success), err and err or "Yay!")
end, false)

RegisterCommand("getjobs", function (source, args)
    local jobId = args[1]

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    local jobs = GetPlayerJobs(cid)

    print(type(jobs) == "table" and json.encode(jobs) or jobs)
end, false)

RegisterCommand("getjob", function (source, args)
    local jobId = args[1]

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    local job = GetPlayerCurrentJob(cid)

    print(job)
end, false)


RegisterCommand("ondutyjob", function (source, args)
    local jobId = "salvage_temp"

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    local dutySet, err = SetDutyForJob(jobId, source, true, true)

    print(dutySet and "Success!" or "Failed to set duty! : ".. err)
end, false)

RegisterCommand("hasjob", function (source, args)
    local jobId = args[1] or "up-n-atom"

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        return false, "PLY_INVALID"
    end

    local cid = Player.PlayerData.citizenid
    if not cid then
        return false, "CITIZEN_ID_INVALID"
    end

    local dutySet, err = PlayerHasJob(source, cid, jobId)

    print(dutySet and "Success!" or "False, Return: ".. err)
end, false)