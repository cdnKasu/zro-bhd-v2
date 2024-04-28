fx_version 'cerulean'
game 'gta5'
version '1.0.0'
shared_scripts {
    '@ox_lib/init.lua',
    'shared/sh_config.lua',
}

server_scripts {
    -- sql prolly not needed
    '@oxmysql/lib/MySQL.lua',
    'server/sv_*.lua',
    'shared/sh_server.lua',
}

client_script {
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/ComboZone.lua',
    'client/cl_*.lua',
    'shared/sh_client.lua',
}

ui_page "html/index.html"

files {
    'html/index.html',
    'html/img/*.png',
    'html/css/styles.css',
    'html/js/*.js',
}

lua54 'yes'
use_fxv2_oal 'yes'