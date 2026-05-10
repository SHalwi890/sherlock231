fx_version 'cerulean'
game 'gta5'

name 'sh-crafting'
description 'Advanced 3D Crafting System with Leveling, Blueprints & Admin Panel'
author 'SH Development'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
    'client/bench.lua',
    'client/nui.lua',
    'client/admin.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/crafting.lua',
    'server/admin.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js',
    'html/js/crafting.js',
    'html/js/admin.js',
    'html/img/*.png',
}

dependencies {
    'qb-core',
    'qb-target',
    'qb-inventory',
    'oxmysql',
}
