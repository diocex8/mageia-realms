--!strict
-- Apuntado real con cursor del mouse (ViewportPointToRay + Raycast) con soporte Shift-Lock sin jitter.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local UserInputService, Workspace = game:GetService("UserInputService"), game:GetService("Workspace")
local MouseAimResolver = {}
local RAY_LENGTH, FALLBACK_DIST, TURN_DURATION = 240, 180, 0.09
local DEFAULT_AIM = Vector3.new(0, 0, -1)
local turnConn: RBXScriptConnection? = nil

local function isGamepadType(kind: Enum.UserInputType): boolean
	return string.find(kind.Name, "Gamepad", 1, true) ~= nil
end

local function isMouseMode(): boolean
	if not UserInputService.MouseEnabled then
		return false
	end
	local last = UserInputService:GetLastInputType()
	return last ~= Enum.UserInputType.Touch and not isGamepadType(last)
end

local function buildExcludeList(): { Instance }
	local excluded: { Instance } = {}
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	if character then
		excluded[#excluded + 1] = character
	end
	for _, name in { "MageiaVFXPool", "MageiaCraterPool", "Drops", "ArenaDrops" } do
		local found = Workspace:FindFirstChild(name)
		if found then
			excluded[#excluded + 1] = found
		end
	end
	return excluded
end

function MouseAimResolver.resolve(origin: Vector3): Vector3
	local camera = Workspace.CurrentCamera
	local look = DEFAULT_AIM
	if camera and camera.CFrame.LookVector.Magnitude > 1e-4 then
		look = camera.CFrame.LookVector.Unit
	end
	if not camera or not isMouseMode() or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return look
	end
	local mousePos = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = buildExcludeList()
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * RAY_LENGTH, params)
	local targetPoint = hit and hit.Position or (ray.Origin + ray.Direction * FALLBACK_DIST)
	local offset = targetPoint - origin
	if offset.Magnitude <= 1e-4 or offset.X ~= offset.X or offset.Unit:Dot(ray.Direction.Unit) < 0.15 then
		offset = (ray.Origin + ray.Direction * FALLBACK_DIST) - origin
	end
	if offset.Magnitude <= 1e-4 or offset.X ~= offset.X then
		return look
	end
	return offset.Unit
end

local function stopTurn(): ()
	if turnConn then
		turnConn:Disconnect()
		turnConn = nil
	end
end

local function startSmoothTurn(root: BasePart, hum: Humanoid, unitFlat: Vector3): ()
	stopTurn()
	local elapsed = 0
	turnConn = RunService.Heartbeat:Connect(function(dt: number)
		if not root.Parent or hum.Health <= 0 or root.Anchored then
			stopTurn()
			return
		end
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			stopTurn()
			return
		end
		elapsed += math.max(0, dt)
		local alpha = math.clamp(elapsed / TURN_DURATION, 0, 1)
		local eased = 1 - (1 - alpha) * (1 - alpha)
		root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + unitFlat), eased)
		if alpha >= 1 then
			stopTurn()
		end
	end)
end

function MouseAimResolver.faceDirection(aimDir: Vector3): ()
	-- En Shift-Lock el motor ya orienta el avatar sin jitter.
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return
	end
	local flat = Vector3.new(aimDir.X, 0, aimDir.Z)
	if flat.Magnitude <= 1e-4 or flat.X ~= flat.X then
		return
	end
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead or hum.Sit then
		return
	end
	if not root or not root:IsA("BasePart") or root.Anchored then
		return
	end
	startSmoothTurn(root, hum, flat.Unit)
end

function MouseAimResolver.destroy(): ()
	stopTurn()
end

script.Destroying:Once(MouseAimResolver.destroy)
return table.freeze(MouseAimResolver)
