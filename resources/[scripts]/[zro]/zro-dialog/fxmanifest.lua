fx_version 'cerulean'
game 'gta5'
description 'Example Manifest'
version '1.0.0'
lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'client/*.lua'
}

server_scripts {
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/styles.css',
    'html/scripts.js',
    'html/fonts/*.ttf',
}