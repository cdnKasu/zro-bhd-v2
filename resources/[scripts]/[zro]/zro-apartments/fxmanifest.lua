fx_version 'cerulean'
game 'gta5'

description 'zro-apartments'
version '2.1.0'

shared_scripts {
    'config.lua',
    '@zro-core/shared/locale.lua',
    'locales/en.lua', -- Change to the language you want
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

client_scripts {
	'client/main.lua',
	'client/cutscene.lua',
	'@PolyZone/client.lua',
	'@PolyZone/BoxZone.lua',
	'@PolyZone/EntityZone.lua',
	'@PolyZone/CircleZone.lua',
	'@PolyZone/ComboZone.lua',
}

dependencies {
	'zro-core',
	'zro-interiors',
	'zro-weather'
}

this_is_a_map "yes"

lua54 'yes'

export "inApartment"