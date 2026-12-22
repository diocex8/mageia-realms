--!strict
-- Orquestación R15 (Mixamo v3 + blending 0.16/0.22s + Hitstop) y fallback PreSimulation .Transform.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local RS_Shared = game:GetService("ReplicatedStorage").Shared
local AssetManifest, SpellCombatProfile, UITheme =
	require(RS_Shared.AssetManifest), require(RS_Shared.SpellCombatProfile), require(RS_Shared.UITheme)
local PoseCurves, VFXMeshLayers = require(script.Parent.AnimationPoseCurves), require(script.Parent.VFXMeshLayers)
local CharacterAnimationController = {}
type ActivePlayback = { [string]: any }
local ACTION_FADE, LOOP_FADE = 0.16, 0.22
local jointCache: { [string]: any }, cachedChar: Model?, trackCache: { [string]: AnimationTrack } = {}, nil, {}
local activePlay: ActivePlayback?, activeTrack: AnimationTrack?, loopTrack: AnimationTrack? = nil, nil, nil
local connections: { RBXScriptConnection }, initialized = {}, false
local function getLiveChar(): (Model?, Humanoid?)
	local c = Players.LocalPlayer and Players.LocalPlayer.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return (c and h and h.Health > 0) and c or nil, h
end
local function refreshJoints(char: Model): ()
	if cachedChar == char and next(jointCache) ~= nil then
		return
	end
	table.clear(jointCache)
	cachedChar = char
	for _, d in char:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			jointCache[d.Name] = d
			for canon, alias in PoseCurves.JOINT_ALIAS do
				if d.Name == alias then
					jointCache[canon] = d
				end
			end
		end
	end
end
local function hasRealAnim(action: string): boolean
	local id = (AssetManifest.Animations :: any)[action]
	return typeof(id) == "string" and id ~= "" and id ~= "rbxassetid://0"
end
local function loadTrack(char: Model, action: string): AnimationTrack?
	local hum = hasRealAnim(action) and char:FindFirstChildOfClass("Humanoid") or nil
	local animtr = hum and hum:FindFirstChildOfClass("Animator")
	if not animtr or trackCache[action] then
		return trackCache[action]
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = (AssetManifest.Animations :: any)[action]
	local ok, loaded = pcall(animtr.LoadAnimation, animtr, anim)
	anim:Destroy()
	if ok and loaded then
		loaded.Priority, trackCache[action] = PoseCurves.PRIORITY_MAP[action] or Enum.AnimationPriority.Action2, loaded
		return loaded
	end
	return nil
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
local function stopTrack(t: AnimationTrack?, fade: number): nil
	if t then
		t:Stop(fade)
	end
	return nil
end
local function resetState(): ()
	activePlay, activeTrack, loopTrack, cachedChar = nil, nil, nil, nil
	table.clear(jointCache)
	table.clear(trackCache)
end
local function isLobbyOpen(): boolean
	local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local m = pg and pg:FindFirstChild("LobbyMenuView", true)
	return m ~= nil and m:IsA("GuiObject") and m.Visible
end
local function onPreSimulation(dt: number): ()
	local char, hum = getLiveChar()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root or not root:IsA("BasePart") then
		activePlay = nil
		return
	end
	local want = hum.MoveDirection.Magnitude > 0.15 and "CombatRun" or "CombatIdle"
	if not isLobbyOpen() and hum.FloorMaterial ~= Enum.Material.Air and hasRealAnim(want) then
		CharacterAnimationController.playLoop(want)
	end
	if (activeTrack and activeTrack.IsPlaying) or (loopTrack and loopTrack.IsPlaying) or hasRealAnim("CombatIdle") then
		return
	end
	refreshJoints(char)
	local loco, combat = PoseCurves.computeLocomotion(hum, root), stepActivePlayback(dt)
	for name, joint in jointCache do
		local skip = activePlay ~= nil and activePlay.upperOnly and PoseCurves.LOWER_JOINTS[name] == true
		if joint.Parent then
			joint.Transform *= (loco[name] or CFrame.identity) * ((not skip and combat[name]) or CFrame.identity)
		end
	end
end
local function bindCastPoint(track: AnimationTrack, delaySec: number, cb: (() -> ())?): ()
	if not cb then
		return
	end
	local fired = false
	local function fireOnce()
		if not fired then
			fired = true
			task.spawn(cb)
		end
	end
	track:GetMarkerReachedSignal("CastPoint"):Once(fireOnce)
	task.delay(math.max(0.05, delaySec), fireOnce)
end
local function startAction(char: Model, action: string, windows: { number }, onRelease: (() -> ())?): ()
	local root = PoseCurves.TRAIL_ACTIONS[action] and char:FindFirstChild("HumanoidRootPart") or nil
	if root and root:IsA("BasePart") then
		VFXMeshLayers.attachMobilityTrail(root, UITheme.RunicCrystal, windows[1] + windows[2] + windows[3])
	end
	local track = loadTrack(char, action)
	if track then
		stopTrack(activeTrack ~= track and activeTrack or nil, ACTION_FADE)
		bindCastPoint(track, windows[1], onRelease)
		activeTrack = track
		track:Play(ACTION_FADE)
		return
	end
	local upper = action == "Cast_Light" or action == "Cast_Heavy" or action == "Guard"
	activePlay = { action = action, elapsed = 0, windows = windows, upperOnly = upper, onRelease = onRelease }
end
local function freezeAnimator(model: Model?, dur: number): ()
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	local animtr = hum and hum:FindFirstChildOfClass("Animator")
	for _, t in animtr and animtr:GetPlayingAnimationTracks() or {} do
		local prev = t.Speed
		t:AdjustSpeed(0)
		task.delay(dur, function()
			if t.IsPlaying then
				t:AdjustSpeed(prev > 0 and prev or 1)
			end
		end)
	end
end
function CharacterAnimationController.applyHitstop(seconds: number, targetModel: Model?): ()
	local dur, me = math.clamp(seconds, 0.03, 0.10), Players.LocalPlayer and Players.LocalPlayer.Character
	freezeAnimator(me, dur)
	if targetModel and targetModel ~= me then
		freezeAnimator(targetModel, dur)
	end
end
function CharacterAnimationController.playLoop(action: string): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local track = char and loadTrack(char, action) or nil
	if not track then
		return
	end
	stopTrack(loopTrack ~= track and loopTrack or nil, LOOP_FADE)
	track.Looped, loopTrack = true, track
	if not track.IsPlaying then
		track:Play(LOOP_FADE)
	end
end
function CharacterAnimationController.stopAction(): ()
	activePlay, activeTrack = nil, stopTrack(activeTrack, 0.15)
end
function CharacterAnimationController.stopLoop(): ()
	loopTrack = stopTrack(loopTrack, 0.18)
end
function CharacterAnimationController.stop(): ()
	activePlay, activeTrack, loopTrack = nil, stopTrack(activeTrack, 0.15), stopTrack(loopTrack, 0.18)
end
function CharacterAnimationController.play(action: string, duration: number?, onCastPoint: (() -> ())?): ()
	local char, d = getLiveChar(), math.clamp(duration or 0.34, 0.14, 1.2)
	if char then
		startAction(char, action, { d * 0.28, d * 0.42, d * 0.30 }, onCastPoint)
	end
end
function CharacterAnimationController.playSpell(spellId: string, onRelease: (() -> ())?): ()
	local char, p = getLiveChar(), SpellCombatProfile.get(spellId)
	if char then
		startAction(char, p.AnimationKey, { p.Anticipation, p.Active, p.Recovery }, onRelease)
		if activePlay then
			activePlay.upperOnly = p.UpperBodyOnly
		end
	end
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
	CharacterAnimationController.stop()
	resetState()
	initialized = false
end
return table.freeze(CharacterAnimationController)
