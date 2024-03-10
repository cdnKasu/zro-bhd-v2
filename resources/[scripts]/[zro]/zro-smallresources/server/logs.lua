local QBCore = exports['zro-core']:GetCoreObject()

local Webhooks = {
    ['default'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['testwebhook'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['playermoney'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['playerinventory'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['robbing'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['cuffing'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['drop'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['trunk'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['stash'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['glovebox'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['banking'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['vehicleshop'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['vehicleupgrades'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['shops'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['dealers'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['storerobbery'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['bankrobbery'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['powerplants'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['death'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['joinleave'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['ooc'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['report'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['me'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['pmelding'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['112'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['bans'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['anticheat'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['weather'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['moneysafes'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['bennys'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['bossmenu'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['robbery'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['casino'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['traphouse'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['911'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['palert'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
    ['house'] = 'https://discord.com/api/webhooks/987115373075791992/Gr2WSxHMc2OYLf-Irlkbf_ViQI1Y_EaaTYnqhEfeizxPmZFgRhaVjvxuJErM_iaLsSzP',
}

local Colors = { -- https://www.spycolor.com/
    ['default'] = 14423100,
    ['blue'] = 255,
    ['red'] = 16711680,
    ['green'] = 65280,
    ['white'] = 16777215,
    ['black'] = 0,
    ['orange'] = 16744192,
    ['yellow'] = 16776960,
    ['pink'] = 16761035,
    ["lightgreen"] = 65309,
}

RegisterNetEvent('qb-log:server:CreateLog', function(name, title, color, message, tagEveryone)
    local tag = tagEveryone or false
    local webHook = Webhooks[name] or Webhooks['default']
    local embedData = {
        {
            ['title'] = title,
            ['color'] = Colors[color] or Colors['default'],
            ['footer'] = {
                ['text'] = os.date('%c'),
            },
            ['description'] = message,
            ['author'] = {
                ['name'] = 'QBCore Logs',
                ['icon_url'] = 'https://media.discordapp.net/attachments/870094209783308299/870104331142189126/Logo_-_Display_Picture_-_Stylized_-_Red.png?width=670&height=670',
            },
        }
    }
    PerformHttpRequest(webHook, function() end, 'POST', json.encode({ username = 'QB Logs', embeds = embedData}), { ['Content-Type'] = 'application/json' })
    Citizen.Wait(100)
    if tag then
        PerformHttpRequest(webHook, function() end, 'POST', json.encode({ username = 'QB Logs', content = '@everyone'}), { ['Content-Type'] = 'application/json' })
    end
end)

QBCore.Commands.Add('testwebhook', 'Test Your Discord Webhook For Logs (God Only)', {}, false, function()
    TriggerEvent('qb-log:server:CreateLog', 'testwebhook', 'Test Webhook', 'default', 'Webhook setup successfully')
end, 'god')
