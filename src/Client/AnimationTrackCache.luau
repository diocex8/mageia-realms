--!strict
-- Caché y carga de AnimationTrack R15 con Looped=false estricto en skills/M1 y fallback Fase 1.
local RS_Shared = game:GetService("ReplicatedStorage").Shared
local AssetManifest = require(RS_Shared.AssetManifest)
local PoseCurves = require(script.Parent.AnimationPoseCurves)

local AnimationTrackCache = {}

AnimationTrackCache.LOOP_WHITELIST = table.freeze({
	LobbyIdle = true,
	CombatIdle = true,
	CombatRun = true,
	BlockHold = true,
})

local FALLBACK_ACTION: { [string]: string } = {
	M1_4 = "Cast_Heavy",
	Dash_Left = "Dash",
	Dash_Right = "Dash",
	Dash_Back = "Dash",
	DashAttack = "M1_1",
	GuardBreak = "Cast_Heavy",
	BlockHold = "Guard",
	ParryDeflect = "Evasive",
	GuardBreakStun = "Evasive",
}

local cache: { [string]: AnimationTrack } = {}

function AnimationTrackCache.resolveClipId(action: string): string?
	local direct = (AssetManifest.Animations :: any)[action]
	if typeof(direct) == "string" and direct ~= "" and direct ~= "rbxassetid://0" then
		return direct
	end
	local fallback = FALLBACK_ACTION[action]
	local fbId = fallback and (AssetManifest.Animations :: any)[fallback]
	return (typeof(fbId) == "string" and fbId ~= "" and fbId ~= "rbxassetid://0") and fbId or nil
end

function AnimationTrackCache.load(char: Model, action: string): AnimationTrack?
	local clipId = AnimationTrackCache.resolveClipId(action)
	local hum = clipId and char:FindFirstChildOfClass("Humanoid") or nil
	local animtr = hum and hum:FindFirstChildOfClass("Animator")
	if not animtr or not clipId then
		return nil
	end
	local existing = cache[action]
	if existing then
		existing.Looped = AnimationTrackCache.LOOP_WHITELIST[action] == true
		return existing
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = clipId
	local ok, loaded = pcall(animtr.LoadAnimation, animtr, anim)
	anim:Destroy()
	if ok and loaded then
		loaded.Looped = AnimationTrackCache.LOOP_WHITELIST[action] == true
		loaded.Priority = PoseCurves.PRIORITY_MAP[action] or Enum.AnimationPriority.Action3
		cache[action] = loaded
		return loaded
	end
	return nil
end

function AnimationTrackCache.stopConflicting(char: Model, keep: AnimationTrack?, fade: number): ()
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animtr = hum and hum:FindFirstChildOfClass("Animator")
	for _, track in animtr and animtr:GetPlayingAnimationTracks() or {} do
		if track ~= keep and not track.Looped and track.Priority.Value >= Enum.AnimationPriority.Action.Value then
			track:Stop(fade)
		end
	end
end

function AnimationTrackCache.bindImpactMarker(track: AnimationTrack, delaySec: number, cb: (() -> ())?): ()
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
	track:GetMarkerReachedSignal("Impact"):Once(fireOnce)
	track:GetMarkerReachedSignal("CastPoint"):Once(fireOnce)
	task.delay(math.max(0.05, delaySec), fireOnce)
end

function AnimationTrackCache.freezeAnimator(model: Model?, dur: number): ()
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	local animtr = hum and hum:FindFirstChildOfClass("Animator")
	for _, track in animtr and animtr:GetPlayingAnimationTracks() or {} do
		local prev = track.Speed
		track:AdjustSpeed(0)
		task.delay(dur, function()
			if track.IsPlaying then
				track:AdjustSpeed(prev > 0 and prev or 1)
			end
		end)
	end
end

function AnimationTrackCache.clear(): ()
	table.clear(cache)
end

return table.freeze(AnimationTrackCache)
