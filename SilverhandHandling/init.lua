-- Silverhand Performance Handling 0.1.1
local response = require('silverhand_response')
local profile, scope = 'stock', 'manual'
local names = {stock='Stock', grip='Performance Grip', arcade='Arcade Performance', drift='Drift'}
local scopes = {manual='Manual', auto='Autonomous', both='Both'}
local info = {
    stock='All assists off. Native tuning stays in place.',
    grip='More planted through turns, stronger brakes and modest exit power.',
    arcade='Stronger turn-in, acceleration, braking and high-speed support.',
    drift='Cars only. Power through an existing slide, lift for the catch.'
}
local visible, ready = false, false
local state, current, warning
local status, lastStatus = 'Starting', 'Starting'

local function reset(reason)
    state, current, status = nil, nil, reason
end

local function loadSettings()
    local f = io.open('preferences.txt', 'r')
    if not f then return end
    local p, s = f:read('*l'), f:read('*l')
    f:close()
    if names[p] and scopes[s] then profile, scope = p, s
    else warning = 'Invalid preferences. Using Stock and Manual.' end
end

local function saveSettings(p, s)
    local f = assert(io.open('preferences.txt', 'w'))
    local written = f:write(p, '\n', s, '\n')
    local closed = f:close()
    assert(written and closed)
end

local function selectMode(p, s)
    profile, scope = p, s
    reset('Selection changed')
    warning = nil
    if not pcall(saveSettings, p, s) then warning = 'Cannot save preferences. Session only.' end
end

local function driverIsAuto(car, id)
    if car:IsAutoDriveModeEnabled() then return true end
    if type(GetMod) ~= 'function' then return false end
    local pilot = GetMod('SilverhandAutopilot')
    if not pilot then return false end
    if type(pilot.isDriving) ~= 'function' then return nil end
    local active = pilot.isDriving(id)
    if type(active) == 'boolean' then return active end
end

local function playing()
    local sys = Game.GetSystemRequestsHandler()
    if sys:IsPreGame() or sys:IsGamePaused()
        or Game.GetTimeSystem():IsTimeDilationActive(CName.new('radialMenu')) then return false end
    local defs = (GetAllBlackboardDefs or Game.GetAllBlackboardDefs)()
    local blackboards = Game.GetBlackboardSystem()
    local ui = blackboards:Get(defs.UI_System)
    local photo = blackboards:Get(defs.PhotoMode)
    return ui and photo and not ui:GetBool(defs.UI_System.IsInMenu) and not photo:GetBool(defs.PhotoMode.IsActive)
end

-- Companion selectors can change the same two preferences while parked.
-- This check runs only on an explicit request, including when Stock is selected.
local function parked()
    if not ready or visible or not playing() or GetMod('RoadPilot') then return false end
    local player = Game.GetPlayer()
    local car = player and GetMountedVehicle(player)
    if not car or not car:IsPlayerDriver() or player:IsInCombat() or player:PSIsInDriverCombat() then
        return false
    end
    local kind = car:GetVehicleType()
    if kind ~= gamedataVehicleType.Car and kind ~= gamedataVehicleType.Bike then return false end
    local entity = car:GetEntityID()
    local system = Game.GetScriptableSystemsContainer():Get('AutoDriveSystem')
    if system:GetAutodriveEnabled() ~= false or car:IsAutoDriveModeEnabled() ~= false
        or driverIsAuto(car, tostring(entity.hash)) ~= false or car:IsInAir()
        or car:IsInQuestOrScenePhysicsState() or car:IsVehicleForceBrakesQuickhackActive()
        or car:IsVehicleAccelerateQuickhackActive() then return false end
    local pools = Game.GetStatPoolsSystem()
    local health = gamedataStatPoolType.Health
    local v = car:GetLinearVelocity()
    local q = car:GetWorldOrientation()
    return pools:GetStatPoolValue(player:GetEntityID(), health, true) > 0
        and pools:GetStatPoolValue(entity, health, true) > 22
        and 1-2*(q.i^2 + q.j^2) > 0.88
        and car.acceleration == 0 and car.deceleration == 0
        and v.x^2 + v.y^2 + v.z^2 < 0.05^2
end

local function persist(p, s)
    saveSettings(p, s)
    local f = assert(io.open('preferences.txt', 'r'))
    local saved = f:read('*a')
    assert(f:close() and saved == p .. '\n' .. s .. '\n')
end

local function configure(request)
    if type(request) ~= 'table' or request.v ~= 1 then return false end
    local p, s = request.profile, request.scope
    if not names[p] or not scopes[s] then return false end
    for k in pairs(request) do
        if k ~= 'v' and k ~= 'profile' and k ~= 'scope' then return false end
    end
    if not parked() then return false end
    if not pcall(persist, p, s) then
        -- A failed write may already have truncated the file. Keep the
        -- previous session selection and try to restore it on disk.
        pcall(saveSettings, profile, scope)
        warning = 'Could not verify preferences. Check settings before restarting.'
        return false
    end
    profile, scope, warning = p, s, nil
    reset('Selection changed')
    return true
end

local function sample(car, id, auto, bike, hp)
    local p = car:GetWorldPosition()
    local f = car:GetWorldForward()
    local v = car:GetLinearVelocity()
    local q = car:GetWorldOrientation()
    return {
        id=id, auto=auto, bike=bike, profile=profile, mass=car:GetTotalMass(), hp=hp,
        x=p.x, y=p.y, z=p.z, fx=f.x, fy=f.y, fz=f.z, vx=v.x, vy=v.y, vz=v.z,
        bank=2*(q.i*q.k - q.r*q.j), up=1-2*(q.i^2 + q.j^2),
        gas=car.acceleration, brake=car.deceleration,
        centered=bike or car:AreFrontWheelsCentered()
    }
end

local function impulse(a, dx, dy, x, y, z)
    local event = PhysicalImpulseEvent.new()
    event.radius = 0.5
    event.worldPosition = Vector3.new(a.x+dx, a.y+dy, a.z+0.45)
    event.worldImpulse = Vector3.new(x, y, z)
    return event
end

local function apply(car, a, r)
    if r.x*r.x + r.y*r.y + r.z*r.z > 0.0001 then
        car:QueueEvent(impulse(a, 0, 0, r.x, r.y, r.z))
    end
    if r.twist ~= 0 then
        local x, y = -a.fy*r.couple, a.fx*r.couple
        local dx, dy = 1.35*a.fx, 1.35*a.fy
        local front = impulse(a, dx, dy, x, y, 0)
        local rear = impulse(a, -dx, -dy, -x, -y, 0)
        car:QueueEvent(front)
        car:QueueEvent(rear)
    end
end

local function update(dt)
    if not ready or profile == 'stock' then return reset('Stock') end
    if visible or not (dt > 0 and dt <= 0.075) or not playing() then return reset('Paused') end
    local player = Game.GetPlayer()
    local car = player and GetMountedVehicle(player)
    if not car or not car:IsPlayerDriver() then return reset('Waiting for driver') end
    local kind = car:GetVehicleType()
    local bike = kind == gamedataVehicleType.Bike
    if not bike and kind ~= gamedataVehicleType.Car then return reset('Unsupported vehicle') end
    if bike and profile == 'drift' then return reset('Stock on motorcycles') end
    local entity = car:GetEntityID()
    local id = tostring(entity.hash)
    local auto = driverIsAuto(car, id)
    if auto == nil or (scope == 'manual' and auto) or (scope == 'auto' and not auto) then
        return reset('Inactive for this driver')
    end
    if car:IsInAir() or car:IsInQuestOrScenePhysicsState()
        or car:IsVehicleForceBrakesQuickhackActive() or car:IsVehicleAccelerateQuickhackActive() then
        return reset('Native vehicle control')
    end
    local pools = Game.GetStatPoolsSystem()
    if pools:GetStatPoolValue(player:GetEntityID(), gamedataStatPoolType.Health, true) <= 0 then
        return reset('Inactive')
    end
    local hp = pools:GetStatPoolValue(entity, gamedataStatPoolType.Health, true)
    local a = sample(car, id, auto, bike, hp)
    local r
    state, r = response.step(state, a, dt)
    if not r then current, status = nil, 'Waiting for stable motion'; return end
    apply(car, a, r)
    current, status = id, (auto and 'Autonomous' or 'Manual') .. ' / ' .. r.phase
end

registerForEvent('onInit', function()
    profile, scope, warning = 'stock', 'manual', nil
    if not pcall(loadSettings) then warning = 'Cannot read preferences. Using Stock and Manual.' end
    ready = true
    reset('Ready')
end)
registerForEvent('onUpdate', function(dt)
    if not pcall(update, dt) then
        reset('Game or companion API unavailable')
        warning = 'Assists suspended. Check CET and optional integrations.'
    end
end)
registerForEvent('onShutdown', function()
    ready, visible = false, false
    reset('Stopped')
end)
registerForEvent('onOverlayOpen', function()
    visible, lastStatus = true, status
    reset('Overlay open. Assists paused.')
end)
registerForEvent('onOverlayClose', function() visible = false end)

registerForEvent('onDraw', function()
    if not ready or not visible then return end
    if ImGui.Begin('Silverhand Performance Handling') then
        ImGui.Text('0.1.1 private preview')
        ImGui.Text('Selected  ' .. names[profile] .. ' / ' .. scopes[scope])
        ImGui.Separator()
        for _,key in ipairs({'stock','grip','arcade','drift'}) do
            if ImGui.Button(names[key]) then selectMode(key, scope) end
            ImGui.SameLine()
            ImGui.Text(info[key])
        end
        ImGui.Separator()
        for i,key in ipairs({'manual','auto','both'}) do
            if i > 1 then ImGui.SameLine() end
            if ImGui.Button(scopes[key]) then selectMode(profile, key) end
        end
        ImGui.Text('Autonomous includes native AutoDrive and Silverhand Autopilot.')
        ImGui.Text('Close the overlay to drive. Stock stops new impulses.')
        ImGui.Text('Before opening  ' .. lastStatus)
        if warning then ImGui.Text(warning) end
    end
    ImGui.End()
end)

local configuring = false
return {
    configure=function(request)
        if configuring then return false end
        configuring = true
        local ok, accepted = pcall(configure, request)
        configuring = false
        return ok and accepted == true
    end,
    -- Read-only, fresh table. Unverified profiles carry no numerical forecasts.
    getResponse=function(id)
        if ready and current and current == id then
            return {version=1, vehicleId=current, profile=profile, verified=false}
        end
    end
}
