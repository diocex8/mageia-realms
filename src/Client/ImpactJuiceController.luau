--!strict
-- Juice de impacto cliente: FOV kick, Trauma Shake rotacional, Hitstop 0.05-0.07s, Flash Ultimate y cráteres.
local Lighting, Players = game:GetService("Lighting"), game:GetService("Players")
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local AssetManifest, ElementVFXProfile =
	require(ReplicatedStorage.Shared.AssetManifest), require(ReplicatedStorage.Shared.ElementVFXProfile)
local SpellDefinitions, UITheme =
	require(ReplicatedStorage.Shared.SpellDefinitions), require(ReplicatedStorage.Shared.UITheme)
local MovesetConfig = require(ReplicatedStorage.Shared.MovesetConfig)
local AnimController, VFXPool = require(script.Parent.CharacterAnimationController), require(script.Parent.VFXPool)
local CombatCameraController = require(script.Parent.CombatCameraController)
local ImpactJuiceController = {}
local IMPACT_FRAME_SECONDS, HITSTOP_SECONDS, MAX_CRATER_POOL = 0.05, 0.05, 12
local EXP_STYLE = Enum.EasingStyle.Exponential
local CRATER_FADE_INFO = TweenInfo.new(1.3, EXP_STYLE, Enum.EasingDirection.In)
local craterFolder: Folder?, flashEffect: ColorCorrectionEffect? = nil, nil
local craterPool: { BasePart }, activeConnections: { RBXScriptConnection }, activeTweens: { Tween } = {}, {}, {}
local poolCursor, flashToken, initialized = 0, 0, false

local function trackTween(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local index = table.find(activeTweens, tween)
		if index then
			table.remove(activeTweens, index)
		end
	end)
	tween:Play()
	return tween
end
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
	folder.Name, folder.Parent, craterFolder = "MageiaCraterPool", Workspace, folder
	return folder
end
local function acquireCrater(): BasePart
	if #craterPool < MAX_CRATER_POOL then
		local disc, gui, mark = Instance.new("Part"), Instance.new("SurfaceGui"), Instance.new("ImageLabel")
		disc.Name, disc.Anchored, disc.CastShadow = "PooledCrater", true, false
		disc.CanCollide, disc.CanQuery, disc.CanTouch, disc.Transparency = false, false, false, 1
		gui.Name, gui.Face, gui.LightInfluence, gui.CanvasSize, gui.Parent =
			"MarkGui", Enum.NormalId.Top, 0.25, Vector2.new(256, 256), disc
		mark.Name, mark.BackgroundTransparency, mark.ScaleType = "RuneMark", 1, Enum.ScaleType.Fit
		mark.Size, mark.Image, mark.ImageTransparency, mark.Parent =
			UDim2.fromScale(1, 1), AssetManifest.UI.AstrolabeRingInner, 1, gui
		disc.Parent, craterPool[#craterPool + 1] = ensureCraterFolder(), disc
		return disc
	end
	poolCursor = (poolCursor % MAX_CRATER_POOL) + 1
	return craterPool[poolCursor]
end
local function findNearbyDummy(origin: Vector3): Model?
	local folder = Workspace:FindFirstChild("DojoDummies")
	for _, child in folder and folder:GetChildren() or {} do
		local root = child:IsA("Model") and child:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (root.Position - origin).Magnitude <= 20 then
			return child :: Model
		end
	end
	return nil
end
local function triggerLocalHitstop(origin: Vector3, duration: number): ()
	AnimController.applyHitstop(duration, findNearbyDummy(origin))
	VFXPool.setActiveTimeScale(0.05)
	task.delay(duration, function()
		VFXPool.setActiveTimeScale(1)
	end)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if char and root and root:IsA("BasePart") and (root.Position - origin).Magnitude <= 32 then
		local flash = Instance.new("Highlight")
		flash.Name, flash.FillColor, flash.OutlineColor = "HitstopFlash", UITheme.SheenLight, UITheme.SheenLight
		flash.FillTransparency, flash.OutlineTransparency, flash.Adornee, flash.Parent = 0.28, 0, char, char
		task.delay(duration, function()
			if flash.Parent then
				flash:Destroy()
			end
		end)
	end
end
local function triggerUltimateFlash(tintColor: Color3): ()
	if not flashEffect or not flashEffect.Parent then
		local corr = Instance.new("ColorCorrectionEffect")
		corr.Name, corr.Enabled, corr.Parent = "MageiaImpactFrame", false, Lighting
		flashEffect = corr
	end
	if not flashEffect then
		return
	end
	flashToken += 1
	local currentToken, effect = flashToken, flashEffect
	effect.TintColor, effect.Contrast, effect.Brightness, effect.Enabled = tintColor, 0.25, 0.08, true
	task.delay(IMPACT_FRAME_SECONDS, function()
		if flashToken == currentToken and effect.Parent then
			effect.Enabled = false
		end
	end)
end
local function sampleFloorY(origin: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ensureCraterFolder(), VFXPool.ensureFolder() }
	local hit = Workspace:Raycast(origin + Vector3.new(0, 4, 0), Vector3.new(0, -18, 0), params)
	return hit and (hit.Position.Y + 0.06) or (origin.Y - 2.6)
end
local function spawnCrater(origin: Vector3, color: Color3, radius: number): ()
	local disc = acquireCrater()
	local diameter = math.clamp(radius * 1.6, 3.6, 15.0)
	disc.Size = Vector3.new(diameter, 0.06, diameter)
	disc.CFrame = CFrame.new(origin.X, sampleFloorY(origin), origin.Z)
		* CFrame.Angles(0, math.random() * math.pi * 2, 0)
	local mark = disc:FindFirstChild("RuneMark", true)
	if mark and mark:IsA("ImageLabel") then
		mark.ImageColor3 = UITheme.ShadowTint:Lerp(color, 0.35)
		mark.ImageTransparency = 0.35
		trackTween(mark, CRATER_FADE_INFO, { ImageTransparency = 1 })
	end
end
local function handleGuardBreakJuice(origin: Vector3): ()
	CombatCameraController.addTrauma(0.75, origin)
	CombatCameraController.kickFov(6)
	triggerLocalHitstop(origin, 0.065)
	triggerUltimateFlash(UITheme.SheenLight)
end
local function onSpellVFX(payload: any): ()
	if typeof(payload) ~= "table" or payload.phase ~= "Impact" or typeof(payload.spellId) ~= "string" then
		return
	end
	if typeof(payload.origin) ~= "Vector3" then
		return
	end
	if string.sub(payload.spellId, 1, 11) == "GuardBreak_" then
		handleGuardBreakJuice(payload.origin)
		return
	end
	local def = SpellDefinitions[payload.spellId]
	if not def then
		return
	end
	local profile, meta = ElementVFXProfile.getProfile(def.Element), MovesetConfig.get(def.Id)
	local isUlt = def.Delivery == "Ultimate"
	local isHeavy = isUlt or def.Delivery == "AoE" or def.Delivery == "GuardBreak"
	spawnCrater(payload.origin, profile.Impact, def.HitboxRadius or 3)
	CombatCameraController.addTrauma(meta.CameraTrauma, payload.origin)
	if isHeavy then
		CombatCameraController.kickFov(isUlt and 8 or 5)
		triggerLocalHitstop(payload.origin, meta.Hitstop > 0 and meta.Hitstop or HITSTOP_SECONDS)
	elseif def.Damage >= 18 then
		CombatCameraController.kickFov(2.5)
	end
	if isUlt then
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
	VFXPool.setActiveTimeScale(1)
	for _, conn in activeConnections do
		conn:Disconnect()
	end
	for _, tween in activeTweens do
		tween:Cancel()
	end
	for _, disc in craterPool do
		disc:Destroy()
	end
	table.clear(activeConnections)
	table.clear(activeTweens)
	table.clear(craterPool)
	if flashEffect then
		flashEffect:Destroy()
	end
	if craterFolder then
		craterFolder:Destroy()
	end
	flashEffect, craterFolder, initialized = nil, nil, false
end
return table.freeze(ImpactJuiceController)
