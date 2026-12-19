--!strict
-- Arcane Grimoire (Reference-First): 7 elementos, círculo de maestría, 5 hechizos y 3 ramas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local GrimoireBodyView = require(script.Parent.GrimoireBodyView)

local GrimoireModal = {}

local panel: CanvasGroup? = nil
local subtitleLabel: TextLabel?, equipCaption: TextLabel? = nil, nil
local centerRefs: GrimoireBodyView.CenterRefs? = nil
local tabBars: { [string]: Frame }, branchStrokes: { [string]: UIStroke } = {}, {}
local selectedElement = "Fire"
local onEquipCallback: ((string) -> ())? = nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local ELEMENTS = { "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" }
local BRANCHES: { GrimoireBodyView.BranchDef } = {
	{ Label = "OFFENSIVE", Id = "Offensive", Stat = "+8% DMG", Fill = 0.72, Accent = "HealthFill" },
	{ Label = "TACTICAL", Id = "Tactical", Stat = "-8% CD", Fill = 0.58, Accent = "RunicCrystal" },
	{ Label = "KINETIC", Id = "Kinetic", Stat = "+8% SPD", Fill = 0.64, Accent = "DivineGold" },
}

local function refreshElementView(): ()
	local upper = string.upper(selectedElement)
	if subtitleLabel then
		subtitleLabel.Text = upper .. " MASTERY  ·  7 ELEMENTS"
	end
	if equipCaption then
		equipCaption.Text = "EQUIP " .. upper
	end
	for elem, bar in tabBars do
		bar.Visible = elem == selectedElement
	end
	if not centerRefs then
		return
	end
	for slot = 1, 5 do
		local row = centerRefs.KitRows[slot]
		local def = SpellDefinitions[selectedElement .. "_" .. tostring(slot)]
		if row and def then
			row.Text = string.format("%d. %s  (%d DMG · %.1fs)", slot, def.Name, def.Damage, def.Cooldown)
		end
	end
end

local function onPickElement(elem: string): ()
	selectedElement = elem
	refreshElementView()
end

local function selectBranch(branchId: string): ()
	for id, stroke in branchStrokes do
		if id == branchId then
			stroke.Color, stroke.Thickness = UITheme.DivineGold, 2.2
		else
			stroke.Color, stroke.Thickness = UITheme.StrokeNeutral, 1.4
		end
	end
	ModalKit.fireRemote("MasteryUpgradeRequest", { branch = branchId, element = selectedElement })
end

local function onEquipClick(): ()
	ModalKit.fireRemote("SelectElementRequest", { elementId = selectedElement })
	if onEquipCallback then
		onEquipCallback(selectedElement)
	end
end

local function onCloseClick(): ()
	GrimoireModal.setVisible(false)
	ModalKit.notifyClosed("GRIMOIRE")
end

local function buildChrome(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "Title", 20)
	title.Size, title.FontFace = UDim2.fromScale(0.52, 0.09), UITheme.FontDisplay
	title.TextColor3, title.Text = UITheme.DivineGold, "ARCANE GRIMOIRE"
	subtitleLabel = ModalKit.makeLabel(surface, "Subtitle", 12)
	subtitleLabel.Position, subtitleLabel.Size = UDim2.fromScale(0.50, 0.015), UDim2.fromScale(0.39, 0.07)
	subtitleLabel.FontFace, subtitleLabel.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Right
	local closeSpec: ModalKit.ButtonSpec = {
		text = "X",
		x = 0.92,
		y = 0,
		width = 0.08,
		height = 0.09,
		accent = UITheme.DivineGold,
		onClick = onCloseClick,
	}
	ModalKit.addButton(surface, closeSpec, buttonCleanups)
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "HeaderRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, 0.112), UDim2.fromScale(1, 0.004)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, surface
end

local function onMasterySync(payload: any): ()
	if typeof(payload) ~= "table" or not centerRefs then
		return
	end
	if typeof(payload.level) == "number" then
		local maxLv = MasteryFusionMath.MAX_MASTERY_LEVEL
		local lv = math.clamp(math.floor(payload.level), 1, maxLv)
		centerRefs.LevelLabel.Text = "LV. " .. tostring(lv) .. " / " .. tostring(maxLv)
		UIAnimator.tweenBarFill(centerRefs.XpFill, lv / maxLv, 0.2, UITheme.DivineGold)
	end
	if typeof(payload.circleTier) == "number" then
		local aura = " · AURA LOCKED"
		if payload.auraUnlocked == true then
			aura = " · AURA ACTIVE"
		end
		centerRefs.TierLabel.Text = "CIRCLE TIER " .. tostring(payload.circleTier) .. aura
	end
end

function GrimoireModal.mount(screenGui: ScreenGui, onEquip: ((string) -> ())?): CanvasGroup
	if panel then
		GrimoireModal.destroy()
	end
	onEquipCallback = onEquip
	-- Error #19: CanvasGroup transparente + Frame("Surface") gestionado por ModalKit.createShell.
	local bounds = { Vector2.new(650, 400), Vector2.new(960, 580) }
	local root, surface = ModalKit.createShell(screenGui, "GrimoireModal", UDim2.fromScale(0.72, 0.64), bounds)
	buildChrome(surface)
	tabBars = GrimoireBodyView.buildSidebar(surface, ELEMENTS, onPickElement, buttonCleanups)
	centerRefs = GrimoireBodyView.buildCenterChamber(surface)
	local branchActions: GrimoireBodyView.BranchActions = {
		OnSelect = selectBranch,
		OnEquip = onEquipClick,
		Cleanups = buttonCleanups,
	}
	branchStrokes, equipCaption = GrimoireBodyView.buildBranchPanel(surface, BRANCHES, branchActions)
	refreshElementView()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("MasteryStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onMasterySync)
	end
	root.Destroying:Once(GrimoireModal.destroy)
	panel = root
	return root
end

function GrimoireModal.setVisible(isOpen: boolean): ()
	if not panel then
		return
	end
	if isOpen then
		panel.Visible = true
		UIAnimator.openModal(panel)
	else
		panel.Visible = false
	end
end

function GrimoireModal.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(tabBars)
	table.clear(branchStrokes)
	subtitleLabel, equipCaption, centerRefs = nil, nil, nil
	if panel then
		local target = panel
		panel = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(GrimoireModal)
