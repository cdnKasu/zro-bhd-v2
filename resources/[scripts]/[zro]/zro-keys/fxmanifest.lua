fx_version 'cerulean'
game 'gta5'
description 'zro-keys'
version '1.0.0'
shared_scripts {
	'@ox_lib/init.lua',
	'config.lua',
}
dependencies { -- Make sure these are started before zro-fuel in your server.cfg!
	'library'
}
export "HasKeys"
client_script 'client/main.lua'
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}
lua54 'yes'