-- Isolated fake API. Tests run against a fresh package in a disposable directory.
local callbacks, flags, events, click, lines = {}, {}, {}, nil, {}
local player, car = {}, {acceleration=1, deceleration=0, mass=1800, vx=15, vy=0, heading=0, id='8ULL'}
local function noop() end
local function vector(x,y,z) return {x=x,y=y,z=z} end
function registerForEvent(key, f) callbacks[key] = f end
function GetMountedVehicle() if not flags.dismount then return car end end
function GetMod(name)
    if name == 'RoadPilot' then return flags.legacy and {} end
    assert(name == 'SilverhandAutopilot')
    if flags.pilot then
        return {isDriving=function(id)
            assert(id == car.id)
            if flags.pilot == 'fail' then error('API unavailable') end
            if flags.pilot == 'invalid' then return 1 end
            return flags.pilot == 'on'
        end}
    end
end
ImGui = {
    Begin=function() return true end, End=noop, Separator=noop, SameLine=noop,
    Button=function(k) return k==click end, Text=function(v) lines[#lines+1] = v end
}
Game = {}
CName = {new=function(k) return k end}
Vector3 = {new=vector}
PhysicalImpulseEvent = {new=function() return {} end}
gamedataVehicleType = {Bike=2, Car=1}
gamedataStatPoolType = {Health='hp'}
function GetAllBlackboardDefs()
    return {UI_System={IsInMenu='menu'}, PhotoMode={IsActive='photo'}}
end
function Game.GetSystemRequestsHandler()
    return {IsPreGame=function() return flags.pregame end, IsGamePaused=function() return flags.pause end}
end
function Game.GetTimeSystem()
    return {IsTimeDilationActive=function() return flags.radial end}
end
function Game.GetBlackboardSystem()
    return {Get=function() return {GetBool=function(_,k) return flags[k] end} end}
end
function Game.GetStatPoolsSystem()
    return {GetStatPoolValue=function(_,entity)
        if entity.hash == 'player' then return flags.dead and 0 or 90 end
        return flags.damage and 10 or 90
    end}
end
function Game.GetScriptableSystemsContainer()
    return {Get=function(_,key)
        assert(key == 'AutoDriveSystem')
        if flags.noSystem then return nil end
        return {GetAutodriveEnabled=function() return flags.native == true end}
    end}
end
function player:IsInCombat() return flags.combat end
function player:PSIsInDriverCombat() return flags.driverCombat end
function Game.GetPlayer() if not flags.absent then return player end end
function player:GetEntityID() return {hash='player'} end
function car:GetEntityID() return {hash=self.id} end
function car:GetVehicleType() return flags.bike and 2 or (flags.boat and 3 or 1) end
function car:IsPlayerDriver() return not flags.passenger end
function car:IsAutoDriveModeEnabled() return flags.auto == true end
function car:IsInAir() return flags.air end
function car:IsInQuestOrScenePhysicsState() return flags.scene end
function car:IsVehicleForceBrakesQuickhackActive() return flags.hackBrake end
function car:IsVehicleAccelerateQuickhackActive() return flags.hackGas end
function car:GetWorldPosition() return vector(42, -12, 3) end
function car:GetWorldForward() return vector(math.cos(self.heading), math.sin(self.heading), 0) end
function car:GetLinearVelocity() return vector(self.vx, self.vy, self.vz or 0) end
function car:GetWorldOrientation() return {i=flags.tilt and 1 or 0, j=0, k=0, r=1} end
function car:GetTotalMass() return self.mass end
function car:AreFrontWheelsCentered() return false end
function car:QueueEvent(e) events[#events+1] = e end

local api = dofile('init.lua')
local function frame(dt, delta)
    events = {}
    car.vx = car.vx + (delta or 0)
    callbacks.onUpdate(dt or 0.02)
    return #events
end
local function selectMode(label)
    callbacks.onOverlayOpen()
    click, lines = label, {}
    callbacks.onDraw()
    assert(frame() == 0 and api.getResponse(car.id)==nil)
    callbacks.onOverlayClose()
    click = nil
    return table.concat(lines, ' ')
end
local function active(expectedProfile)
    car.vx = 15
    assert(frame()==0 and api.getResponse(car.id)==nil)
    assert(frame(0.02,0.16)==1)
    local r = assert(api.getResponse(car.id))
    assert(r.version==1 and r.verified==false and r.profile==(expectedProfile or 'grip'))
    assert(r.vehicleId==car.id and api.getResponse('wrong')==nil)
    r.profile = 'fake'
    assert(api.getResponse(car.id).profile~='fake')
    local e = events[1]
    assert(e.radius==0.5 and e.worldPosition.z==3.45)
    if expectedProfile == nil then
        assert(math.abs(e.worldImpulse.x-1.2*car.mass*0.02)<1e-6)
    end
end
local function inactive()
    assert(frame()==0 and frame(0.02,0.16)==0 and api.getResponse(car.id)==nil)
end

callbacks.onInit()
assert(selectMode(''):find('Stock / Manual'))
inactive()
selectMode('Performance Grip')
active()
for _,key in ipairs({'pregame','pause','menu','photo','radial','air','scene','passenger','dismount',
                    'absent','hackBrake','hackGas','boat','damage','dead','auto'}) do
    flags[key]=true
    inactive()
    flags[key]=nil
    active()
end
for _,delta in ipairs({0,-1,0.076,0/0}) do
    assert(frame(delta)==0 and api.getResponse(car.id)==nil)
    active()
end
car.id = '899ULL'
active()
assert(api.getResponse('8ULL')==nil)
car.mass = 3700
active()
car.mass = 1800
active()
for _,mode in ipairs({'on', 'fail', 'invalid'}) do
    flags.pilot = mode
    inactive()
    flags.pilot = 'off'
    active()
end
flags.pilot = nil
selectMode('Autonomous')
inactive()
flags.pilot = 'on'
active()
flags.pilot = nil
inactive()
flags.auto = true
active()
selectMode('Both')
active()
flags.auto = false
active()
selectMode('Arcade Performance')
active('arcade')
flags.bike, car.mass = true, 380
active('arcade')
selectMode('Drift')
inactive()
flags.bike, car.mass = false, 1800
active('drift')
-- Actual yaw events must balance at the chassis and have opposite offsets.
local pair = false
for i=1,16 do
    local angle = 0.009*i
    car.vx, car.vy, car.heading = 15.16*math.cos(angle), 15.16*math.sin(angle), angle
    if frame()==3 then
        local front, rear = events[2], events[3]
        assert(front.worldImpulse.x == -rear.worldImpulse.x)
        assert(front.worldImpulse.y == -rear.worldImpulse.y)
        assert(math.abs(front.worldPosition.x + rear.worldPosition.x - 84)<1e-9)
        assert(front.worldImpulse.y > 0)
        pair = true
    end
end
assert(pair)
local original = {car.mass, car.acceleration, car.deceleration}
selectMode('Stock')
inactive()
car.vx, car.vy, car.heading = 15, 0, 0
selectMode('Performance Grip')
active()
callbacks.onShutdown()
inactive()
assert(car.mass==original[1] and car.acceleration==original[2] and car.deceleration==original[3])
callbacks.onInit()
assert(selectMode(''):find('Performance Grip / Both'))
active()
callbacks.onShutdown()
local f = assert(io.open('preferences.txt','w'))
f:write('invalid\nauto\n')
f:close()
callbacks.onInit()
assert(selectMode(''):find('Stock / Manual'))
inactive()
local opener = io.open
io.open = function() return nil end
selectMode('Performance Grip')
assert(selectMode(''):find('Cannot save'))
io.open = opener
active()
callbacks.onShutdown()
print('CET lifecycle, handoffs, interruptions, bike exclusion, impulses and preferences passed.')

-- No new I/O on updates. Failed selectors cannot change the live selection.
local function request(p, s)
    return api.configure({v=1,profile=p or 'arcade',scope=s or 'manual'})
end
local function saved()
    local fh = assert(opener('preferences.txt','r'))
    local bytes = fh:read('*a')
    fh:close()
    return bytes
end
car.vx, car.acceleration = 0, 0
assert(request() == false)
callbacks.onInit()
assert(request('stock') == true)
assert(saved() == 'stock\nmanual\n')
local opens = 0
io.open = function(...) opens = opens+1; return opener(...) end
assert(api.configure(nil)==false)
for _,invalid in ipairs({
    'arcade',{}, {v=1,profile='invalid',scope='manual'}, {v=2,profile='grip',scope='auto'},
    {v=1,profile='arcade',scope='bad'}, {v=1,profile='arcade'}, {v=1,scope='both'},
    {v='1',profile='grip',scope='auto'}, {v=1,profile='arcade',scope='manual',extra=true}
}) do assert(api.configure(invalid)==false) end
for _,key in ipairs({'pregame','pause','menu','photo','radial','air','scene','passenger','dismount',
                    'absent','hackBrake','hackGas','boat','damage','dead','auto','legacy','combat',
                    'driverCombat','native','noSystem','tilt'}) do
    flags[key]=true
    assert(request()==false,key)
    flags[key]=nil
end
for _,mode in ipairs({'on','fail','invalid'}) do
    flags.pilot=mode
    assert(request()==false)
end
flags.pilot=nil
callbacks.onOverlayOpen()
assert(request()==false)
callbacks.onOverlayClose()
for _,k in ipairs({'vx','vy','vz','acceleration','deceleration'}) do
    car[k]=0.05
    assert(request()==false, k)
    car[k]=-0.1
    assert(request()==false, k)
    car[k]=0/0
    assert(request()==false, k)
    car[k]=0
end
for i=1,60 do frame() end
assert(opens==0 and saved()=='stock\nmanual\n')
assert(request()==true and opens==2)
assert(saved()=='arcade\nmanual\n' and api.getResponse(car.id)==nil)
car.acceleration=1
active('arcade')
assert(request('stock')==false and api.getResponse(car.id).profile=='arcade')
assert(opens==2)
car.acceleration,car.vx=0,0
io.open=opener
for _,fault in ipairs({'write','close','missing','mismatch'}) do
    local attempts=0
    io.open=function(path,mode)
        attempts=attempts+1
        if fault=='write' and attempts==1 then return nil end
        if fault=='close' and attempts==1 then
            return {write=function() return true end,close=function() return nil end}
        end
        if mode=='r' and fault=='missing' then return nil end
        if mode=='r' and fault=='mismatch' then
            return {read=function() return 'grip\nboth\n' end,close=function() return true end}
        end
        return opener(path,mode)
    end
    assert(request('stock')==false)
    io.open=opener
    assert(saved()=='arcade\nmanual\n')
    assert(selectMode(''):find('Arcade Performance / Manual'))
end
flags.pilot='off'
for _,p in ipairs({'grip','drift','arcade','stock'}) do
    for _,s in ipairs({'manual','both','auto'}) do
        assert(request(p,s)==true)
        assert(saved()==p..'\n'..s..'\n')
    end
end
flags.bike,car.mass=true,380
assert(request('grip','both')==true)
callbacks.onShutdown()
assert(request()==false)
callbacks.onInit()
assert(selectMode(''):find('Performance Grip / Both'))
callbacks.onShutdown()
print('Parked selector validation, no polling, save readback, failed writes and reload passed.')
