--!strict
-- Animaciones híbridas cliente: clips R15 reales (AssetManifest.Animations) + fallback procedural Motor6D.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local AssetManifest, UITheme =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.UITheme)
local VFXMeshLayers = require(script.Parent.VFXMeshLayers)

local CharacterAnimationController = {}
local JOINT_ALIAS =
	{ RightShoulder = "Right Shoulder", LeftShoulder = "Left Shoulder", RightHip = "Right Hip", LeftHip = "Left Hip" }
local TRAIL_ACTIONS = { Dash = true, AirStep = true, Slide = true, Evasive = true }
local function ang(px: number, py: number, pz: number): CFrame
	return CFrame.Angles(math.rad(px), math.rad(py), math.rad(pz))
end
local POSES: { [string]: { [string]: CFrame } } = {
	M1_1 = { Waist = ang(0, -26, 0), RightShoulder = ang(68, 22, -18), LeftShoulder = ang(-24, 0, -12) },
	M1_2 = { Waist = ang(0, 26, 0), LeftShoulder = ang(72, -22, 18), RightShoulder = ang(-26, 0, 12) },
	M1_3 = { Waist = ang(-14, 0, 0), RightShoulder = ang(92, 0, -8), LeftShoulder = ang(88, 0, 8) },
	Cast_Light = { RightShoulder = ang(85, 0, -10) },
	Cast_Heavy = { RightShoulder = ang(96, 0, -14), LeftShoulder = ang(92, 0, 14) },
	Ultimate = { Waist = ang(12, 0, 0), RightShoulder = ang(158, 0, -18), LeftShoulder = ang(158, 0, 18) },
	Dash = { Waist = ang(-28, 0, 0), RightShoulder = ang(-50, 0, 14), LeftShoulder = ang(-50, 0, -14) },
	AirStep = { Waist = ang(-24, 0, 0), RightShoulder = ang(-42, 0, 22), LeftShoulder = ang(-42, 0, -22) },
	Slide = { Waist = ang(34, 0, 0), RightHip = ang(68, 0, 0), LeftHip = ang(42, 0, 0) },
	Guard = { RightShoulder = ang(72, -28, -16), LeftShoulder = ang(72, 28, 16) },
	Evasive = { RootJoint = ang(0, 180, 0), RightShoulder = ang(-35, 0, 24), LeftShoulder = ang(-35, 0, -24) },
}
local baseC0: { [Motor6D]: CFrame }, activeTweens: { Tween } = {}, {}
local connections: { RBXScriptConnection } = {}
local activeTrack: AnimationTrack? = nil
local restoreToken, initialized = 0, false

local function cancelTweens(): ()
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
end

local function restoreAllJoints(duration: number): ()
	cancelTweens()
	local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for joint, originC0 in baseC0 do
		if not joint.Parent then
			continue
		end
		if duration > 0 then
			local tween = TweenService:Create(joint, info, { C0 = originC0 })
			activeTweens[#activeTweens + 1] = tween
			tween:Play()
		else
			joint.C0 = originC0
		end
	end
end

local function findJoint(character: Model, targetName: string): Motor6D?
	local alt = JOINT_ALIAS[targetName]
	for _, desc in character:GetDescendants() do
		if desc:IsA("Motor6D") and (desc.Name == targetName or (alt ~= nil and desc.Name == alt)) then
			return desc
		end
	end
	return nil
end

local function tryPlayRealTrack(character: Model, action: string, onCastPoint: (() -> ())?): boolean
	local animId = AssetManifest.Animations[action]
	if typeof(animId) ~= "string" or animId == "" or animId == "rbxassetid://0" then
		return false
	end
	local hum = character:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then
		return false
	end
	if activeTrack then
		activeTrack:Stop(0.08)
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action
	if onCastPoint then
		track:GetMarkerReachedSignal("CastPoint"):Once(onCastPoint)
	end
	activeTrack = track
	track:Play(0.08)
	return true
end

local function attachTrailIfNeeded(character: Model, action: string, duration: number): ()
	if not TRAIL_ACTIONS[action] then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFXMeshLayers.attachMobilityTrail(root, UITheme.RunicCrystal, duration)
	end
end

local function playProcedural(character: Model, action: string, duration: number): ()
	local pose = POSES[action]
	if not pose then
		return
	end
	cancelTweens()
	restoreToken += 1
	local token = restoreToken
	local snapInfo = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for jointName, offset in pose do
		local joint = findJoint(character, jointName)
		if joint then
			local base = baseC0[joint] or joint.C0
			baseC0[joint] = base
			local tween = TweenService:Create(joint, snapInfo, { C0 = base * offset })
			activeTweens[#activeTweens + 1] = tween
			tween:Play()
		end
	end
	attachTrailIfNeeded(character, action, duration)
	task.delay(duration, function()
		if restoreToken == token then
			restoreAllJoints(0.14)
		end
	end)
end

function CharacterAnimationController.stop(): ()
	restoreToken += 1
	if activeTrack then
		activeTrack:Stop(0.08)
		activeTrack = nil
	end
	restoreAllJoints(0.1)
end

function CharacterAnimationController.play(action: string, duration: number?, onCastPoint: (() -> ())?): ()
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return
	end
	if not tryPlayRealTrack(character, action, onCastPoint) then
		playProcedural(character, action, math.clamp(duration or 0.26, 0.12, 1.0))
		if onCastPoint then
			onCastPoint()
		end
	end
end

local function bindCharacter(character: Model): ()
	restoreToken += 1
	cancelTweens()
	table.clear(baseC0)
	for _, desc in character:GetDescendants() do
		if desc:IsA("Motor6D") then
			baseC0[desc] = desc.C0
		end
	end
	local hum = character:WaitForChild("Humanoid", 5)
	if hum and hum:IsA("Humanoid") then
		connections[#connections + 1] = hum.Died:Connect(function()
			CharacterAnimationController.stop()
			restoreAllJoints(0)
		end)
	end
end

function CharacterAnimationController.init(): ()
	if initialized then
		return
	end
	initialized = true
	local player = Players.LocalPlayer
	if player then
		if player.Character then
			task.spawn(bindCharacter, player.Character)
		end
		connections[#connections + 1] = player.CharacterAdded:Connect(bindCharacter)
	end
	script.Destroying:Once(CharacterAnimationController.destroy)
end

function CharacterAnimationController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	CharacterAnimationController.stop()
	restoreAllJoints(0)
	table.clear(baseC0)
	initialized = false
end

return table.freeze(CharacterAnimationController)
