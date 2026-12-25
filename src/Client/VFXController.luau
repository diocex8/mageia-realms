--!strict
-- Renderizador VFX cliente: M1 por elemento, Block/Parry/GuardBreak, patrones únicos y Trauma Shake.
local RS = game:GetService("ReplicatedStorage")
local Players, TweenService, Workspace =
	game:GetService("Players"), game:GetService("TweenService"), game:GetService("Workspace")
local ElementVFXProfile = require(RS.Shared.ElementVFXProfile)
local MovesetConfig = require(RS.Shared.MovesetConfig)
local ArcaneFlowMath = require(RS.Shared.Logic.ArcaneFlowMath)
local AudioController = require(script.Parent.AudioController)
local CombatCameraController = require(script.Parent.CombatCameraController)
local CharacterAnimationController = require(script.Parent.CharacterAnimationController)
local VFXMetaResolver = require(script.Parent.VFXMetaResolver)
local BlockShieldVFX = require(script.Parent.BlockShieldVFX)
local VFXMeshLayers, VFXRecipes, VFXController =
	require(script.Parent.VFXMeshLayers), require(script.Parent.VFXRecipes), {}
local MAX_POOL_SIZE, HIGHLIGHT_DURATION = 24, 0.1
local poolFolder: Folder?, poolCursor, initialized = nil, 0, false
local partPool: { BasePart }, activeConnections: { RBXScriptConnection } = {}, {}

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
local function flashImpactHighlight(effectPart: BasePart, color: Color3): ()
	local existing = effectPart:FindFirstChildOfClass("Highlight")
	if existing then
		existing:Destroy()
	end
	local hl = Instance.new("Highlight")
	hl.Name, hl.FillColor, hl.OutlineColor = "ImpactFlash", color, color
	hl.FillTransparency, hl.OutlineTransparency, hl.Adornee, hl.Parent = 0.25, 0, effectPart, effectPart
	local fadeInfo = TweenInfo.new(HIGHLIGHT_DURATION, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	TweenService:Create(hl, fadeInfo, { FillTransparency = 1, OutlineTransparency = 1 }):Play()
	task.delay(HIGHLIGHT_DURATION + 0.02, function()
		if hl.Parent then
			hl:Destroy()
		end
	end)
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
		secondary = (p.phase == "Travel" and profile.Travel) or profile.Release,
		damage = shown,
		damageType = p.damageType,
		reaction = p.reaction,
		folder = ensurePoolFolder(),
	}
end
local function applyRecipeOverlay(payload: any, element: string, delivery: string): ()
	local profile = ElementVFXProfile.getProfile(element)
	local primary = (payload.phase == "Windup" and profile.Windup[1]) or profile.Impact
	local pattern = MovesetConfig.get(payload.spellId).Pattern
	if payload.phase == "Windup" then
		if delivery == "Ultimate" then
			VFXRecipes.spawnUltimateTelegraph(payload.origin, primary, 14)
		elseif delivery == "GuardBreak" or delivery == "Shield" or delivery == "AoE" then
			VFXRecipes.spawnAuraPulse(payload.origin, primary, delivery == "GuardBreak" and 7.5 or 6.0)
		end
	elseif payload.phase == "Release" then
		if delivery == "Shield" then
			VFXRecipes.spawnAuraPulse(payload.origin, profile.Release, 5.2)
		elseif
			pattern == "CycloneLift"
			or pattern == "VacuumSlash"
			or pattern == "MultiSlashVortex"
			or element == "Storm"
		then
			VFXRecipes.spawnVortexFunnel(payload.origin, profile.Release, 9)
		end
	elseif payload.phase == "Impact" then
		local radius = (delivery == "Ultimate" and 14)
			or (delivery == "GuardBreak" and 10.5)
			or (delivery == "AoE" and 9)
			or 5.5
		VFXRecipes.spawnShockwaveRing(payload.origin, primary, radius)
	end
end
local function handleBlockEvent(payload: any, element: string): boolean
	if string.sub(payload.spellId, 1, 6) ~= "Block_" or typeof(payload.casterUserId) ~= "number" then
		return false
	end
	if payload.phase == "Windup" then
		BlockShieldVFX.setPlayerShield(payload.casterUserId, element, true)
		return true
	elseif payload.phase == "Interrupted" then
		BlockShieldVFX.setPlayerShield(payload.casterUserId, element, false)
		return true
	elseif payload.phase == "Impact" then
		BlockShieldVFX.pulseAbsorb(payload.casterUserId, element)
	end
	return false
end
local function handleImpactFeedback(payload: any, profile: any): ()
	local core = acquireEffectPart()
	core.Position, core.Color = payload.origin, profile.Impact
	flashImpactHighlight(core, profile.Impact)
	local isParry = payload.spellId == "Parry_Success"
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local charRoot = char and char:FindFirstChild("HumanoidRootPart")
	local dist = (charRoot and charRoot:IsA("BasePart")) and (charRoot.Position - payload.origin).Magnitude or 0
	local trauma = ArcaneFlowMath.computeShakeIntensity(isParry and 0.65 or (profile.CameraShake * 0.45), dist)
	CombatCameraController.addTrauma(math.min(1, trauma), payload.origin)
	if isParry then
		CharacterAnimationController.applyHitstop(0.06, char)
		AudioController.playUiSfx("Parry")
	end
end
function VFXController.playPhase(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.spellId) ~= "string" then
		return
	elseif typeof(payload.phase) ~= "string" or typeof(payload.origin) ~= "Vector3" then
		return
	end
	local element, delivery, damage = VFXMetaResolver.resolve(payload.spellId)
	if handleBlockEvent(payload, element) then
		return
	end
	local profile = ElementVFXProfile.getProfile(element)
	applyRecipeOverlay(payload, element, delivery)
	VFXMeshLayers.renderPhase(buildLayerContext(payload, element, delivery, damage))
	if payload.phase == "Impact" then
		handleImpactFeedback(payload, profile)
	end
	AudioController.playSpellPhase(element, payload.phase, payload.origin)
end
function VFXController.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensurePoolFolder()
	task.spawn(VFXMetaResolver.preloadFlipbooks)
	local remotes = RS:WaitForChild("Remotes", 8)
	local vfxChannel = remotes and remotes:WaitForChild("ReplicateSpellVFX", 8)
	if vfxChannel and vfxChannel:IsA("UnreliableRemoteEvent") then
		activeConnections[#activeConnections + 1] = vfxChannel.OnClientEvent:Connect(VFXController.playPhase)
	end
end
function VFXController.destroy(): ()
	for _, connection in activeConnections do
		connection:Disconnect()
	end
	for _, effectPart in partPool do
		effectPart:Destroy()
	end
	table.clear(activeConnections)
	table.clear(partPool)
	BlockShieldVFX.destroy()
	VFXMeshLayers.destroy()
	if poolFolder then
		poolFolder:Destroy()
		poolFolder = nil
	end
	initialized = false
end
script.Destroying:Once(VFXController.destroy)
return table.freeze(VFXController)
