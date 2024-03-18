-- This resource is part of the default Cfx.re asset pack (cfx-server-data)
-- Altering or recreating for local use only is strongly discouraged.
fx_version   'cerulean'
-- use_experimental_fxv2_oal 'yes'
lua54        'yes'

version '1.0.0'
author 'ziro'
description 'NUI Based Chat'

ui_page 'web/index.html'
shared_scripts {
    '@ox_lib/init.lua'
}
client_script 'client/*.lua'
server_script 'server/*.lua'

files {
    'web/js/*.js',
    'web/css/*.css',
    'web/index.html'
}

games {"gta5"}