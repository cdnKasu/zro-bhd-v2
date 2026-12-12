fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_fxv2_oal 'yes'

name 'zro-progression'
description 'ZIRØ skills, XP and levels. Every job and crime can feed it; unlocks check it.'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/levels.lua',
    'config.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
    'client/phone.lua',
}

files {
    'ui/index.html',
    'ui/style.css',
    'ui/app.js',
    'ui/icon.svg',
}

dependencies {
    'oxmysql',
    'ox_lib',
    'zro-core',
}
