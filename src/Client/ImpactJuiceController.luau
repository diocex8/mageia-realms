--!strict
-- Juice de impacto cliente: micro-flash Ultimate (ColorCorrectionEffect 0.05s) + cráteres pooled.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local ImpactJuiceController = {}

local IMPACT_FRAME_SECONDS = 0.05
local MAX_CRATER_POOL = 12
local CRATER_FADE_INFO = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local craterFolder: Folder? = nil
local craterPool: { BasePart } = {}
local activeConnections: { RBXScriptConnection } = {}
local activeTweens: { Tween } = {}
local flashEffect: ColorCorrectionEffect? = nil
local poolCursor = 0
local flashToken = 0
local initialized = false

local function ensureCraterFolder(): Folder
	if craterFolder and craterFolder.Parent then
		return craterFolder
	end
	local existing = Workspace:FindFirstChild("MageiaCraterPool")
	if existing and existing:IsA("Folder") then
		craterFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "MageiaCraterPool"
	folder.Parent = Workspace
	craterFolder = folder
	return folder
end

local function acquireCrater(): BasePart
	if #craterPool < MAX_CRATER_POOL then
		local disc = Instance.new("Part")
		disc.Name, disc.Anchored, disc.CastShadow = "PooledCrater", true, false
		disc.CanCollide, disc.CanQuery, disc.CanTouch = false, false, false
		disc.Shape = Enum.PartType.Cylinder
		disc.Material = Enum.Material.Slate
		disc.Transparency = 1
		disc.Parent = ensureCraterFolder()
		craterPool[#craterPool + 1] = disc
		return disc
	end
	poolCursor = (poolCursor % MAX_CRATER_POOL) + 1
	return craterPool[poolCursor]
end

local function triggerUltimateFlash(tintColor: Color3): ()
	if not flashEffect or not flashEffect.Parent then
		local correction = Instance.new("ColorCorrectionEffect")
		correction.Name = "MageiaImpactFrame"
		correction.Enabled = false
		correction.Parent = Lighting
		flashEffect = correction
	end
	local effect = flashEffect
	if not effect then
		return
	end
	flashToken += 1
	local currentToken = flashToken
	effect.TintColor = tintColor
	effect.Contrast = 0.25
	effect.Brightness = 0.08
	effect.Enabled = true
	task.delay(IMPACT_FRAME_SECONDS, function()
		if flashToken == currentToken and effect.Parent then
			effect.Enabled = false
		end
	end)
end

local function spawnCrater(origin: Vector3, color: Color3, radius: number): ()
	local disc = acquireCrater()
	local diameter = math.clamp(radius * 1.4, 3.0, 14.0)
	disc.Color = color
	disc.Size = Vector3.new(0.18, diameter, diameter)
	disc.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	disc.Transparency = 0.25
	local tween = TweenService:Create(disc, CRATER_FADE_INFO, { Transparency = 1 })
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local index = table.find(activeTweens, tween)
		if index then
			table.remove(activeTweens, index)
		end
	end)
	tween:Play()
end

local function onSpellVFX(payload: any): ()
	if typeof(payload) ~= "table" or payload.phase ~= "Impact" then
		return
	end
	if typeof(payload.spellId) ~= "string" or typeof(payload.origin) ~= "Vector3" then
		return
	end
	local def = SpellDefinitions[payload.spellId]
	if not def then
		return
	end
	local profile = ElementVFXProfile.getProfile(def.Element)
	spawnCrater(payload.origin, profile.Impact, def.HitboxRadius or 3)
	if def.Delivery == "Ultimate" then
		triggerUltimateFlash(profile.Release)
	end
end

function ImpactJuiceController.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensureCraterFolder()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	local channel = remotes and remotes:WaitForChild("ReplicateSpellVFX", 8)
	if channel and channel:IsA("UnreliableRemoteEvent") then
		activeConnections[#activeConnections + 1] = channel.OnClientEvent:Connect(onSpellVFX)
	end
	script.Destroying:Once(ImpactJuiceController.destroy)
end

function ImpactJuiceController.destroy(): ()
	flashToken += 1
	for _, conn in activeConnections do
		conn:Disconnect()
	end
	table.clear(activeConnections)
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
	for _, disc in craterPool do
		disc:Destroy()
	end
	table.clear(craterPool)
	if flashEffect then
		flashEffect:Destroy()
		flashEffect = nil
	end
	if craterFolder then
		craterFolder:Destroy()
		craterFolder = nil
	end
	initialized = false
end

return table.freeze(ImpactJuiceController)
