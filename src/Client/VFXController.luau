--!strict
-- Renderizador VFX cliente de 4 fases (Windup/Release/Travel/Impact) con object pooling.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local AudioController = require(script.Parent.AudioController)

local VFXController = {}

local MAX_POOL_SIZE = 24
local HIGHLIGHT_DURATION = 0.1
local WINDUP_INFO = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BURST_INFO = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SHAKE_INFO = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local poolFolder: Folder? = nil
local partPool: { BasePart } = {}
local activeConnections: { RBXScriptConnection } = {}
local activeTweens: { Tween } = {}
local poolCursor = 0
local initialized = false

local function ensurePoolFolder(): Folder
	if poolFolder and poolFolder.Parent then
		return poolFolder
	end
	local existing = Workspace:FindFirstChild("MageiaVFXPool")
	if existing and existing:IsA("Folder") then
		poolFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "MageiaVFXPool"
	folder.Parent = Workspace
	poolFolder = folder
	return folder
end

local function acquireEffectPart(): BasePart
	if #partPool < MAX_POOL_SIZE then
		local effectPart = Instance.new("Part")
		effectPart.Name, effectPart.Anchored, effectPart.CastShadow = "PooledVFX", true, false
		effectPart.CanCollide, effectPart.CanQuery, effectPart.CanTouch = false, false, false
		effectPart.Material, effectPart.Transparency = Enum.Material.Neon, 1
		effectPart.Parent = ensurePoolFolder()
		partPool[#partPool + 1] = effectPart
		return effectPart
	end
	poolCursor = (poolCursor % MAX_POOL_SIZE) + 1
	return partPool[poolCursor]
end

local function playTween(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local found = table.find(activeTweens, tween)
		if found then
			table.remove(activeTweens, found)
		end
	end)
	tween:Play()
	return tween
end

local function triggerCameraShake(baseShake: number, impactPos: Vector3): ()
	local player = Players.LocalPlayer
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		return
	end
	local distance = (root.Position - impactPos).Magnitude
	local intensity = ArcaneFlowMath.computeShakeIntensity(baseShake, distance)
	if intensity <= 0.01 then
		return
	end
	local offset = Vector3.new((math.random() - 0.5) * intensity, (math.random() - 0.5) * intensity, 0)
	humanoid.CameraOffset = offset
	playTween(humanoid, SHAKE_INFO, { CameraOffset = Vector3.zero })
end

local function flashImpactHighlight(effectPart: BasePart, color: Color3): ()
	local existing = effectPart:FindFirstChildOfClass("Highlight")
	if existing then
		existing:Destroy()
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "ImpactFlash"
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.FillTransparency = 0.25
	highlight.OutlineTransparency = 0
	highlight.Adornee = effectPart
	highlight.Parent = effectPart
	task.delay(HIGHLIGHT_DURATION, function()
		if highlight.Parent then
			highlight:Destroy()
		end
	end)
end

local function resolveElement(spellId: string): string
	local def = SpellDefinitions[spellId]
	if def then
		return def.Element
	end
	return "Fire"
end

local function animateWindup(effectPart: BasePart, profile: any, origin: Vector3): ()
	effectPart.Shape = Enum.PartType.Ball
	effectPart.Color = profile.Windup[1]
	effectPart.Position = origin
	effectPart.Size = Vector3.new(0.8, 0.8, 0.8)
	effectPart.Transparency = 0.2
	playTween(effectPart, WINDUP_INFO, { Size = Vector3.new(2.2, 2.2, 2.2), Transparency = 1 })
end

local function animateRelease(effectPart: BasePart, profile: any, origin: Vector3): ()
	effectPart.Shape = Enum.PartType.Cylinder
	effectPart.Color = profile.Release
	effectPart.Position = origin
	effectPart.Size = Vector3.new(0.4, 2.2, 2.2)
	effectPart.Transparency = 0.15
	playTween(effectPart, BURST_INFO, { Size = Vector3.new(0.2, 6.0, 6.0), Transparency = 1 })
end

local function animateTravel(effectPart: BasePart, profile: any, origin: Vector3, direction: Vector3): ()
	local target = origin + direction.Unit * 22
	effectPart.Shape = Enum.PartType.Ball
	effectPart.Color = profile.Travel
	effectPart.Position = origin
	effectPart.Size = Vector3.new(1.5, 1.5, 1.5)
	effectPart.Transparency = 0.1
	playTween(effectPart, BURST_INFO, { Position = target, Transparency = 1 })
end

local function animateImpact(effectPart: BasePart, profile: any, origin: Vector3): ()
	effectPart.Shape = Enum.PartType.Ball
	effectPart.Color = profile.Impact
	effectPart.Position = origin
	effectPart.Size = Vector3.new(1.6, 1.6, 1.6)
	effectPart.Transparency = 0.08
	flashImpactHighlight(effectPart, profile.Impact)
	playTween(effectPart, BURST_INFO, { Size = Vector3.new(7.5, 7.5, 7.5), Transparency = 1 })
	triggerCameraShake(profile.CameraShake, origin)
end

function VFXController.playPhase(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.spellId) ~= "string" then
		return
	end
	if typeof(payload.phase) ~= "string" or typeof(payload.origin) ~= "Vector3" then
		return
	end
	local element = resolveElement(payload.spellId)
	local profile = ElementVFXProfile.getProfile(element)
	local effectPart = acquireEffectPart()
	local phase = payload.phase
	if phase == "Windup" then
		animateWindup(effectPart, profile, payload.origin)
	elseif phase == "Release" then
		animateRelease(effectPart, profile, payload.origin)
	elseif phase == "Travel" then
		local dir = Vector3.new(0, 0, -1)
		if typeof(payload.aimDirection) == "Vector3" and payload.aimDirection.Magnitude > 1e-4 then
			dir = payload.aimDirection
		end
		animateTravel(effectPart, profile, payload.origin, dir)
	elseif phase == "Impact" then
		animateImpact(effectPart, profile, payload.origin)
	end
	AudioController.playSpellPhase(element, phase, payload.origin)
end

function VFXController.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensurePoolFolder()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local vfxChannel = remotes:WaitForChild("ReplicateSpellVFX")
	if vfxChannel:IsA("UnreliableRemoteEvent") then
		activeConnections[#activeConnections + 1] = vfxChannel.OnClientEvent:Connect(VFXController.playPhase)
	end
end

function VFXController.destroy(): ()
	for _, connection in activeConnections do
		connection:Disconnect()
	end
	table.clear(activeConnections)
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
	for _, effectPart in partPool do
		effectPart:Destroy()
	end
	table.clear(partPool)
	if poolFolder then
		poolFolder:Destroy()
		poolFolder = nil
	end
	initialized = false
end

script.Destroying:Once(VFXController.destroy)

return table.freeze(VFXController)
