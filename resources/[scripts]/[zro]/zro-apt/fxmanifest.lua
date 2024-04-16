fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
game 'gta5'
author 'Ziro'
description 'Apartments Script (Currently In Development)'

dependencies {
    'oxmysql',
    'ox_lib',
    -- 'disable_resource', -- Line this in if you want to turn this resource off from starting.
}

shared_scripts {
	'@ox_lib/init.lua',
	'shared/sh_config.lua',
}

server_scripts {
    -- OxMySQL
    '@oxmysql/lib/MySQL.lua',
	'shared/sv_config.lua',
    'server/sv_main.lua',
}

client_scripts {
    'shared/cl_config.lua',
    'client/cl_main.lua',
    'client/cl_cutscene.lua',
}