fx_version 'cerulean'
game 'gta5'
description 'Libraries, used for importing various simple functions.'
lua54 'yes'

shared_scripts { 
    '@ox_lib/init.lua',
}

client_scripts {
    -- Export:
    'modules/cl_modules.lua',
    -- Init Modules:
    'modules/client/*.lua',
}

server_scripts {
    -- OxMySQL
    '@oxmysql/lib/MySQL.lua',
    -- Export:
    'modules/sv_modules.lua',
    -- Init Modules:
    'modules/server/*.lua',
}