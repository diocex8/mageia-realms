--!strict
-- Orquestación R15: Looped=false estricto en skills/M1, Impact marker + timeout, Hitstop y PreSimulation .Transform.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local RS_Shared = game:GetService("ReplicatedStorage").Shared
local SpellCombatProfile, UITheme = require(RS_Shared.SpellCombatProfile), require(RS_Shared.UITheme)
local PoseCurves = require(script.Parent.AnimationPoseCurves)
local TrackCache = require(script.Parent.AnimationTrackCache)
local VFXMeshLayers = require(script.Parent.VFXMeshLayers)

local CharacterAnimationController = {}
export type PlayOpts = { fade: number?, speed: number?, onImpact: (() -> ())? }
type ActivePlayback = { [string]: any }
local ACTION_FADE, LOOP_FADE = 0.12, 0.20
local jointCache: { [string]: any }, cachedChar: Model? = {}, nil
local activePlay: ActivePlayback?, activeTrack: AnimationTrack?, loopTrack: AnimationTrack?, blockTrack: AnimationTrack? =
	nil, nil, nil, nil
local connections: { RBXScriptConnection }, initialized = {}, false

local function getLiveChar(): (Model?, Humanoid?)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return (char and hum and hum.Health > 0) and char or nil, hum
end
local function stopTrack(track: AnimationTrack?, fade: number): nil
	if track then
		track:Stop(fade)
	end
	return nil
end
local function startAction(char: Model, action: string, windows: { number }, opts: PlayOpts?): ()
	local root = PoseCurves.TRAIL_ACTIONS[action] and char:FindFirstChild("HumanoidRootPart") or nil
	if root and root:IsA("BasePart") then
		VFXMeshLayers.attachMobilityTrail(root, UITheme.RunicCrystal, windows[1] + windows[2] + windows[3])
	end
	local fade = (opts and opts.fade) or ACTION_FADE
	local speed = math.clamp((opts and opts.speed) or 1.0, 0.5, 2.0)
	local track = TrackCache.load(char, action)
	if track then
		track.Looped = TrackCache.LOOP_WHITELIST[action] == true
		track.Priority = PoseCurves.PRIORITY_MAP[action] or Enum.AnimationPriority.Action3
		TrackCache.stopConflicting(char, track, fade)
		TrackCache.bindImpactMarker(track, windows[1] / speed, opts and opts.onImpact or nil)
		activeTrack = track
		track:Play(fade, 1, speed)
		return
	end
	local upper = action == "Cast_Light" or action == "Guard" or action == "BlockHold"
	activePlay =
		{ action = action, elapsed = 0, windows = windows, upperOnly = upper, onRelease = opts and opts.onImpact }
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
local function isLobbyOpen(): boolean
	local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local lobby = pg and pg:FindFirstChild("LobbyMenuView", true)
	return lobby ~= nil and lobby:IsA("GuiObject") and lobby.Visible
end
local function applyFallback(char: Model, hum: Humanoid, root: BasePart, dt: number): ()
	if cachedChar ~= char or next(jointCache) == nil then
		table.clear(jointCache)
		cachedChar = char
		for _, desc in char:GetDescendants() do
			if desc:IsA("Motor6D") or desc:IsA("AnimationConstraint") then
				jointCache[desc.Name] = desc
			end
		end
	end
	local loco, combat = PoseCurves.computeLocomotion(hum, root), stepActivePlayback(dt)
	for name, joint in jointCache do
		local skip = activePlay ~= nil and activePlay.upperOnly and PoseCurves.LOWER_JOINTS[name] == true
		if joint.Parent then
			joint.Transform *= (loco[name] or CFrame.identity) * ((not skip and combat[name]) or CFrame.identity)
		end
	end
end
local function onPreSimulation(dt: number): ()
	local char, hum = getLiveChar()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root or not root:IsA("BasePart") then
		activePlay = nil
		return
	end
	if blockTrack and blockTrack.IsPlaying then
		return
	end
	local want = hum.MoveDirection.Magnitude > 0.15 and "CombatRun" or "CombatIdle"
	if not isLobbyOpen() and hum.FloorMaterial ~= Enum.Material.Air and TrackCache.resolveClipId(want) then
		CharacterAnimationController.playLoop(want)
	end
	if
		(activeTrack and activeTrack.IsPlaying)
		or (loopTrack and loopTrack.IsPlaying)
		or TrackCache.resolveClipId("CombatIdle")
	then
		return
	end
	applyFallback(char, hum, root, dt)
end
function CharacterAnimationController.applyHitstop(seconds: number, targetModel: Model?): ()
	local dur, me = math.clamp(seconds, 0.03, 0.10), Players.LocalPlayer and Players.LocalPlayer.Character
	TrackCache.freezeAnimator(me, dur)
	if targetModel and targetModel ~= me then
		TrackCache.freezeAnimator(targetModel, dur)
	end
end
function CharacterAnimationController.playLoop(action: string): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local track = char and TrackCache.load(char, action) or nil
	if not track then
		return
	end
	stopTrack(loopTrack ~= track and loopTrack or nil, LOOP_FADE)
	track.Looped, loopTrack = true, track
	if not track.IsPlaying then
		track:Play(LOOP_FADE)
	end
end
function CharacterAnimationController.playBlock(enabled: boolean): ()
	if not enabled then
		blockTrack = stopTrack(blockTrack, 0.10)
		return
	end
	local char = getLiveChar()
	local track = char and TrackCache.load(char, "BlockHold") or nil
	if char and track then
		TrackCache.stopConflicting(char, track, 0.08)
		track.Looped, track.Priority, blockTrack = true, Enum.AnimationPriority.Action3, track
		if not track.IsPlaying then
			track:Play(0.08)
		end
	end
end
function CharacterAnimationController.play(action: string, duration: number?, onImpactOrOpts: any?): ()
	local char, dur = getLiveChar(), math.clamp(duration or 0.34, 0.14, 1.2)
	local opts: PlayOpts? = typeof(onImpactOrOpts) == "function" and { onImpact = onImpactOrOpts } or onImpactOrOpts
	if char then
		startAction(char, action, { dur * 0.28, dur * 0.42, dur * 0.30 }, opts)
	end
end
function CharacterAnimationController.playSpell(spellId: string, onReleaseOrOpts: any?): ()
	local char, prof = getLiveChar(), SpellCombatProfile.get(spellId)
	local opts: PlayOpts? = typeof(onReleaseOrOpts) == "function" and { onImpact = onReleaseOrOpts } or onReleaseOrOpts
	if char then
		startAction(char, prof.AnimationKey, { prof.Anticipation, prof.Active, prof.Recovery }, opts)
	end
end
function CharacterAnimationController.stopAction(): ()
	activePlay, activeTrack = nil, stopTrack(activeTrack, 0.12)
end
function CharacterAnimationController.stopLoop(): ()
	loopTrack = stopTrack(loopTrack, 0.18)
end
function CharacterAnimationController.stop(): ()
	CharacterAnimationController.stopAction()
	CharacterAnimationController.stopLoop()
	blockTrack = stopTrack(blockTrack, 0.12)
end
local function resetState(): ()
	CharacterAnimationController.stop()
	cachedChar = nil
	table.clear(jointCache)
	TrackCache.clear()
end
function CharacterAnimationController.init(): ()
	if initialized then
		return
	end
	initialized, connections[#connections + 1] = true, RunService.PreSimulation:Connect(onPreSimulation)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(resetState)
	end
	script.Destroying:Once(CharacterAnimationController.destroy)
end
function CharacterAnimationController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	resetState()
	initialized = false
end
return table.freeze(CharacterAnimationController)
