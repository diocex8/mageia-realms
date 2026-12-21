--!strict
-- Motor de animación dinámica cliente (ARCH-05 / Error #36): PreSimulation .Transform 3 fases + locomoción + AnimationPriority.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local SpellCombatProfile = require(ReplicatedStorage.Shared.SpellCombatProfile)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local PoseCurves = require(script.Parent.AnimationPoseCurves)
local VFXMeshLayers = require(script.Parent.VFXMeshLayers)

local CharacterAnimationController = {}
type ActivePlayback = {
	action: string,
	elapsed: number,
	windows: { number },
	upperOnly: boolean,
	firedRelease: boolean,
	onRelease: (() -> ())?,
}

local jointCache: { [string]: any }, cachedChar: Model? = {}, nil
local trackCache: { [string]: AnimationTrack } = {}
local activePlay: ActivePlayback?, activeTrack: AnimationTrack? = nil, nil
local connections: { RBXScriptConnection }, initialized = {}, false

local function refreshJoints(character: Model): ()
	if cachedChar == character and next(jointCache) ~= nil then
		return
	end
	table.clear(jointCache)
	cachedChar = character
	for _, desc in character:GetDescendants() do
		if not (desc:IsA("Motor6D") or desc:IsA("AnimationConstraint")) then
			continue
		end
		jointCache[desc.Name] = desc
		for canon, alias in PoseCurves.JOINT_ALIAS do
			if desc.Name == alias then
				jointCache[canon] = desc
			end
		end
	end
end

local function stepActivePlayback(dt: number): PoseCurves.PoseTable
	local play = activePlay
	if not play then
		return {}
	end
	play.elapsed += math.clamp(dt, 0, 0.08)
	if not play.firedRelease and play.elapsed >= play.windows[1] then
		play.firedRelease = true
		if play.onRelease then
			task.spawn(play.onRelease)
		end
	end
	local total = play.windows[1] + play.windows[2] + play.windows[3]
	if play.elapsed >= total then
		activePlay = nil
		return {}
	end
	return PoseCurves.sample(play.action, play.elapsed, play.windows)
end

local function onPreSimulation(dt: number): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root or not root:IsA("BasePart") or hum.Health <= 0 then
		activePlay = nil
		return
	end
	refreshJoints(char)
	local loco = PoseCurves.computeLocomotion(hum, root)
	local combat = stepActivePlayback(dt)
	for name, joint in jointCache do
		if not joint.Parent then
			continue
		end
		local skipLower = activePlay ~= nil and activePlay.upperOnly and PoseCurves.LOWER_JOINTS[name] == true
		local combatCf = (not skipLower and combat[name]) or CFrame.identity
		local locoCf = loco[name] or CFrame.identity
		joint.Transform = joint.Transform * locoCf * combatCf
	end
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
	local track = trackCache[action]
	if not track then
		local anim = Instance.new("Animation")
		anim.AnimationId = animId
		track = animator:LoadAnimation(anim)
		track.Priority = PoseCurves.PRIORITY_MAP[action] or Enum.AnimationPriority.Action2
		trackCache[action] = track
	end
	if activeTrack and activeTrack ~= track then
		activeTrack:Stop(0.08)
	end
	if onCastPoint then
		track:GetMarkerReachedSignal("CastPoint"):Once(onCastPoint)
	end
	activeTrack = track
	track:Play(0.08)
	return true
end

local function startAction(char: Model, action: string, windows: { number }, onRelease: (() -> ())?): ()
	local total = windows[1] + windows[2] + windows[3]
	if PoseCurves.TRAIL_ACTIONS[action] then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			VFXMeshLayers.attachMobilityTrail(root, UITheme.RunicCrystal, total)
		end
	end
	if tryPlayRealTrack(char, action, onRelease) then
		return
	end
	activePlay = {
		action = action,
		elapsed = 0,
		windows = windows,
		upperOnly = action == "Cast_Light" or action == "Cast_Heavy" or action == "Guard",
		firedRelease = false,
		onRelease = onRelease,
	}
end

function CharacterAnimationController.stop(): ()
	activePlay = nil
	if activeTrack then
		activeTrack:Stop(0.08)
		activeTrack = nil
	end
end

function CharacterAnimationController.play(action: string, duration: number?, onCastPoint: (() -> ())?): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 then
		return
	end
	local dur = math.clamp(duration or 0.34, 0.14, 1.2)
	startAction(char, action, { dur * 0.28, dur * 0.42, dur * 0.30 }, onCastPoint)
end

function CharacterAnimationController.playSpell(spellId: string, onRelease: (() -> ())?): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 then
		return
	end
	local prof = SpellCombatProfile.get(spellId)
	startAction(char, prof.AnimationKey, { prof.Anticipation, prof.Active, prof.Recovery }, onRelease)
	if activePlay then
		activePlay.upperOnly = prof.UpperBodyOnly
	end
end

function CharacterAnimationController.init(): ()
	if initialized then
		return
	end
	initialized = true
	connections[#connections + 1] = RunService.PreSimulation:Connect(onPreSimulation)
	local player = Players.LocalPlayer
	if player then
		connections[#connections + 1] = player.CharacterAdded:Connect(function()
			activePlay, activeTrack, cachedChar = nil, nil, nil
			table.clear(jointCache)
			table.clear(trackCache)
		end)
	end
	script.Destroying:Once(CharacterAnimationController.destroy)
end

function CharacterAnimationController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	CharacterAnimationController.stop()
	table.clear(jointCache)
	table.clear(trackCache)
	cachedChar, initialized = nil, false
end

return table.freeze(CharacterAnimationController)
