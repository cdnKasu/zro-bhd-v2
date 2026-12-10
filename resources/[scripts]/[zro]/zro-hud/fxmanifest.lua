fx_version "adamant"

description "EyesStore"
author "Raider#0101"
version '1.0.0'
repository 'https://discord.com/invite/EkwWvFS'

game "gta5"

dependencies {
    'ox_lib',
    -- 'disable_resource', -- Line this in if you want to turn this resource off from starting.
}

shared_scripts {
	'@ox_lib/init.lua',
    'main/shared.lua',
}


client_script { 
    "main/client.lua",
    "main/crosshair.lua",
    "main/nitro_cl.lua"
}

server_script {
    '@mysql-async/lib/MySQL.lua',
    "main/server.lua",
    "main/nitro_sv.lua"
} 

ui_page "index.html"

files {
    'index.html',
    'vue.js',
    'assets/**/*.*',
    'assets/font/*.otf',  
}

escrow_ignore { 'main/shared.lua' }

lua54 'yes'
-- dependency '/assetpacks'