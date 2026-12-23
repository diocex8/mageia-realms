--!strict
-- Cámara de combate: Trauma Shake rotacional (trauma² sin drift), FOV Kick dinámico y soporte Shift-Lock.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local UserInputService, Workspace = game:GetService("UserInputService"), game:GetService("Workspace")

local CombatCameraController = {}

local BIND_NAME = "MageiaCombatCamera"
local BASE_FOV, MAX_FOV_KICK, FOV_DECAY = 70, 10, 6.8
local TRAUMA_DECAY, MAX_PITCH_RAD, MAX_ROLL_RAD, MAX_YAW_RAD = 2.6, math.rad(2.2), math.rad(1.6), math.rad(1.8)
local FALLOFF_DIST = 28

local trauma, fovKick, shakeTime, initialized = 0, 0, 0, false
local connections: { RBXScriptConnection } = {}

local function isLobbyOpen(): boolean
	local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local lobby = pg and pg:FindFirstChild("LobbyMenuView", true)
	return lobby ~= nil and lobby:IsA("GuiObject") and lobby.Visible
end

function CombatCameraController.addTrauma(amount: number, origin: Vector3?): ()
	if typeof(amount) ~= "number" or amount ~= amount or amount <= 0 then
		return
	end
	local scale = 1.0
	if origin then
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local dist = (root.Position - origin).Magnitude
			scale = math.clamp(1.0 - (dist / (FALLOFF_DIST * 3.0)), 0.1, 1.0)
		end
	end
	trauma = math.clamp(trauma + amount * scale, 0, 1)
end

function CombatCameraController.kickFov(delta: number): ()
	if typeof(delta) ~= "number" or delta ~= delta then
		return
	end
	fovKick = math.clamp(math.max(fovKick, delta), 0, MAX_FOV_KICK)
end

local function onRenderStep(dt: number): ()
	local cam = Workspace.CurrentCamera
	if not cam or isLobbyOpen() then
		trauma, fovKick = 0, 0
		return
	end
	local safeDt = math.clamp(dt, 0, 0.06)
	shakeTime += safeDt * 28
	if trauma > 0.001 then
		trauma = math.max(0, trauma - TRAUMA_DECAY * safeDt)
		local power = trauma * trauma
		local pitch = math.sin(shakeTime * 1.13) * MAX_PITCH_RAD * power
		local yaw = math.cos(shakeTime * 0.91) * MAX_YAW_RAD * power
		local roll = math.sin(shakeTime * 1.47) * MAX_ROLL_RAD * power
		cam.CFrame *= CFrame.Angles(pitch, yaw, roll)
	end
	if fovKick > 0.01 then
		fovKick *= math.exp(-FOV_DECAY * safeDt)
		cam.FieldOfView = BASE_FOV + fovKick
	elseif
		math.abs(cam.FieldOfView - BASE_FOV) > 0.15
		and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter
	then
		cam.FieldOfView += (BASE_FOV - cam.FieldOfView) * math.min(1, safeDt * 10)
	end
end

function CombatCameraController.init(): ()
	if initialized then
		return
	end
	initialized = true
	RunService:UnbindFromRenderStep(BIND_NAME)
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, onRenderStep)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(function()
			trauma, fovKick = 0, 0
		end)
	end
	script.Destroying:Once(CombatCameraController.destroy)
end

function CombatCameraController.destroy(): ()
	RunService:UnbindFromRenderStep(BIND_NAME)
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	trauma, fovKick, initialized = 0, 0, false
end

return table.freeze(CombatCameraController)
