--!strict
-- Arcane Grimoire reactivo: 7 elementos, [LOCKED] + LockedTooltip, maestría, presets y 3 ramas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local GrimoireBodyView = require(script.Parent.GrimoireBodyView)
local LoadoutPresetBar = require(script.Parent.LoadoutPresetBar)
local GrimoireModal = {}

local panel: CanvasGroup?, subtitleLabel: TextLabel?, equipCaption: TextLabel? = nil, nil, nil
local centerRefs: GrimoireBodyView.CenterRefs? = nil
local tabBars: { [string]: Frame }, tabCaptions: { [string]: TextLabel } = {}, {}
local branchStrokes: { [string]: UIStroke } = {}
local unlockedMap: { [string]: boolean }, masteryMap: { [string]: number } = { Fire = true }, { Fire = 1 }
local selectedElement, connections, buttonCleanups = "Fire", {}, {}
local onEquipCallback: ((string) -> ())?, onLoadoutCallback: (({ string }) -> ())? = nil, nil
local ELEMENTS = { "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" }
local BRANCHES: { GrimoireBodyView.BranchDef } = {
	{ Label = "OFFENSIVE", Id = "Offensive", Stat = "+8% DMG", Fill = 0.72, Accent = "HealthFill" },
	{ Label = "TACTICAL", Id = "Tactical", Stat = "-8% CD", Fill = 0.58, Accent = "RunicCrystal" },
	{ Label = "KINETIC", Id = "Kinetic", Stat = "+8% SPD", Fill = 0.64, Accent = "DivineGold" },
}

local function formatLockedReason(elem: string): string
	local recipe = MasteryFusionMath.FUSION_RECIPES[elem]
	if recipe then
		local reqLv = MasteryFusionMath.FUSION_MASTERY_REQUIREMENT
		return string.format(
			"LOCKED · %s+%s Lv.%d · %d Int · %d E",
			recipe.parents[1],
			recipe.parents[2],
			reqLv,
			recipe.runeCost,
			recipe.essenceCost
		)
	end
	return "LOCKED · Unlock this element first"
end
local function refreshCenterDetails(isUnlocked: boolean): ()
	if not centerRefs then
		return
	end
	local maxLv = MasteryFusionMath.MAX_MASTERY_LEVEL
	local lv = math.clamp(math.floor(masteryMap[selectedElement] or 1), 1, maxLv)
	centerRefs.LevelLabel.Text = "LV. " .. tostring(lv) .. " / " .. tostring(maxLv)
	UIAnimator.tweenBarFill(centerRefs.XpFill, lv / maxLv, 0.2, UITheme.DivineGold)
	centerRefs.LockedTooltip.Visible = not isUnlocked
	if not isUnlocked then
		centerRefs.LockedTooltip.Text = formatLockedReason(selectedElement)
	end
	for slot = 1, 5 do
		local row, def = centerRefs.KitRows[slot], SpellDefinitions[selectedElement .. "_" .. tostring(slot)]
		if row and def then
			row.Text = string.format("%d. %s  (%d DMG · %.1fs)", slot, def.Name, def.Damage, def.Cooldown)
		end
	end
end
local function refreshElementView(): ()
	local upper, isUnlocked = string.upper(selectedElement), unlockedMap[selectedElement] == true
	if subtitleLabel then
		subtitleLabel.Text = upper .. " MASTERY  ·  7 ELEMENTS"
	end
	if equipCaption then
		equipCaption.Text = isUnlocked and ("EQUIP " .. upper) or (upper .. " [LOCKED]")
	end
	for elem, bar in tabBars do
		bar.Visible = elem == selectedElement
	end
	for elem, caption in tabCaptions do
		caption.Text = unlockedMap[elem] == true and string.upper(elem) or (string.upper(elem) .. " [LOCKED]")
	end
	refreshCenterDetails(isUnlocked)
end
local function onPickElement(elem: string): ()
	selectedElement = elem
	refreshElementView()
end
local function selectBranch(branchId: string): ()
	for id, stroke in branchStrokes do
		stroke.Color = (id == branchId) and UITheme.DivineGold or UITheme.StrokeNeutral
		stroke.Thickness = (id == branchId) and 2.2 or 1.4
	end
	ModalKit.fireRemote("MasteryUpgradeRequest", { branch = branchId, element = selectedElement })
end
local function onEquipClick(): ()
	ModalKit.fireRemote("SelectElementRequest", { elementId = selectedElement })
	if unlockedMap[selectedElement] ~= true and centerRefs then
		centerRefs.LockedTooltip.Visible, centerRefs.LockedTooltip.Text = true, formatLockedReason(selectedElement)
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
	ModalKit.addButton(surface, {
		text = "X",
		x = 0.92,
		y = 0,
		width = 0.08,
		height = 0.09,
		accent = UITheme.DivineGold,
		onClick = onCloseClick,
	}, buttonCleanups)
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "HeaderRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, 0.112), UDim2.fromScale(1, 0.004)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, surface
end
local function syncLoadoutAndTier(payload: any): ()
	if typeof(payload.loadout) == "table" then
		LoadoutPresetBar.setLoadout(payload.loadout)
		if onLoadoutCallback then
			onLoadoutCallback(payload.loadout)
		end
	end
	if typeof(payload.activePreset) == "number" then
		LoadoutPresetBar.setActivePreset(payload.activePreset)
	end
	if centerRefs and typeof(payload.circleTier) == "number" then
		local aura = payload.auraUnlocked == true and " · AURA ACTIVE" or " · AURA LOCKED"
		centerRefs.TierLabel.Text = "CIRCLE TIER " .. tostring(payload.circleTier) .. aura
	end
end
local function onMasterySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	unlockedMap = typeof(payload.unlocked) == "table" and payload.unlocked or unlockedMap
	masteryMap = typeof(payload.mastery) == "table" and payload.mastery or masteryMap
	if typeof(payload.equipped) == "string" and onEquipCallback then
		onEquipCallback(payload.equipped)
	end
	syncLoadoutAndTier(payload)
	refreshElementView()
	if typeof(payload.rejectedElement) == "string" and centerRefs then
		centerRefs.LockedTooltip.Visible = true
		centerRefs.LockedTooltip.Text = formatLockedReason(payload.rejectedElement)
	end
end
local function getSelectedElement(): string
	return selectedElement
end
local function finishMount(root: CanvasGroup, surface: Frame): ()
	local branchPanel = surface:FindFirstChild("BranchPanel")
	if branchPanel and branchPanel:IsA("Frame") then
		LoadoutPresetBar.mount(branchPanel, LoadoutPresetBar.makeDefaultCallbacks(getSelectedElement, buttonCleanups))
	end
	refreshElementView()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("MasteryStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onMasterySync)
	end
	root.Destroying:Once(GrimoireModal.destroy)
	panel = root
end
function GrimoireModal.mount(
	screenGui: ScreenGui,
	onEquip: ((string) -> ())?,
	onLoadout: (({ string }) -> ())?
): CanvasGroup
	if panel then
		GrimoireModal.destroy()
	end
	onEquipCallback, onLoadoutCallback = onEquip, onLoadout
	-- Error #19: CanvasGroup transparente + Frame("Surface") gestionado por ModalKit.createShell.
	local bounds = { Vector2.new(640, 360), Vector2.new(940, 520) }
	local root, surface = ModalKit.createShell(screenGui, "GrimoireModal", UDim2.fromScale(0.70, 0.58), bounds)
	buildChrome(surface)
	tabBars, tabCaptions = GrimoireBodyView.buildSidebar(surface, ELEMENTS, onPickElement, buttonCleanups)
	centerRefs = GrimoireBodyView.buildCenterChamber(surface)
	local actions = { OnSelect = selectBranch, OnEquip = onEquipClick, Cleanups = buttonCleanups }
	branchStrokes, equipCaption = GrimoireBodyView.buildBranchPanel(surface, BRANCHES, actions)
	finishMount(root, surface)
	return root
end
function GrimoireModal.setVisible(isOpen: boolean): ()
	if panel then
		panel.Visible = isOpen
		if isOpen then
			UIAnimator.openModal(panel)
		end
	end
end
local function cleanupLists(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(tabBars)
	table.clear(tabCaptions)
	table.clear(branchStrokes)
end
function GrimoireModal.destroy(): ()
	cleanupLists()
	subtitleLabel, equipCaption, centerRefs = nil, nil, nil
	if panel and panel.Parent then
		panel:Destroy()
	end
	panel = nil
end
return table.freeze(GrimoireModal)
