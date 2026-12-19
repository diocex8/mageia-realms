--!strict
-- Decorador modular 9-Slice v1.1: marco esculpido, ticks independientes 25/50/75% y medallón.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local RelicSkinDecorator = {}

local TICK_POSITIONS = { 0.25, 0.5, 0.75 }

local function hasValidAsset(assetId: string): boolean
	return typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0"
end

local function makeSliceOverlay(parent: GuiObject, name: string, assetId: string, sliceRect: Rect): ImageLabel
	local overlay = Instance.new("ImageLabel")
	overlay.Name = name
	overlay.BackgroundTransparency = 1
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.ScaleType = Enum.ScaleType.Slice
	overlay.SliceCenter = sliceRect
	overlay.ImageColor3 = UITheme.SheenLight
	overlay.ZIndex = 4
	local ready = hasValidAsset(assetId)
	overlay.Image = ""
	overlay.Visible = ready
	if ready then
		overlay.Image = assetId
	end
	overlay.Parent = parent
	return overlay
end

local function attachDividerTicks(parent: GuiObject): ()
	local tickId = AssetManifest.UI.RelicBarDividerTick
	local ready = hasValidAsset(tickId)
	for index, frac in TICK_POSITIONS do
		local tick = Instance.new("ImageLabel")
		tick.Name = "DividerTick" .. tostring(index)
		tick.BackgroundTransparency = 1
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.fromScale(frac, 0.5)
		tick.Size = UDim2.fromScale(0.03, 1.08)
		tick.ScaleType = Enum.ScaleType.Fit
		tick.ImageColor3 = UITheme.DivineGold
		tick.ZIndex = 5
		tick.Image = ""
		tick.Visible = ready
		if ready then
			tick.Image = tickId
		end
		tick.Parent = parent
	end
end

local function attachCrestMedallion(group: CanvasGroup): ()
	local crestId = AssetManifest.UI.RelicCrestMedallion
	local ready = hasValidAsset(crestId)
	local crest = Instance.new("ImageLabel")
	crest.Name = "RelicCrest"
	crest.BackgroundTransparency = 1
	crest.AnchorPoint = Vector2.new(0.5, 0.5)
	crest.Position = UDim2.fromScale(0.02, 0.5)
	crest.Size = UDim2.fromScale(0.24, 1.35)
	crest.ScaleType = Enum.ScaleType.Fit
	crest.ImageColor3 = UITheme.SheenLight
	crest.ZIndex = 6
	crest.Image = ""
	crest.Visible = ready
	if ready then
		crest.Image = crestId
	end
	crest.Parent = group
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = crest
end

function RelicSkinDecorator.applyBarSkin(group: CanvasGroup, showCrest: boolean?): ()
	if group:FindFirstChild("RelicBarOverlay") then
		return
	end
	makeSliceOverlay(group, "RelicBarOverlay", AssetManifest.UI.RelicBarFrame, AssetManifest.SliceCenters.RelicBar)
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
end

return table.freeze(RelicSkinDecorator)
