--!strict
-- Motor de animación híbrido R15 (Mixamo real + CastPoint con fallback temporizado) + PreSimulation .Transform.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local SpellCombatProfile = require(ReplicatedStorage.Shared.SpellCombatProfile)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local PoseCurves = require(script.Parent.AnimationPoseCurves)
local VFXMeshLayers = require(script.Parent.VFXMeshLayers)

local CharacterAnimationController = {}
type ActivePlayback = { [string]: any }
local jointCache: { [string]: any }, cachedChar: Model?, trackCache: { [string]: AnimationTrack } = {}, nil, {}
local activePlay: ActivePlayback?, activeTrack: AnimationTrack?, loopTrack: AnimationTrack? = nil, nil, nil
local connections: { RBXScriptConnection }, initialized = {}, false

local function refreshJoints(character: Model): ()
	if cachedChar == character and next(jointCache) ~= nil then
		return
	end
	table.clear(jointCache)
	cachedChar = character
	for _, desc in character:GetDescendants() do
		if desc:IsA("Motor6D") or desc:IsA("AnimationConstraint") then
			jointCache[desc.Name] = desc
			for canon, alias in PoseCurves.JOINT_ALIAS do
				if desc.Name == alias then
					jointCache[canon] = desc
				end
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
	if play.elapsed >= (play.windows[1] + play.windows[2] + play.windows[3]) then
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
	if (activeTrack and activeTrack.IsPlaying) or (loopTrack and loopTrack.IsPlaying) then
		return
	end
	refreshJoints(char)
	local loco, combat = PoseCurves.computeLocomotion(hum, root), stepActivePlayback(dt)
	for name, joint in jointCache do
		if joint.Parent then
			local skipLower = activePlay ~= nil and activePlay.upperOnly and PoseCurves.LOWER_JOINTS[name] == true
			joint.Transform = joint.Transform
				* (loco[name] or CFrame.identity)
				* ((not skipLower and combat[name]) or CFrame.identity)
		end
	end
end

local function loadTrack(character: Model, action: string): AnimationTrack?
	local animId = (AssetManifest.Animations :: any)[action]
	local hum = character:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if typeof(animId) ~= "string" or animId == "" or animId == "rbxassetid://0" or not animator then
		return nil
	end
	local track = trackCache[action]
	if not track then
		local anim = Instance.new("Animation")
		anim.AnimationId = animId
		local ok, loaded = pcall(animator.LoadAnimation, animator, anim)
		anim:Destroy()
		if not ok or not loaded then
			return nil
		end
		loaded.Priority = PoseCurves.PRIORITY_MAP[action] or Enum.AnimationPriority.Action2
		trackCache[action], track = loaded, loaded
	end
	return track
end
local function tryPlayRealTrack(char: Model, action: string, windows: { number }, onCastPoint: (() -> ())?): boolean
	local track = loadTrack(char, action)
	if not track then
		return false
	end
	if activeTrack and activeTrack ~= track then
		activeTrack:Stop(0.08)
	end
	if onCastPoint then
		local fired = false
		local function fireOnce()
			if not fired then
				fired = true
				task.spawn(onCastPoint)
			end
		end
		track:GetMarkerReachedSignal("CastPoint"):Once(fireOnce)
		task.delay(math.max(0.05, windows[1]), fireOnce)
	end
	activeTrack = track
	track:Play(0.08)
	return true
end
local function startAction(char: Model, action: string, windows: { number }, onRelease: (() -> ())?): ()
	if PoseCurves.TRAIL_ACTIONS[action] then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			VFXMeshLayers.attachMobilityTrail(root, UITheme.RunicCrystal, windows[1] + windows[2] + windows[3])
		end
	end
	if tryPlayRealTrack(char, action, windows, onRelease) then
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
function CharacterAnimationController.playLoop(action: string): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local track = char and loadTrack(char, action) or nil
	if not track then
		return
	end
	if loopTrack and loopTrack ~= track then
		loopTrack:Stop(0.18)
	end
	track.Looped, loopTrack = true, track
	if not track.IsPlaying then
		track:Play(0.18)
	end
end
function CharacterAnimationController.stopLoop(): ()
	if loopTrack then
		loopTrack:Stop(0.14)
		loopTrack = nil
	end
end
function CharacterAnimationController.stop(): ()
	activePlay = nil
	if activeTrack then
		activeTrack:Stop(0.08)
		activeTrack = nil
	end
	CharacterAnimationController.stopLoop()
end
function CharacterAnimationController.play(action: string, duration: number?, onCastPoint: (() -> ())?): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char and hum and hum.Health > 0 then
		local dur = math.clamp(duration or 0.34, 0.14, 1.2)
		startAction(char, action, { dur * 0.28, dur * 0.42, dur * 0.30 }, onCastPoint)
	end
end
function CharacterAnimationController.playSpell(spellId: string, onRelease: (() -> ())?): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char and hum and hum.Health > 0 then
		local prof = SpellCombatProfile.get(spellId)
		startAction(char, prof.AnimationKey, { prof.Anticipation, prof.Active, prof.Recovery }, onRelease)
		if activePlay then
			activePlay.upperOnly = prof.UpperBodyOnly
		end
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
			activePlay, activeTrack, loopTrack, cachedChar = nil, nil, nil, nil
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
