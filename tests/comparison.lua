local physics = require('silverhand_response')
local dt, abs = 0.02, math.abs
local function near(a, b, epsilon)
    assert(abs(a-b) < (epsilon or 1e-8), tostring(a) .. ' differs from ' .. tostring(b))
end

local function frame(profile, changes)
    local a = {
        id='1', auto=false, bike=false, profile=profile, mass=1800, hp=90, bank=0, up=1,
        gas=0, brake=0, centered=false, x=0, y=0, z=0, vx=15, vy=0, vz=0, fx=1, fy=0, fz=0
    }
    for key,value in pairs(changes or {}) do a[key] = value end
    return a
end

local function two(profile, base, nextFrame)
    local s, r = physics.step(nil, frame(profile, base), dt)
    assert(r == nil)
    _, r = physics.step(s, frame(profile, nextFrame), dt)
    if profile == 'stock' then
        assert(s == nil and r == nil)
        return {drive=0, twist=0, heave=0, side=0, phase='stock'}
    end
    return assert(r)
end

local function corner(profile, speed, beta, yaw, rate, frames, args)
    local s, r, a
    for i=0,frames do
        local head = yaw*i*dt
        local course = rate*i*dt - beta
        a = frame(profile, args)
        a.fx, a.fy = math.cos(head), math.sin(head)
        a.vx, a.vy = speed*math.cos(course), speed*math.sin(course)
        s, r = physics.step(s, a, dt)
    end
    if profile == 'stock' then
        assert(not s and not r)
        return {drive=0, twist=0, heave=0, side=0, phase='stock'}
    end
    assert(r)
    if r.drive == 0 then
        near((a.vx+r.x/a.mass)^2 + (a.vy+r.y/a.mass)^2, speed^2)
    end
    return r, s, a
end

local results = {}
print('Synthetic response, extra m/s^2 except twist (yaw command)')
print('profile   drive   brake   turn    side   twist   load    bump')
for _,p in ipairs({'stock', 'grip', 'arcade', 'drift'}) do
    local gas = two(p, {}, {vx=15+8*dt, gas=1}).drive
    local brake = two(p, {}, {vx=15-10*dt, brake=1}).drive
    local turn = corner(p, 14, 0.03, 0.45, 0.45, 18)
    local slide = corner(p, 15, 0.12, 0.5, 0.42, 18, {gas=0.8})
    local load = two(p, {vx=42}, {vx=42}).heave
    local bump = two(p, {}, {vz=0.6}).heave
    print(string.format('%-7s %7.3f %7.3f %7.3f %7.3f %7.3f %7.3f %7.3f',
        p, gas, brake, turn.twist, slide.side, slide.twist, load, bump))
    results[p] = {gas=gas, brake=brake, turn=turn.twist, side=slide.side, yaw=slide.twist, load=load, bump=bump}
end
local g,a,d = results.grip, results.arcade, results.drift
assert(a.gas > d.gas and d.gas > g.gas and g.gas > 0)
assert(a.brake < g.brake and g.brake < d.brake and d.brake < 0)
assert(a.turn > g.turn and g.turn > 0 and a.load < g.load and g.load < d.load)
assert(a.side > g.side and g.side > d.side and d.yaw > a.yaw and d.yaw > 0)
assert(a.bump < g.bump and g.bump < d.bump and d.bump < 0)

-- Different native power, a coast, gear interruption and two pressed pedals.
local slow = two('grip', {}, {vx=15+4*dt, gas=1})
near(slow.drive*2, g.gas)
near(two('grip', {}, {vx=15, gas=1}).drive, 0)
near(two('arcade', {}, {vx=15+8*dt, gas=0}).drive, 0)
near(two('arcade', {}, {vx=15+8*dt, gas=1, brake=0.1}).drive, 0)
assert(two('arcade', {}, {vx=15-8*dt, gas=1, brake=1}).drive < 0)
near(two('arcade', {}, {vx=15+0.98*dt, gas=1, fz=-0.1, fx=math.sqrt(.99), vz=-1.5}).drive, 0)
near(two('arcade', {vx=61}, {vx=61.12, gas=1}).drive, 0)
-- Prior assist must not feed subsequent assist, regardless of input cadence.
for _,step in ipairs({1/30,1/60,1/144}) do
    local speed, drive, s, r = 10, 0
    for i=0,math.floor(1/step) do
        s,r = physics.step(s, frame('arcade', {vx=speed, gas=1}), step)
        if i > 0 then near(r.drive, 2.72); drive = r.drive end
        speed = speed + step*(8+drive)
    end
end

local fast = corner('grip', 41, 0.03, 0.45, 0.45, 18)
assert(fast.twist < 0 and g.turn > 0)
assert(corner('grip', 14, 0.03, 0.45, 0.45, 18, {mass=4000}).twist < g.turn)
local left, s, last = corner('drift', 15, 0.12, 0.5, 0.42, 18, {gas=0.8})
local right = corner('drift', 15, -0.12, -0.5, -0.42, 18, {gas=0.8})
near(left.side, -right.side)
near(left.twist, -right.twist)
assert(left.phase == 'entry' and left.twist > 0)
local hold = corner('drift', 15, 0.12, 0.5, 0.42, 35, {gas=0.8})
assert(hold.phase == 'hold')
local r
s,r = physics.step(s, frame('drift', {vx=last.vx, vy=last.vy, fx=last.fx, fy=last.fy, centered=true}), dt)
assert(r.phase == 'catch' and r.twist < 0 and r.drive == 0)
assert(corner('drift', 15, 0.12, 0.5, 0.42, 18, {gas=0.8, centered=true}).phase == 'track')
assert(corner('drift', 15, 0.12, 0.5, 0.42, 18).phase == 'track')
assert(corner('grip', 15, 0.27, 0.5, 0.42, 18).twist < 0)
near(corner('grip', 15, 0.42, -0.8, 0.1, 10).twist, 0)
local bike = {mass=380, bike=true, bank=0.18}
local lean = corner('grip', 15, 0.05, 0.5, 0.5, 18, bike)
assert(lean.phase == 'lean' and lean.side > 0 and lean.twist == 0)
bike.bank = -0.18
near(corner('grip', 15, 0.05, 0.5, 0.5, 18, bike).side, 0)
bike.bank = 0.61
near(corner('grip', 15, 0.05, 0.5, 0.5, 18, bike).side, 0)
assert(two('grip', {}, {vz=-1}).heave > 0)
assert(two('grip', {}, {vz=-1}).heave <= 0.65)
for _,bad in ipairs({{vx=-10}, {vx=0/0}, {vz=1.9}, {mass=50}, {up=-1}, {bank=0.5}, {hp=0},
                     {gas=1.5}, {vx=math.huge}, {brake=-1}}) do
    assert(physics.step(nil, frame('grip', bad), dt) == nil)
end
for _,bad in ipairs({{hp=88}, {x=66}, {vx=18}, {bank=0.2}}) do
    local old = physics.step(nil, frame('grip'), dt)
    assert(physics.step(old, frame('grip', bad), dt) == nil)
end
print('Signed corners, lift/catch, braking, grade, shifts, lean, heave and invalid frames passed.')
