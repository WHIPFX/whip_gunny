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
--   it settle, so tapped shots stay tight and held ones go wide. Each shot jolts the camera as GTA's own guns do, and
--   each kind of gun has its own crosshair that opens with the spread.
--   mode 'pinpoint': GTA 5's own aim, every shot on the dot.
-- A gun's kind comes from GTA's group for it; a gun's `recoil` in items/weapons.lua can say another.
Config.Recoil = {
    mode = 'advanced',
    crosshairs = true,   -- false: whip_core's dot for every gun, with the spread just the same
    -- In degrees. idle: the spread at rest. perShot: what each shot adds. max: the most it reaches.
    -- recovery: how fast it settles back, degrees a second.
    -- kick: the camera's jolt on each shot, as a share of GTA's own for that gun: 1 is GTA's, 2 twice it, 0 none.
    -- crosshair: the one it is aimed with, any registered crosshair's name; 'dot' for whip_core's dot.
    classes = {
        pistol  = { crosshair = 'gunny_ticks',    idle = 0.17, perShot = 0.3,   max = 1.5,  recovery = 1.6,  kick = 1.5 },
        smg     = { crosshair = 'gunny_quarters', idle = 0.45, perShot = 0.15,  max = 2.0,  recovery = 2.25, kick = 1.25 },
        rifle   = { crosshair = 'gunny_ring',     idle = 0.12, perShot = 0.11,  max = 2.25, recovery = 1.4,  kick = 1.5 },
        lmg     = { crosshair = 'gunny_quarters', idle = 0.6,  perShot = 0.14,  max = 2.75, recovery = 1.0,  kick = 1.5 },
        shotgun = { crosshair = 'gunny_brackets', idle = 1.2,  perShot = 0.45,  max = 2.5,  recovery = 0.9,  kick = 1.5 },
        sniper  = { crosshair = 'dot',            idle = 0,    perShot = 0,     max = 0,    recovery = 0,    kick = 1 },
    },
    -- The spread is multiplied by these while they apply.
    walking = 1.5, running = 2.4, crouched = 0.75, firstPerson = 0.8, inVehicle = 1.5,
    -- A shotgun's spread grows with the distance to what it points at: this share of it at 3 m, all of it from 25 m.
    shotgunClose = 0.4,
    -- How much faster the shots spread out than the crosshair opens, as GTA keeps a burst's first shots tighter than
    -- it is told: 1 together, 2.5 two and a half times as fast. Both reach the same most, and settle back together.
    bulletsLead = 2.5,
    -- GTA's spread number for one degree of gunny's. Gunny Debug (/w) shows how far each shot really landed off the
    -- aim line: if shots land outside the crosshair, lower this; if they never reach its edge, raise it.
    gameScale = 8.0,
}
