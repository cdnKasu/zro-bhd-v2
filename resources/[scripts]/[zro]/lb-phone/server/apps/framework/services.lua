-- Get open companies
local lastRefresh = 0
local refreshInterval = 60 -- refresh at most once every 60 seconds

RegisterLegacyCallback("services:getOnline", function(_, cb)
    if (lastRefresh + refreshInterval) < os.time() and RefreshCompanies then
        RefreshCompanies()
        lastRefresh = os.time()
    end

    cb(Config.Companies.Services)
end)

---@return ServiceCompany[]
RegisterCallback("services:getAddedCompanies", function()
    local addedCompanies = {}

    for i = 1, #Config.Companies.Services do
        local company = Config.Companies.Services[i]

        if company.resource then
            addedCompanies[#addedCompanies + 1] = company
        end
    end

    return addedCompanies
end)

---@param company ServiceCompany
---@return boolean success
---@return string? errorMessage
exports("AddCompany", function(company)
    if type(company?.job) ~= "string" then
        return false, "No job provided"
    end

    if type(company.name) ~= "string" then
        return false, "No name provided"
    end

    if GetServiceCompany(company.job) then
        return false, "Company already exists"
    end

    ---@type ServiceCompany
    local addedCompany = {
        job = company.job,
        name = company.name,
        icon = company.icon,
        customIcon = company.customIcon,
        canCall = company.canCall,
        canMessage = company.canMessage,
        bossRanks = company.bossRanks,
        location = company.location,
        quickReplies = company.quickReplies,
        resource = GetInvokingResource()
    }

    Config.Companies.Services[#Config.Companies.Services + 1] = addedCompany

    if RefreshCompanies then
        RefreshCompanies()
    end

    TriggerClientEvent("phone:services:companyAdded", -1, addedCompany)

    return true
end)

---@param job string
---@return boolean success
---@return string? errorMessage
exports("RemoveCompany", function(job)
    local resource = GetInvokingResource()
    local company = GetServiceCompany(job)

    if not company then
        return false, "Company does not exist"
    end

    if company.resource ~= resource then
        return false, "Company was not added by " .. resource
    end

    local _, index = table.contains(Config.Companies.Services, company)

    table.remove(Config.Companies.Services, index)
    TriggerClientEvent("phone:services:companyRemoved", -1, job)

    return true
end)

AddEventHandler("onResourceStop", function(resource)
    local services = Config.Companies.Services

    for i = #services, 1, -1 do
        local company = services[i]

        if company.resource == resource then
            table.remove(services, i)
            TriggerClientEvent("phone:services:companyRemoved", -1, company.job)
        end
    end
end)

-- Messages
local function GetChannel(company, phoneNumber)
    local channel = MySQL.scalar.await("SELECT id FROM phone_services_channels WHERE company = ? AND phone_number = ?", { company, phoneNumber })

    if channel then
        return channel
    end

    return MySQL.insert.await("INSERT INTO phone_services_channels (company, phone_number) VALUES (?, ?)", { company, phoneNumber })
end

---@class ServicesChannel
---@field company string
---@field phone_number string

---@param channelId number
---@param source number
---@param phoneNumber string
---@return ServicesChannel?
local function GetChannelIfParticipant(channelId, source, phoneNumber)
    ---@type ServicesChannel?
    local channel = MySQL.single.await("SELECT company, phone_number FROM phone_services_channels WHERE id = ?", { channelId })

    if not channel or (channel.phone_number ~= phoneNumber and channel.company ~= GetJob(source)) then
        return
    end

    return channel
end

---@param employees number[]
---@param contacter string
---@param senderSource number
---@param event string
local function TriggerChannelEvent(employees, contacter, senderSource, event, ...)
    local recipients = table.clone(employees)
    local contacterSource = GetSourceFromNumber(contacter)

    if not table.contains(recipients, senderSource) then
        recipients[#recipients + 1] = senderSource
    end

    if contacterSource and not table.contains(recipients, contacterSource) then
        recipients[#recipients + 1] = contacterSource
    end

    TriggerMultiClientEvent(event, recipients, ...)
end

---@param job string
BaseCallback("services:getChannelId", function (source, phoneNumber, job)
    if not GetServiceCompany(job) then
        return
    end

    return GetChannel(job, phoneNumber)
end)

---@param channelId number
---@param company string
---@param message string
---@param anonymous? boolean
BaseCallback("services:sendMessage", function(source, phoneNumber, channelId, company, message, anonymous)
    if not company or not GetServiceCompany(company) then
        debugprint("company not allowed", company)
        return false
    end

    if not IsTextWithinLimit(message, 4000, 1) then
        return false
    end

    local contacter

    if anonymous then
        phoneNumber = L("BACKEND.SERVICES.ANONYMOUS")
        contacter = phoneNumber
        channelId = GetChannel(company, phoneNumber)
    elseif channelId then
        local channel = GetChannelIfParticipant(channelId, source, phoneNumber)

        if not channel or channel.company ~= company then
            debugprint("services:sendMessage:", phoneNumber, "can't send to channel", channelId)

            return false
        end

        contacter = channel.phone_number
    else
        contacter = phoneNumber
        channelId = GetChannel(company, phoneNumber)
    end

    debugprint("phone:services:sendMessage, company:", company, " message:", message)

    local isContacter = contacter == phoneNumber
    local x, y

    if isContacter then
        local coords = GetEntityCoords(GetPlayerPed(source))

        x = coords.x
        y = coords.y
    end

    local messageId = MySQL.insert.await([[
        INSERT INTO phone_services_messages (channel_id, sender, message, x_pos, y_pos)
        VALUES (@channelId, @sender, @message, @xPos, @yPos)
    ]], {
        ["@channelId"] = channelId,
        ["@sender"] = phoneNumber,
        ["@message"] = message,
        ["@xPos"] = x,
        ["@yPos"] = y
    })

    local employees = GetEmployees(company)

    TriggerChannelEvent(employees, contacter, source, "phone:services:newMessage", {
        channelId = channelId,
        id = messageId,
        sender = phoneNumber,
        content = message,
        x = x,
        y = y
    })

    if isContacter then -- if it was sent by the original contacter, alert all employees
        for i = 1, #employees do
            local employeeNumber = GetEquippedPhoneNumber(employees[i])

            if not employeeNumber then
                goto continue
            end

            SendNotification(employeeNumber, {
                source = employees[i],
                app = "Services",
                title = L("BACKEND.SERVICES.NEW_MESSAGE"),
                content = message
            })

            ::continue::
        end
    elseif contacter then
        -- alert the contacter
        SendNotification(contacter, {
            app = "Services",
            title = L("BACKEND.SERVICES.NEW_MESSAGE"),
            content = message
        })
    end

    Log("Services", source, "info", L("BACKEND.LOGS.NEW_SERVICE_TITLE"), L("BACKEND.LOGS.NEW_SERVICE_CONTENT", {
        sender = FormatNumber(phoneNumber),
        channel = company,
        message = message
    }))

    TriggerEvent("lb-phone:newCompanyMessage", {
        company = company,
        sender = phoneNumber,
        sentByEmployee = not isContacter,
        message = message,
        coords = x and y and vector2(x, y),
        anonymous = anonymous
    })

    MySQL.update("UPDATE phone_services_channels SET last_message = SUBSTRING(?, 1, 50) WHERE id = ?", { message, channelId })

    return messageId
end)

---@param page? number
BaseCallback("services:getRecentMessages", function(source, phoneNumber, page)
    return MySQL.query.await([[
        SELECT id, phone_number, company, last_message, `timestamp`
        FROM phone_services_channels
        WHERE phone_number = ? OR company = ?
        ORDER BY `timestamp` DESC
        LIMIT ?, ?
    ]], { phoneNumber, GetJob(source), (page or 0) * 25, 25 })
end)

---@param channelId number
---@param page? number
BaseCallback("services:getMessages", function(source, phoneNumber, channelId, page)
    if not GetChannelIfParticipant(channelId, source, phoneNumber) then
        return {}
    end

    return MySQL.query.await([[
        SELECT id, sender, message, x_pos, y_pos, `timestamp`
        FROM phone_services_messages
        WHERE channel_id = ?
        ORDER BY `timestamp` DESC
        LIMIT ?, ?
    ]], { channelId, (page or 0) * 25, 25 })
end)

---@param channelId number
BaseCallback("services:deleteChannel", function(source, phoneNumber, channelId)
    if not Config.Companies.DeleteConversations then
        return false
    end

    local job = GetJob(source)

    ---@type ServicesChannel?
    local channel = MySQL.single.await("SELECT company, phone_number FROM phone_services_channels WHERE id = ? AND company = ?", { channelId, job })

    if not channel or MySQL.update.await("DELETE FROM phone_services_channels WHERE id = ? AND company = ?", { channelId, job }) == 0 then
        return false
    end

    TriggerChannelEvent(GetEmployees(channel.company), channel.phone_number, source, "phone:services:channelDeleted", channelId)

    return true
end, false)

---@param company string
---@return { firstname: string, lastname: string, grade: string, number?: string, online: boolean }[] | false
BaseCallback("services:getEmployees", function(source, phoneNumber, company)
    if not Config.Companies.SeeEmployees or Config.Companies.SeeEmployees == "none" or not GetServiceCompany(company) or not GetAllEmployees then
        return false
    end

    if Config.Companies.SeeEmployees == "employees" and GetJob(source) ~= company then
        return false
    end

    ---@type { firstname: string, lastname: string, grade: string, number?: string, online: boolean, duty?: boolean }[]
    local employees = GetAllEmployees(company)

    for i = 1, #employees do
        local employee = employees[i]
        local onDuty = employee.duty == true or employee.duty == nil

        employee.online = (employee.number and onDuty and GetSourceFromNumber(employee.number) ~= false) or false
    end

    return employees
end, {})
