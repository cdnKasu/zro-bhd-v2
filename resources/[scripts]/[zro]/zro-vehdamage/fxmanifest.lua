fx_version 'cerulean'
game 'gta5'

description 'zro-vehdamage'
version '1.2.2'

shared_scripts {
    '@zro-core/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua'
}

client_script 'client.lua'
server_script 'server.lua'

lua54 'yes'
