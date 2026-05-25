fx_version 'cerulean'
game 'gta5'
name 'at-mechanic'
description 'Mechanic job script — Aliens Technology'
version '1.0.0'
author 'Aliens Technology'

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua',
    'config/locales/*.lua',
}

client_scripts {
    'bridge/cl_bridge.lua',
    'client/cl_main.lua',
    'client/cl_job.lua',
    'client/cl_repair.lua',
    'client/cl_tuning.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/sv_bridge.lua',
    'server/sv_main.lua',
    'server/sv_job.lua',
    'server/sv_tuning.lua',
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/app.js',
    'nui/style.css',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'oxmysql',
}
