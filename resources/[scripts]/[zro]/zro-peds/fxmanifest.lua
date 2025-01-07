fx_version 'cerulean'
game 'gta5'
description 'Handles Ped Interactions for the Client'
author 'Ziro'

shared_scripts {
	'@ox_lib/init.lua',
	'shared/sh_config.lua',
}

server_scripts {
	'server/sv_main.lua',
}

client_scripts {
	'client/cl_main.lua',
	'client/cl_mugshot.lua',
}

-- UI
file "html/index.html"
ui_page "html/index.html"

lua54 'yes'