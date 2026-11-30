-- whip_gunny — SETTINGS
--
-- The items gunny adds are in items/: calibers.lua, weapons.lua, magazines.lua and attachments.lua. A magazine's size
-- and a gun's reload time and rounds are also set per item on /whip's Items page.

Config = {}

-- The weapon bench, where attachments go on and come off: E at it with a gun in hand. enabled = false: no bench.
-- coords is x, y, z and heading.
Config.WeaponBench = {
    enabled = true,
    coords  = vector4(-1069.5194, -1666.3589, 3.3856, 302.7092),
    model   = `gr_prop_gr_bench_04b`,
    label   = 'Weapon Bench',
}

-- How guns shoot.
--   mode 'advanced': each shot lands somewhere inside a spread round the aim point. Firing opens it and resting lets
--   it settle, so tapped shots stay tight and held ones go wide. Each shot also lifts the view a little, and each kind
--   of gun has its own crosshair that opens with the spread.
--   mode 'pinpoint': GTA 5's own aim, every shot on the dot.
-- A gun's kind comes from GTA's group for it; a gun's `recoil` in items/weapons.lua can say another.
Config.Recoil = {
    mode = 'advanced',
    crosshairs = true,   -- false: whip_core's dot for every gun, with the spread just the same
    -- In degrees. idle: the spread at rest. perShot: what each shot adds. max: the most it reaches.
    -- recovery: how fast it settles back, degrees a second. kick: how far each shot lifts the view.
    -- crosshair: the one it is aimed with, any registered crosshair's name; 'dot' for whip_core's dot.
    classes = {
        pistol  = { crosshair = 'gunny_ticks',    idle = 0.7, perShot = 0.6,  max = 3.0, recovery = 3.2, kick = 0.45 },
        smg     = { crosshair = 'gunny_quarters', idle = 0.9, perShot = 0.3,  max = 4.0, recovery = 4.5, kick = 0.2 },
        rifle   = { crosshair = 'gunny_ring',     idle = 0.5, perShot = 0.45, max = 4.5, recovery = 2.8, kick = 0.28 },
        lmg     = { crosshair = 'gunny_quarters', idle = 1.2, perShot = 0.28, max = 5.5, recovery = 2.0, kick = 0.24 },
        shotgun = { crosshair = 'gunny_brackets', idle = 2.4, perShot = 0.9,  max = 5.0, recovery = 1.8, kick = 0.9 },
        sniper  = { crosshair = 'dot',            idle = 0,   perShot = 0,    max = 0,   recovery = 0,   kick = 1.4 },
    },
    -- The spread is multiplied by these while they apply.
    walking = 1.5, running = 2.4, crouched = 0.75, firstPerson = 0.8, inVehicle = 1.5,
    -- A shotgun's spread grows with the distance to what it points at: this share of it at 3 m, all of it from 25 m.
    shotgunClose = 0.4,
    -- The kick in first person, as a share of the third-person kick.
    firstPersonKick = 0.5,
    -- GTA's spread number for one degree of gunny's. Gunny Debug (/w) shows how far each shot really landed off the
    -- aim line: if shots land outside the crosshair, lower this; if they never reach its edge, raise it.
    gameScale = 1.0,
}
