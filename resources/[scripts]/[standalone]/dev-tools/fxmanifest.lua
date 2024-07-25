fx_version 'cerulean'
game 'gta5'
description 'Dev Tools!'
lua54 'yes'

client_scripts {
    -- Export:
    'client/cfg/*.lua',
    'client/*.lua',
}

-- Manifest
ui_page 'web/index.html'

files {
	-- 'web/**',
    'client/*.lua',
}

-- Lua 5.4
lua54 'yes'

server_scripts {
    -- OxMySQL
    '@oxmysql/lib/MySQL.lua',
    -- Export:
    -- 'modules/sv_modules.lua',
    -- Init Modules:
    -- 'modules/server/*.lua',
}