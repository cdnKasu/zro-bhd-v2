QBCore = exports['zro-core']:GetCoreObject()

RegisterNetEvent('zro-walkstyles:openmenu', function()
	OpenWalkMenu()
end)

-- // Walkstyle Events \\ --
RegisterNetEvent('zro-walkstyles:arrogant', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@arrogant@a')
end)
RegisterNetEvent('zro-walkstyles:casual', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@a')
end)
RegisterNetEvent('zro-walkstyles:casual2', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@b')
end)
RegisterNetEvent('zro-walkstyles:casual3', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@c')
end)
RegisterNetEvent('zro-walkstyles:casual4', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@d')
end)
RegisterNetEvent('zro-walkstyles:casual5', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@e')
end)
RegisterNetEvent('zro-walkstyles:casual6', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@casual@f')
end)
RegisterNetEvent('zro-walkstyles:confident', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@confident')
end)
RegisterNetEvent('zro-walkstyles:business', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@business@a')
end)
RegisterNetEvent('zro-walkstyles:business2', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@business@b')
end)
RegisterNetEvent('zro-walkstyles:business3', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@business@c')
end)
RegisterNetEvent('zro-walkstyles:femme', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@femme@')
end)
RegisterNetEvent('zro-walkstyles:flee', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@flee@a')
end)
RegisterNetEvent('zro-walkstyles:gangster', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@gangster@generic')
end)
RegisterNetEvent('zro-walkstyles:gangster2', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@gangster@ng')
end)
RegisterNetEvent('zro-walkstyles:gangster3', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@gangster@var_e')
end)
RegisterNetEvent('zro-walkstyles:gangster4', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@gangster@var_f')
end)
RegisterNetEvent('zro-walkstyles:gangster5', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@gangster@var_i')
end)
RegisterNetEvent('zro-walkstyles:heels', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@heels@c')
end)
RegisterNetEvent('zro-walkstyles:heels2', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@heels@d')
end)
RegisterNetEvent('zro-walkstyles:hiking', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@hiking')
end)
RegisterNetEvent('zro-walkstyles:muscle', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@muscle@a')
end)
RegisterNetEvent('zro-walkstyles:quick', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@quick')
end)
RegisterNetEvent('zro-walkstyles:wide', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@bag')
end)
RegisterNetEvent('zro-walkstyles:scared', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@scared')
end)
RegisterNetEvent('zro-walkstyles:brave', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@brave')
end)
RegisterNetEvent('zro-walkstyles:tipsy', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@drunk@slightlydrunk')
end)
RegisterNetEvent('zro-walkstyles:injured', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@injured')
end)
RegisterNetEvent('zro-walkstyles:tough', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@tough_guy@')
end)
RegisterNetEvent('zro-walkstyles:sassy', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@sassy')
end)
RegisterNetEvent('zro-walkstyles:sad', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@sad@a')
end)
RegisterNetEvent('zro-walkstyles:posh', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@posh@')
end)
RegisterNetEvent('zro-walkstyles:alien', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@alien')
end)
RegisterNetEvent('zro-walkstyles:nonchalant', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@non_chalant')
end)
RegisterNetEvent('zro-walkstyles:hobo', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@hobo@a')
end)
RegisterNetEvent('zro-walkstyles:money', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@money')
end)
RegisterNetEvent('zro-walkstyles:swagger', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@swagger')
end)
RegisterNetEvent('zro-walkstyles:shady', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_m@shadyped@a')
end)
RegisterNetEvent('zro-walkstyles:maneater', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@maneater')
end)
RegisterNetEvent('zro-walkstyles:chichi', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'move_f@chichi')
end)
RegisterNetEvent('zro-walkstyles:default', function()
	TriggerEvent("zro-walkstyles:setwalkstyle", 'default')
end)
-- // Walkstyle Events \\ --

RegisterCommand('walk', function()
    OpenWalkMenu()
end)

RegisterCommand('fetch-style', function()
	TriggerServerEvent('zro-emotes:server:walkstyles', 'get')
end)

function OpenWalkMenu()
	local MenuOptions = {
		{
			header = "QB Walkstyles",
			isMenuHeader = true
		},
	}
	for k, v in pairs(Config.WalkStyles) do

		MenuOptions[#MenuOptions+1] = {
			header = "<h8>"..v.label.."</h>",
			txt = "Choose",
			params = {
				event = "zro-walkstyles:setwalkstyle",
				args = v.value,
			}
		}
	end

	MenuOptions[#MenuOptions+1] = {
		header = "⬅ Close Menu",
		txt = "",
		params = {
			event = "zro-menus:closeMenu",
		}
	}
	exports['zro-menus']:openMenu(MenuOptions)
end

RegisterNetEvent('zro-walkstyles:setwalkstyle', function(anim)
    setwalkstyle(anim)
    TriggerServerEvent('zro-emotes:server:walkstyles', 'update', anim)
    SetResourceKvp('walkstyle', anim)
end)

function setwalkstyle(anim)
	local playerped = PlayerPedId()

	if anim == 'default' then
		ResetPedMovementClipset(playerped)
		ResetPedWeaponMovementClipset(playerped)
		ResetPedStrafeClipset(playerped)
	else
		RequestAnimSet(anim)
		while not HasAnimSetLoaded(anim) do Citizen.Wait(0) end
		SetPedMovementClipset(playerped, anim)
		ResetPedWeaponMovementClipset(playerped)
		ResetPedStrafeClipset(playerped)
	end
end

RegisterNetEvent('zro-walkstyles:client:walkstyles', function(walkstyle)
    setwalkstyle(walkstyle)
    SetResourceKvp('walkstyle', walkstyle)
end)


-- UI --
RegisterNUICallback('clickedOption', function(data)
	if data.action then
		local action = data.action
		if action == 'walks' then
			if data.newStyle then
				TriggerEvent("zro-walkstyles:setwalkstyle", data.newStyle)
			else
				QBCore.Functions.Notify('Error! Style not valid!', 'error', 7500)
			end
		elseif action == 'dance' then

		elseif action == 'stance' then

		end	
	end
end)


local isEmoteMenuCurrentlyVisible = false

RegisterNUICallback('hideUI', function(data)
	SetNuiFocus(state, state)
	isEmoteMenuCurrentlyVisible = false
end)

function EmoteMenuNuiSwapState(state)
	SendNUIMessage({
        action = "showUI",
        newState = state,
    })
	SetNuiFocus(state, state)
end

RegisterCommand('emotemenu2', function ()
	isEmoteMenuCurrentlyVisible = not isEmoteMenuCurrentlyVisible
	EmoteMenuNuiSwapState(isEmoteMenuCurrentlyVisible)
end, false)