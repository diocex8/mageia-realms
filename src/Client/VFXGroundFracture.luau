--!strict
-- Suelo Fracturado con Herencia de Material (Raycast piso -> Color/Material/MaterialVariant -> Quint/Out -> Quad/In).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService, Workspace = game:GetService("TweenService"), game:GetService("Workspace")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local VFXPool = require(script.Parent.VFXPool)

local VFXGroundFracture = {}

local RISE_INFO = TweenInfo.new(0.10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SINK_INFO = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local activeTweens: { Tween } = {}

local function playTween(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(target, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local idx = table.find(activeTweens, tween)
		if idx then
			table.remove(activeTweens, idx)
		end
	end)
	tween:Play()
	return tween
end

local function sampleFloor(origin: Vector3): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { VFXPool.ensureFolder() }
	for _, name in { "Drops", "DojoDummies" } do
		local found = Workspace:FindFirstChild(name)
		if found then
			exclude[#exclude + 1] = found
		end
	end
	params.FilterDescendantsInstances = exclude
	return Workspace:Raycast(origin + Vector3.new(0, 4, 0), Vector3.new(0, -18, 0), params)
end

local function animateSlab(floorPart: BasePart, hitPos: Vector3, radius: number, idx: number): ()
	local angle = (idx / 8) * math.pi * 2 + (idx % 2) * 0.18
	local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local basePos = hitPos + radial * math.clamp(radius * 0.55, 2.2, 6.5)
	local slab = VFXPool.acquireGroundSlab(idx)
	slab.Color = floorPart.Color:Lerp(UITheme.ShadowTint, 0.22)
	slab.Material, slab.MaterialVariant, slab.Reflectance = floorPart.Material, floorPart.MaterialVariant, 0
	if slab:IsA("MeshPart") then
		slab.TextureID = ""
	end
	local mult = 0.85 + (idx % 3) * 0.25
	slab.Size = Vector3.new(2.2 * mult, 0.72 * mult, 1.95 * mult)
	slab.Transparency = 0
	local startCf = CFrame.lookAt(basePos - Vector3.new(0, 1.1, 0), basePos + radial)
	local tilt = math.rad(15 + (idx * 7) % 21)
	local peakCf = CFrame.lookAt(basePos + Vector3.new(0, 0.35, 0), basePos + radial) * CFrame.Angles(-tilt, 0, 0)
	slab.CFrame = startCf
	playTween(slab, RISE_INFO, { CFrame = peakCf })
	task.delay(0.80, function()
		local sink = playTween(slab, SINK_INFO, { CFrame = startCf, Transparency = 1 })
		sink.Completed:Once(function()
			VFXPool.releaseGroundSlab(slab)
		end)
	end)
end

function VFXGroundFracture.spawn(origin: Vector3, radius: number): ()
	local hit = sampleFloor(origin)
	if not hit or not hit.Instance:IsA("BasePart") then
		return
	end
	for idx = 1, 8 do
		animateSlab(hit.Instance, hit.Position, radius, idx)
	end
end

function VFXGroundFracture.destroy(): ()
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(activeTweens)
end

script.Destroying:Once(VFXGroundFracture.destroy)
return table.freeze(VFXGroundFracture)
