if Config.Framework ~= "qbox" then
    return
end

if not Config.QBMailEvent then
    return
end

while not QB do
    Wait(500)
    debugprint("Mail: Waiting for QBox to load")
end

local function SendQBMail(phoneNumber, data)
    if not phoneNumber then
        return
    end

    local address = exports["lb-phone"]:GetEmailAddress(phoneNumber)

    if not address then
        return
    end

    local actions
    if data.button?.enabled then
        actions = {
            {
                label = "button",
                data = {
                    event = data.button.buttonEvent,
                    isServer = false,
                    data = {
                        qbMail = true,
                        data = data.button.buttonData
                    }
                }
            }
        }
    end

    exports["lb-phone"]:SendMail({
        to = address,
        sender = data.sender,
        subject = data.subject,
        message = data.message,
        actions = actions
    })
end

RegisterNetEvent("qb-phone:server:sendNewMail", function(data)
    local phoneNumber = GetEquippedPhoneNumber(source)

    SendQBMail(phoneNumber, data)
end)

---@param citizenid string
local function SendQBMailToOffline(citizenid, data)
    local src = GetSourceFromIdentifier(citizenid)
    local phoneNumber = src and GetEquippedPhoneNumber(src)

    if not phoneNumber and Config.Item.Unique then
        phoneNumber = MySQL.scalar.await("SELECT phone_number FROM phone_last_phone WHERE id = ?", { citizenid })
    elseif not phoneNumber then
        phoneNumber = MySQL.scalar.await("SELECT phone_number FROM phone_phones WHERE id = ?", { citizenid })
    end

    SendQBMail(phoneNumber, data)
end

RegisterNetEvent("qb-phone:server:sendNewMailToOffline", SendQBMailToOffline)

AddEventHandler("__cfx_export_qb-phone_sendNewMailToOffline", function(setCB)
    setCB(SendQBMailToOffline)
end)
