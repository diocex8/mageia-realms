--!strict
-- Modal CanvasGroup editorial de Rune Forge 5->1 multi-tier y Relic Trait Roll con feedback reactivo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)
local RuneForgeModal = {}

local SOURCE_TIERS = { "Basic", "Intermediate", "Master" }
local NEXT_TIER: { [string]: string } = { Basic = "Intermediate", Intermediate = "Master", Master = "Arcane" }
local modalGroup: CanvasGroup? = nil
local pityLabel: TextLabel?, pityFill: Frame?, traitLabel: TextLabel? = nil, nil, nil
local feedbackLabel: TextLabel?, tierCaption: TextLabel? = nil, nil
local selectedTierIdx, essencesBalance = 1, 100
local runeBalances: { [string]: number } = { Basic = 100, Intermediate = 0, Master = 0, Arcane = 0 }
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

local function setFeedback(text: string, isError: boolean): ()
	if feedbackLabel then
		feedbackLabel.Text = text
		feedbackLabel.TextColor3 = isError and UITheme.HealthGlow or UITheme.RunicCrystal
	end
end

local function addBtn(parent: GuiObject, spec: { any }, onClick: () -> ()): TextButton
	return ModalKit.addButton(parent, {
		text = spec[1],
		x = spec[2],
		y = spec[3],
		width = spec[4],
		height = spec[5],
		accent = spec[7],
		onClick = onClick,
	}, buttonCleanups)
end

local function refreshTierLabel(): ()
	local src = SOURCE_TIERS[selectedTierIdx]
	if tierCaption then
		tierCaption.Text = string.format("TIER: %s → %s", string.upper(src), string.upper(NEXT_TIER[src]))
	end
end

local function buildRarityCards(surface: Frame): ()
	local odds, header = EconomyForgeMath.RELIC_ROLL_ODDS, ModalKit.makeLabel(surface, "OddsHeader", 12)
	header.Position, header.Size = UDim2.fromScale(0, 0.17), UDim2.fromScale(1, 0.06)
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
			UDim2.fromScale((idx - 1) * 0.256, 0.245), UDim2.fromScale(0.232, 0.225), surface
		ModalKit.styleSurface(card, info[3])
		MagitecKit.createAtlasBadge(card, SpriteAtlasCatalog.rarity(info[1]), UDim2.fromScale(0.5, 0.24), 0.34)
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
	pity.Position, pity.Size = UDim2.fromScale(0, 0.50), UDim2.fromScale(0.58, 0.062)
	pity.FontFace, pity.TextColor3 = UITheme.FontLabel, UITheme.DivineGold
	pity.Text = string.format("PITY: 0 / %d (MYTHIC GUARANTEE)", EconomyForgeMath.PITY_GUARANTEE_THRESHOLD)
	trait.Position, trait.Size = UDim2.fromScale(0.58, 0.50), UDim2.fromScale(0.42, 0.062)
	trait.TextColor3, trait.TextXAlignment = UITheme.TextMuted, Enum.TextXAlignment.Right
	trait.Text, pityLabel, traitLabel = "Equipped Trait: None", pity, trait
	pityFill = ModalKit.makeBar(surface, UDim2.fromScale(0, 0.57), UDim2.fromScale(1, 0.048), UITheme.DivineGold)
	if pityFill then
		pityFill.Size = UDim2.fromScale(0, 1)
	end
	local fb = ModalKit.makeLabel(surface, "FeedbackLabel", 11)
	fb.Position, fb.Size = UDim2.fromScale(0, 0.63), UDim2.fromScale(0.52, 0.085)
	fb.FontFace, fb.TextColor3, fb.Text = UITheme.FontLabel, UITheme.RunicCrystal, "Select tier & forge 5→1 or roll"
	feedbackLabel = fb
	local btn = addBtn(
		surface,
		{ "TIER: BASIC → INT", 0.54, 0.63, 0.46, 0.095, 11, UITheme.DivineGoldDark },
		function()
			selectedTierIdx = (selectedTierIdx % #SOURCE_TIERS) + 1
			refreshTierLabel()
		end
	)
	local cap = btn:FindFirstChild("Caption")
	tierCaption = (cap and cap:IsA("TextLabel")) and cap or nil
	refreshTierLabel()
end

local function updateBalances(payload: any): ()
	if typeof(payload.Essences) == "number" then
		essencesBalance = payload.Essences
	end
	if typeof(payload.Runes) == "table" then
		for _, tier in EconomyForgeMath.RUNE_TIERS do
			if typeof(payload.Runes[tier]) == "number" then
				runeBalances[tier] = payload.Runes[tier]
			end
		end
	end
end

local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	updateBalances(payload)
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
		traitLabel.Text = "Equipped Trait: " .. (payload.EquippedTrait ~= "" and payload.EquippedTrait or "None")
	end
end

local function buildChrome(surface: Frame): ()
	local divider = Instance.new("Frame")
	local title = ModalKit.makeLabel(surface, "Title", 18)
	title.Size, title.FontFace = UDim2.fromScale(0.82, 0.11), UITheme.FontDisplay
	title.TextColor3, title.Text = UITheme.DivineGold, "RUNE FORGE & RELIC ALTAR"
	divider.BackgroundColor3 = UITheme.DivineGoldDark
	divider.Position, divider.Size, divider.BorderSizePixel, divider.Parent =
		UDim2.fromScale(0, 0.135), UDim2.fromScale(1, 0.005), 0, surface
	addBtn(surface, { "X", 0.88, 0.005, 0.12, 0.10, 13, UITheme.DivineGold }, function()
		RuneForgeModal.setVisible(false)
		ModalKit.notifyClosed("SHOP")
	end)
	addBtn(surface, { "FORGE 5→1", 0, 0.77, 0.475, 0.19, 14, UITheme.RunicCrystal }, function()
		local tier = SOURCE_TIERS[selectedTierIdx]
		if (runeBalances[tier] or 0) < EconomyForgeMath.FORGE_COST then
			setFeedback(string.format("Need %d %s Runes", EconomyForgeMath.FORGE_COST, tier), true)
			return
		end
		setFeedback(string.format("Forging 5 %s → 1 %s", tier, NEXT_TIER[tier]), false)
		fireRemote("RuneForgeRequest", tier, 1)
	end)
	addBtn(surface, { "RELIC ROLL", 0.525, 0.77, 0.475, 0.19, 14, UITheme.DivineGold }, function()
		if essencesBalance < 50 then
			setFeedback("Need 50 Essences to roll", true)
			return
		end
		setFeedback("Rolling Relic Trait (50 Essences)...", false)
		fireRemote("RelicRollRequest", 1, nil)
	end)
end

function RuneForgeModal.mount(screenGui: ScreenGui): CanvasGroup
	if modalGroup then
		RuneForgeModal.destroy()
	end
	local bounds = { Vector2.new(500, 340), Vector2.new(680, 440) }
	local panel, surface = ModalKit.createShell(screenGui, "RuneForgeModal", UDim2.fromScale(0.46, 0.50), bounds)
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
	pityLabel, pityFill, traitLabel, feedbackLabel, tierCaption = nil, nil, nil, nil, nil
	if modalGroup and modalGroup.Parent then
		modalGroup:Destroy()
	end
	modalGroup = nil
end
return table.freeze(RuneForgeModal)
