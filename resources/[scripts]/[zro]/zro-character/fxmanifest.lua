--[[ FX Information ]]--
fx_version   'cerulean'
use_experimental_fxv2_oal 'yes'
lua54        'yes'
game         'gta5'

--[[ Resource Information ]]--
name         'zro-character'
author       'kylend'
version      '1.0.0'
description  'multicharacter system for ziro-content'


shared_scripts {
	'@ox_lib/init.lua',
   'shared/sh_config.lua',
}


client_script {
   'c_main.lua',
   'client/cl_main.lua',
   'client/cl_camera.lua',
}

server_scripts { 
   'server/sv_main.lua',
   '@oxmysql/lib/MySQL.lua',
}

ui_page {
   "html/dist/index.html"
}

files {
   "html/dist/index.html",
   "html/dist/assets/*.*",
}

lua54 'yes'

dependencies { 'zro-core', 'ox_lib', 'oxmysql' }