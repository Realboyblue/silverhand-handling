-- Synthetic longitudinal comparison. No game data files or controller.
-- The plant supplies a native gear shift, drag and service braking, then
-- integrates the packaged overlay's actual impulse. See ORIGIN.md.
local physics = require('silverhand_response')
local function trial(profile, bike, power)
    local dt = 1/60
    local mass = bike and 380 or 1800
    local speed, x, t, s, origin = 10, 0, 0, nil, 0
    local shiftAt = bike and 12.8 or 16.2
    local gear, shift, braking, launch = 1, 0, false, nil
    for i=1,900 do
        if speed >= 20 and not braking then
            braking, launch, origin = true, t, x
        end
        if braking and speed <= 3 then return launch, x-origin end
        if gear == 1 and speed >= shiftAt then
            gear, shift = 2, bike and 0.28 or 0.31
        end
        local drive = gear == 1 and (bike and 13.4 or 11.7) or (bike and 7.9 or 9)
        local drag = bike and 1.5 or 1.32
        local decel = bike and 8.8 or (7.6+0.12*speed)
        local native = (braking and -decel or (shift > 0 and 0 or drive*power))-drag
        shift = math.max(0, shift-dt)
        local frame = {
            profile=profile, bike=bike, id='synthetic', mass=mass, hp=95,
            gas=braking and 0 or 1, brake=braking and 1 or 0, centered=true,
            x=x, y=0, z=0, fx=1, fy=0, fz=0, vx=speed, vy=0, vz=0, up=1, bank=0
        }
        local r
        s,r = physics.step(s, frame, dt)
        local delta = native*dt + (r and r.x/mass or 0)
        -- Clamp only the endpoint of each timed leg for an identical
        -- brake entry and finish. Time is resolved to a single frame.
        if braking then delta = math.max(3-speed, delta)
        else delta = math.min(20-speed, delta) end
        x = x + dt*(speed+0.5*delta)
        speed, t = speed+delta, t+dt
    end
    error('trial never completed')
end

print('Idealized straight-line model, 10 to 20 m/s then 20 to 3 m/s')
for _,bike in ipairs({false,true}) do
    local m = {}
    for _,profile in ipairs({'stock','grip','arcade','drift'}) do
        local time, stop = trial(profile,bike,1)
        local slower = trial(profile,bike,0.7)
        assert(slower > time)
        m[profile] = {time=time, stop=stop}
        print(string.format('%s %-7s %5.2f s %5.2f m   reduced power %5.2f s',
            bike and 'bike' or 'car ', profile, time, stop, slower))
    end
    assert(m.arcade.time < m.grip.time and m.grip.time < m.stock.time)
    assert(m.arcade.stop < m.grip.stop and m.grip.stop < m.stock.stop)
    if bike then
        assert(m.drift.time == m.stock.time and m.drift.stop == m.stock.stop)
    else
        assert(m.drift.time < m.grip.time and m.drift.stop > m.grip.stop)
    end
end
