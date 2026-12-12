fx_version 'cerulean'
game 'gta5'
version '1.0.0'
shared_scripts {
    '@ox_lib/init.lua',
    'shared/sh_config.lua',
    'shared/sh_chop.lua',
    'shared/sh_houserobbery.lua',
}


files {'html/index.html', 'html/css/styles.css', 'html/css/safe.css', 'html/js/scripts.js', 'html/js/safe.js', 'html/img/**/*.png'}

ui_page "html/index.html"

server_scripts {
    -- sql prolly not needed
    '@oxmysql/lib/MySQL.lua',
    -- same order the old 'server/sv_*.lua' glob gave; the house robbery core loads before sv_hr_* (they share HRS)
    'server/sv_chop.lua',
    'server/sv_crimehideout.lua',
    'server/sv_houserobbery.lua',
    'server/sv_hr_market.lua',
    'server/sv_hr_safes.lua',
    'server/sv_hr_security.lua',
    'server/sv_vangelico.lua',
    'shared/sh_server.lua',
}

client_script {
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/ComboZone.lua',
    -- same order the old 'client/cl_*.lua' glob gave; the house robbery core loads before cl_hr_* (they share HRC)
    'client/cl_atm.lua',
    'client/cl_chop.lua',
    'client/cl_crimehideout.lua',
    'client/cl_houserobbery.lua',
    'client/cl_hr_market.lua',
    'client/cl_hr_safes.lua',
    'client/cl_hr_security.lua',
    'client/cl_main.lua',
    'client/cl_store.lua',
    'client/cl_vangelico.lua',
    'shared/sh_client.lua',
}

lua54 'yes'
use_fxv2_oal 'yes'
this_is_a_map 'yes'