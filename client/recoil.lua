-- whip_gunny — RECOIL: where a shot lands, the camera's kick, and the crosshair that shows it
--
-- Config.Recoil.mode 'advanced', gunny's default. Every gun has a SPREAD, an angle round the aim line, and GTA lands
-- each shot somewhere inside it. Each shot opens it (perShot, up to max) and it settles back once the trigger rests
-- (recovery), so a tapped rifle stays tight and a held one goes wide. Walking, running, crouching, first person and a
-- seat scale it, and a shotgun's grows with the distance to what it points at.
--
-- The game takes the spread through SetWeaponAccuracySpread (FiveM's own native), for the gun in the hand. That number
-- is the gun's for everyone on this game, NPCs too, so the gun's own goes back when it is put away and when gunny
-- stops. gameScale turns gunny's degrees into GTA's number; Gunny Debug shows how far each shot really landed. While
-- the spread opens, the game is told more than the crosshair shows (bulletsLead): GTA holds a burst's first shots
-- tighter than it is told, so without it the bullets lag the crosshair.
--
-- The KICK is GTA's own: every gun jolts the camera on each shot and brings it back by itself. `kick` scales that jolt
-- for the gun in the hand (SetWeaponRecoilShakeAmplitude), and its own goes back the same way the spread's does. Gunny
-- never moves the camera itself: reading the aim camera's pitch and setting it back plus a little ran away upwards.
--
-- whip_core draws the crosshair (RegisterCrosshair): gunny registers its four, asks for the gun's kind's while the gun
-- is drawn, and opens it to the same spread, so a shot lands inside what the player sees. 'dot', or crosshairs =
-- false, leaves whip_core's dot. mode 'pinpoint' touches none of this: GTA's own aim and whip_core's dot.

local GROUPS = {}
for group, class in pairs({ GROUP_PISTOL = 'pistol', GROUP_SMG = 'smg', GROUP_RIFLE = 'rifle', GROUP_MG = 'lmg',
                            GROUP_SHOTGUN = 'shotgun', GROUP_SNIPER = 'sniper' }) do
    GROUPS[GetHashKey(group) & 0xFFFFFFFF] = class
end

-- Gunny's crosshairs, which whip_core draws: angles from straight up, clockwise; sizes in px at 1440p.
local CROSSHAIRS = {
    gunny_ring     = { parts = { { kind = 'ring' } }, min = 5 },
    gunny_ticks    = { parts = { { kind = 'tick', at = 270, length = 12 }, { kind = 'tick', at = 90, length = 12 },
                                 { kind = 'tick', at = 180, length = 12 } }, min = 4 },
    gunny_brackets = { parts = { { kind = 'arc', from = 230, to = 310 }, { kind = 'arc', from = 50, to = 130 } },
                       min = 12 },
    gunny_quarters = { parts = { { kind = 'arc', from = 15, to = 75 }, { kind = 'arc', from = 105, to = 165 },
                                 { kind = 'arc', from = 195, to = 255 }, { kind = 'arc', from = 285, to = 345 } },
                       min = 7 },
}

local RECOVER_AFTER = 100     -- ms after a shot before the spread starts to settle
local SET_STEP      = 0.02    -- degrees: the game is told the spread only when it has moved this far
local SENT_STEP     = 0.01    -- degrees: the same for the crosshair
local PROBE_EVERY   = 4       -- frames between a shotgun's distance probes
local PROBE_FAR     = 60      -- m: as far as it looks
local PROBE_FLAGS   = 1 + 2 + 4 + 8 + 16
local STRAYS_KEPT   = 12

local crosshairsOk = false    -- whip_core took gunny's crosshairs (an older whip_core has none)
local stock = {}              -- [hash] = the gun's own spread, before gunny changed it
local stockShake = {}         -- [hash] = the gun's own camera jolt, the same
local gun = nil               -- the drawn gun's recoil, while mode is 'advanced' and it has a kind

--- Gunny Debug's view (client/debug.lua): the kind and spread now, and how far the last shots really landed off the
--- aim line, each with the spread it was fired at.
---@class GunnyRecoilDebug
---@field class string|nil
---@field spread number
---@field strays { angle: number, spread: number, dist: number }[]
GunnyRecoilDebug = { class = nil, spread = 0, strays = {} }

local function settings()
    return type(Config.Recoil) == 'table' and Config.Recoil or {}
end

local function n(v) return tonumber(v) or 0 end

local function firstPerson()
    return GetCamViewModeForContext(GetCamActiveViewModeContext()) == 4
end

--- Where the camera looks: a unit vector.
local function camDir()
    local rot = GetGameplayCamRot(2)
    local rz, rx = math.rad(rot.z), math.rad(rot.x)
    local cx = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * cx, math.cos(rz) * cx, math.sin(rx))
end

--- The kind of gun this is in Config.Recoil.classes, or nil: one gunny's recoil leaves alone.
local function classOf(w)
    local cfg = w.config
    if not Config.IsFirearm(cfg) or cfg.recoil == false then return nil end
    local class = type(cfg.recoil) == 'string' and cfg.recoil or GROUPS[GetWeapontypeGroup(w.hash) & 0xFFFFFFFF]
    local classes = settings().classes
    if class and type(classes) == 'table' and type(classes[class]) == 'table' then return class end
    return nil
end

--- The crosshair for a kind, or nil for whip_core's dot.
local function crosshairOf(prof)
    if settings().crosshairs == false or not crosshairsOk then return nil end
    local name = prof.crosshair
    if type(name) ~= 'string' or name == '' or name == 'dot' then return nil end
    return name
end

-- ============================================
-- THE SPREAD
-- ============================================

--- What standing, moving, crouching, first person and a seat do to the spread now.
local function situation(ped, s)
    local m
    if IsPedInAnyVehicle(ped, false) then
        m = tonumber(s.inVehicle) or 1
    elseif IsPedRunning(ped) or IsPedSprinting(ped) or IsPedJumping(ped) or IsPedFalling(ped) or IsPedClimbing(ped)
        or IsPedRagdoll(ped) then
        m = tonumber(s.running) or 1
    elseif IsPedWalking(ped) then
        m = tonumber(s.walking) or 1
    else
        m = 1
    end
    if GetPedStealthMovement(ped) then m = m * (tonumber(s.crouched) or 1) end
    if firstPerson() then m = m * (tonumber(s.firstPerson) or 1) end
    return m
end

--- A shotgun's share of its spread at this distance: shotgunClose at 3 m, all of it from 25 m.
local function closeShare(dist, s)
    local close = math.max(0, math.min(1, tonumber(s.shotgunClose) or 1))
    return math.max(close, math.min(1, close + (1 - close) * (dist - 3) / 22))
end

--- How much faster the shots' spread opens than the crosshair's (bulletsLead): GTA holds a burst's first shots tighter
--- than it is told, building up its own inaccuracy shot by shot, so the game is told more while the spread opens.
local function lead(s)
    return math.max(1, tonumber(s.bulletsLead) or 1)
end

--- The spread the crosshair shows, and the one the game is given: the same at rest and at the most, but the game's
--- runs ahead while it opens and comes back to the crosshair's as it settles.
local function spreadsOf(g, ped, s)
    local idle, max = n(g.prof.idle), n(g.prof.max)
    local top = math.max(idle, max)
    local m = situation(ped, s)
    if g.class == 'shotgun' then m = m * closeShare(g.dist, s) end
    return math.min(idle + g.bloom, top) * m, math.min(idle + g.shotBloom, top) * m
end

--- How far away the shotgun's aim is, a few times a second, by an async probe read when it is ready.
local function probe(g, ped)
    if g.probe then
        local status, hit, at = GetShapeTestResult(g.probe)
        if status == 1 then return end   -- not ready yet
        g.probe = nil
        if status == 2 then g.dist = hit == 1 and #(at - GetEntityCoords(ped)) or PROBE_FAR end
        return
    end
    g.frame = g.frame + 1
    if g.frame < PROBE_EVERY then return end
    g.frame = 0
    local from = GetGameplayCamCoord()
    local to = from + camDir() * PROBE_FAR
    g.probe = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, PROBE_FLAGS, ped, 7)
end

-- ============================================
-- A SHOT
-- ============================================

local function onShot(g, now, s)
    local p = g.prof
    local room = math.max(0, n(p.max) - n(p.idle))
    g.bloom = math.min(g.bloom + n(p.perShot), room)
    g.shotBloom = math.min(g.shotBloom + n(p.perShot) * lead(s), room)
    g.lastShot = now
    -- Gunny Debug: the aim line as it was fired, to measure where the shot landed against it.
    if GunnyDebugOn then g.shot = { from = GetGameplayCamCoord(), dir = camDir(), at = now, spread = g.set } end
end

--- Gunny Debug: a new impact since last frame belongs to the last shot; how far off the aim line did it land?
local function measure(g, ped, now)
    local hit, coords = GetPedLastWeaponImpactCoord(ped)
    if not hit then return end
    local before = g.impact
    g.impact = coords
    if not before or #(coords - before) < 0.001 then return end
    local shot = g.shot
    if not shot or now - shot.at > 400 then return end
    g.shot = nil
    local to = coords - shot.from
    local dist = #to
    if dist < 1 then return end
    local cos = (to.x * shot.dir.x + to.y * shot.dir.y + to.z * shot.dir.z) / dist
    local strays = GunnyRecoilDebug.strays
    strays[#strays + 1] = { angle = math.deg(math.acos(math.max(-1, math.min(1, cos)))), spread = shot.spread, dist = dist }
    while #strays > STRAYS_KEPT do table.remove(strays, 1) end
end

-- ============================================
-- THE CROSSHAIR
-- ============================================

local function crosshair(g, spread)
    if not g.cross then return end
    if g.asked == nil then
        local ok, why = exports.whip_core:UseCrosshair(g.cross)
        g.asked = ok == true
        g.sent = -1
        if not ok then print(('[whip_gunny] crosshair %s: %s'):format(g.cross, tostring(why))) end
    end
    if g.asked and math.abs(spread - g.sent) >= SENT_STEP then
        g.sent = spread
        exports.whip_core:SetCrosshairSpread(spread)
    end
end

-- ============================================
-- DRAWN AND PUT AWAY
-- ============================================

local function start(w)
    if settings().mode ~= 'advanced' then return end
    local class = classOf(w)
    if not class then return end
    if stock[w.hash] == nil then stock[w.hash] = GetWeaponAccuracySpread(w.hash) end
    if stockShake[w.hash] == nil then stockShake[w.hash] = GetWeaponRecoilShakeAmplitude(w.hash) end
    local prof = settings().classes[class]
    local kick = tonumber(prof.kick)
    if kick then SetWeaponRecoilShakeAmplitude(w.hash, stockShake[w.hash] * math.max(0, kick)) end
    gun = {
        hash = w.hash, class = class, prof = prof, cross = crosshairOf(prof), asked = nil,
        bloom = 0, shotBloom = 0, lastShot = -1e9, last = GetGameTimer(), set = -1, sent = -1,
        dist = PROBE_FAR, probe = nil, frame = 0, shot = nil, impact = nil,
    }
    GunnyRecoilDebug.class, GunnyRecoilDebug.spread = class, 0
end

local function stop()
    local g = gun
    if not g then return end
    gun = nil
    if stock[g.hash] ~= nil then SetWeaponAccuracySpread(g.hash, stock[g.hash]) end
    if stockShake[g.hash] ~= nil then SetWeaponRecoilShakeAmplitude(g.hash, stockShake[g.hash]) end
    if g.asked then Whip.core:UseCrosshair(false) end
    GunnyRecoilDebug.class = nil
end

GunnyAfterDraw(start)
GunnyAfterHolster(stop)

-- Every frame while a gun is drawn (client/main.lua). Away from the aim, only a shot and the spread settling are looked
-- after; the spread and crosshair follow while aiming, which a shot needs first.
RegisterGunnyTick('recoil', function(ped, now)
    local g = gun
    if not g then return end
    local s = settings()
    local dt = math.min(0.1, (now - g.last) / 1000)
    g.last = now

    local shooting = IsPedShooting(ped)
    if shooting then onShot(g, now, s) end
    if now - g.lastShot > RECOVER_AFTER then
        local back = n(g.prof.recovery) * dt
        if g.bloom > 0 then g.bloom = math.max(0, g.bloom - back) end
        if g.shotBloom > g.bloom then g.shotBloom = math.max(g.bloom, g.shotBloom - back * lead(s)) end
    end
    if GunnyDebugOn then measure(g, ped, now) end

    local player = PlayerId()
    if not shooting and not IsPlayerFreeAiming(player) and not IsPlayerTargettingAnything(player) then return end
    if g.class == 'shotgun' then probe(g, ped) end
    local spread, shotSpread = spreadsOf(g, ped, s)
    if math.abs(shotSpread - g.set) >= SET_STEP then
        g.set = shotSpread
        SetWeaponAccuracySpread(g.hash, shotSpread * (tonumber(s.gameScale) or 1))
    end
    crosshair(g, spread)
    GunnyRecoilDebug.spread = spread
end)

-- whip_core (again): gunny's crosshairs registered, and the drawn gun's asked for afresh.
Whip.register(function()
    local ok = true
    for name, def in pairs(CROSSHAIRS) do
        local done, why = Whip.core:RegisterCrosshair(name, def)
        if not done then
            ok = false
            print(('[whip_gunny] crosshair %s not registered: %s'):format(name, tostring(why)))
        end
    end
    crosshairsOk = ok
    if gun then
        gun.cross = crosshairOf(gun.prof)
        gun.asked = nil
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for hash, value in pairs(stock) do SetWeaponAccuracySpread(hash, value) end
    for hash, value in pairs(stockShake) do SetWeaponRecoilShakeAmplitude(hash, value) end
end)
