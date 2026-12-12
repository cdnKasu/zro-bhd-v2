--[[
    ZIRØ house robberies (client): selling (Dee, the art dealer, the tech buyer, the pawn shop),
    Dee's tools, respec, small safes and the big score, and cracking cold-wallet USBs.
    Shares HRC with client/cl_houserobbery.lua. Server side: server/sv_hr_market.lua
]]

local HR = Config.HouseRobbery
local C = HRC

local talking = false
local buyers = {} -- [key] = { ped, blip }

local function commas(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local k
    repeat s, k = s:gsub('^(%d+)(%d%d%d)', '%1,%2') until k == 0
    return s
end

local function money(n) return '$' .. commas(n) end

-- an ox_lib menu that waits for a choice (nil if closed)
local function menu(id, title, options)
    local p = promise.new()
    for _, option in ipairs(options) do
        local value = option.value
        option.value = nil
        if not option.disabled then
            option.onSelect = function() p:resolve(value) end
        end
    end
    lib.registerContext({ id = id, title = title, options = options, onExit = function() p:resolve(nil) end })
    lib.showContext(id)
    return Citizen.Await(p)
end

local function itemImage(item) return ('nui://ox_inventory/web/images/%s.png'):format(item) end

---------------------------------------------------------------------------------------------------
-- Selling: Dee and the specialty buyers share this
---------------------------------------------------------------------------------------------------

local function breakdown(quote, key)
    local options = {}
    for _, line in ipairs(quote.lines) do
        options[#options + 1] = {
            title = ('%dx %s'):format(line.count, line.label),
            description = ('%s each%s'):format(money(line.price), line.hot and '  ·  still hot, worth more once it cools off' or ''),
            icon = line.hot and 'fire' or 'tag',
            image = itemImage(line.item),
            readOnly = true,
        }
    end
    if quote.bonus then
        options[#options + 1] = { title = ('Collector bonus: %s'):format(quote.bonus.label), description = ('+%s'):format(money(quote.bonus.amount)), icon = 'star', readOnly = true }
    end
    if (quote.refused or 0) > 0 then
        options[#options + 1] = { title = ("Won't take %d of it"):format(quote.refused), description = 'Hot goods. Try somewhere else, or wait.', icon = 'ban', readOnly = true }
    end
    options[#options + 1] = { title = ('Sell it all for %s'):format(money(quote.total)), icon = 'handshake', value = 'sell' }
    options[#options + 1] = { title = 'Not today', icon = 'xmark', value = 'no' }
    return menu('hr_sell_' .. key, 'What it is worth', options)
end

-- key 'dee' or a key of HR.Buyers. lines: that buyer's lines.
function C.sellFlow(entity, key, asker, lines)
    lines = lines or {}
    local quote, why = lib.callback.await('zro-crimes:hr:quote', false, key)
    if not quote then
        if why == 'closed' then
            C.ask(entity, lines.closed or "Not now.", { 'Fine.' }, asker)
        elseif why == 'perk' then
            C.ask(entity, 'Do I know you? Beat it.', { 'My mistake.' }, asker)
        end
        return
    end
    if quote.total <= 0 or #quote.lines == 0 then
        if (quote.refused or 0) > 0 and lines.hot then
            C.ask(entity, lines.hot, { 'Fine.' }, asker)
        else
            C.ask(entity, key == 'dee' and HR.Lines.sellNothing or (lines.nothing or HR.Lines.sellNothing), { 'Fine.' }, asker)
        end
        return
    end

    local parts = {}
    for i, line in ipairs(quote.lines) do
        if i > 4 then
            parts[#parts + 1] = ('and %d more'):format(#quote.lines - 4)
            break
        end
        parts[#parts + 1] = ('%dx %s%s'):format(line.count, line.label, line.hot and ' (hot)' or '')
    end
    local text = ('%s for %s.'):format(money(quote.total), table.concat(parts, ', '))
    if quote.hot > 0 then
        local buyer = HR.Buyers[key]
        if key == 'dee' then
            text = text .. ' ' .. HR.Lines.hot
        elseif buyer and (buyer.hotMult or HR.Fence.hotMult) < 1.0 then
            text = text .. " Some of it's still hot. That costs you."
        end
    end
    if (quote.refused or 0) > 0 and lines.hot then text = text .. ' ' .. lines.hot end
    if quote.bonus then
        text = text .. (" And there's that %s my buyer wanted: %s extra."):format(quote.bonus.label, money(quote.bonus.amount))
    end

    local choice = C.ask(entity, text, { 'Deal.', "What's each one worth?", 'No deal.' }, asker)
    if choice == 2 then
        choice = breakdown(quote, key) == 'sell' and 1 or 3
    end
    if choice ~= 1 then return end

    local ok, total, bonus = lib.callback.await('zro-crimes:hr:sell', false, key)
    if not ok then
        C.ask(entity, "Where'd it all go? Forget it.", { 'Right.' }, asker)
        return
    end
    if key == 'dee' then
        C.ask(entity, C.fill(HR.Lines.sold, { total = commas(total) }) .. (bonus and " My buyer's going to love that one." or ''), { 'Pleasure.' }, asker)
    else
        C.ask(entity, ('%s. Pleasure doing business.'):format(money(total)), { 'Likewise.' }, asker)
    end
end

---------------------------------------------------------------------------------------------------
-- Dee: tools, and everything under "Something else"
---------------------------------------------------------------------------------------------------

function C.toolsFlow(entity)
    while true do
        local list = lib.callback.await('zro-crimes:hr:shop', false)
        if not list or #list == 0 then return end
        local options = {}
        for _, entry in ipairs(list) do
            options[#options + 1] = {
                title = entry.label,
                description = entry.locked or money(entry.price),
                icon = entry.locked and 'lock' or 'cart-shopping',
                image = itemImage(entry.item),
                disabled = entry.locked ~= nil,
                value = entry.index,
            }
        end
        local index = menu('hr_dee_shop', "Dee's tools", options)
        if not index then return end
        local ok, why, price = lib.callback.await('zro-crimes:hr:buy', false, index)
        if ok then
            C.notify('Bought.', 'success')
        elseif why == 'poor' then
            C.ask(entity, C.fill(HR.Lines.poor, { price = commas(price or 0) }), { 'Fine.' })
            return
        elseif why == 'full' then
            C.notify("You can't carry that.", 'error')
            return
        else
            C.notify('Dee shook their head.', 'error')
            return
        end
    end
end

local function safeFlow(entity, info)
    local choice = C.ask(entity, C.fill(HR.Lines.safeAsk, { price = commas(info.safeFee) }), { 'Do it.', "I'll crack it myself." })
    if choice ~= 1 then return end
    local ok, given, dropped = lib.callback.await('zro-crimes:hr:deeSafe', false)
    if not ok then
        if given == 'poor' then
            C.ask(entity, C.fill(HR.Lines.poor, { price = commas(dropped or info.safeFee) }), { 'Fine.' })
        else
            C.ask(entity, "Where's the safe? Stop wasting my time.", { 'Right.' })
        end
        return
    end
    local text = C.lootText(given)
    C.ask(entity, text and ('Easy. Here: %s.'):format(text) or 'Empty. Some people keep nothing in a safe. Funny, huh?', { 'Thanks.' })
end

local function respecFlow(entity, info)
    if not info.respec or (info.spent or 0) <= 0 then
        C.ask(entity, HR.Lines.respecNone, { 'Right.' })
        return
    end
    local choice = C.ask(entity, C.fill(HR.Lines.respecAsk, { price = commas(info.respec) }), { 'Do it.', 'No.' })
    if choice ~= 1 then return end
    local ok, why, price = lib.callback.await('zro-crimes:hr:respec', false)
    if ok then
        C.ask(entity, HR.Lines.respecDone, { 'Thanks.' })
        C.notify('Your Burglary perk points are back. Spend them in the Skills app.', 'success')
    elseif why == 'poor' then
        C.ask(entity, C.fill(HR.Lines.poor, { price = commas(price or info.respec) }), { 'Fine.' })
    elseif why == 'none' then
        C.ask(entity, HR.Lines.respecNone, { 'Right.' })
    else
        C.notify('That did not work. Try again later.', 'error')
    end
end

local function bigFlow(entity, setLead)
    local list = lib.callback.await('zro-crimes:hr:bigInfo', false) or {}
    local open, state = {}, 'locked'
    local rank = { locked = 1, done = 2, taken = 3, open = 4 }
    for _, big in ipairs(list) do
        if big.state == 'open' then open[#open + 1] = big end
        if (rank[big.state] or 0) > (rank[state] or 0) then state = big.state end
    end
    if #open == 0 then
        local line = state == 'done' and HR.Lines.bigDone or state == 'taken' and HR.Lines.bigTaken or HR.Lines.bigLocked
        C.ask(entity, line, { 'Fine.' })
        return
    end
    local big = open[1]
    if #open > 1 then
        local options = {}
        for i, b in ipairs(open) do options[i] = b.label end
        options[#options + 1] = 'Never mind.'
        local choice = C.ask(entity, 'I know of a few. Pick one.', options)
        big = type(choice) == 'number' and open[choice]
        if not big then return end
    end
    local choice = C.ask(entity, C.fill(HR.Lines.bigOffer, { blurb = big.blurb, price = commas(big.price) }), { "I'm in.", 'Not now.' })
    if choice ~= 1 then return end
    local ok, result, extra = lib.callback.await('zro-crimes:hr:bigTake', false, big.key)
    if ok then
        setLead(result)
        C.ask(entity, HR.Lines.bigGo, { 'On it.' })
    elseif result == 'haveLead' then
        C.ask(entity, C.fill(HR.Lines.haveLead, { street = extra or 'that place' }), { 'Right.' })
    elseif result == 'poor' then
        C.ask(entity, C.fill(HR.Lines.poor, { price = commas(extra or big.price) }), { 'Fine.' })
    elseif result == 'police' then
        C.ask(entity, HR.Lines.police, { 'Fine.' })
    elseif result == 'full' then
        C.ask(entity, 'Make some room in your pockets first.', { 'Right.' })
    elseif HR.Lines[result] then
        C.ask(entity, HR.Lines[result], { 'Fine.' })
    else
        C.ask(entity, HR.Lines.none, { 'Fine.' })
    end
end

function C.otherFlow(entity, setLead)
    local info = lib.callback.await('zro-crimes:hr:deeExtra', false)
    if not info then return end
    local options, actions = {}, {}
    local function add(label, fn)
        options[#options + 1] = label
        actions[#actions + 1] = fn
    end
    if info.collector then
        add(('About that %s...'):format(info.collector), function()
            C.ask(entity, ("My buyer still wants a %s. Bring it before they lose interest and I pay double."):format(info.collector), { 'On it.' })
        end)
    end
    if info.smallSafe then add('Can you open a safe for me?', function() safeFlow(entity, info) end) end
    add('I want to change how I work.', function() respecFlow(entity, info) end)
    add('Got anything bigger?', function() bigFlow(entity, setLead) end)
    add('Never mind.', nil)
    local choice = C.ask(entity, 'What else?', options)
    local fn = type(choice) == 'number' and actions[choice]
    if fn then fn() end
end

---------------------------------------------------------------------------------------------------
-- The specialty buyers (their own peds: they face the street and only exist while you're near)
---------------------------------------------------------------------------------------------------

local function buyerTalk(key, ped)
    if talking or C.isBusy() then return end
    local buyer = HR.Buyers[key]
    if not buyer then return end
    talking = true
    local ok, err = pcall(function()
        local name = buyer.name
        if buyer.perk and not C.perk(buyer.perk) then
            C.ask(ped, 'Do I know you? Beat it.', { 'My mistake.' }, name)
            return
        end
        local quote, why = lib.callback.await('zro-crimes:hr:quote', false, key)
        if not quote and why == 'closed' then
            C.ask(ped, buyer.lines.closed or 'Not now.', { 'Fine.' }, name)
            return
        end
        local choice = C.ask(ped, buyer.lines.greet, { 'Take a look at this.', 'Never mind.' }, name)
        if choice == 1 then C.sellFlow(ped, key, name, buyer.lines) end
    end)
    if not ok then print(('^1[zro-crimes:houses] buyer %s: %s^7'):format(key, err)) end
    talking = false
end

local function spawnBuyer(key, buyer)
    if not C.loadModel(buyer.model) then return nil end
    local c = buyer.coords
    local found, ground = GetGroundZFor_3dCoord(c.x, c.y, c.z + 1.5, false)
    local z = (found and math.abs(ground - c.z) < 3.0) and ground or (c.z - 1.0)
    local heading = c.w
    if not heading then
        local hasNode, node = GetClosestVehicleNode(c.x, c.y, c.z, 1, 3.0, 0)
        heading = hasNode and GetHeadingFromVector_2d(node.x - c.x, node.y - c.y) or 0.0
    end
    local ped = CreatePed(4, joaat(buyer.model), c.x, c.y, z, heading, false, false)
    SetModelAsNoLongerNeeded(joaat(buyer.model))
    if ped == 0 then return nil end
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCanRagdoll(ped, false)
    SetPedDefaultComponentVariation(ped)
    FreezeEntityPosition(ped, true)
    TaskStartScenarioInPlace(ped, buyer.scenario or 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)
    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'hr_buyer_' .. key,
            label = ('Talk to %s'):format(buyer.name),
            icon = 'fas fa-comments-dollar',
            distance = 2.5,
            canInteract = function() return not talking and not C.isBusy() end,
            onSelect = function() CreateThread(function() buyerTalk(key, ped) end) end,
        },
    })
    return ped
end

local function removeBuyerPed(state)
    if state.ped and DoesEntityExist(state.ped) then
        exports.ox_target:removeLocalEntity(state.ped)
        DeleteEntity(state.ped)
    end
    state.ped = nil
end

local BlipDefaults = { art = { 617, 27 }, tech = { 521, 3 }, pawn = { 431, 5 } }

local function setBlip(key, buyer, show)
    local state = buyers[key]
    if show and not state.blip then
        local def = buyer.blip or BlipDefaults[key] or { 500, 0 }
        local blip = AddBlipForCoord(buyer.coords.x, buyer.coords.y, buyer.coords.z)
        SetBlipSprite(blip, def[1] or def.sprite or 500)
        SetBlipColour(blip, def[2] or def.color or 0)
        SetBlipScale(blip, 0.75)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(buyer.label)
        EndTextCommandSetBlipName(blip)
        state.blip = blip
    elseif not show and state.blip then
        RemoveBlip(state.blip)
        state.blip = nil
    end
end

CreateThread(function()
    for key in pairs(HR.Buyers) do buyers[key] = {} end
    local nextBlips = 0
    while true do
        Wait(1500)
        if LocalPlayer.state.isLoggedIn then
            local pos = GetEntityCoords(PlayerPedId())
            local now = GetGameTimer()
            local checkBlips = now >= nextBlips
            if checkBlips then nextBlips = now + 15000 end
            for key, buyer in pairs(HR.Buyers) do
                local state = buyers[key]
                local dist = #(pos - vector3(buyer.coords.x, buyer.coords.y, buyer.coords.z))
                if dist < 45.0 and not state.ped then
                    state.ped = spawnBuyer(key, buyer)
                elseif dist > 65.0 and state.ped then
                    removeBuyerPed(state)
                elseif state.ped and not DoesEntityExist(state.ped) then
                    state.ped = nil
                end
                -- only people who know them (the Connected perk) know where they are
                if checkBlips then setBlip(key, buyer, not buyer.perk or C.perk(buyer.perk)) end
            end
        end
    end
end)

---------------------------------------------------------------------------------------------------
-- Cold-wallet USB (ox_inventory: crypto_usb, client.export = 'zro-crimes.useCryptoUsb')
---------------------------------------------------------------------------------------------------

exports('useCryptoUsb', function(_, slot)
    if C.isBusy() or C.inside() or not slot then return end
    C.setBusy(true)
    local ok, info = lib.callback.await('zro-crimes:hr:cryptoStart', false, slot.slot)
    if not ok then
        C.setBusy(false)
        return C.notify(info or "It won't take.", 'error')
    end
    local word = info.tries == 1 and 'try' or 'tries'
    local done = C.progress(('Cracking the wallet (%d %s left)'):format(info.tries, word), info.time, { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle' })
    if not done then
        C.setBusy(false)
        return
    end
    local passed = lib.skillCheck(info.checks, { 'w', 'a', 's', 'd' })
    local good, result = lib.callback.await('zro-crimes:hr:cryptoFinish', false, passed)
    C.setBusy(false)
    if good then
        C.notify(('Cracked it. %s moved to your pocket.'):format(money(result)), 'success')
    else
        C.notify(result or 'Wrong key.', 'error')
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, state in pairs(buyers) do
        removeBuyerPed(state)
        if state.blip then RemoveBlip(state.blip) end
    end
end)
