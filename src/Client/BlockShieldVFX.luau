--!strict
-- Escudo elemental persistente de guardia (Block / Perfect Parry): malla hex + anillos rúnicos + chispas.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local RunService, TweenService = game:GetService("RunService"), game:GetService("TweenService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local ElementVFXTextures = require(ReplicatedStorage.Shared.ElementVFXTextures)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXPool = require(script.Parent.VFXPool)

local BlockShieldVFX = {}

type ShieldEntry = {
	userId: number,
	element: string,
	shield: BasePart,
	ringPart: Part,
	outer: ImageLabel,
	inner: ImageLabel,
	emitter: ParticleEmitter,
	light: PointLight,
	parryUntil: number,
	baseColor: Color3,
}

local SHIELD_OFFSET = CFrame.new(0, 0.35, -2.55)
local PARRY_WINDOW = 0.18
local shields: { [number]: ShieldEntry } = {}
local stepConn: RBXScriptConnection? = nil

local function makeRingImg(gui: SurfaceGui, name: string, uri: string, sizeScale: number): ImageLabel
	local img = Instance.new("ImageLabel")
	img.Name, img.BackgroundTransparency, img.ScaleType = name, 1, Enum.ScaleType.Fit
	img.AnchorPoint, img.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	img.Size, img.Image, img.ImageTransparency, img.Parent = UDim2.fromScale(sizeScale, sizeScale), uri, 0.12, gui
	return img
end

local function makeRingAndEmitter(
	shield: BasePart,
	baseColor: Color3
): (Part, ImageLabel, ImageLabel, ParticleEmitter, PointLight)
	local ringPart = Instance.new("Part")
	ringPart.Name, ringPart.Anchored, ringPart.Transparency = "BlockRingPlane", true, 1
	ringPart.CanCollide, ringPart.CanTouch, ringPart.CanQuery, ringPart.CastShadow = false, false, false, false
	ringPart.Size, ringPart.Parent = Vector3.new(4.6, 4.6, 0.08), VFXPool.ensureFolder()
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.LightInfluence, gui.CanvasSize, gui.Parent = Enum.NormalId.Front, 0, Vector2.new(512, 512), ringPart
	local outer = makeRingImg(gui, "OuterRing", AssetManifest.UI.AstrolabeRingOuter, 1.0)
	local inner = makeRingImg(gui, "InnerRing", AssetManifest.UI.AstrolabeRingInner, 0.68)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture, emitter.LightEmission, emitter.Rate = AssetManifest.VFX.ArcaneImpact_4x4, 1, 16
	pcall(function()
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	end)
	emitter.Lifetime, emitter.Speed = NumberRange.new(0.25, 0.48), NumberRange.new(2, 6)
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
	emitter.Color, emitter.Parent = ColorSequence.new(UITheme.SheenLight, baseColor), shield
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color, light.Parent = 12, 2.4, baseColor, shield
	return ringPart, outer, inner, emitter, light
end

local function buildShieldVisuals(element: string): ShieldEntry
	local baseColor = ElementVFXProfile.getProfile(element).Release
	local shield = VFXPool.acquireMesh("BlockShieldHex")
	VFXPool.applyScrollTexture(shield, AssetManifest.VFX.RunicShield_UV)
	shield.Size, shield.Color, shield.Transparency = Vector3.new(4.2, 4.8, 1.3), baseColor, 0.16
	shield.Parent = VFXPool.ensureFolder()
	local ringPart, outer, inner, emitter, light = makeRingAndEmitter(shield, baseColor)
	return {
		userId = 0,
		element = element,
		shield = shield,
		ringPart = ringPart,
		outer = outer,
		inner = inner,
		emitter = emitter,
		light = light,
		parryUntil = os.clock() + PARRY_WINDOW,
		baseColor = baseColor,
	}
end

local function tintEntry(entry: ShieldEntry, element: string): ()
	local color = ElementVFXProfile.getProfile(element).Release
	local eSpec = ElementVFXTextures.get(element)
	local accel = eSpec.Physics.sparkAccel
	entry.element, entry.baseColor = element, color
	entry.shield.Color, entry.light.Color = color, color
	entry.outer.ImageColor3, entry.inner.ImageColor3 = color, UITheme.SheenLight
	entry.emitter.Texture = eSpec.Sparks4x4
	entry.emitter.Acceleration = Vector3.new(accel[1], accel[2], accel[3])
	entry.emitter.Color = ColorSequence.new(UITheme.SheenLight, color)
end

local function removeEntry(userId: number): ()
	local entry = shields[userId]
	if not entry then
		return
	end
	shields[userId] = nil
	entry.emitter:Destroy()
	entry.light:Destroy()
	entry.ringPart:Destroy()
	VFXPool.releaseMesh("BlockShieldHex", entry.shield)
end

local function onRenderStep(dt: number): ()
	local now = os.clock()
	for userId, entry in shields do
		local plr = Players:GetPlayerByUserId(userId)
		local root = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if not (root and root:IsA("BasePart")) then
			removeEntry(userId)
			continue
		end
		local cf = root.CFrame * SHIELD_OFFSET
		entry.shield.CFrame, entry.ringPart.CFrame = cf, cf * CFrame.new(0, 0, -0.35)
		local parryActive = now <= entry.parryUntil
		entry.shield.Color = parryActive and UITheme.DivineGold or entry.baseColor
		entry.light.Brightness = parryActive and 3.6 or 1.8
		entry.outer.Rotation = (entry.outer.Rotation + 75 * dt) % 360
		entry.inner.Rotation = (entry.inner.Rotation - 115 * dt) % 360
	end
	if next(shields) == nil and stepConn then
		stepConn:Disconnect()
		stepConn = nil
	end
end

local function ensureStep(): ()
	if not stepConn then
		stepConn = RunService.RenderStepped:Connect(onRenderStep)
	end
end

function BlockShieldVFX.setPlayerShield(userId: number, element: string, active: boolean): ()
	if not active then
		removeEntry(userId)
		return
	end
	local existing = shields[userId]
	if existing then
		tintEntry(existing, element)
		return
	end
	local entry = buildShieldVisuals(element)
	entry.userId = userId
	tintEntry(entry, element)
	entry.shield.Transparency = 0.08
	TweenService:Create(entry.shield, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 0.22,
	}):Play()
	shields[userId] = entry
	ensureStep()
end

function BlockShieldVFX.setLocalShield(active: boolean, element: string): ()
	local plr = Players.LocalPlayer
	if plr then
		BlockShieldVFX.setPlayerShield(plr.UserId, element, active)
	end
end

function BlockShieldVFX.pulseAbsorb(userId: number, element: string): ()
	local entry = shields[userId]
	if not entry then
		return
	end
	tintEntry(entry, element)
	entry.emitter:Emit(14)
	entry.light.Brightness = 4.2
	TweenService:Create(entry.light, TweenInfo.new(0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Brightness = 1.8,
	}):Play()
end

function BlockShieldVFX.destroy(): ()
	if stepConn then
		stepConn:Disconnect()
		stepConn = nil
	end
	local ids: { number } = {}
	for userId in shields do
		ids[#ids + 1] = userId
	end
	for _, userId in ids do
		removeEntry(userId)
	end
end

script.Destroying:Once(BlockShieldVFX.destroy)
return table.freeze(BlockShieldVFX)
