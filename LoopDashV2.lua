--LoopDash V2
--PART 1/7
local SCRIPT_NAME = "LoopDash V2"
local LOG_TAG = "[LoopDashV2] "
local CONFIG = {
DASH_DELAY = 0.28,
STEER_DELAY = 0.15,
DASH_COOLDOWN = 5,
WAIT_FOR_DASH = true,
DASH_CONFIRM = 0.3,
OVAL_LENGTH = 0,
OVAL_ASPECT = 0.6,
OVAL_FILL = 0.65,
OVAL_DIRECTION = 1,
OVAL_FALLBACK_LENGTH = 12,
MAX_TURN_DEG = 2400,
LOOKAHEAD = 0.8,
RETURN_FROM = 0.6,
RETURN_RAMP = 0.2,
AIM_DURATION = 0.6,
ACCURACY = 1,
SHIFTLOCK_FIX = true,
UNSHIFTLOCK = true,
KILL_GYROS = true,
SHIFTLOCK_BACK = 0.1,
ABOVE_STOP = true,
ABOVE_HEIGHT = 4,
ABOVE_RADIUS = 6,
DISABLE_AUTOROTATE = true,
JUMP_POWER = 55,
JUMP_DELAY = 0.05,
JUMP_HOLD = 0.1,
AUTO_M1 = false,
HIT_LEAD = 0.12,
FALLBACK_DASH_TIME = 0.8,
MAX_TARGET_DISTANCE = 25,
DEBUG_INTERVAL = 0.1,
TAP_HOLD = 0.05,
REQUIRE_ALIVE = true,
UI_SOUNDS = true,
SHOW_INTRO = true,
}
local CONFIG_FILE = "LoopDashV2_config.json"
local DEFAULTS_VERSION = 2
local CHANGED_IN = { JUMP_DELAY = 2 }
local INTRO = {
CREDIT = "Made By Deadline",
DISCORD_URL = "https://discord.gg/XgsQysfWsS",
AUTO_CLOSE = 12,
}
local SOUNDS = {
intro = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.5, speed = 0.9 },
open = { id = "rbxasset://sounds/swoosh.wav", volume = 0.45, speed = 1.1 },
close = { id = "rbxasset://sounds/swoosh.wav", volume = 0.35, speed = 1.35 },
click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.4, speed = 1 },
on = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.45, speed = 1.1 },
off = { id = "rbxasset://sounds/clickfast.wav", volume = 0.5, speed = 0.8 },
}
local SCHEMA = {
{ section = "Timing" },
{ key = "DASH_DELAY", label = "Dash delay", desc = "Seconds after the uppercut", min = 0, max = 2, step = 0.01, dec = 2 },
{ key = "STEER_DELAY", label = "Steer delay", desc = "Seconds after the dash fires", min = 0, max = 1, step = 0.01, dec = 2 },
{ key = "DASH_COOLDOWN", label = "Dash cooldown", desc = "Seconds from a dash until the next. Skips the combo meanwhile, 0 = off", min = 0, max = 15, step = 0.1, dec = 1 },
{ key = "WAIT_FOR_DASH", kind = "bool", label = "Wait for dash", desc = "Steer, jump and M1 only once the dash really starts" },
{ key = "DASH_CONFIRM", label = "Dash confirm", desc = "Seconds to wait for the dash to start before giving up", min = 0.05, max = 1, step = 0.05, dec = 2 },
{ section = "Oval" },
{ key = "OVAL_LENGTH", label = "Oval reach", desc = "Studs from the enemy, 0 = auto", min = 0, max = 60, step = 0.5, dec = 1 },
{ key = "OVAL_ASPECT", label = "Oval width", desc = "Width / length, 1 = round", min = 0.2, max = 1.5, step = 0.05, dec = 2 },
{ key = "OVAL_FILL", label = "Oval size", desc = "Share of the dash distance used", min = 0.3, max = 1.2, step = 0.05, dec = 2 },
{ key = "OVAL_DIRECTION", kind = "side", label = "Flip side", desc = "A or B, flip if it swings the wrong way" },
{ key = "OVAL_FALLBACK_LENGTH", label = "Fallback reach", desc = "Studs, if speed is unmeasured", min = 2, max = 60, step = 1, dec = 0 },
{ section = "Steering" },
{ key = "MAX_TURN_DEG", label = "Turn speed", desc = "Degrees per second", min = 90, max = 6000, step = 50, dec = 0 },
{ key = "LOOKAHEAD", label = "Look ahead", desc = "Radians ahead on the oval", min = 0.1, max = 2, step = 0.1, dec = 1 },
{ key = "RETURN_FROM", label = "Return from", desc = "Dash progress where it turns to the enemy", min = 0.2, max = 0.95, step = 0.05, dec = 2 },
{ key = "RETURN_RAMP", label = "Return time", desc = "Progress span of the turn back", min = 0.05, max = 0.6, step = 0.05, dec = 2 },
{ key = "AIM_DURATION", label = "Aim time", desc = "Seconds it aims, then holds. 0 = whole dash", min = 0, max = 3, step = 0.05, dec = 2 },
{ key = "ACCURACY", label = "Accuracy", desc = "1 = tight on the path, lower = looser", min = 0.2, max = 1, step = 0.05, dec = 2 },
{ key = "SHIFTLOCK_FIX", kind = "bool", label = "Shift lock bypass", desc = "Shift lock is off while it aims" },
{ key = "UNSHIFTLOCK", kind = "bool", label = "Real shift lock off", desc = "Toggles shift lock off while aiming, back after" },
{ key = "KILL_GYROS", kind = "bool", label = "Pause gyros", desc = "Pauses the game's own turn-to-camera while aiming" },
{ key = "SHIFTLOCK_BACK", label = "Shift lock back", desc = "Seconds before the hit it returns", min = -0.5, max = 0.5, step = 0.01, dec = 2 },
{ key = "ABOVE_STOP", kind = "bool", label = "Stop when above", desc = "Aim off when the enemy is over you" },
{ key = "ABOVE_HEIGHT", label = "Above height", desc = "Studs the enemy is higher than you", min = 1, max = 30, step = 0.5, dec = 1 },
{ key = "ABOVE_RADIUS", label = "Above radius", desc = "Sideways studs that still count", min = 1, max = 30, step = 0.5, dec = 1 },
{ key = "DISABLE_AUTOROTATE", kind = "bool", label = "Lock auto-rotate", desc = "While steering, restored after" },
{ section = "Jump" },
{ key = "JUMP_POWER", label = "Jump power", desc = "Upward studs/s, 0 = no jump", min = 0, max = 150, step = 1, dec = 0 },
{ key = "JUMP_DELAY", label = "Jump delay", desc = "Seconds after the dash fires", min = 0, max = 1.5, step = 0.01, dec = 2 },
{ key = "JUMP_HOLD", label = "Jump hold", desc = "Seconds the upward speed is held against dash forces", min = 0, max = 0.5, step = 0.01, dec = 2 },
{ section = "Hit" },
{ key = "AUTO_M1", kind = "bool", label = "Auto M1", desc = "Tap M1 as the dash ends" },
{ kind = "m1", label = "M1 button", desc = "Needed for Auto M1" },
{ key = "HIT_LEAD", label = "Hit lead", desc = "Seconds before the dash ends", min = 0, max = 0.5, step = 0.01, dec = 2 },
{ key = "FALLBACK_DASH_TIME", label = "Dash length", desc = "Seconds, if its animation is not seen", min = 0.2, max = 3, step = 0.05, dec = 2 },
{ key = "MAX_TARGET_DISTANCE", label = "Target range", desc = "Studs from you", min = 5, max = 100, step = 1, dec = 0 },
{ section = "Interface" },
{ key = "UI_SOUNDS", kind = "bool", label = "UI sounds", desc = "Clicks and swooshes in the menu" },
{ key = "SHOW_INTRO", kind = "bool", label = "Intro on load", desc = "Credits splash when the script starts" },
}
local DEFAULTS = {}
for key, value in pairs(CONFIG) do
DEFAULTS[key] = value
end
local THEME = {
window = Color3.fromRGB(13, 14, 19),
header = Color3.fromRGB(19, 21, 28),
card = Color3.fromRGB(23, 26, 34),
field = Color3.fromRGB(16, 18, 24),
stroke = Color3.fromRGB(41, 45, 58),
text = Color3.fromRGB(236, 239, 246),
sub = Color3.fromRGB(135, 142, 160),
accent = Color3.fromRGB(96, 132, 255),
accent2 = Color3.fromRGB(160, 104, 255),
on = Color3.fromRGB(46, 196, 118),
off = Color3.fromRGB(222, 80, 80),
warn = Color3.fromRGB(240, 182, 62),
track = Color3.fromRGB(52, 57, 72),
}
local TWO_PI = math.pi * 2
local MIN_MEASURE_SPEED = 5
local ABOVE_MIN_PHI = 1.5
local PHI_WINDOW = 1.0
local PHI_STEPS = 20
local UPPERCUT_IDS = { ["10503381238"] = true, ["13379003796"] = true }
local DASH_IDS = { ["10479335397"] = true }
local MOVER_CLASSES = {
BodyVelocity = true, BodyPosition = true, BodyForce = true, BodyThrust = true,
LinearVelocity = true, VectorForce = true, AlignPosition = true,
}
local function service(name)
local ok, s = pcall(function()
return game:GetService(name)
end)
if ok then
return s
end
return nil
end
local Players = service("Players")
local UserInputService = service("UserInputService")
local RunService = service("RunService")
local GuiService = service("GuiService")
local TweenService = service("TweenService")
local HttpService = service("HttpService")
local VirtualInputManager = service("VirtualInputManager")
local SoundService = service("SoundService")
local env = (getgenv and getgenv()) or _G
for _, oldName in ipairs({ "AutoLoopDash", "LoopDashV2" }) do
local old = env[oldName]
if type(old) == "table" and old.Destroy then
pcall(old.Destroy)
end
env[oldName] = nil
end
local localPlayer = Players.LocalPlayer
local enabled = false
local picking = false
local m1Target = nil
local state = "idle"
local detectTime, dashAt, lastDebug = 0, 0, 0
local dashTrack = nil
local targetModel = nil
local aiming = false
local aimStopped = false
local savedRotation = nil
local shiftlockCtl = nil
local forceFacing = false
local pausedGyros = {}
local overwrites = { render = 0, stepped = 0, heartbeat = 0 }
local jumped = false
local lastDashSeen = -math.huge
local jumpJob = 0
local boost = nil
local savedJump = nil
local GameSettings = nil
pcall(function()
GameSettings = UserSettings():GetService("UserGameSettings")
end)
local aimStart = 0
local heldLook = nil
local savedAutoRotate = true
local ovalU, ovalV = Vector3.new(0, 0, 1), Vector3.new(1, 0, 0)
local ovalA, ovalB = 6, 3.6
local ovalPhi = 0
local touchId = 0
local connections = {}
local gui, window, pill = nil, nil, nil
local statusLabel, statsLabel, toggleButton, statusDot, pillStroke
local phaseLabel, targetLabel, jumpLabel, dashLabel
local refreshers = {}
local introGui = nil
local windowScale, pillScale = nil, nil
local soundCache = {}
local destroyAll
local function log(fmt, ...)
local ok, text = pcall(string.format, fmt, ...)
print(LOG_TAG .. (ok and text or tostring(fmt)))
end
local function flat(v)
return Vector3.new(v.X, 0, v.Z)
end
local function smoothstep(x)
x = math.clamp(x, 0, 1)
return x * x * (3 - 2 * x)
end
local function turnToward(current, desired, maxAngle)
local dot = math.clamp(current.X * desired.X + current.Z * desired.Z, -1, 1)
if math.acos(dot) <= maxAngle then
return desired
end
local sign = (current.Z * desired.X - current.X * desired.Z) >= 0 and 1 or -1
local theta = sign * maxAngle
local c, s = math.cos(theta), math.sin(theta)
return Vector3.new(current.X * c + current.Z * s, 0, -current.X * s + current.Z * c)
end
local function perimeterPerA(aspect)
return math.pi * (3 * (1 + aspect) - math.sqrt((3 + aspect) * (1 + 3 * aspect)))
end
local function ovalPoint(enemyFlat, u, v, a, b, phi)
return enemyFlat + u * (a - a * math.cos(phi)) + v * (b * math.sin(phi))
end
local function snap(value, spec)
value = math.clamp(value, spec.min, spec.max)
local scale = 10 ^ spec.dec
return math.floor(value * scale + 0.5) / scale
end
--PART 2/7
local canSave = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" and HttpService ~= nil
local function saveConfig()
if not canSave then
return
end
local out = {}
for _, spec in ipairs(SCHEMA) do
if spec.key then
out[spec.key] = CONFIG[spec.key]
end
end
out._defaultsVersion = DEFAULTS_VERSION
pcall(function()
writefile(CONFIG_FILE, HttpService:JSONEncode(out))
end)
end
local saveToken = 0
local function scheduleSave()
saveToken = saveToken + 1
local token = saveToken
task.delay(0.6, function()
if token == saveToken then
saveConfig()
end
end)
end
local function loadConfig()
if not canSave then
return
end
local okRead, raw = pcall(function()
if isfile(CONFIG_FILE) then
return readfile(CONFIG_FILE)
end
return nil
end)
if not okRead or not raw then
return
end
local okDecode, data = pcall(function()
return HttpService:JSONDecode(raw)
end)
if not okDecode or type(data) ~= "table" then
return
end
local savedVersion = type(data._defaultsVersion) == "number" and data._defaultsVersion or 1
for _, spec in ipairs(SCHEMA) do
local value = spec.key and data[spec.key]
if value ~= nil and CHANGED_IN[spec.key] and savedVersion < CHANGED_IN[spec.key] then
value = nil
end
if value ~= nil then
if spec.kind == "bool" then
if type(value) == "boolean" then
CONFIG[spec.key] = value
end
elseif spec.kind == "side" then
if value == 1 or value == -1 then
CONFIG[spec.key] = value
end
elseif spec.kind == nil then
if type(value) == "number" and value == value then
CONFIG[spec.key] = snap(value, spec)
end
end
end
end
end
local function setStatus(text)
if statusLabel then
statusLabel.Text = text
end
print(LOG_TAG .. text)
end
local function setStats(text)
if statsLabel then
statsLabel.Text = text
end
end
local function setJumpInfo(text, color)
if jumpLabel then
jumpLabel.Text = text
jumpLabel.TextColor3 = color or THEME.text
end
end
local function playSound(name)
if not CONFIG.UI_SOUNDS then
return
end
local spec = SOUNDS[name]
if not spec then
return
end
local sound = soundCache[name]
if not (sound and sound.Parent) then
local ok, created = pcall(function()
local s = Instance.new("Sound")
s.Name = "LoopDashV2_" .. name
s.SoundId = spec.id
s.Volume = spec.volume
s.PlaybackSpeed = spec.speed or 1
s.Parent = SoundService or gui
return s
end)
if not ok or not created then
return
end
sound = created
soundCache[name] = sound
task.delay(3, function()
if sound.Parent and not sound.IsLoaded then
log("sound '%s' (%s) did not load; change SOUNDS.%s to another id", name, spec.id, name)
end
end)
end
pcall(function()
sound.TimePosition = 0
sound:Play()
end)
end
local function getRoot(model)
return model and model:FindFirstChild("HumanoidRootPart")
end
local function getHumanoid()
local character = localPlayer.Character
return character and character:FindFirstChildOfClass("Humanoid")
end
local function characterIsAlive()
if not CONFIG.REQUIRE_ALIVE then
return true
end
local humanoid = getHumanoid()
return humanoid ~= nil and humanoid.Health > 0
end
local function fireDash()
local character = localPlayer.Character
local remote = character and character:FindFirstChild("Communicate")
if not remote then
return false
end
return (pcall(function()
remote:FireServer({ Dash = Enum.KeyCode.W, Key = Enum.KeyCode.Q, Goal = "KeyPress" })
end))
end
local function dashLength()
if dashTrack and dashTrack.Length > 0 then
return dashTrack.Length
end
return CONFIG.FALLBACK_DASH_TIME
end
local function dashProgress(sinceDash)
if dashTrack and dashTrack.Length > 0 then
return math.clamp(dashTrack.TimePosition / dashTrack.Length, 0, 1)
end
return math.clamp(sinceDash / CONFIG.FALLBACK_DASH_TIME, 0, 1)
end
local function dashCooldownLeft(at)
if CONFIG.DASH_COOLDOWN <= 0 then
return 0
end
return math.max(0, lastDashSeen + CONFIG.DASH_COOLDOWN - at)
end
--PART 3/7
local function restoreJump()
if not savedJump then
return
end
local saved = savedJump
savedJump = nil
local humanoid = saved.humanoid
if not (humanoid and humanoid.Parent) then
return
end
pcall(function()
humanoid.JumpPower = saved.power
end)
pcall(function()
humanoid.UseJumpPower = saved.use
end)
if saved.jumpEnabled ~= nil then
pcall(function()
humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, saved.jumpEnabled)
end)
end
end
local function describeMovers(character)
local found = {}
for _, object in ipairs(character:GetDescendants()) do
if MOVER_CLASSES[object.ClassName] then
local detail = object.Name .. ":" .. object.ClassName
pcall(function()
if object:IsA("BodyVelocity") then
detail = detail .. (" maxForceY=%.0f"):format(object.MaxForce.Y)
elseif object:IsA("LinearVelocity") or object:IsA("VectorForce") or object:IsA("AlignPosition") then
detail = detail .. " enabled=" .. tostring(object.Enabled)
end
end)
table.insert(found, detail)
end
end
return found
end
local function endBoost(reason)
local b = boost
if not b then
return
end
boost = nil
restoreJump()
local best = b.samples > 0 and b.maxAfter or 0
local lowest = b.samples > 0 and b.minAfter or 0
local worked = best >= b.power * 0.5
log("jump end (%s): humanoidState=%s forcedFrames=%d postPhysicsY best=%.1f lowest=%.1f target=%d",
reason, b.humanoidState, b.forced, best, lowest, b.power)
if worked then
setJumpInfo(("OK, up %.0f studs/s (held %d frames)"):format(best, b.forced), THEME.on)
else
setJumpInfo(("Blocked, up only %.0f studs/s. Raise Jump hold"):format(best), THEME.off)
end
end
local function doJump()
jumped = true
local character = localPlayer.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local root = getRoot(character)
if not (humanoid and root) then
setJumpInfo("Skipped: no character", THEME.warn)
log("jump skipped: no humanoid or root")
return
end
endBoost("replaced")
local jumpEnabled = nil
pcall(function()
jumpEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping)
end)
savedJump = { humanoid = humanoid, use = humanoid.UseJumpPower, power = humanoid.JumpPower, jumpEnabled = jumpEnabled }
local stateBefore = tostring(humanoid:GetState())
pcall(function()
humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
end)
pcall(function()
humanoid.UseJumpPower = true
humanoid.JumpPower = CONFIG.JUMP_POWER
humanoid.Jump = true
humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end)
local velocity = root.AssemblyLinearVelocity
if velocity.Y < CONFIG.JUMP_POWER then
root.AssemblyLinearVelocity = Vector3.new(velocity.X, CONFIG.JUMP_POWER, velocity.Z)
end
boost = {
root = root,
power = CONFIG.JUMP_POWER,
untilTime = os.clock() + CONFIG.JUMP_HOLD,
forced = 0,
samples = 0,
maxAfter = -math.huge,
minAfter = math.huge,
humanoidState = stateBefore,
}
local movers = describeMovers(character)
log("jump start: %.2fs after dash, humanoidState=%s jumpStateWasEnabled=%s movers=[%s]",
os.clock() - dashAt, stateBefore, tostring(jumpEnabled), table.concat(movers, ", "))
end
local function stepBoost(phase)
local b = boost
if not b then
return
end
local root = b.root
if not root.Parent then
return endBoost("character gone")
end
local velocity = root.AssemblyLinearVelocity
if phase == "heartbeat" then
b.samples = b.samples + 1
b.maxAfter = math.max(b.maxAfter, velocity.Y)
b.minAfter = math.min(b.minAfter, velocity.Y)
end
local now = os.clock()
if now >= b.untilTime then
if b.samples >= 2 then
endBoost("hold over")
end
return
end
if velocity.Y < b.power then
root.AssemblyLinearVelocity = Vector3.new(velocity.X, b.power, velocity.Z)
if phase == "stepped" then
b.forced = b.forced + 1
end
end
end
local function scheduleJump(delay)
jumpJob = jumpJob + 1
if CONFIG.JUMP_POWER <= 0 then
setJumpInfo("Off (Jump power is 0)", THEME.sub)
return
end
local job = jumpJob
setJumpInfo(("Queued in %.2fs"):format(delay), THEME.sub)
task.delay(delay, function()
if job == jumpJob and enabled and characterIsAlive() then
doJump()
end
end)
end
local function cancelJump()
jumpJob = jumpJob + 1
endBoost("cancelled")
restoreJump()
end
--PART 4/7
local function pauseGyros()
table.clear(pausedGyros)
local found = {}
local character = localPlayer.Character
if not character then
return found
end
for _, object in ipairs(character:GetDescendants()) do
local property, value
if object:IsA("BodyGyro") then
property, value = "MaxTorque", Vector3.zero
elseif object:IsA("AlignOrientation") then
property, value = "Enabled", false
end
if property then
table.insert(found, object.Name .. ":" .. object.ClassName)
if CONFIG.KILL_GYROS then
local ok, old = pcall(function()
return object[property]
end)
if ok then
table.insert(pausedGyros, { object = object, property = property, old = old })
pcall(function()
object[property] = value
end)
end
end
end
end
return found
end
local function restoreGyros()
for _, entry in ipairs(pausedGyros) do
pcall(function()
entry.object[entry.property] = entry.old
end)
end
table.clear(pausedGyros)
end
local function facingDrift(root)
if not heldLook then
return 0
end
local look = flat(root.CFrame.LookVector)
if look.Magnitude < 0.01 then
return 0
end
return math.acos(math.clamp(look.Unit:Dot(heldLook), -1, 1))
end
local function getMouseLockController()
local ok, controller = pcall(function()
local scripts = localPlayer:FindFirstChild("PlayerScripts")
local module = scripts and scripts:FindFirstChild("PlayerModule")
if not module then
return nil
end
return require(module):GetCameras().activeMouseLockController
end)
if ok then
return controller
end
return nil
end
local function unshiftlock()
local controller = getMouseLockController()
if not (controller and controller.GetIsMouseLocked and controller.OnMouseLockToggled) then
return "unknown"
end
local ok, locked = pcall(controller.GetIsMouseLocked, controller)
if not ok then
return "unknown"
end
if locked then
pcall(controller.OnMouseLockToggled, controller)
shiftlockCtl = controller
return "toggled"
end
return "off"
end
local function relockShiftlock()
local controller = shiftlockCtl
shiftlockCtl = nil
if not controller then
return
end
local ok, locked = pcall(controller.GetIsMouseLocked, controller)
if ok and not locked then
pcall(controller.OnMouseLockToggled, controller)
end
end
local function startSteering(root, enemyRoot, sinceDash)
aiming = true
overwrites.render, overwrites.stepped, overwrites.heartbeat = 0, 0, 0
local humanoidNow = getHumanoid()
if humanoidNow then
savedAutoRotate = humanoidNow.AutoRotate
end
local rotationBefore = nil
if GameSettings then
pcall(function()
rotationBefore = GameSettings.RotationType
end)
end
local mode = "unknown"
if CONFIG.UNSHIFTLOCK then
mode = unshiftlock()
end
forceFacing = CONFIG.SHIFTLOCK_FIX and mode ~= "toggled"
if forceFacing then
savedRotation = rotationBefore
end
local gyros = CONFIG.SHIFTLOCK_FIX and pauseGyros() or {}
log("aim start: shiftlock=%s forcedFacing=%s rotationType=%s autoRotate=%s mouseBehavior=%s turn-objects=[%s]",
mode, tostring(forceFacing), tostring(rotationBefore), tostring(savedAutoRotate),
tostring(UserInputService and UserInputService.MouseBehavior), table.concat(gyros, ", "))
if CONFIG.DISABLE_AUTOROTATE or CONFIG.SHIFTLOCK_FIX then
if humanoidNow then
humanoidNow.AutoRotate = false
end
end
local offset = flat(root.Position - enemyRoot.Position)
local look = flat(root.CFrame.LookVector)
local outward
if offset.Magnitude > 0.5 then
outward = offset.Unit
elseif look.Magnitude > 0.01 then
outward = -look.Unit
else
outward = Vector3.new(0, 0, -1)
end
ovalU = outward
ovalV = Vector3.new(-outward.Z, 0, outward.X) * CONFIG.OVAL_DIRECTION
ovalPhi = 0
local speed = flat(root.AssemblyLinearVelocity).Magnitude
local remaining = dashLength() - sinceDash
if CONFIG.AIM_DURATION > 0 then
remaining = math.min(remaining, CONFIG.AIM_DURATION)
end
aimStart = os.clock()
heldLook = nil
local length = CONFIG.OVAL_LENGTH
if length <= 0 then
if speed >= MIN_MEASURE_SPEED and remaining > 0 then
local travel = speed * remaining * CONFIG.OVAL_FILL
ovalA = travel / perimeterPerA(CONFIG.OVAL_ASPECT)
else
ovalA = CONFIG.OVAL_FALLBACK_LENGTH / 2
end
else
ovalA = length / 2
end
ovalB = ovalA * CONFIG.OVAL_ASPECT
setStats(("Speed %.0f studs/s | reach %.1f | width %.1f | dash left %.2fs"):format(speed, ovalA * 2, ovalB, remaining))
log("oval: reach=%.1f studs, width=%.1f studs, speed=%.1f, dash time left=%.2f", ovalA * 2, ovalB, speed, remaining)
end
local function releaseSteering()
if not aiming then
return
end
aiming = false
heldLook = nil
forceFacing = false
relockShiftlock()
if savedRotation and GameSettings then
pcall(function()
GameSettings.RotationType = savedRotation
end)
end
savedRotation = nil
restoreGyros()
log("aim end: facing was overwritten by something else in render=%d stepped=%d heartbeat=%d frames",
overwrites.render, overwrites.stepped, overwrites.heartbeat)
if CONFIG.DISABLE_AUTOROTATE or CONFIG.SHIFTLOCK_FIX then
local humanoid = getHumanoid()
if humanoid then
humanoid.AutoRotate = savedAutoRotate
end
end
end
local function steer(root, enemyRoot, dt, progress)
if not (dt > 0) then
return
end
local position = root.Position
if facingDrift(root) > math.rad(3) then
overwrites.heartbeat = overwrites.heartbeat + 1
end
local here = flat(position)
local enemyFlat = flat(enemyRoot.Position)
local bestPhi, bestDistance = ovalPhi, math.huge
for i = 0, PHI_STEPS do
local phi = ovalPhi + PHI_WINDOW * i / PHI_STEPS
if phi > TWO_PI then
break
end
local distance = (ovalPoint(enemyFlat, ovalU, ovalV, ovalA, ovalB, phi) - here).Magnitude
if distance < bestDistance then
bestPhi, bestDistance = phi, distance
end
end
ovalPhi = bestPhi
local aheadPhi = math.min(ovalPhi + CONFIG.LOOKAHEAD / math.max(CONFIG.ACCURACY, 0.05), TWO_PI)
local toOval = ovalPoint(enemyFlat, ovalU, ovalV, ovalA, ovalB, aheadPhi) - here
local toEnemy = enemyFlat - here
local blend = smoothstep((progress - CONFIG.RETURN_FROM) / CONFIG.RETURN_RAMP)
local desired = Vector3.zero
if toOval.Magnitude > 0.05 then
desired = desired + toOval.Unit * (1 - blend)
end
if toEnemy.Magnitude > 0.05 then
desired = desired + toEnemy.Unit * blend
end
if desired.Magnitude < 0.01 then
return
end
local look = flat(root.CFrame.LookVector)
if look.Magnitude < 0.01 then
look = desired
end
local newLook = turnToward(look.Unit, desired.Unit, math.rad(CONFIG.MAX_TURN_DEG) * dt)
heldLook = newLook
root.CFrame = CFrame.lookAt(position, position + newLook)
end
local RENDER_NAME = "LoopDashV2Facing"
local function applyHeldFacing(phase)
if not (aiming and heldLook and forceFacing) then
return
end
if GameSettings then
pcall(function()
GameSettings.RotationType = Enum.RotationType.MovementOnly
end)
end
local root = getRoot(localPlayer.Character)
if not root then
return
end
if facingDrift(root) > math.rad(3) then
overwrites[phase] = overwrites[phase] + 1
end
local position = root.Position
root.CFrame = CFrame.lookAt(position, position + heldLook)
end
--PART 5/7
local function guiCenter(target)
local inset = Vector2.zero
if GuiService then
inset = GuiService:GetGuiInset()
local screenGui = target:FindFirstAncestorWhichIsA("ScreenGui")
if screenGui and screenGui.IgnoreGuiInset then
inset = Vector2.zero
end
end
return target.AbsolutePosition + target.AbsoluteSize / 2 + inset
end
local function tapByTouch(target)
if not VirtualInputManager then
return false
end
local p = guiCenter(target)
touchId = touchId + 1
local id = touchId
local ok = pcall(function()
VirtualInputManager:SendTouchEvent(id, Enum.UserInputState.Begin.Value, p.X, p.Y)
end)
if not ok then
return false
end
task.delay(CONFIG.TAP_HOLD, function()
pcall(function()
VirtualInputManager:SendTouchEvent(id, Enum.UserInputState.End.Value, p.X, p.Y)
end)
end)
return true
end
local function tapByFire(target)
if not firesignal or not target:IsA("GuiButton") then
return false
end
for _, signalName in ipairs({ "MouseButton1Down", "MouseButton1Click", "MouseButton1Up", "Activated" }) do
pcall(function()
firesignal(target[signalName])
end)
end
return true
end
local function tapTarget(target, label)
if not target or not target:IsDescendantOf(game) then
return false, "The M1 button is gone. Pick it again in Config."
end
local touchOk = tapByTouch(target)
local fireOk = tapByFire(target)
log("tap %s: touch=%s fire=%s", label or "?", tostring(touchOk), tostring(fireOk))
if touchOk or fireOk then
return true
end
return false, "This executor cannot tap buttons (no touch input, no firesignal)."
end
local function phaseText()
if picking then
return "Picking M1 button", THEME.warn
end
if not enabled then
return "Off", THEME.sub
end
if state == "idle" then
return "Waiting for uppercut", THEME.text
end
if state == "pending" then
return "Uppercut seen, dash queued", THEME.warn
end
if aiming then
return "Dashing, steering", THEME.accent
end
return "Dashing", THEME.accent
end
local function refreshLive()
if phaseLabel then
local text, color = phaseText()
phaseLabel.Text = text
phaseLabel.TextColor3 = color
end
if targetLabel then
targetLabel.Text = (targetModel and targetModel.Parent) and targetModel.Name or "-"
end
if dashLabel then
local left = dashCooldownLeft(os.clock())
dashLabel.Text = left > 0 and ("Cooldown %.1fs"):format(left) or "Ready"
dashLabel.TextColor3 = left > 0 and THEME.warn or THEME.on
end
end
local function render()
local color = enabled and THEME.on or THEME.off
if picking then
color = THEME.warn
end
if toggleButton then
toggleButton.Text = enabled and "ON" or "OFF"
toggleButton.BackgroundColor3 = color
end
if statusDot then
statusDot.BackgroundColor3 = color
end
if pillStroke then
pillStroke.Color = color
end
for _, refresh in ipairs(refreshers) do
refresh()
end
refreshLive()
end
local function failCombo(text)
state = "idle"
targetModel = nil
dashTrack = nil
releaseSteering()
cancelJump()
setStatus(text)
end
local function setEnabled(value)
enabled = value
failCombo(value and "Armed. Do your mini uppercut." or "Stopped.")
render()
end
local function onToggle()
setEnabled(not enabled)
playSound(enabled and "on" or "off")
end
local function insideUi(position)
for _, object in ipairs({ window, pill }) do
if object and object.Visible then
local p, s = object.AbsolutePosition, object.AbsoluteSize
if position.X >= p.X and position.X <= p.X + s.X and position.Y >= p.Y and position.Y <= p.Y + s.Y then
return true
end
end
end
return false
end
local function pickM1At(position)
local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
if not playerGui then
setStatus("No PlayerGui found.")
return
end
local ok, objects = pcall(function()
return playerGui:GetGuiObjectsAtPosition(position.X, position.Y)
end)
if not ok or #objects == 0 then
setStatus("Nothing under that tap. Tap your M1 button again.")
return
end
local chosen = nil
for _, object in ipairs(objects) do
if not (gui and object:IsDescendantOf(gui)) then
if object:IsA("GuiButton") then
chosen = object
break
end
chosen = chosen or object
end
end
if not chosen then
return
end
log("picked m1: %s", chosen:GetFullName())
m1Target = chosen
picking = false
setStatus("M1 button set: " .. chosen.Name)
render()
end
local function findTarget(root)
local best, bestDistance = nil, CONFIG.MAX_TARGET_DISTANCE
for _, descendant in ipairs(workspace:GetDescendants()) do
if descendant:IsA("Humanoid") and descendant.Health > 0 then
local model = descendant.Parent
if model and model ~= localPlayer.Character then
local otherRoot = getRoot(model)
if otherRoot then
local distance = (otherRoot.Position - root.Position).Magnitude
if distance < bestDistance then
best, bestDistance = model, distance
end
end
end
end
end
return best
end
local function enterPending()
local root = getRoot(localPlayer.Character)
if not root then
return
end
local cooldownLeft = dashCooldownLeft(os.clock() + CONFIG.DASH_DELAY)
if cooldownLeft > 0 then
setStatus(("Uppercut seen, but dash is on cooldown (%.1fs left). Skipped."):format(cooldownLeft))
return
end
local model = findTarget(root)
if not model then
setStatus("Uppercut seen, but no enemy within " .. CONFIG.MAX_TARGET_DISTANCE .. " studs.")
return
end
targetModel = model
state = "pending"
detectTime = os.clock()
setStatus("Uppercut seen. Target: " .. model.Name .. ". Dash in " .. CONFIG.DASH_DELAY .. "s.")
end
local function onTrack(track)
local animation = track.Animation
local rawId = animation and animation.AnimationId
local id = rawId and rawId:match("%d+")
if not id then
return
end
if DASH_IDS[id] then
lastDashSeen = os.clock()
end
if not enabled then
return
end
if state == "idle" and UPPERCUT_IDS[id] then
enterPending()
elseif state == "dash" and DASH_IDS[id] and not dashTrack then
dashTrack = track
local latency = os.clock() - dashAt
log("dash animation seen %.2fs after firing, length %.2f", latency, track.Length)
if CONFIG.WAIT_FOR_DASH then
setStatus(("Dash started after %.2fs. Steering in %.2fs."):format(latency, math.max(0, CONFIG.STEER_DELAY - latency)))
scheduleJump(math.max(0, CONFIG.JUMP_DELAY - latency))
end
end
end
local function hookCharacter(character)
aiming = false
local humanoid = character:WaitForChild("Humanoid", 10)
if not humanoid then
return
end
local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 5)
if not animator then
setStatus("No Animator found on your character.")
return
end
table.insert(connections, animator.AnimationPlayed:Connect(onTrack))
end
local function finishHit(reason)
local message = "Dash done (" .. reason .. "). Waiting for the next uppercut."
if CONFIG.AUTO_M1 then
if m1Target then
local ok, err = tapTarget(m1Target, "m1")
message = ok and ("Hit sent (" .. reason .. "). Waiting for the next uppercut.") or (err or message)
else
message = "Auto M1 is on but no M1 button is picked. Open Config and press Pick."
end
end
local sinceDash = os.clock() - dashAt
if CONFIG.JUMP_POWER > 0 and not jumped then
log("dash finished %.2fs after firing, before the %.2fs jump delay; jump still runs on its own timer", sinceDash, CONFIG.JUMP_DELAY)
end
state = "idle"
targetModel = nil
dashTrack = nil
setStatus(message)
task.delay(math.max(0, -CONFIG.SHIFTLOCK_BACK), releaseSteering)
end
local function stepCombo(dt)
local now = os.clock()
local root = getRoot(localPlayer.Character)
local enemyRoot = getRoot(targetModel)
local enemyHumanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
if not root or not enemyRoot or not enemyHumanoid or enemyHumanoid.Health <= 0 then
return failCombo("Target lost. Waiting for the next uppercut.")
end
if state == "pending" then
if now - detectTime >= CONFIG.DASH_DELAY then
state = "dash"
dashAt = now
dashTrack = nil
lastDebug = 0
aimStopped = false
jumped = false
local fired = fireDash()
if not fired then
return failCombo("Communicate remote not found, no dash fired.")
end
if CONFIG.WAIT_FOR_DASH then
setStatus("Dash fired. Waiting for it to start.")
else
setStatus("Dash fired. Steering in " .. CONFIG.STEER_DELAY .. "s.")
scheduleJump(CONFIG.JUMP_DELAY)
end
end
return
end
local sinceDash = now - dashAt
if CONFIG.WAIT_FOR_DASH and not dashTrack then
if sinceDash >= CONFIG.DASH_CONFIRM then
log("dash not seen within %.2fs of firing; aborting with no steer, jump or M1", CONFIG.DASH_CONFIRM)
return failCombo(("Dash did not start within %.2fs (on cooldown?). Nothing else fired."):format(CONFIG.DASH_CONFIRM))
end
return
end
local progress = dashProgress(sinceDash)
if sinceDash >= CONFIG.STEER_DELAY and not aimStopped then
if not aiming then
startSteering(root, enemyRoot, sinceDash)
setStatus("Steering on: oval macro.")
end
local aimProgress = progress
if CONFIG.AIM_DURATION > 0 then
aimProgress = math.clamp((now - aimStart) / CONFIG.AIM_DURATION, 0, 1)
end
steer(root, enemyRoot, dt, aimProgress)
if CONFIG.AIM_DURATION > 0 and now - aimStart >= CONFIG.AIM_DURATION then
aimStopped = true
setStatus("Aim time over. Facing held until the dash ends.")
end
end
if aiming and (CONFIG.DISABLE_AUTOROTATE or CONFIG.SHIFTLOCK_FIX) then
local humanoid = getHumanoid()
if humanoid and humanoid.AutoRotate then
humanoid.AutoRotate = false
end
end
if CONFIG.ABOVE_STOP and aiming and ovalPhi >= ABOVE_MIN_PHI then
local delta = enemyRoot.Position - root.Position
if delta.Y >= CONFIG.ABOVE_HEIGHT and flat(delta).Magnitude <= CONFIG.ABOVE_RADIUS then
aimStopped = true
releaseSteering()
setStatus("Enemy is above you. Aim off.")
end
end
if aiming and CONFIG.SHIFTLOCK_BACK > 0 then
local left = dashLength() - sinceDash
if dashTrack then
left = dashTrack.Length - dashTrack.TimePosition
end
if left <= CONFIG.HIT_LEAD + CONFIG.SHIFTLOCK_BACK then
aimStopped = true
releaseSteering()
end
end
if now - lastDebug >= CONFIG.DEBUG_INTERVAL then
lastDebug = now
local velocity = flat(root.AssemblyLinearVelocity)
local look = flat(root.CFrame.LookVector)
local headingOffset = -1
if velocity.Magnitude > 0.5 and look.Magnitude > 0.01 then
headingOffset = math.deg(math.acos(math.clamp(velocity.Unit:Dot(look.Unit), -1, 1)))
end
local toEnemy = flat(enemyRoot.Position - root.Position)
log("dash t=%.2f p=%.2f steer=%s phi=%.2f speed=%.1f vy=%.1f headingVsFacing=%.0f deg flatDistToEnemy=%.1f",
sinceDash, progress, tostring(aiming), ovalPhi, velocity.Magnitude, root.AssemblyLinearVelocity.Y, headingOffset, toEnemy.Magnitude)
end
if dashTrack then
if not dashTrack.IsPlaying then
finishHit("dash ended")
elseif dashTrack.Length - dashTrack.TimePosition <= CONFIG.HIT_LEAD then
finishHit("dash ending")
end
elseif sinceDash >= CONFIG.FALLBACK_DASH_TIME then
finishHit("dash animation never seen, timer")
end
end
--PART 6/7
local function make(className, props, parent)
local instance = Instance.new(className)
for key, value in pairs(props) do
instance[key] = value
end
instance.Parent = parent
return instance
end
local function round(instance, radius)
make("UICorner", { CornerRadius = UDim.new(0, radius) }, instance)
end
local function outline(instance, color, transparency)
return make("UIStroke", {
Color = color or THEME.stroke,
Thickness = 1,
Transparency = transparency or 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, instance)
end
local function gradient(instance)
return make("UIGradient", {
Color = ColorSequence.new(THEME.accent, THEME.accent2),
}, instance)
end
local function tween(object, props, duration, style, direction)
if not TweenService then
pcall(function()
for key, value in pairs(props) do
object[key] = value
end
end)
return nil
end
local ok, created = pcall(function()
local info = TweenInfo.new(duration or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
local t = TweenService:Create(object, info, props)
t:Play()
return t
end)
return ok and created or nil
end
local function pulse(object)
local scale = object:FindFirstChildOfClass("UIScale") or make("UIScale", { Scale = 1 }, object)
scale.Scale = 0.93
tween(scale, { Scale = 1 }, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end
local function isPointerBegin(input)
return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end
local function isSamePointer(startInput, input)
if startInput.UserInputType == Enum.UserInputType.Touch then
return input == startInput
end
return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1
end
local function makeDraggable(handle, target, onTap)
local dragInput, moved, dragStart, startPos = nil, false, Vector3.zero, target.Position
handle.InputBegan:Connect(function(input)
if isPointerBegin(input) then
dragInput, moved = input, false
dragStart = input.Position
startPos = target.Position
end
end)
table.insert(connections, UserInputService.InputChanged:Connect(function(input)
if dragInput and isSamePointer(dragInput, input) then
local delta = input.Position - dragStart
if delta.Magnitude > 6 then
moved = true
end
if moved then
target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
end
end))
table.insert(connections, UserInputService.InputEnded:Connect(function(input)
if dragInput and isPointerBegin(input) and isSamePointer(dragInput, input) then
dragInput = nil
if not moved and onTap then
onTap()
end
end
end))
end
local function makeLabel(parent, props)
local base = {
BackgroundTransparency = 1,
TextColor3 = THEME.text,
Font = Enum.Font.Gotham,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
}
for key, value in pairs(props) do
base[key] = value
end
return make("TextLabel", base, parent)
end
local layoutCounter = 0
local function nextOrder()
layoutCounter = layoutCounter + 1
return layoutCounter
end
local function makeCard(parent, height)
local card = make("Frame", {
Size = UDim2.new(1, 0, 0, height),
BackgroundColor3 = THEME.card,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
}, parent)
round(card, 10)
outline(card)
return card
end
local function addSection(parent, text)
local holder = make("Frame", {
Size = UDim2.new(1, 0, 0, 26),
BackgroundTransparency = 1,
LayoutOrder = nextOrder(),
}, parent)
local bar = make("Frame", {
Size = UDim2.fromOffset(3, 12),
Position = UDim2.fromOffset(2, 10),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
}, holder)
round(bar, 2)
gradient(bar)
makeLabel(holder, {
Size = UDim2.new(1, -14, 0, 14),
Position = UDim2.fromOffset(12, 9),
Text = string.upper(text),
TextColor3 = THEME.sub,
Font = Enum.Font.GothamBold,
TextSize = 11,
})
end
local function addRowText(card, spec, rightSpace)
makeLabel(card, {
Size = UDim2.new(1, -(rightSpace + 12), 0, 16),
Position = UDim2.fromOffset(12, 9),
Text = spec.label,
Font = Enum.Font.GothamMedium,
TextTruncate = Enum.TextTruncate.AtEnd,
})
return makeLabel(card, {
Size = UDim2.new(1, -(rightSpace + 12), 0, 26),
Position = UDim2.fromOffset(12, 26),
Text = spec.desc or "",
TextColor3 = THEME.sub,
TextSize = 11,
TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top,
})
end
local function addNumberRow(list, spec)
local card = makeCard(list, 80)
addRowText(card, spec, 92)
local box = make("TextBox", {
Size = UDim2.fromOffset(72, 28),
Position = UDim2.new(1, -84, 0, 10),
BackgroundColor3 = THEME.field,
TextColor3 = THEME.text,
Font = Enum.Font.GothamBold,
TextSize = 13,
ClearTextOnFocus = false,
Text = "",
}, card)
round(box, 8)
outline(box)
local hit = make("TextButton", {
Size = UDim2.new(1, -28, 0, 24),
Position = UDim2.fromOffset(14, 50),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
}, card)
local bar = make("Frame", {
Size = UDim2.new(1, 0, 0, 6),
Position = UDim2.new(0, 0, 0.5, -3),
BackgroundColor3 = THEME.track,
BorderSizePixel = 0,
}, hit)
round(bar, 3)
local fill = make("Frame", {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
}, bar)
round(fill, 3)
gradient(fill)
local knob = make("Frame", {
Size = UDim2.fromOffset(16, 16),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0, 0.5),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 2,
}, hit)
round(knob, 8)
outline(knob, THEME.accent, 0)
local function show()
local value = CONFIG[spec.key]
box.Text = string.format("%." .. spec.dec .. "f", value)
local alpha = math.clamp((value - spec.min) / (spec.max - spec.min), 0, 1)
fill.Size = UDim2.fromScale(alpha, 1)
knob.Position = UDim2.fromScale(alpha, 0.5)
end
local function apply(value)
CONFIG[spec.key] = snap(value, spec)
show()
scheduleSave()
end
local function applyFromX(x)
local width = math.max(hit.AbsoluteSize.X, 1)
local alpha = math.clamp((x - hit.AbsolutePosition.X) / width, 0, 1)
local raw = spec.min + alpha * (spec.max - spec.min)
raw = spec.min + math.floor((raw - spec.min) / spec.step + 0.5) * spec.step
apply(raw)
end
local slideInput = nil
hit.InputBegan:Connect(function(input)
if isPointerBegin(input) then
slideInput = input
list.ScrollingEnabled = false
applyFromX(input.Position.X)
end
end)
table.insert(connections, UserInputService.InputChanged:Connect(function(input)
if slideInput and isSamePointer(slideInput, input) then
applyFromX(input.Position.X)
end
end))
table.insert(connections, UserInputService.InputEnded:Connect(function(input)
if slideInput and isPointerBegin(input) and isSamePointer(slideInput, input) then
slideInput = nil
list.ScrollingEnabled = true
end
end))
box.FocusLost:Connect(function()
local typed = tonumber(box.Text)
if typed and typed == typed then
apply(typed)
else
show()
end
end)
show()
table.insert(refreshers, show)
end
local function addSwitchRow(list, spec)
local card = makeCard(list, 60)
addRowText(card, spec, 64)
local track = make("TextButton", {
Size = UDim2.fromOffset(46, 26),
Position = UDim2.new(1, -58, 0.5, -13),
BackgroundColor3 = THEME.track,
Text = "",
AutoButtonColor = false,
}, card)
round(track, 13)
local knob = make("Frame", {
Size = UDim2.fromOffset(20, 20),
Position = UDim2.fromOffset(3, 3),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
}, track)
round(knob, 10)
local function paint()
local on = CONFIG[spec.key]
tween(track, { BackgroundColor3 = on and THEME.accent or THEME.track })
tween(knob, { Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) })
end
track.Activated:Connect(function()
playSound("click")
CONFIG[spec.key] = not CONFIG[spec.key]
paint()
scheduleSave()
end)
paint()
table.insert(refreshers, paint)
end
local function addSideRow(list, spec)
local card = makeCard(list, 60)
addRowText(card, spec, 112)
local buttons = {}
for index, side in ipairs({ { text = "A", value = 1 }, { text = "B", value = -1 } }) do
local button = make("TextButton", {
Size = UDim2.fromOffset(46, 30),
Position = UDim2.new(1, -108 + (index - 1) * 50, 0.5, -15),
BackgroundColor3 = THEME.field,
Text = side.text,
TextColor3 = THEME.text,
Font = Enum.Font.GothamBold,
TextSize = 14,
AutoButtonColor = false,
}, card)
round(button, 8)
outline(button)
button.Activated:Connect(function()
playSound("click")
CONFIG[spec.key] = side.value
for _, refresh in ipairs(buttons) do
refresh()
end
scheduleSave()
end)
table.insert(buttons, function()
local active = CONFIG[spec.key] == side.value
tween(button, { BackgroundColor3 = active and THEME.accent or THEME.field })
end)
end
local function paint()
for _, refresh in ipairs(buttons) do
refresh()
end
end
paint()
table.insert(refreshers, paint)
end
local function addM1Row(list, spec)
local card = makeCard(list, 60)
local descLabel = addRowText(card, spec, 100)
local button = make("TextButton", {
Size = UDim2.fromOffset(84, 30),
Position = UDim2.new(1, -96, 0.5, -15),
BackgroundColor3 = THEME.field,
Text = "Pick",
TextColor3 = THEME.text,
Font = Enum.Font.GothamBold,
TextSize = 13,
AutoButtonColor = true,
}, card)
round(button, 8)
outline(button)
local function paint()
button.Text = picking and "Cancel" or "Pick"
button.BackgroundColor3 = picking and THEME.warn or THEME.field
button.TextColor3 = picking and Color3.fromRGB(20, 20, 20) or THEME.text
if picking then
descLabel.Text = "Tap your M1 button now"
elseif m1Target and m1Target:IsDescendantOf(game) then
descLabel.Text = "Set: " .. m1Target.Name
else
descLabel.Text = spec.desc
end
end
button.Activated:Connect(function()
playSound("click")
picking = not picking
setStatus(picking and "Tap your on-screen M1 button now." or "Pick cancelled.")
render()
end)
paint()
table.insert(refreshers, paint)
end
local function makeScrollList(page, padding)
local list = make("ScrollingFrame", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = THEME.track,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, page)
make("UIListLayout", { Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder }, list)
make("UIPadding", {
PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14),
PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 12),
}, list)
return list
end
local function buildConfigPage(page)
local list = makeScrollList(page, 8)
for _, spec in ipairs(SCHEMA) do
if spec.section then
addSection(list, spec.section)
elseif spec.kind == "bool" then
addSwitchRow(list, spec)
elseif spec.kind == "side" then
addSideRow(list, spec)
elseif spec.kind == "m1" then
addM1Row(list, spec)
else
addNumberRow(list, spec)
end
end
local reset = make("TextButton", {
Size = UDim2.new(1, 0, 0, 40),
BackgroundColor3 = THEME.field,
Text = "Reset all to defaults",
TextColor3 = THEME.off,
Font = Enum.Font.GothamBold,
TextSize = 13,
LayoutOrder = nextOrder(),
}, list)
round(reset, 10)
outline(reset)
local armedUntil = 0
reset.Activated:Connect(function()
playSound("click")
pulse(reset)
local now = os.clock()
if now > armedUntil then
armedUntil = now + 2.5
reset.Text = "Tap again to confirm"
task.delay(2.5, function()
if os.clock() >= armedUntil then
reset.Text = "Reset all to defaults"
end
end)
return
end
armedUntil = 0
reset.Text = "Reset all to defaults"
for key, value in pairs(DEFAULTS) do
CONFIG[key] = value
end
render()
scheduleSave()
setStatus("Config reset to defaults.")
end)
makeLabel(list, {
Size = UDim2.new(1, 0, 0, 30),
Text = canSave and "Changes apply instantly and are saved to " .. CONFIG_FILE .. "."
or "Changes apply instantly. This executor cannot save files, so they reset on re-run.",
TextColor3 = THEME.sub,
TextSize = 11,
TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top,
LayoutOrder = nextOrder(),
})
end
local function addInfoRow(card, y, name)
makeLabel(card, {
Size = UDim2.new(0, 80, 0, 16), Position = UDim2.fromOffset(12, y),
Text = name, TextColor3 = THEME.sub, TextSize = 12,
})
return makeLabel(card, {
Size = UDim2.new(1, -104, 0, 16), Position = UDim2.fromOffset(92, y),
Text = "-", Font = Enum.Font.GothamMedium, TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
})
end
local function buildMainPage(page)
local list = makeScrollList(page, 10)
toggleButton = make("TextButton", {
Size = UDim2.new(1, 0, 0, 56),
BackgroundColor3 = THEME.off,
Text = "OFF",
TextColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamBold,
TextSize = 22,
AutoButtonColor = true,
LayoutOrder = nextOrder(),
}, list)
round(toggleButton, 12)
toggleButton.Activated:Connect(function()
onToggle()
pulse(toggleButton)
end)
local statusCard = makeCard(list, 96)
makeLabel(statusCard, {
Size = UDim2.new(1, -24, 0, 14), Position = UDim2.fromOffset(12, 10),
Text = "STATUS", TextColor3 = THEME.sub, Font = Enum.Font.GothamBold, TextSize = 10,
})
statusLabel = makeLabel(statusCard, {
Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 26),
Text = "Loaded. Press ON, then do your mini uppercut.", TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.GothamMedium,
})
statsLabel = makeLabel(statusCard, {
Size = UDim2.new(1, -24, 0, 28), Position = UDim2.fromOffset(12, 62),
Text = "No dash yet.", TextColor3 = THEME.sub, TextSize = 11, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top,
})
local infoCard = makeCard(list, 116)
phaseLabel = addInfoRow(infoCard, 12, "Phase")
dashLabel = addInfoRow(infoCard, 38, "Dash")
targetLabel = addInfoRow(infoCard, 64, "Target")
jumpLabel = addInfoRow(infoCard, 90, "Last jump")
makeLabel(list, {
Size = UDim2.new(1, 0, 0, 28),
Text = "Drag the header to move. Right Ctrl hides the window on keyboard.",
TextColor3 = THEME.sub, TextSize = 11, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nextOrder(),
})
end
--PART 7/7
local function parentScreenGui(screenGui)
local candidates = {
function() return gethui and gethui() end,
function() return game:GetService("CoreGui") end,
function() return localPlayer:FindFirstChildOfClass("PlayerGui") end,
}
for _, getParent in ipairs(candidates) do
local okGet, parent = pcall(getParent)
if okGet and parent then
local okSet = pcall(function()
screenGui.Parent = parent
end)
if okSet and screenGui.Parent then
return true
end
end
end
return false
end
local hideToken = 0
local function openWindow(position)
if not window then
return
end
hideToken = hideToken + 1
if position then
window.Position = position
end
if pill then
pill.Visible = false
end
window.Visible = true
if windowScale then
windowScale.Scale = 0.82
tween(windowScale, { Scale = 1 }, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end
playSound("open")
end
local function hideWindow(showPill)
if not (window and window.Visible) then
return
end
hideToken = hideToken + 1
local token = hideToken
playSound("close")
if windowScale then
tween(windowScale, { Scale = 0.82 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end
task.delay(0.14, function()
if token ~= hideToken or not window then
return
end
window.Visible = false
if windowScale then
windowScale.Scale = 1
end
if showPill and pill then
pill.Position = window.Position
pill.Visible = true
if pillScale then
pillScale.Scale = 0
tween(pillScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end
end
end)
end
local function playIntro(onDone)
local BLACK = Color3.fromRGB(8, 8, 8)
local WHITE = Color3.fromRGB(245, 245, 245)
local GREY = Color3.fromRGB(150, 150, 150)
local screen = Instance.new("ScreenGui")
screen.Name = "LoopDashV2Intro"
screen.ResetOnSpawn = false
screen.DisplayOrder = 1000
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not parentScreenGui(screen) then
onDone()
return
end
introGui = screen
local overlay = make("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1, BorderSizePixel = 0,
}, screen)
local isGroup, card = pcall(Instance.new, "CanvasGroup")
if not isGroup then
card = Instance.new("Frame")
end
card.Size = UDim2.fromOffset(340, 244)
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.BackgroundColor3 = BLACK
card.BorderSizePixel = 0
if isGroup then
card.GroupTransparency = 1
end
card.Parent = screen
round(card, 16)
outline(card, WHITE, 0.75)
local cardScale = make("UIScale", { Scale = 0.8 }, card)
local ring = make("Frame", {
Size = UDim2.fromOffset(52, 30), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0, 36), BackgroundTransparency = 1,
}, card)
round(ring, 15)
make("UIStroke", { Color = WHITE, Thickness = 2, Transparency = 0.25 }, ring)
local dot = make("Frame", {
Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0,
}, ring)
round(dot, 4)
local title = makeLabel(card, {
Size = UDim2.new(1, -32, 0, 34), Position = UDim2.fromOffset(16, 60),
Text = SCRIPT_NAME, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 30,
TextXAlignment = Enum.TextXAlignment.Center, MaxVisibleGraphemes = 0,
})
local bar = make("Frame", {
Size = UDim2.fromOffset(0, 2), AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 98), BackgroundColor3 = WHITE, BorderSizePixel = 0,
}, card)
local credit = makeLabel(card, {
Size = UDim2.new(1, -32, 0, 18), Position = UDim2.fromOffset(16, 126),
Text = INTRO.CREDIT, TextColor3 = GREY, Font = Enum.Font.GothamMedium, TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1,
})
local linkBox = make("TextBox", {
Size = UDim2.new(1, -120, 0, 34), Position = UDim2.fromOffset(16, 152),
BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 1,
TextColor3 = WHITE, TextTransparency = 1, Font = Enum.Font.Code, TextSize = 12,
Text = INTRO.DISCORD_URL, TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false, TextEditable = false,
}, card)
round(linkBox, 8)
local linkStroke = outline(linkBox, WHITE, 1)
make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6) }, linkBox)
local copyButton = make("TextButton", {
Size = UDim2.fromOffset(88, 34), Position = UDim2.new(1, -104, 0, 152),
BackgroundColor3 = WHITE, BackgroundTransparency = 1, TextColor3 = BLACK, TextTransparency = 1,
Text = "Copy", Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = true,
}, card)
round(copyButton, 8)
local continueButton = make("TextButton", {
Size = UDim2.new(1, -32, 0, 34), Position = UDim2.fromOffset(16, 194),
BackgroundColor3 = BLACK, TextColor3 = WHITE, TextTransparency = 1,
Text = "Continue", Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = true,
}, card)
round(continueButton, 8)
local continueStroke = outline(continueButton, WHITE, 1)
local countdown = make("Frame", {
Size = UDim2.new(1, -32, 0, 2), Position = UDim2.new(0, 16, 1, -10),
BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0,
}, card)
local orbitStart = os.clock()
local orbit = RunService.RenderStepped:Connect(function()
local t = (os.clock() - orbitStart) * 3.2
dot.Position = UDim2.new(0.5, math.cos(t) * 25, 0.5, math.sin(t) * 14)
end)
table.insert(connections, orbit)
local finished, interacted = false, false
local function alive()
return not finished and screen.Parent ~= nil
end
local function finish()
if finished then
return
end
finished = true
playSound("click")
tween(cardScale, { Scale = 0.9 }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
if isGroup then
tween(card, { GroupTransparency = 1 }, 0.22)
end
tween(overlay, { BackgroundTransparency = 1 }, 0.25)
task.delay(0.26, function()
orbit:Disconnect()
if introGui == screen then
introGui = nil
end
screen:Destroy()
if gui then
onDone()
end
end)
end
local function copyLink()
interacted = true
pulse(copyButton)
local clip = setclipboard or toclipboard
local ok = type(clip) == "function" and (pcall(clip, INTRO.DISCORD_URL))
if ok then
copyButton.Text = "Copied!"
playSound("on")
else
copyButton.Text = "Ctrl+C"
playSound("click")
pcall(function()
linkBox:CaptureFocus()
linkBox.SelectionStart = 1
linkBox.CursorPosition = #INTRO.DISCORD_URL + 1
end)
end
log("discord link copy: %s", ok and "copied to clipboard" or "no clipboard function, link selected in the box")
task.delay(1.6, function()
if copyButton.Parent then
copyButton.Text = "Copy"
end
end)
end
copyButton.Activated:Connect(copyLink)
linkBox.Focused:Connect(function()
interacted = true
end)
continueButton.Activated:Connect(finish)
task.spawn(function()
tween(overlay, { BackgroundTransparency = 0.35 }, 0.35)
tween(cardScale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
if isGroup then
tween(card, { GroupTransparency = 0 }, 0.35)
end
playSound("intro")
task.wait(0.3)
for i = 1, #SCRIPT_NAME do
if not alive() then
return
end
title.MaxVisibleGraphemes = i
task.wait(0.045)
end
title.MaxVisibleGraphemes = -1
tween(bar, { Size = UDim2.fromOffset(140, 2) }, 0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
task.wait(0.15)
tween(credit, { TextTransparency = 0, Position = UDim2.fromOffset(16, 116) }, 0.35)
task.wait(0.15)
tween(linkBox, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.3)
tween(linkStroke, { Transparency = 0.6 }, 0.3)
tween(copyButton, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.3)
task.wait(0.1)
tween(continueButton, { TextTransparency = 0 }, 0.3)
tween(continueStroke, { Transparency = 0.5 }, 0.3)
countdown.BackgroundTransparency = 0.4
local started = os.clock()
while alive() do
if interacted then
tween(countdown, { BackgroundTransparency = 1 }, 0.2)
return
end
local left = 1 - (os.clock() - started) / INTRO.AUTO_CLOSE
if left <= 0 then
finish()
return
end
countdown.Size = UDim2.new(left, -32 * left, 0, 2)
task.wait()
end
end)
end
local function buildUi()
local newGui = Instance.new("ScreenGui")
newGui.Name = "LoopDashV2UI"
newGui.ResetOnSpawn = false
newGui.DisplayOrder = 999
newGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not parentScreenGui(newGui) then
warn(LOG_TAG .. "Could not parent the UI anywhere.")
return nil
end
window = make("Frame", {
Size = UDim2.new(0, 320, 0.85, 0),
Position = UDim2.new(0, 16, 0, 24),
BackgroundColor3 = THEME.window,
BorderSizePixel = 0,
Visible = false,
}, newGui)
round(window, 14)
outline(window)
windowScale = make("UIScale", { Scale = 1 }, window)
make("UISizeConstraint", { MinSize = Vector2.new(280, 260), MaxSize = Vector2.new(320, 460) }, window)
local header = make("Frame", {
Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = THEME.header, BorderSizePixel = 0,
}, window)
round(header, 14)
make("Frame", {
Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14),
BackgroundColor3 = THEME.header, BorderSizePixel = 0,
}, header)
local accentLine = make("Frame", {
Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, 0),
BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, header)
gradient(accentLine)
local dragArea = make("Frame", {
Size = UDim2.new(1, -84, 1, 0), BackgroundTransparency = 1,
}, header)
statusDot = make("Frame", {
Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(16, 20),
BackgroundColor3 = THEME.off, BorderSizePixel = 0,
}, dragArea)
round(statusDot, 5)
makeLabel(dragArea, {
Size = UDim2.new(1, -40, 0, 18), Position = UDim2.fromOffset(34, 8),
Text = SCRIPT_NAME, Font = Enum.Font.GothamBold, TextSize = 16,
})
makeLabel(dragArea, {
Size = UDim2.new(1, -40, 0, 14), Position = UDim2.fromOffset(34, 28),
Text = "TSB oval loop dash", TextColor3 = THEME.sub, TextSize = 11,
})
local minimize = make("TextButton", {
Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -78, 0, 9),
BackgroundColor3 = THEME.field, Text = "-", TextColor3 = THEME.text,
Font = Enum.Font.GothamBold, TextSize = 18,
}, header)
round(minimize, 9)
outline(minimize)
local close = make("TextButton", {
Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -40, 0, 9),
BackgroundColor3 = THEME.field, Text = "X", TextColor3 = THEME.off,
Font = Enum.Font.GothamBold, TextSize = 14,
}, header)
round(close, 9)
outline(close)
local tabBar = make("Frame", {
Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 62),
BackgroundColor3 = THEME.field, BorderSizePixel = 0,
}, window)
round(tabBar, 10)
outline(tabBar)
local pages = make("Frame", {
Size = UDim2.new(1, 0, 1, -106), Position = UDim2.fromOffset(0, 104),
BackgroundTransparency = 1, ClipsDescendants = true,
}, window)
local mainPage = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pages)
local configPage = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
local tabButtons = {}
local function showTab(name)
mainPage.Visible = name == "Main"
configPage.Visible = name == "Config"
for tabName, button in pairs(tabButtons) do
local active = tabName == name
tween(button, { BackgroundColor3 = active and THEME.accent or THEME.field })
button.TextColor3 = active and Color3.new(1, 1, 1) or THEME.sub
end
end
for index, name in ipairs({ "Main", "Config" }) do
local button = make("TextButton", {
Size = UDim2.new(0.5, -6, 1, -8), Position = UDim2.new((index - 1) * 0.5, 4, 0, 4),
BackgroundColor3 = THEME.field, Text = name, TextColor3 = THEME.sub,
Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
}, tabBar)
round(button, 8)
button.Activated:Connect(function()
playSound("click")
showTab(name)
end)
tabButtons[name] = button
end
buildMainPage(mainPage)
buildConfigPage(configPage)
showTab("Main")
pill = make("TextButton", {
Size = UDim2.fromOffset(50, 50), Position = window.Position, BackgroundColor3 = THEME.window,
Text = "LD2", TextColor3 = THEME.text, Font = Enum.Font.GothamBold, TextSize = 13,
AutoButtonColor = false, Visible = false,
}, newGui)
round(pill, 25)
pillStroke = make("UIStroke", {
Color = THEME.off, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, pill)
pillScale = make("UIScale", { Scale = 1 }, pill)
minimize.Activated:Connect(function()
hideWindow(true)
end)
close.Activated:Connect(function()
hideWindow(false)
task.delay(0.16, function()
if destroyAll then
destroyAll()
end
end)
end)
makeDraggable(dragArea, window)
makeDraggable(pill, pill, function()
openWindow(pill.Position)
end)
table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed or input.KeyCode ~= Enum.KeyCode.RightControl or introGui then
return
end
if window.Visible then
hideWindow(false)
else
openWindow(pill.Visible and pill.Position or nil)
end
end))
return newGui
end
local function start()
loadConfig()
gui = buildUi()
render()
setJumpInfo(CONFIG.JUMP_POWER > 0 and "None yet" or "Off (Jump power is 0)", THEME.sub)
if gui then
if CONFIG.SHOW_INTRO then
local okIntro, errIntro = pcall(playIntro, function()
openWindow()
end)
if not okIntro then
warn(LOG_TAG .. "intro failed: " .. tostring(errIntro))
if introGui then
introGui:Destroy()
introGui = nil
end
openWindow()
end
else
openWindow()
end
end
table.insert(connections, UserInputService.InputBegan:Connect(function(input)
if picking and isPointerBegin(input) and not insideUi(input.Position) then
pickM1At(input.Position)
end
end))
pcall(function()
RunService:UnbindFromRenderStep(RENDER_NAME)
RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Last.Value, function()
applyHeldFacing("render")
end)
end)
table.insert(connections, RunService.Stepped:Connect(function()
applyHeldFacing("stepped")
stepBoost("stepped")
end))
local liveTimer = 0
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
stepBoost("heartbeat")
if enabled and state ~= "idle" then
if characterIsAlive() then
stepCombo(dt)
else
failCombo("You died. Waiting for the next uppercut.")
end
end
liveTimer = liveTimer + dt
if liveTimer >= 0.15 then
liveTimer = 0
refreshLive()
end
end))
table.insert(connections, localPlayer.CharacterAdded:Connect(function(character)
task.spawn(hookCharacter, character)
end))
if localPlayer.Character then
task.spawn(hookCharacter, localPlayer.Character)
end
end
destroyAll = function()
enabled = false
picking = false
state = "idle"
pcall(releaseSteering)
pcall(cancelJump)
pcall(function()
RunService:UnbindFromRenderStep(RENDER_NAME)
end)
for _, connection in ipairs(connections) do
pcall(function()
connection:Disconnect()
end)
end
table.clear(connections)
if introGui then
introGui:Destroy()
introGui = nil
end
if gui then
gui:Destroy()
gui = nil
end
for name, sound in pairs(soundCache) do
soundCache[name] = nil
task.delay(1, function()
pcall(function()
sound:Destroy()
end)
end)
end
if env.LoopDashV2 and env.LoopDashV2.Destroy == destroyAll then
env.LoopDashV2 = nil
end
print(LOG_TAG .. "unloaded.")
end
env.LoopDashV2 = { Destroy = destroyAll, Config = CONFIG }
local okStart, errStart = pcall(start)
if not okStart then
warn(LOG_TAG .. "failed to start: " .. tostring(errStart))
end
print(LOG_TAG .. "loaded.")
--END
