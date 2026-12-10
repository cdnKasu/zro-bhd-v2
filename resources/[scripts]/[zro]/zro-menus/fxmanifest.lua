fx_version 'cerulean'
game 'gta5'

description 'zro-menus'
version '1.2.0'

client_script 'client/*.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/input.js',
    'html/menu.js',
    'html/menu.css',
    'html/input.css',
    'html/fonts/*.ttf'
}

lua54 'yes'

provide "qb-menu"
provide "qb-input"

exports {
    "openMenu"
}