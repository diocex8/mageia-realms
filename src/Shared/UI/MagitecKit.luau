--!strict
-- Design System declarativo Magitec (ARCH-02): único constructor de primitivas, medallón, end-caps y crestas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local MagitecKit = {}

local function hasAsset(uri: string?): boolean
	return typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0"
end

function MagitecKit.applyCorner(target: GuiObject, radius: UDim): UICorner
	local corner = target:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = radius, target
	return corner
end
function MagitecKit.applyBevelStroke(target: GuiObject, color: Color3, thickness: number, gradEnd: Color3?): UIStroke
	local stroke = target:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = gradEnd and UITheme.SheenLight or color, thickness
	stroke.ApplyStrokeMode, stroke.LineJoinMode, stroke.Parent =
		Enum.ApplyStrokeMode.Border, Enum.LineJoinMode.Bevel, target
	if gradEnd then
		local grad = stroke:FindFirstChild("StrokeGradient")
		local uiGrad = (grad and grad:IsA("UIGradient")) and grad or Instance.new("UIGradient")
		uiGrad.Name, uiGrad.Rotation, uiGrad.Color, uiGrad.Parent =
			"StrokeGradient", 90, ColorSequence.new(color, gradEnd), stroke
	end
	return stroke
end
function MagitecKit.applyTextStroke(label: TextLabel, color: Color3, thickness: number): UIStroke
	local stroke = label:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode, stroke.Parent =
		color, thickness, Enum.ApplyStrokeMode.Contextual, label
	return stroke
end
function MagitecKit.applyRunicPanel(target: GuiObject, accent: Color3, cornerR: UDim?, darkBottom: Color3?): UIStroke
	MagitecKit.applyCorner(target, cornerR or UDim.new(0, UITheme.ModalCornerRadius))
	local found = target:FindFirstChild("SurfaceGradient")
	local grad = (found and found:IsA("UIGradient")) and found or Instance.new("UIGradient")
	grad.Name, grad.Rotation = "SurfaceGradient", 90
	grad.Color, grad.Parent = ColorSequence.new(UITheme.SurfaceElevated, darkBottom or UITheme.BackgroundDeep), target
	return MagitecKit.applyBevelStroke(target, accent, UITheme.StrokeThickness, UITheme.DivineGoldDark)
end

function MagitecKit.applyGlossyFill(
	target: GuiObject,
	topColor: Color3,
	midColor: Color3,
	darkColor: Color3
): UIGradient
	local found = target:FindFirstChild("GlossGradient")
	local grad = (found and found:IsA("UIGradient")) and found or Instance.new("UIGradient")
	grad.Name, grad.Rotation = "GlossGradient", 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, topColor),
		ColorSequenceKeypoint.new(0.42, midColor),
		ColorSequenceKeypoint.new(1, darkColor),
	})
	grad.Parent = target
	return grad
end

-- rect = { x, y, sizeScale, rotDeg }
local function makePip(parent: GuiObject, name: string, rect: { number }, color: Color3): Frame
	local pip = Instance.new("Frame")
	pip.Name, pip.AnchorPoint = name, Vector2.new(0.5, 0.5)
	pip.Position, pip.Size = UDim2.fromScale(rect[1], rect[2]), UDim2.fromScale(rect[3], rect[3])
	pip.BackgroundColor3, pip.BorderSizePixel, pip.Rotation, pip.Parent = color, 0, rect[4], parent
	return pip
end

function MagitecKit.createCrestBadge(parent: GuiObject, accent: Color3, pos: UDim2, sizeScale: number): Frame
	local root = Instance.new("Frame")
	root.Name, root.AnchorPoint, root.ClipsDescendants = "CrestBadge", Vector2.new(0.5, 0.5), false
	root.Position, root.Size = pos, UDim2.fromScale(sizeScale, sizeScale)
	root.BackgroundColor3, root.BorderSizePixel, root.Parent = UITheme.BackgroundDeep, 0, parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio, aspect.Parent = 1, root
	MagitecKit.applyCorner(root, UDim.new(0.28, 0))
	MagitecKit.applyBevelStroke(root, UITheme.DivineGold, 1.4, UITheme.DivineGoldDark)
	local ring = makePip(root, "OuterStar", { 0.5, 0.5, 0.72, 45 }, accent)
	ring.BackgroundTransparency = 0.25
	MagitecKit.applyCorner(ring, UDim.new(0.18, 0))
	local core = makePip(root, "InnerJewel", { 0.5, 0.5, 0.42, 0 }, UITheme.SheenLight)
	MagitecKit.applyCorner(core, UDim.new(1, 0))
	MagitecKit.applyBevelStroke(core, accent, 1.2, nil)
	local spriteUri = AssetManifest.UI.ArcaneCrestEmblem
	if hasAsset(spriteUri) then
		local img = Instance.new("ImageLabel")
		img.Name, img.BackgroundTransparency, img.ScaleType = "CrestSprite", 1, Enum.ScaleType.Fit
		img.Size, img.Image, img.ImageColor3, img.Parent = UDim2.fromScale(1.15, 1.15), spriteUri, accent, root
		img.AnchorPoint, img.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	end
	return root
end

function MagitecKit.updateMedallionElement(medallion: GuiObject, elementId: string): ()
	local palette = UITheme.getElementPalette(elementId)
	local outerFlame = medallion:FindFirstChild("SigilOuter", true)
	local midFlame = medallion:FindFirstChild("SigilMid", true)
	local sprite = medallion:FindFirstChild("SigilSprite", true)
	if outerFlame and outerFlame:IsA("Frame") then
		outerFlame.BackgroundColor3 = palette.Primary
	end
	if midFlame and midFlame:IsA("Frame") then
		midFlame.BackgroundColor3 = palette.SecondaryGlow
	end
	if sprite and sprite:IsA("ImageLabel") then
		local custom = AssetManifest.iconFor(elementId .. "_1")
		local uri = hasAsset(custom) and custom or AssetManifest.UI.ElementCoreSigil
		sprite.Visible = hasAsset(uri)
		sprite.Image = sprite.Visible and uri or ""
		sprite.ImageColor3 = palette.Primary
	end
end

local function buildMedallionCore(med: Frame): ()
	for idx, pt in { { 0.5, 0.03 }, { 0.97, 0.5 }, { 0.5, 0.97 }, { 0.03, 0.5 } } do
		makePip(med, "CardinalSpike" .. tostring(idx), { pt[1], pt[2], 0.19, 45 }, UITheme.DivineGold)
		makePip(med, "CardinalGem" .. tostring(idx), { pt[1], pt[2], 0.085, 45 }, UITheme.RunicCrystal)
	end
	local oct = makePip(med, "OctagonPlate", { 0.5, 0.5, 0.80, 0 }, UITheme.SurfacePanel)
	MagitecKit.applyCorner(oct, UDim.new(0.24, 0))
	MagitecKit.applyBevelStroke(oct, UITheme.DivineGold, 2.2, UITheme.DivineGoldDark)
	local well = makePip(oct, "ObsidianWell", { 0.5, 0.5, 0.80, 0 }, UITheme.BackgroundDeep)
	MagitecKit.applyCorner(well, UDim.new(1, 0))
	MagitecKit.applyBevelStroke(well, UITheme.DivineGoldDark, 1.4, nil)
	local sOuter = makePip(well, "SigilOuter", { 0.5, 0.52, 0.52, 45 }, UITheme.DivineGold)
	MagitecKit.applyCorner(sOuter, UDim.new(0.22, 0))
	local sMid = makePip(well, "SigilMid", { 0.5, 0.52, 0.34, 45 }, UITheme.SheenLight)
	MagitecKit.applyCorner(sMid, UDim.new(0.25, 0))
	makePip(well, "SigilCore", { 0.5, 0.54, 0.16, 45 }, UITheme.SheenLight)
end

local function addFitSprite(parent: GuiObject, name: string, uri: string, size: UDim2): ImageLabel
	local img = Instance.new("ImageLabel")
	img.Name, img.BackgroundTransparency, img.ScaleType = name, 1, Enum.ScaleType.Fit
	img.AnchorPoint, img.Position, img.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), size
	img.Image, img.Parent = uri, parent
	return img
end
function MagitecKit.createMedallionFrame(parent: GuiObject, elementId: string): Frame
	local med = Instance.new("Frame")
	med.Name, med.BackgroundTransparency, med.ClipsDescendants = "ElementMedallion", 1, false
	med.AnchorPoint, med.Position = Vector2.new(0, 0.5), UDim2.fromScale(0.01, 0.52)
	med.Size, med.ZIndex, med.Parent = UDim2.fromScale(0.165, 0.94), 8, parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1, med
	buildMedallionCore(med)
	local ringUri = AssetManifest.UI.OctagonMedallion
	if hasAsset(ringUri) then
		addFitSprite(med, "MedallionSprite", ringUri, UDim2.fromScale(1.06, 1.06)).ZIndex = 9
	end
	local sigilImg = addFitSprite(med, "SigilSprite", "", UDim2.fromScale(0.54, 0.54))
	sigilImg.ZIndex, sigilImg.Visible = 10, false
	MagitecKit.updateMedallionElement(med, elementId)
	return med
end
function MagitecKit.createOrnateBarEndCap(parent: GuiObject, isRight: boolean, spriteUri: string?): Frame
	local cap = Instance.new("Frame")
	cap.Name, cap.BackgroundTransparency, cap.ClipsDescendants = isRight and "RightCap" or "LeftCap", 1, false
	cap.AnchorPoint, cap.Position = Vector2.new(isRight and 1 or 0, 0.5), UDim2.fromScale(isRight and 1 or 0, 0.5)
	cap.Size, cap.ZIndex, cap.Parent = UDim2.fromScale(0.085, 1.36), 6, parent
	local dir = isRight and 1 or -1
	local tipX, bodyX, collarX = isRight and 0.84 or 0.16, isRight and 0.48 or 0.52, isRight and 0.16 or 0.84
	makePip(cap, "SpearTip", { tipX, 0.5, 0.34, 45 }, UITheme.DivineGold)
	local body = makePip(cap, "CapShield", { bodyX, 0.5, 0.56, 45 }, UITheme.SurfacePanel)
	MagitecKit.applyBevelStroke(body, UITheme.DivineGold, 1.3, UITheme.DivineGoldDark)
	makePip(cap, "CyanGem", { bodyX + dir * 0.02, 0.5, 0.24, 45 }, UITheme.RunicCrystal)
	local collar = Instance.new("Frame")
	collar.Name, collar.AnchorPoint = "GoldCollar", Vector2.new(0.5, 0.5)
	collar.Position, collar.Size = UDim2.fromScale(collarX, 0.5), UDim2.fromScale(0.22, 0.88)
	collar.BackgroundColor3, collar.BorderSizePixel, collar.Parent = UITheme.DivineGold, 0, cap
	MagitecKit.applyCorner(collar, UDim.new(0.2, 0))
	if hasAsset(spriteUri) then
		addFitSprite(cap, "EndCapSprite", spriteUri :: string, UDim2.fromScale(1, 1)).ZIndex = 7
	end
	return cap
end

function MagitecKit.createDividerTicks(track: GuiObject): ()
	for idx, ratio in { 0.25, 0.50, 0.75 } do
		local tick = Instance.new("Frame")
		tick.Name, tick.AnchorPoint = "GoldTick_" .. tostring(idx), Vector2.new(0.5, 0.5)
		tick.Position, tick.Size = UDim2.fromScale(ratio, 0.5), UDim2.fromScale(0.005, 1)
		tick.BackgroundColor3, tick.BackgroundTransparency = UITheme.DivineGold, 0.12
		tick.BorderSizePixel, tick.ZIndex, tick.Parent = 0, 5, track
	end
end

local function makeLabel(parent: GuiObject, name: string, color: Color3, maxPx: number): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name, lbl.BackgroundTransparency, lbl.FontFace, lbl.TextScaled = name, 1, UITheme.FontDisplay, true
	lbl.TextColor3, lbl.TextXAlignment, lbl.Parent = color, Enum.TextXAlignment.Left, parent
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = maxPx, 5, lbl
	return lbl
end
function MagitecKit.applyRuneHeader(parent: GuiObject, titleText: string, accent: Color3, yRule: number): TextLabel
	local lbl = makeLabel(parent, "RuneHeader", accent, 22)
	lbl.Size, lbl.Text = UDim2.fromScale(0.75, math.max(0.06, yRule - 0.015)), titleText
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "RuneRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, yRule), UDim2.fromScale(1, 0.004)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, parent
	local pip = Instance.new("Frame")
	pip.Name, pip.AnchorPoint, pip.Rotation = "RulePip", Vector2.new(0.5, 0.5), 45
	pip.Position, pip.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(8, 8)
	pip.BackgroundColor3, pip.BorderSizePixel, pip.Parent = UITheme.DivineGold, 0, rule
	return lbl
end

return table.freeze(MagitecKit)
