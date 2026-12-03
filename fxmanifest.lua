fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'whip_gunny'
author 'Whippy'
description 'Advanced Weapon System for whip_core'
version '2.0.3'
whip_updates 'WHIPFX/whip_gunny'   -- whip_core checks this repository's releases for a newer version

dependency 'whip_core'
whip_requires '1.6.2'   -- the whip_core it is built for: the setup report flags an older one

shared_scripts {
    -- whip's satellite helper: first
    '@whip_core/lib/satellite.lua',

    'config.lua',
    -- the items gunny adds, then the lookups into them
    'items/calibers.lua',
    'items/weapons.lua',
    'items/magazines.lua',
    'items/attachments.lua',
    'shared/catalog.lua',
    'shared/packs.lua',         -- weapons and magazines from other resources
    'shared/whip_weapons.lua',  -- gunny's guns in whip_core's weapon lists (Director, Object Viewer)
}

server_scripts {
    'server/main.lua',          -- callbacks and events, each player's drawn weapon
    'server/items.lua',         -- every item registered with whip_core
    'server/weapons.lua',       -- drawing and putting away
    'server/magpanel.lua',      -- a gun's magazine slot
    'server/magazines.lua',     -- loading and unloading magazines
    'server/reload.lua',
    'server/shooting.lua',
    'server/throwables.lua',
    'server/attachments.lua',   -- the weapon bench
    'server/debug.lua',
    'server/ledger.lua',        -- Gunny Debug's ammo ledger
}

client_scripts {
    'client/main.lua',          -- the drawn weapon
    'client/ammo.lua',          -- the ped's ammunition: before weapons.lua, reload.lua and shooting.lua
    'client/weapons.lua',
    'client/reload.lua',
    'client/shooting.lua',
    'client/throwables.lua',
    'client/vehicle.lua',       -- shooting from a seat: automatic reloads, RB on a controller
    'client/magazines.lua',     -- loading and unloading, the magazine in hand
    'client/attachments.lua',   -- the weapon bench
    'client/debug.lua',
}

-- the magazine-loading animation and the round the hand presses in
data_file 'DLC_ITYP_REQUEST' 'stream/whippy_mag_round.ytyp'

-- the ammo boxes, one per ammo item
data_file 'DLC_ITYP_REQUEST' 'stream/whip_ammo_props.ytyp'

-- thrown and dropped guns: the assault rifle, the Double-Action, the Navy
data_file 'DLC_ITYP_REQUEST' 'stream/whip_gun_props.ytyp'

-- gunny's own add-on weapons (WEAPON_WHIP_*)
-- components before the weapons that list them
data_file 'CLIP_SETS_FILE' 'data/whip_shotgun_clip_sets.xml'
data_file 'WEAPONCOMPONENTSINFO_FILE' 'data/whip_weaponcomponents.meta'
data_file 'WEAPON_METADATA_FILE' 'data/whip_weaponarchetypes.meta'          -- the models and textures
data_file 'WEAPON_ANIMATIONS_FILE' 'data/whip_weaponanimations.meta'
data_file 'PED_PERSONALITY_FILE' 'data/whip_pedpersonality.meta'            -- movement and holster animations
data_file 'WEAPONINFO_FILE' 'data/whip_weapons.meta'                        -- the weapons: GTA's stats, no pickups

-- the chrome heavy pistol
data_file 'WEAPONCOMPONENTSINFO_FILE' 'data/whip_heavypistol_weaponcomponents.meta'
data_file 'WEAPON_METADATA_FILE' 'data/whip_heavypistol_weaponarchetypes.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'data/whip_heavypistol_weaponanimations.meta'
data_file 'PED_PERSONALITY_FILE' 'data/whip_heavypistol_pedpersonality.meta'
data_file 'WEAPONINFO_FILE' 'data/whip_heavypistol_weapons.meta'

-- GTA's pump Mk II and combat shotgun, patched to reload shell by shell
data_file 'WEAPONINFO_FILE_PATCH' 'data/whip_patch_pumpshotgun_mk2.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'data/whip_patch_combatshotgun.meta'

-- gunny's sounds: the recordings, and the sound set that plays them
-- the data_file names the .rel without ".54.rel"
data_file 'AUDIO_WAVEPACK' 'audiodirectory'
data_file 'AUDIO_SOUNDDATA' 'data/whippy_gunny_sounds.dat'

ui_page 'html/index.html'

-- only this resource's page may call its NUI callbacks
nui_callback_strict_mode 'true'

files {
    -- the helper weapon packs load with shared_script '@whip_gunny/lib/pack.lua'
    'lib/pack.lua',

    'html/index.html',
    'html/style.css',
    'html/script.js',

    -- item icons, named after the item key; WebP is used over PNG when both exist
    'html/img/items/*.webp',
    'html/img/items/*.png',

    'audiodirectory/whippy_gunny.awc',
    'data/whippy_gunny_sounds.dat54.rel',

    'data/whip_shotgun_clip_sets.xml',
    'data/whip_weaponcomponents.meta',
    'data/whip_weaponarchetypes.meta',
    'data/whip_weaponanimations.meta',
    'data/whip_pedpersonality.meta',
    'data/whip_weapons.meta',
    'data/whip_heavypistol_weaponcomponents.meta',
    'data/whip_heavypistol_weaponarchetypes.meta',
    'data/whip_heavypistol_weaponanimations.meta',
    'data/whip_heavypistol_pedpersonality.meta',
    'data/whip_heavypistol_weapons.meta',
    'data/whip_patch_pumpshotgun_mk2.meta',
    'data/whip_patch_combatshotgun.meta',

    -- no stream/ files in here
}
