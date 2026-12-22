--!strict
-- Renderizador VFX cliente de 4 fases (Windup/Release/Travel/Impact) con object pooling y recetas.
local ContentProvider, Players = game:GetService("ContentProvider"), game:GetService("Players")
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local AudioController, VFXMeshLayers = require(script.Parent.AudioController), require(script.Parent.VFXMeshLayers)
local VFXRecipes, VFXController = require(script.Parent.VFXRecipes), {}
local MAX_POOL_SIZE, HIGHLIGHT_DURATION = 24, 0.1
local SHAKE_INFO = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local poolFolder: Folder?, poolCursor, initialized = nil, 0, false
local partPool: { BasePart }, activeConnections: { RBXScriptConnection }, activeTweens: { Tween } = {}, {}, {}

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
	folder.Name, folder.Parent = "MageiaVFXPool", Workspace
	poolFolder = folder
	return folder
end
local function acquireEffectPart(): BasePart
	if #partPool < MAX_POOL_SIZE then
		local effectPart = Instance.new("Part")
		effectPart.Name, effectPart.Anchored, effectPart.CastShadow = "PooledVFX", true, false
		effectPart.CanCollide, effectPart.CanQuery, effectPart.CanTouch = false, false, false
		effectPart.Material, effectPart.Transparency, effectPart.Parent =
			Enum.Material.ForceField, 1, ensurePoolFolder()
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
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		return
	end
	local intensity = ArcaneFlowMath.computeShakeIntensity(baseShake, (root.Position - impactPos).Magnitude)
	if intensity <= 0.01 then
		return
	end
	local dx, dy = (math.random() - 0.5) * intensity, (math.random() - 0.5) * intensity
	humanoid.CameraOffset = Vector3.new(dx, dy, 0)
	playTween(humanoid, SHAKE_INFO, { CameraOffset = Vector3.zero })
end
local function flashImpactHighlight(effectPart: BasePart, color: Color3): ()
	local existing = effectPart:FindFirstChildOfClass("Highlight")
	if existing then
		existing:Destroy()
	end
	local hl = Instance.new("Highlight")
	hl.Name, hl.FillColor, hl.OutlineColor = "ImpactFlash", color, color
	hl.FillTransparency, hl.OutlineTransparency, hl.Adornee, hl.Parent = 0.25, 0, effectPart, effectPart
	task.delay(HIGHLIGHT_DURATION, function()
		if hl.Parent then
			hl:Destroy()
		end
	end)
end

local function resolveSpellMeta(spellId: string): (string, string, number)
	if spellId == "Evasive_Break" then
		return "Lightning", "Shield", 0
	elseif spellId == "ManaStep" then
		return "Wind", "Dash", 0
	elseif spellId == "M1_Hit" then
		return "Fire", "Projectile", 10
	end
	local def = SpellDefinitions[spellId]
	if def then
		return def.Element, def.Delivery, def.Damage
	end
	return "Fire", "Projectile", 0
end

local function buildLayerContext(p: any, element: string, delivery: string, damage: number): VFXMeshLayers.LayerContext
	local profile = ElementVFXProfile.getProfile(element)
	local dir = (typeof(p.aimDirection) == "Vector3" and p.aimDirection.Magnitude > 1e-4) and p.aimDirection.Unit
		or Vector3.new(0, 0, -1)
	local shown = (typeof(p.damage) == "number" and p.damage == p.damage and p.damage >= 0) and p.damage or damage
	return {
		castId = p.castId,
		spellId = p.spellId,
		element = element,
		delivery = delivery,
		phase = p.phase,
		origin = p.origin,
		direction = dir,
		speed = p.speed,
		maxRange = p.maxRange,
		primary = (p.phase == "Windup" and profile.Windup[1]) or profile.Impact,
		secondary = profile.Release,
		damage = shown,
		damageType = p.damageType,
		reaction = p.reaction,
		folder = ensurePoolFolder(),
	}
end

local function applyRecipeOverlay(payload: any, element: string, delivery: string): ()
	local profile = ElementVFXProfile.getProfile(element)
	local primary = (payload.phase == "Windup" and profile.Windup[1]) or profile.Impact
	if payload.phase == "Windup" then
		if delivery == "Ultimate" then
			VFXRecipes.spawnUltimateTelegraph(payload.origin, primary, 14)
		elseif delivery == "Shield" or delivery == "AoE" then
			VFXRecipes.spawnAuraPulse(payload.origin, primary, 6.5)
		end
	elseif payload.phase == "Release" and (element == "Wind" or element == "Storm" or delivery == "Ultimate") then
		VFXRecipes.spawnVortexFunnel(payload.origin, profile.Release, 8)
	elseif payload.phase == "Impact" then
		local radius = (delivery == "Ultimate" and 14) or (delivery == "AoE" and 9) or 5.5
		VFXRecipes.spawnShockwaveRing(payload.origin, primary, radius)
	end
end

function VFXController.playPhase(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.spellId) ~= "string" then
		return
	elseif typeof(payload.phase) ~= "string" or typeof(payload.origin) ~= "Vector3" then
		return
	end
	local element, delivery, damage = resolveSpellMeta(payload.spellId)
	local profile = ElementVFXProfile.getProfile(element)
	applyRecipeOverlay(payload, element, delivery)
	VFXMeshLayers.renderPhase(buildLayerContext(payload, element, delivery, damage))
	if payload.phase == "Impact" then
		local core = acquireEffectPart()
		core.Position, core.Color = payload.origin, profile.Impact
		flashImpactHighlight(core, profile.Impact)
		triggerCameraShake(profile.CameraShake, payload.origin)
	end
	AudioController.playSpellPhase(element, payload.phase, payload.origin)
end

local function preloadFlipbooks(): ()
	local emitters: { Instance } = {}
	for _, uri in AssetManifest.VFX do
		if typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0" then
			local pe = Instance.new("ParticleEmitter")
			pe.Texture, pe.FlipbookLayout = uri, Enum.ParticleFlipbookLayout.Grid4x4
			pe.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			emitters[#emitters + 1] = pe
		end
	end
	if #emitters > 0 then
		pcall(ContentProvider.PreloadAsync, ContentProvider, emitters)
		for _, inst in emitters do
			inst:Destroy()
		end
	end
end
function VFXController.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensurePoolFolder()
	task.spawn(preloadFlipbooks)
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	local vfxChannel = remotes and remotes:WaitForChild("ReplicateSpellVFX", 8)
	if vfxChannel and vfxChannel:IsA("UnreliableRemoteEvent") then
		activeConnections[#activeConnections + 1] = vfxChannel.OnClientEvent:Connect(VFXController.playPhase)
	end
end
function VFXController.destroy(): ()
	for _, connection in activeConnections do
		connection:Disconnect()
	end
	for _, tween in activeTweens do
		tween:Cancel()
	end
	for _, effectPart in partPool do
		effectPart:Destroy()
	end
	table.clear(activeConnections)
	table.clear(activeTweens)
	table.clear(partPool)
	VFXMeshLayers.destroy()
	if poolFolder then
		poolFolder:Destroy()
		poolFolder = nil
	end
	initialized = false
end

script.Destroying:Once(VFXController.destroy)
return table.freeze(VFXController)
