--!strict
-- Controlador de audio cliente con variación anti-fatiga (±8%) y reciclaje de instancias Sound.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)

local AudioController = {}

local MAX_POOL_SIZE = 12
local PHASE_VOLUME: { [string]: number } = {
	Windup = 0.35,
	Release = 0.55,
	Travel = 0.25,
	Impact = 0.72,
}

local soundPool: { Sound } = {}
local anchorPool: { Attachment } = {}
local poolFolder: Folder? = nil
local poolCursor = 0
local destroyed = false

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
	folder.Name = "MageiaAudioPool"
	folder.Parent = SoundService
	poolFolder = folder
	return folder
end

local function acquireSound(): Sound
	if #soundPool < MAX_POOL_SIZE then
		local sound = Instance.new("Sound")
		sound.Name = "PooledSound"
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 12
		sound.RollOffMaxDistance = 140
		sound.Parent = ensurePoolFolder()
		soundPool[#soundPool + 1] = sound
		return sound
	end
	poolCursor = (poolCursor % MAX_POOL_SIZE) + 1
	return soundPool[poolCursor]
end

local function acquireAnchor(position: Vector3): Attachment?
	local terrain = Workspace.Terrain
	if not terrain then
		return nil
	end
	if #anchorPool < MAX_POOL_SIZE then
		local attachment = Instance.new("Attachment")
		attachment.Name = "AudioAnchor"
		attachment.WorldPosition = position
		attachment.Parent = terrain
		anchorPool[#anchorPool + 1] = attachment
		return attachment
	end
	local index = (poolCursor % MAX_POOL_SIZE) + 1
	local attachment = anchorPool[index]
	attachment.WorldPosition = position
	return attachment
end

local function isPlayableSoundId(soundId: string): boolean
	return soundId ~= "" and soundId ~= "rbxassetid://0"
end

function AudioController.playSpellPhase(element: string, phase: string, position: Vector3?): ()
	if destroyed then
		return
	end
	local profile = ElementVFXProfile.getProfile(element)
	local soundId = profile.SoundId
	if not isPlayableSoundId(soundId) then
		return
	end
	local sound = acquireSound()
	sound:Stop()
	sound.SoundId = soundId
	sound.Volume = PHASE_VOLUME[phase] or 0.45
	sound.PlaybackSpeed = ArcaneFlowMath.computePitch(profile.PitchMin, profile.PitchMax, math.random())
	if position then
		local anchor = acquireAnchor(position)
		if anchor then
			sound.Parent = anchor
		end
	else
		sound.Parent = ensurePoolFolder()
	end
	sound:Play()
end

function AudioController.playUiSfx(kind: string): ()
	if destroyed then
		return
	end
	local soundId = AssetManifest.Audio.InterfaceClick
	if kind == "Error" then
		soundId = AssetManifest.Audio.InterfaceError
	end
	if not isPlayableSoundId(soundId) then
		return
	end
	local sound = acquireSound()
	sound:Stop()
	sound.Parent = ensurePoolFolder()
	sound.SoundId = soundId
	sound.Volume = 0.4
	sound.PlaybackSpeed = ArcaneFlowMath.computePitch(0.95, 1.05, math.random())
	sound:Play()
end

function AudioController.destroy(): ()
	destroyed = true
	for _, sound in soundPool do
		sound:Stop()
		sound:Destroy()
	end
	for _, attachment in anchorPool do
		attachment:Destroy()
	end
	table.clear(soundPool)
	table.clear(anchorPool)
	if poolFolder then
		poolFolder:Destroy()
		poolFolder = nil
	end
end

script.Destroying:Once(AudioController.destroy)

return table.freeze(AudioController)
