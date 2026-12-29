-- Vehicle-local, SI units. Positive yaw and slip are nose-left.
-- Adapted from Project Silverhand Cinematic. See ORIGIN.md.
local M = {}
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
local atan2 = math.atan2 or math.atan

local function clamp(x, lo, hi)
    return max(lo, min(hi, x))
end

local function unit(x)
    return clamp(x, 0, 1)
end

local profiles = {
    grip   = {side=0.68, steer=0.43, catch=1.04, drive=0.15, brake=0.24, load=0.88, damp=1.5},
    arcade = {side=0.85, steer=0.72, catch=1.26, drive=0.34, brake=0.40, load=1.20, damp=2.0},
    drift  = {side=0.42, steer=0.49, catch=0.83, drive=0.22, brake=0.17, load=0.48, damp=1.2}
}

local function finite(x)
    return type(x) == 'number' and x == x and abs(x) < math.huge
end

local fields = {'x','y','z','fx','fy','fz','vx','vy','vz','bank','up','mass','gas','brake','hp'}
local function valid(a)
    for _,k in ipairs(fields) do
        if not finite(a[k]) then return false end
    end
    local m = a.mass
    if a.bike and (m < 100 or m > 1200) then return false end
    if not a.bike and (m < 500 or m > 5500) then return false end
    local h = a.fx*a.fx + a.fy*a.fy
    return h > 0.94 and h <= 1.01 and abs(a.fz) < 0.19 and a.up > (a.bike and 0.65 or 0.88)
        and abs(a.bank) < (a.bike and 0.65 or 0.23) and a.hp > 22
        and a.gas >= 0 and a.gas <= 1 and a.brake >= 0 and a.brake <= 1
end

-- Follow an existing power slide. Don't manufacture an entry from a straight
-- or normal corner, and never re-initiate mid-catch. No route is assumed.
local function slide(s, a, dt, forecast)
    local sign = a.beta >= 0 and 1 or -1
    local powered = a.gas > 0.27 and a.brake == 0 and a.speed > 8 and a.speed < 25
    s.lock = max(0, s.lock - dt)
    local arc = s.arc
    if not arc and s.lock == 0 and powered and not a.centered
        and sign*s.yaw > 0.28 and sign*s.rate > 0.07 and abs(a.beta) > 0.075
        and abs(a.beta) < 0.21 and abs(forecast) < 0.26 then
        arc = {age=0, sign=sign}
        s.arc = arc
    end
    if not arc then return end
    arc.age = arc.age + dt
    if not powered or a.centered or sign ~= arc.sign or sign*s.yaw < 0.10
        or sign*s.rate < -0.08 or sign*forecast > 0.35 or arc.age > 1.10 then
        arc.catch = true
    end
    if arc.catch and (abs(a.beta) < 0.075 or arc.age > 2) then
        s.arc, s.lock = nil, 0.65
        return
    end
    return arc
end

local function corner(s, a, cfg, dt, heavy)
    local beta, speed, yaw, rate = a.beta, a.speed, s.yaw, s.rate
    if a.bike then
        -- Keep steering, steering return, roll and balance under bike control.
        if speed > 8 and a.bank*yaw > 0 and abs(a.bank) > 0.045 then
            local lean = unit((0.60 - abs(a.bank))*3)
            return clamp(beta*speed*1.8, -3, 3)*cfg.side*lean, 0, 'lean'
        end
        return 0, 0, 'bike'
    end

    local growth = yaw - rate
    local forecast = beta + 0.14*growth
    local arc = a.profile == 'drift' and slide(s, a, dt, forecast)
    -- Approximate lateral velocities at two virtual axles. Retain native grip.
    local arm = 1.35 + 0.25*heavy
    local cross = speed*math.sin(beta)
    local front = clamp((cross - arm*yaw)*1.12, -3.6, 3.6)
    local rear = clamp((cross + arm*yaw)*0.84, -3.2, 3.2)
    local side = cfg.side*(front + rear)
    local twist, phase = 0, 'track'
    local fast = unit((speed - 17)/22)
    if arc and not arc.catch then
        local target = 0.265 - 0.045*heavy
        local release = unit(0.45*a.gas + 0.38*abs(rate) + 0.9*abs(beta))
        side = 0.38*front + 0.24*rear*(1 - 0.91*release)
        twist = clamp(5*(arc.sign*target - beta) - 1.5*growth, -0.84, 0.84)
        phase = abs(beta) < 0.17 and 'entry' or 'hold'
    elseif arc or abs(forecast) > (a.profile == 'drift' and 0.30 or 0.17) or abs(beta) > 0.32 then
        -- Avoid pushing into a countersteer that's already unwinding the slip.
        side = (front + rear)*min(1.15, cfg.side + 0.43)
        twist = -clamp(4*beta + 1.9*growth, -2.4, 2.4)*cfg.catch
        if twist*beta > 0 then twist = 0 end
        phase = 'catch'
    else
        -- Assist existing turn-in only. At speed taper into directional damping.
        if not a.centered and yaw*rate > 0 and beta*yaw >= 0 and abs(yaw) > 0.12 then
            twist = cfg.steer*clamp(yaw, -1, 1)*(1-fast)*unit(1-abs(forecast)/0.17)
        end
        twist = twist - cfg.catch*clamp(1.45*growth + 3.7*beta, -1, 1)*fast
    end
    twist = twist*(1 - 0.38*heavy)
    if twist*s.effort <= 0 then s.effort = 0 end
    s.effort = s.effort + clamp(twist - s.effort, -12*dt, 12*dt)
    return side, s.effort, phase
end

local function longitudinal(a, cfg, observed, phase, load)
    -- Scale the observed change in speed, corrected for pitch and our previous
    -- impulse. A shift, wheelspin or stalled drivetrain cannot request boost
    -- on pedal position alone. Combined pedals give service braking priority.
    local lean = a.bike and unit((0.41-abs(a.bank))*4) or 1
    local grip = lean*unit((15-load)/8)
    if a.brake > 0 then
        return -min(4, cfg.brake*max(0, -observed), a.brake*5)*grip
    end
    if a.gas < 0.08 or phase == 'catch' then return 0 end
    local slip = unit(1 - abs(a.beta)/((phase == 'hold' or phase == 'entry') and 0.36 or 0.19))
    local top = unit((57-a.speed)/16)
    return min(3.5, cfg.drive*max(0, observed), a.gas*4)*grip*slip*top
end

local function vertical(a, cfg, bump, yaw)
    -- Grounded heave damping opposes chassis motion relative to the grade.
    -- Fade on large kerbs. A vertical impulse cannot change a spring record.
    local damping = -clamp(bump*cfg.damp, -0.65, 1.5)*unit((1.8-abs(bump))/0.6)
    local down = 0
    if abs(a.fz) < 0.09 and abs(bump) < 1.4 and abs(a.beta) < 0.16 and abs(yaw) < 0.52 then
        down = cfg.load*clamp(0.00115*(a.speed^2 - 23^2), 0, 2.6)
    end
    return (damping-down)*(a.bike and 0.42 or 1)
end

-- Returns the next continuity state and a single frame's response or nil.
-- No globals, engine objects or commands survive a continuity reset.
function M.step(s, a, dt)
    local cfg = profiles[a.profile]
    if not cfg or (a.bike and a.profile == 'drift') or not finite(dt) or dt <= 0 or dt > 0.075 or not valid(a) then return nil end
    local speed = sqrt(a.vx*a.vx + a.vy*a.vy)
    local forward = a.vx*a.fx + a.vy*a.fy
    local beta = atan2(a.fy*a.vx - a.fx*a.vy, forward)
    local bump = a.vz - forward*a.fz
    if speed < 3 or speed > 95 or forward <= 0 or abs(beta) > (a.bike and 0.33 or 0.78)
        or abs(bump) > 1.8 then return nil end
    a.speed, a.beta = speed, beta
    local old = s and s.last
    if not old or a.id ~= old.id or a.profile ~= old.profile or a.auto ~= old.auto
        or a.bike ~= old.bike or abs(a.mass - old.mass) > old.mass*0.05 then
        return {last=a, yaw=0, rate=0, effort=0, lock=0, drive=0}
    end
    local accel = (speed - old.speed)/dt
    local yaw = atan2(old.fx*a.fy - old.fy*a.fx, old.fx*a.fx + old.fy*a.fy)/dt
    local rate = atan2(old.vx*a.vy - old.vy*a.vx, old.vx*a.vx + old.vy*a.vy)/dt
    local jump = (a.x-old.x)^2 + (a.y-old.y)^2 + (a.z-old.z)^2
    if abs(accel) > 26 or abs(yaw) > 3 or abs(rate) > 3 or abs(a.bank-old.bank) > 2*dt
        or jump > (2 + speed*dt)^2 or a.hp < old.hp then return nil end
    local gain = 1-math.exp(-dt/0.065)
    s.yaw = s.yaw + gain*(yaw-s.yaw)
    s.rate = s.rate + gain*(rate-s.rate)
    local heavy = unit((a.mass-2050)/1800)
    local side, twist, phase = corner(s, a, cfg, dt, heavy)
    if abs(twist) <= 0.025 then twist = 0 end
    local observed = accel - s.drive + 9.8*a.fz
    local drive = longitudinal(a, cfg, observed, phase, speed*abs(s.rate))
    local heave = vertical(a, cfg, bump, s.yaw)
    local limit = sqrt(max(0, 6^2 - drive^2))
    side = clamp(side, -limit, limit)
    s.last, s.drive = a, drive
    -- Rotate planar velocity without increasing its length, then apply the
    -- longitudinal change in that new direction. Components below are N s.
    local angle = side*dt/speed
    local scale = 1 + drive*dt/speed
    local u, w = scale*math.cos(angle)-1, scale*math.sin(angle)
    return s, {
        x=a.mass*(a.vx*u - a.vy*w), y=a.mass*(a.vx*w + a.vy*u), z=a.mass*heave*dt,
        couple=a.mass*dt*4.5*twist, phase=phase, drive=drive, side=side, heave=heave, twist=twist
    }
end
return M
