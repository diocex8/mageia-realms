--!strict
-- Modal CanvasGroup editorial de Rune Forge 5->1 y Relic Trait Roll (ToS odds + Pity bar, 100% inglés).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local RuneForgeModal = {}

local backdropFrame: Frame? = nil
local modalGroup: CanvasGroup? = nil
local pityLabel: TextLabel?, pityFill: Frame?, traitLabel: TextLabel? = nil, nil, nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local function fireRemote(name: string, firstArg: any, secondArg: any): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		if secondArg ~= nil then
			remote:FireServer(firstArg, secondArg)
		else
			remote:FireServer(firstArg)
		end
	end
end
local function styleBox(target: GuiObject, radiusPx: number, borderColor: Color3, gradBorder: boolean): ()
	local corner, bgGrad, stroke = Instance.new("UICorner"), Instance.new("UIGradient"), Instance.new("UIStroke")
	corner.CornerRadius, corner.Parent = UDim.new(0, radiusPx), target
	bgGrad.Color = ColorSequence.new(UITheme.SurfaceElevated, UITheme.BackgroundDeep)
	bgGrad.Rotation, bgGrad.Parent = 90, target
	stroke.Color, stroke.Thickness, stroke.Parent = borderColor, 1.4, target
	if gradBorder then
		local stGrad = Instance.new("UIGradient")
		stGrad.Color = ColorSequence.new(UITheme.DivineGold, UITheme.DivineGoldDark)
		stGrad.Rotation, stGrad.Parent = 90, stroke
	end
end
local function makeLabel(parent: GuiObject, name: string, maxPx: number): TextLabel
	local label, cap = Instance.new("TextLabel"), Instance.new("UITextSizeConstraint")
	label.Name, label.BackgroundTransparency, label.FontFace = name, 1, UITheme.FontBody
	label.TextScaled, label.TextColor3, label.TextXAlignment = true, UITheme.TextPrimary, Enum.TextXAlignment.Left
	label.Parent, cap.MaxTextSize, cap.MinTextSize, cap.Parent = parent, maxPx, 8, label
	return label
end
local function addBtn(parent: GuiObject, spec: { any }, onClick: () -> ()): ()
	local btn, text, accent = Instance.new("TextButton"), spec[1], spec[7]
	btn.Name, btn.AutoButtonColor, btn.Text = text .. "Button", false, ""
	btn.Position, btn.Size = UDim2.fromScale(spec[2], spec[3]), UDim2.fromScale(spec[4], spec[5])
	btn.BackgroundColor3, btn.BorderSizePixel, btn.Parent = UITheme.SheenLight, 0, parent
	styleBox(btn, 6, accent, false)
	local cap = makeLabel(btn, "Caption", spec[6])
	cap.Size, cap.FontFace, cap.Text = UDim2.fromScale(1, 1), UITheme.FontDisplay, text
	cap.TextColor3, cap.TextXAlignment = accent, Enum.TextXAlignment.Center
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, accent, onClick)
end
local function buildRarityCards(surface: Frame): ()
	local odds, header = EconomyForgeMath.RELIC_ROLL_ODDS, makeLabel(surface, "OddsHeader", 12)
	header.Position, header.Size = UDim2.fromScale(0, 0.19), UDim2.fromScale(1, 0.065)
	header.FontFace, header.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	header.Text = "RELIC ROLL ODDS  ·  MAX ±10% COMBAT DELTA"
	local cards: { { any } } = {
		{ "COMMON", odds.Common * 100, UITheme.StrokeNeutral, UITheme.TextPrimary },
		{ "RARE", odds.Rare * 100, UITheme.ManaFill, UITheme.RunicCrystal },
		{ "EPIC", odds.Epic * 100, UITheme.Elements.Lightning.Primary, UITheme.TextPrimary },
		{ "MYTHIC", odds.Mythic * 100, UITheme.DivineGold, UITheme.DivineGold },
	}
	for idx, info in cards do
		local card, gem, aspect = Instance.new("Frame"), Instance.new("Frame"), Instance.new("UIAspectRatioConstraint")
		card.Name, card.BorderSizePixel, card.BackgroundColor3 = info[1] .. "Card", 0, UITheme.SheenLight
		card.Position, card.Size, card.Parent =
			UDim2.fromScale((idx - 1) * 0.256, 0.27), UDim2.fromScale(0.232, 0.24), surface
		styleBox(card, 6, info[3], false)
		gem.AnchorPoint, gem.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.24)
		gem.Size, gem.Rotation, gem.BackgroundColor3 = UDim2.fromScale(0.11, 0.18), 45, info[4]
		gem.BorderSizePixel, gem.Parent, aspect.AspectRatio, aspect.Parent = 0, card, 1, gem
		local tierLbl, pctLbl = makeLabel(card, "Tier", 11), makeLabel(card, "Percent", 13)
		tierLbl.Position, tierLbl.Size = UDim2.fromScale(0.08, 0.42), UDim2.fromScale(0.84, 0.22)
		tierLbl.FontFace, tierLbl.TextColor3 = UITheme.FontLabel, info[4]
		tierLbl.TextXAlignment, tierLbl.Text = Enum.TextXAlignment.Center, info[1]
		pctLbl.Position, pctLbl.Size = UDim2.fromScale(0.08, 0.66), UDim2.fromScale(0.84, 0.26)
		pctLbl.FontFace, pctLbl.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
		pctLbl.Text = string.format("%.0f%%", info[2])
	end
end
local function buildPitySection(surface: Frame): ()
	local pity, trait = makeLabel(surface, "PityValue", 12), makeLabel(surface, "TraitValue", 12)
	pity.Position, pity.Size = UDim2.fromScale(0, 0.56), UDim2.fromScale(0.58, 0.068)
	pity.FontFace, pity.TextColor3 = UITheme.FontLabel, UITheme.DivineGold
	pity.Text = string.format("PITY: 0 / %d (MYTHIC GUARANTEE)", EconomyForgeMath.PITY_GUARANTEE_THRESHOLD)
	trait.Position, trait.Size = UDim2.fromScale(0.58, 0.56), UDim2.fromScale(0.42, 0.068)
	trait.TextColor3, trait.TextXAlignment = UITheme.TextMuted, Enum.TextXAlignment.Right
	trait.Text, pityLabel, traitLabel = "Equipped Trait: None", pity, trait
	local track, fill, fCorner = Instance.new("Frame"), Instance.new("Frame"), Instance.new("UICorner")
	track.Name, track.BorderSizePixel, track.BackgroundColor3 = "PityTrack", 0, UITheme.BackgroundDeep
	track.Position, track.Size, track.Parent = UDim2.fromScale(0, 0.64), UDim2.fromScale(1, 0.055), surface
	styleBox(track, 4, UITheme.DivineGoldDark, false)
	fill.Name, fill.BorderSizePixel, fill.Size = "PityFill", 0, UDim2.fromScale(0, 1)
	fill.BackgroundColor3, fill.Parent, fCorner.CornerRadius, fCorner.Parent =
		UITheme.DivineGold, track, UDim.new(0, 3), fill
	pityFill = fill
end
local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if typeof(payload.PityCounter) == "number" then
		local count, maxPity = math.max(0, math.floor(payload.PityCounter)), EconomyForgeMath.PITY_GUARANTEE_THRESHOLD
		if pityLabel then
			pityLabel.Text = string.format("PITY: %d / %d (MYTHIC GUARANTEE)", count, maxPity)
		end
		if pityFill then
			UIAnimator.tweenBarFill(pityFill, count / maxPity, 0.18, UITheme.DivineGold)
		end
	end
	if traitLabel and typeof(payload.EquippedTrait) == "string" then
		local traitName = payload.EquippedTrait
		if traitName == "" then
			traitName = "None"
		end
		traitLabel.Text = "Equipped Trait: " .. traitName
	end
end
local function buildChrome(surface: Frame): ()
	local pad, divider = Instance.new("UIPadding"), Instance.new("Frame")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.05, 0), UDim.new(0.05, 0)
	pad.PaddingTop, pad.PaddingBottom, pad.Parent = UDim.new(0.05, 0), UDim.new(0.05, 0), surface
	styleBox(surface, 8, UITheme.DivineGold, true)
	local title = makeLabel(surface, "Title", 18)
	title.Size, title.FontFace, title.TextColor3 = UDim2.fromScale(0.76, 0.11), UITheme.FontDisplay, UITheme.DivineGold
	title.Text, divider.BackgroundColor3 = "RUNE FORGE & RELIC ALTAR", UITheme.DivineGoldDark
	divider.Position, divider.Size, divider.BorderSizePixel, divider.Parent =
		UDim2.fromScale(0, 0.145), UDim2.fromScale(1, 0.005), 0, surface
	addBtn(surface, { "CLOSE", 0.82, 0.01, 0.18, 0.095, 13, UITheme.TextPrimary }, function()
		RuneForgeModal.setVisible(false)
	end)
	addBtn(surface, { "FORGE 5→1", 0, 0.77, 0.475, 0.19, 14, UITheme.RunicCrystal }, function()
		fireRemote("RuneForgeRequest", "Basic", 1)
	end)
	addBtn(surface, { "RELIC ROLL", 0.525, 0.77, 0.475, 0.19, 14, UITheme.DivineGold }, function()
		fireRemote("RelicRollRequest", 1, nil)
	end)
end
function RuneForgeModal.mount(screenGui: ScreenGui): CanvasGroup
	if modalGroup or backdropFrame then
		RuneForgeModal.destroy()
	end
	local veil, panel, surface = Instance.new("Frame"), Instance.new("CanvasGroup"), Instance.new("Frame")
	local constraint = Instance.new("UISizeConstraint")
	veil.Name, veil.Size, veil.ZIndex, veil.Active = "RuneForgeBackdrop", UDim2.fromScale(1, 1), 9, true
	veil.BackgroundColor3, veil.BackgroundTransparency, veil.BorderSizePixel = UITheme.BackgroundDeep, 0.45, 0
	veil.Visible, veil.Parent, backdropFrame = false, screenGui, veil
	panel.Name, panel.AnchorPoint, panel.ZIndex = "RuneForgeModal", Vector2.new(0.5, 0.5), 10
	panel.Position, panel.Size, panel.Visible = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.38, 0.44), false
	panel.BackgroundTransparency, panel.BorderSizePixel, panel.Parent = 1, 0, screenGui
	constraint.MinSize, constraint.MaxSize, constraint.Parent = Vector2.new(480, 320), Vector2.new(640, 420), panel
	surface.Name, surface.Size, surface.BackgroundColor3 = "Surface", UDim2.fromScale(1, 1), UITheme.SheenLight
	surface.BorderSizePixel, surface.Parent = 0, panel
	buildChrome(surface)
	buildRarityCards(surface)
	buildPitySection(surface)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("EconomyStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onEconomySync)
	end
	panel.Destroying:Once(RuneForgeModal.destroy)
	modalGroup = panel
	return panel
end
function RuneForgeModal.setVisible(isOpen: boolean): ()
	if backdropFrame then
		backdropFrame.Visible = isOpen
	end
	if modalGroup then
		modalGroup.Visible = isOpen
		if isOpen then
			UIAnimator.openModal(modalGroup)
		end
	end
end
function RuneForgeModal.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	pityLabel, pityFill, traitLabel = nil, nil, nil
	if backdropFrame then
		backdropFrame:Destroy()
		backdropFrame = nil
	end
	if modalGroup then
		local target = modalGroup
		modalGroup = nil
		if target.Parent then
			target:Destroy()
		end
	end
end
return table.freeze(RuneForgeModal)
