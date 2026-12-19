--!strict
-- Decorador modular HUD: acabado nativo esculpido (oro/obsidiana) + hooks 9-Slice Blender opcionales.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local RelicSkinDecorator = {}

local USE_BLENDER_9SLICE_OVERLAY = false
local TICK_POSITIONS = { 0.25, 0.5, 0.75 }

local function hasValidAsset(assetId: string): boolean
	return typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0"
end

local function makeSliceOverlay(parent: GuiObject, name: string, assetId: string, sliceRect: Rect): ImageLabel
	local overlay = Instance.new("ImageLabel")
	overlay.Name, overlay.BackgroundTransparency = name, 1
	overlay.Size, overlay.ScaleType, overlay.SliceCenter = UDim2.fromScale(1, 1), Enum.ScaleType.Slice, sliceRect
	overlay.ImageColor3, overlay.ZIndex = UITheme.SheenLight, 4
	local ready = USE_BLENDER_9SLICE_OVERLAY and hasValidAsset(assetId)
	overlay.Image, overlay.Visible = ready and assetId or "", ready
	overlay.Parent = parent
	return overlay
end

local function applyMetallicStroke(surface: GuiObject, thickness: number): ()
	local existing = surface:FindFirstChildOfClass("UIStroke")
	local stroke = existing or Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = thickness, UITheme.SheenLight
	stroke.ApplyStrokeMode, stroke.LineJoinMode = Enum.ApplyStrokeMode.Border, Enum.LineJoinMode.Bevel
	stroke.Parent = surface
	local grad = stroke:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, UITheme.DivineGold),
		ColorSequenceKeypoint.new(0.45, UITheme.SheenLight),
		ColorSequenceKeypoint.new(1, UITheme.DivineGoldDark),
	})
	grad.Parent = stroke
end

local function attachNativeBarBevel(surface: GuiObject): ()
	if surface:FindFirstChild("InnerBevel") then
		return
	end
	local bevel = Instance.new("Frame")
	bevel.Name, bevel.BackgroundTransparency, bevel.BorderSizePixel = "InnerBevel", 1, 0
	bevel.Position, bevel.Size, bevel.ZIndex = UDim2.fromScale(0.012, 0.08), UDim2.fromScale(0.976, 0.84), 2
	bevel.Parent = surface
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color, stroke.Transparency = 1, UITheme.StrokeNeutral, 0.35
	stroke.ApplyStrokeMode, stroke.Parent = Enum.ApplyStrokeMode.Border, bevel
end

local function attachNativeTicks(track: GuiObject): ()
	for index, frac in TICK_POSITIONS do
		local tick = Instance.new("Frame")
		tick.Name = "NativeTick" .. tostring(index)
		tick.BorderSizePixel, tick.AnchorPoint = 0, Vector2.new(0.5, 0.5)
		tick.Position, tick.Size = UDim2.fromScale(frac, 0.5), UDim2.fromScale(0.006, 0.65)
		tick.BackgroundColor3, tick.BackgroundTransparency, tick.ZIndex = UITheme.DivineGold, 0.55, 4
		tick.Parent = track
	end
end

local function attachDividerTicks(parent: GuiObject): ()
	local tickId = AssetManifest.UI.RelicBarDividerTick
	local ready = USE_BLENDER_9SLICE_OVERLAY and hasValidAsset(tickId)
	for index, frac in TICK_POSITIONS do
		local tick = Instance.new("ImageLabel")
		tick.Name = "DividerTick" .. tostring(index)
		tick.BackgroundTransparency, tick.AnchorPoint = 1, Vector2.new(0.5, 0.5)
		tick.Position, tick.Size = UDim2.fromScale(frac, 0.5), UDim2.fromScale(0.03, 1.08)
		tick.ScaleType, tick.ImageColor3, tick.ZIndex = Enum.ScaleType.Fit, UITheme.DivineGold, 5
		tick.Image, tick.Visible = ready and tickId or "", ready
		tick.Parent = parent
	end
	if not USE_BLENDER_9SLICE_OVERLAY then
		attachNativeTicks(parent)
	end
end

local function attachCrestMedallion(group: CanvasGroup): ()
	local crestId = AssetManifest.UI.RelicCrestMedallion
	local ready = USE_BLENDER_9SLICE_OVERLAY and hasValidAsset(crestId)
	local crest = Instance.new("ImageLabel")
	crest.Name, crest.BackgroundTransparency = "RelicCrest", 1
	crest.AnchorPoint, crest.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.02, 0.5)
	crest.Size, crest.ScaleType, crest.ImageColor3, crest.ZIndex =
		UDim2.fromScale(0.24, 1.35), Enum.ScaleType.Fit, UITheme.SheenLight, 6
	crest.Image, crest.Visible = ready and crestId or "", ready
	crest.Parent = group
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, crest
end

function RelicSkinDecorator.applyBarSkin(group: CanvasGroup, showCrest: boolean?): ()
	if group:FindFirstChild("RelicBarOverlay") then
		return
	end
	makeSliceOverlay(group, "RelicBarOverlay", AssetManifest.UI.RelicBarFrame, AssetManifest.SliceCenters.RelicBar)
	local surface = group:FindFirstChild("Surface")
	if not USE_BLENDER_9SLICE_OVERLAY and surface and surface:IsA("GuiObject") then
		applyMetallicStroke(surface, 2)
		attachNativeBarBevel(surface)
	end
	local track = group:FindFirstChild("Track", true)
	if track and track:IsA("GuiObject") then
		attachDividerTicks(track)
	end
	if showCrest then
		attachCrestMedallion(group)
	end
end

function RelicSkinDecorator.applySlotSkin(group: CanvasGroup): ()
	if group:FindFirstChild("RelicSlotOverlay") then
		return
	end
	makeSliceOverlay(group, "RelicSlotOverlay", AssetManifest.UI.RelicSlotFrame, AssetManifest.SliceCenters.RelicSlot)
	local surface = group:FindFirstChild("Surface")
	if not USE_BLENDER_9SLICE_OVERLAY and surface and surface:IsA("GuiObject") then
		applyMetallicStroke(surface, 1.8)
		local gleam = Instance.new("Frame")
		gleam.Name, gleam.BorderSizePixel = "NativeTopGleam", 0
		gleam.Position, gleam.Size = UDim2.fromScale(0.08, 0.03), UDim2.fromScale(0.84, 0.035)
		gleam.BackgroundColor3, gleam.BackgroundTransparency, gleam.ZIndex = UITheme.SheenLight, 0.65, 3
		gleam.Parent = surface
	end
end

return table.freeze(RelicSkinDecorator)
