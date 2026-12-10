fx_version 'cerulean'
game 'gta5'
version '1.0.0'
shared_scripts {
    '@ox_lib/init.lua',
    'shared/sh_config.lua',
    'shared/sh_chop.lua',
}


files {'html/index.html', 'html/css/styles.css', 'html/js/scripts.js', 'html/img/**/*.png'}

ui_page "html/index.html"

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

lua54 'yes'
use_fxv2_oal 'yes'
this_is_a_map 'yes'