--!strict
-- Modal CanvasGroup editorial de Rune Forge 5->1 y Relic Trait Roll (comparte backdrop único ModalKit).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local RuneForgeModal = {}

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

local function addBtn(parent: GuiObject, spec: { any }, onClick: () -> ()): ()
	ModalKit.addButton(parent, {
		text = spec[1],
		x = spec[2],
		y = spec[3],
		width = spec[4],
		height = spec[5],
		accent = spec[7],
		onClick = onClick,
	}, buttonCleanups)
end

local function buildRarityCards(surface: Frame): ()
	local odds, header = EconomyForgeMath.RELIC_ROLL_ODDS, ModalKit.makeLabel(surface, "OddsHeader", 12)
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
		local card = Instance.new("Frame")
		card.Name, card.BorderSizePixel, card.BackgroundColor3 = info[1] .. "Card", 0, UITheme.SheenLight
		card.Position, card.Size, card.Parent =
			UDim2.fromScale((idx - 1) * 0.256, 0.27), UDim2.fromScale(0.232, 0.24), surface
		ModalKit.styleSurface(card, info[3])
		ModalKit.addDiamond(card, info[4], UDim2.fromScale(0.5, 0.24), 0.22)
		local tierLbl, pctLbl = ModalKit.makeLabel(card, "Tier", 11), ModalKit.makeLabel(card, "Percent", 13)
		tierLbl.Position, tierLbl.Size = UDim2.fromScale(0.08, 0.42), UDim2.fromScale(0.84, 0.22)
		tierLbl.FontFace, tierLbl.TextColor3 = UITheme.FontLabel, info[4]
		tierLbl.TextXAlignment, tierLbl.Text = Enum.TextXAlignment.Center, info[1]
		pctLbl.Position, pctLbl.Size = UDim2.fromScale(0.08, 0.66), UDim2.fromScale(0.84, 0.26)
		pctLbl.FontFace, pctLbl.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
		pctLbl.Text = string.format("%.0f%%", info[2])
	end
end

local function buildPitySection(surface: Frame): ()
	local pity, trait = ModalKit.makeLabel(surface, "PityValue", 12), ModalKit.makeLabel(surface, "TraitValue", 12)
	pity.Position, pity.Size = UDim2.fromScale(0, 0.56), UDim2.fromScale(0.58, 0.068)
	pity.FontFace, pity.TextColor3 = UITheme.FontLabel, UITheme.DivineGold
	pity.Text = string.format("PITY: 0 / %d (MYTHIC GUARANTEE)", EconomyForgeMath.PITY_GUARANTEE_THRESHOLD)
	trait.Position, trait.Size = UDim2.fromScale(0.58, 0.56), UDim2.fromScale(0.42, 0.068)
	trait.TextColor3, trait.TextXAlignment = UITheme.TextMuted, Enum.TextXAlignment.Right
	trait.Text, pityLabel, traitLabel = "Equipped Trait: None", pity, trait
	pityFill = ModalKit.makeBar(surface, UDim2.fromScale(0, 0.64), UDim2.fromScale(1, 0.055), UITheme.DivineGold)
	if pityFill then
		pityFill.Size = UDim2.fromScale(0, 1)
	end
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
	ModalKit.styleSurface(surface, UITheme.DivineGold)
	local title = ModalKit.makeLabel(surface, "Title", 18)
	title.Size, title.FontFace = UDim2.fromScale(0.82, 0.11), UITheme.FontDisplay
	title.TextColor3, title.Text = UITheme.DivineGold, "RUNE FORGE & RELIC ALTAR"
	divider.BackgroundColor3 = UITheme.DivineGoldDark
	divider.Position, divider.Size, divider.BorderSizePixel, divider.Parent =
		UDim2.fromScale(0, 0.145), UDim2.fromScale(1, 0.005), 0, surface
	addBtn(surface, { "X", 0.88, 0.005, 0.12, 0.10, 13, UITheme.DivineGold }, function()
		RuneForgeModal.setVisible(false)
		ModalKit.notifyClosed("SHOP")
	end)
	addBtn(surface, { "FORGE 5→1", 0, 0.77, 0.475, 0.19, 14, UITheme.RunicCrystal }, function()
		fireRemote("RuneForgeRequest", "Basic", 1)
	end)
	addBtn(surface, { "RELIC ROLL", 0.525, 0.77, 0.475, 0.19, 14, UITheme.DivineGold }, function()
		fireRemote("RelicRollRequest", 1, nil)
	end)
end

function RuneForgeModal.mount(screenGui: ScreenGui): CanvasGroup
	if modalGroup then
		RuneForgeModal.destroy()
	end
	local panel, surface = Instance.new("CanvasGroup"), Instance.new("Frame")
	panel.Name, panel.AnchorPoint, panel.ZIndex = "RuneForgeModal", Vector2.new(0.5, 0.5), 12
	panel.Position, panel.Size, panel.Visible = UDim2.fromScale(0.5, 0.455), UDim2.fromScale(0.46, 0.48), false
	panel.BackgroundTransparency, panel.BorderSizePixel, panel.Parent = 1, 0, screenGui
	ModalKit.constrain(panel, Vector2.new(500, 320), Vector2.new(680, 420))
	surface.Name, surface.Size, surface.Active = "Surface", UDim2.fromScale(1, 1), true
	surface.BackgroundColor3, surface.BorderSizePixel, surface.Parent = UITheme.SheenLight, 0, panel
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
	if not modalGroup then
		return
	end
	if isOpen then
		modalGroup.Visible = true
		UIAnimator.openModal(modalGroup)
	else
		modalGroup.Visible = false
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
	if modalGroup then
		local target = modalGroup
		modalGroup = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(RuneForgeModal)
