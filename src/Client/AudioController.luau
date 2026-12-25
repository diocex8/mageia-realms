--!strict
-- Controlador de audio cliente granular 4 fases: SoundGroups (SFX_Combat/SFX_UI), voice cap y variación ±8%.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)

local AudioController = {}

local MAX_COMBAT_VOICES = 8
local MAX_UI_VOICES = 4
local PHASE_VOLUME: { [string]: number } = {
	Windup = 0.30,
	Release = 0.48,
	Travel = 0.22,
	Impact = 0.62,
}
local UI_ALIASES: { [string]: string } = {
	Click = "InterfaceClick",
	Error = "InterfaceError",
}

local combatPool: { Sound }, uiPool: { Sound }, anchorPool: { Attachment } = {}, {}, {}
local combatCursor, uiCursor = 0, 0
local poolFolder: Folder?, combatGroup: SoundGroup?, uiGroup: SoundGroup? = nil, nil, nil
local destroyed = false

local function ensureGroup(parent: Instance, name: string, volume: number): SoundGroup
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("SoundGroup") then
		return existing
	end
	local group = Instance.new("SoundGroup")
	group.Name, group.Volume, group.Parent = name, volume, parent
	return group
end

local function ensureGroups(): (SoundGroup, SoundGroup)
	if combatGroup and combatGroup.Parent and uiGroup and uiGroup.Parent then
		return combatGroup, uiGroup
	end
	local master = ensureGroup(SoundService, "Master", 1.0)
	local cg = ensureGroup(master, "SFX_Combat", 0.90)
	local ug = ensureGroup(master, "SFX_UI", 0.80)
	combatGroup, uiGroup = cg, ug
	return cg, ug
end

local function ensurePoolFolder(): Folder
	if poolFolder and poolFolder.Parent then
		return poolFolder
	end
	local existing = SoundService:FindFirstChild("MageiaAudioPool")
	if existing and existing:IsA("Folder") then
		poolFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "MageiaAudioPool", SoundService
	poolFolder = folder
	return folder
end

local function acquireFromPool(pool: { Sound }, maxVoices: number, group: SoundGroup, isCombat: boolean): Sound
	for _, s in pool do
		if not s.IsPlaying then
			s.SoundGroup = group
			return s
		end
	end
	if #pool < maxVoices then
		local sound = Instance.new("Sound")
		sound.Name = isCombat and "PooledCombatSound" or "PooledUiSound"
		sound.SoundGroup = group
		if isCombat then
			sound.RollOffMode = Enum.RollOffMode.InverseTapered
			sound.RollOffMinDistance, sound.RollOffMaxDistance = 12, 140
		end
		sound.Parent = ensurePoolFolder()
		pool[#pool + 1] = sound
		return sound
	end
	if isCombat then
		combatCursor = (combatCursor % maxVoices) + 1
		pool[combatCursor].SoundGroup = group
		return pool[combatCursor]
	end
	uiCursor = (uiCursor % maxVoices) + 1
	pool[uiCursor].SoundGroup = group
	return pool[uiCursor]
end

local function acquireAnchor(position: Vector3): Attachment?
	local terrain = Workspace.Terrain
	if not terrain then
		return nil
	end
	if #anchorPool < MAX_COMBAT_VOICES then
		local att = Instance.new("Attachment")
		att.Name, att.WorldPosition, att.Parent = "AudioAnchor", position, terrain
		anchorPool[#anchorPool + 1] = att
		return att
	end
	local idx = (combatCursor % MAX_COMBAT_VOICES) + 1
	local att = anchorPool[idx]
	att.WorldPosition = position
	return att
end

local function isPlayableSoundId(soundId: any): boolean
	return typeof(soundId) == "string" and soundId ~= "" and soundId ~= "rbxassetid://0"
end

local function resolvePhaseSoundId(element: string, phase: string, fallback: string): string
	local elemPhases = (AssetManifest.SpellPhases :: any)[element]
	local granular = elemPhases and elemPhases[phase]
	return isPlayableSoundId(granular) and granular or fallback
end

function AudioController.playSpellPhase(element: string, phase: string, position: Vector3?): ()
	if destroyed then
		return
	end
	local profile = ElementVFXProfile.getProfile(element)
	local soundId = resolvePhaseSoundId(element, phase, profile.SoundId)
	if not isPlayableSoundId(soundId) then
		return
	end
	local cg, _ = ensureGroups()
	local sound = acquireFromPool(combatPool, MAX_COMBAT_VOICES, cg, true)
	sound:Stop()
	sound.SoundId = soundId
	sound.Volume = PHASE_VOLUME[phase] or 0.42
	sound.PlaybackSpeed = ArcaneFlowMath.computePitch(0.92, 1.08, math.random())
	local anchor = position and acquireAnchor(position) or nil
	sound.Parent = anchor or ensurePoolFolder()
	sound:Play()
end

function AudioController.playUiSfx(kind: string): ()
	if destroyed or typeof(kind) ~= "string" then
		return
	end
	local key = UI_ALIASES[kind] or kind
	local soundId = (AssetManifest.Audio :: any)[key]
	if not isPlayableSoundId(soundId) then
		return
	end
	local _, ug = ensureGroups()
	local sound = acquireFromPool(uiPool, MAX_UI_VOICES, ug, false)
	sound:Stop()
	sound.Parent = ensurePoolFolder()
	sound.SoundId = soundId
	sound.Volume = 0.38
	sound.PlaybackSpeed = ArcaneFlowMath.computePitch(0.92, 1.08, math.random())
	sound:Play()
end

function AudioController.destroy(): ()
	destroyed = true
	for _, s in combatPool do
		s:Stop()
		s:Destroy()
	end
	for _, s in uiPool do
		s:Stop()
		s:Destroy()
	end
	for _, att in anchorPool do
		att:Destroy()
	end
	table.clear(combatPool)
	table.clear(uiPool)
	table.clear(anchorPool)
	if poolFolder then
		poolFolder:Destroy()
		poolFolder = nil
	end
end

script.Destroying:Once(AudioController.destroy)
return table.freeze(AudioController)
