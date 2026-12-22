--!strict
-- Juice de impacto cliente: FOV kick (70->78->70), camera shake amortiguado, Hitstop 0.05s + Highlight blanco y cráteres.
local Lighting, Players = game:GetService("Lighting"), game:GetService("Players")
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ElementVFXProfile = require(ReplicatedStorage.Shared.ElementVFXProfile)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local ImpactJuiceController = {}

local IMPACT_FRAME_SECONDS, HITSTOP_SECONDS, BASE_FOV, KICK_FOV = 0.05, 0.05, 70, 78
local MAX_CRATER_POOL = 12
local CRATER_FADE_INFO = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local FOV_IN_INFO = TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local FOV_OUT_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SHAKE_OUT_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local craterFolder: Folder?, flashEffect: ColorCorrectionEffect? = nil, nil
local craterPool: { BasePart }, activeConnections: { RBXScriptConnection }, activeTweens: { Tween } = {}, {}, {}
local poolCursor, flashToken, fovToken, initialized = 0, 0, 0, false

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
	folder.Name, folder.Parent = "MageiaCraterPool", Workspace
	craterFolder = folder
	return folder
end

local function acquireCrater(): BasePart
	if #craterPool < MAX_CRATER_POOL then
		local disc = Instance.new("Part")
		disc.Name, disc.Anchored, disc.CastShadow = "PooledCrater", true, false
		disc.CanCollide, disc.CanQuery, disc.CanTouch = false, false, false
		disc.Shape, disc.Material, disc.Transparency = Enum.PartType.Cylinder, Enum.Material.Slate, 1
		disc.Parent = ensureCraterFolder()
		craterPool[#craterPool + 1] = disc
		return disc
	end
	poolCursor = (poolCursor % MAX_CRATER_POOL) + 1
	return craterPool[poolCursor]
end

local function triggerFovKick(peakFov: number): ()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	fovToken += 1
	local token = fovToken
	local kick = trackTween(cam, FOV_IN_INFO, { FieldOfView = peakFov })
	kick.Completed:Once(function()
		if fovToken == token and cam.Parent then
			trackTween(cam, FOV_OUT_INFO, { FieldOfView = BASE_FOV })
		end
	end)
end

local function triggerDampedShake(origin: Vector3, strength: number): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or not root:IsA("BasePart") then
		return
	end
	local dist = (root.Position - origin).Magnitude
	local scale = strength / math.max(1, dist / 22)
	if scale < 0.05 then
		return
	end
	hum.CameraOffset = Vector3.new((math.random() - 0.5) * scale, -scale * 0.65, 0)
	trackTween(hum, SHAKE_OUT_INFO, { CameraOffset = Vector3.zero })
end

local function triggerLocalHitstop(origin: Vector3): ()
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in animator:GetPlayingAnimationTracks() do
			local prevSpeed = track.Speed
			track:AdjustSpeed(0)
			task.delay(HITSTOP_SECONDS, function()
				if track.IsPlaying then
					track:AdjustSpeed(prevSpeed > 0 and prevSpeed or 1)
				end
			end)
		end
	end
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if char and root and root:IsA("BasePart") and (root.Position - origin).Magnitude <= 32 then
		local flash = Instance.new("Highlight")
		flash.Name, flash.FillColor, flash.OutlineColor = "HitstopFlash", UITheme.SheenLight, UITheme.SheenLight
		flash.FillTransparency, flash.OutlineTransparency = 0.25, 0
		flash.Adornee, flash.Parent = char, char
		task.delay(HITSTOP_SECONDS, function()
			if flash.Parent then
				flash:Destroy()
			end
		end)
	end
end

local function triggerUltimateFlash(tintColor: Color3): ()
	if not flashEffect or not flashEffect.Parent then
		local correction = Instance.new("ColorCorrectionEffect")
		correction.Name, correction.Enabled, correction.Parent = "MageiaImpactFrame", false, Lighting
		flashEffect = correction
	end
	local effect = flashEffect
	if not effect then
		return
	end
	flashToken += 1
	local currentToken = flashToken
	effect.TintColor, effect.Contrast, effect.Brightness, effect.Enabled = tintColor, 0.25, 0.08, true
	task.delay(IMPACT_FRAME_SECONDS, function()
		if flashToken == currentToken and effect.Parent then
			effect.Enabled = false
		end
	end)
end

local function spawnCrater(origin: Vector3, color: Color3, radius: number): ()
	local disc = acquireCrater()
	local diameter = math.clamp(radius * 1.4, 3.0, 14.0)
	disc.Color, disc.Size = color, Vector3.new(0.18, diameter, diameter)
	disc.CFrame, disc.Transparency = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90)), 0.25
	trackTween(disc, CRATER_FADE_INFO, { Transparency = 1 })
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
	local isHeavy = def.Delivery == "Ultimate" or def.Delivery == "AoE"
	spawnCrater(payload.origin, profile.Impact, def.HitboxRadius or 3)
	triggerDampedShake(payload.origin, isHeavy and 1.15 or 0.55)
	if isHeavy then
		triggerFovKick(def.Delivery == "Ultimate" and KICK_FOV or 74)
		triggerLocalHitstop(payload.origin)
	end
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
	fovToken += 1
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
