--!strict
-- Arcane Grimoire Libro Vivo dibujado a mano (hojas reales + surco central + 3D + REQ-M6-07).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local Themes = require(ReplicatedStorage.Shared.GrimoireElementThemes)
local ModalKit, ModalHeaderTitle =
	require(ReplicatedStorage.Shared.UI.ModalKit), require(ReplicatedStorage.Shared.UI.ModalHeaderTitle)
local AudioController = require(script.Parent.Parent.AudioController)
local GrimoireBookStage, GrimoireBodyView =
	require(script.Parent.GrimoireBookStage), require(script.Parent.GrimoireBodyView)
local GrimoireRankStyle, GrimoireSpreadLeft =
	require(script.Parent.GrimoireRankStyle), require(script.Parent.GrimoireSpreadLeft)
local LoadoutPresetBar = require(script.Parent.LoadoutPresetBar)
local GrimoireModal = {}

local panel: CanvasGroup?, subtitleLabel: TextLabel?, equipCaption: TextLabel? = nil, nil, nil
local centerRefs: GrimoireBodyView.CenterRefs?, surfaceStroke: UIStroke? = nil, nil
local spreadFrame: Frame?, pageThemeRefs: GrimoireRankStyle.PageThemeRefs? = nil, nil
local tabBars: { [string]: Frame }, tabCaptions: { [string]: TextLabel }, branchStrokes: { [string]: UIStroke } =
	{}, {}, {}
local unlockedMap: { [string]: boolean }, masteryMap: { [string]: number } = { Fire = true }, { Fire = 1 }
local selectedElement, lastSyncedEquipped, connections, buttonCleanups = "Fire", "Fire", {}, {}
local onEquipCallback: ((string) -> ())?, onLoadoutCallback: (({ string }) -> ())? = nil, nil
local BRANCHES: { GrimoireBodyView.BranchDef } = {
	{ Label = "OFFENSIVE", Id = "Offensive", Stat = "+8% DMG", Fill = 0.72, Accent = "HealthFill" },
	{ Label = "TACTICAL", Id = "Tactical", Stat = "-8% CD", Fill = 0.58, Accent = "RunicCrystal" },
	{ Label = "KINETIC", Id = "Kinetic", Stat = "+8% SPD", Fill = 0.64, Accent = "DivineGold" },
}
local function refreshElementView(): ()
	local upper, isUnlocked = string.upper(selectedElement), unlockedMap[selectedElement] == true
	if subtitleLabel then
		subtitleLabel.Text = upper .. " CODEX · 7 ELEMENTS"
	end
	if equipCaption then
		equipCaption.Text = isUnlocked and ("EQUIP " .. upper) or (upper .. " [LOCKED]")
	end
	for elem, bar in tabBars do
		bar.Visible = elem == selectedElement
	end
	for elem, caption in tabCaptions do
		caption.Text = string.upper(elem)
		caption.TextColor3 = unlockedMap[elem] == true and UITheme.SheenLight or UITheme.TextMuted
	end
	if pageThemeRefs then
		GrimoireRankStyle.applyElementPageTheme(pageThemeRefs, selectedElement)
	end
	if centerRefs then
		local lv = masteryMap[selectedElement] or 1
		GrimoireSpreadLeft.refreshCenter(centerRefs, selectedElement, lv, isUnlocked)
		local ratio = math.clamp(math.floor(lv) / MasteryFusionMath.MAX_MASTERY_LEVEL, 0, 1)
		UIAnimator.tweenBarFill(centerRefs.XpFill, ratio, 0.2, UITheme.InkGold)
	end
end
local function turnToElement(elem: string, explicitDir: number?): ()
	local dir = explicitDir or (Themes.indexOf(elem) >= Themes.indexOf(selectedElement) and 1 or -1)
	selectedElement = elem
	AudioController.playUiSfx("BookFlip")
	GrimoireBookStage.playPageFlip(elem, dir)
	GrimoireRankStyle.playPageFlipVisual(spreadFrame, elem, dir)
	GrimoireRankStyle.flashBorder(surfaceStroke, elem)
	refreshElementView()
end
local function onStepPage(delta: number): ()
	turnToElement(Themes.byIndex(Themes.indexOf(selectedElement) + delta), delta)
end
local function selectBranch(branchId: string): ()
	for id, stroke in branchStrokes do
		stroke.Color, stroke.Thickness =
			(id == branchId) and UITheme.InkGold or UITheme.InkRule, (id == branchId) and 2.2 or 1.4
	end
	ModalKit.fireRemote("MasteryUpgradeRequest", { branch = branchId, element = selectedElement })
end
local function onEquipClick(): ()
	ModalKit.fireRemote("SelectElementRequest", { elementId = selectedElement })
	if unlockedMap[selectedElement] ~= true and centerRefs then
		centerRefs.LockedTooltip.Visible, centerRefs.LockedTooltip.Text =
			true, GrimoireRankStyle.formatLockedReason(selectedElement)
	end
end
local function onCloseClick(): ()
	GrimoireModal.setVisible(false)
	ModalKit.notifyClosed("GRIMOIRE")
end
local function buildChrome(surface: Frame): ()
	local hdr = { UDim2.fromScale(0.24, -0.025), UDim2.fromScale(0.52, 0.125) }
	ModalHeaderTitle.mount(surface, "Grimoire", "ARCANE GRIMOIRE", hdr)
	subtitleLabel = ModalKit.makeLabel(surface, "Subtitle", 10)
	subtitleLabel.Position, subtitleLabel.Size, subtitleLabel.ZIndex =
		UDim2.fromScale(0.03, 0.015), UDim2.fromScale(0.24, 0.056), 6
	subtitleLabel.FontFace, subtitleLabel.TextColor3 = UITheme.FontLabel, UITheme.FiligreeGold
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
	subtitleLabel.BackgroundColor3, subtitleLabel.BackgroundTransparency = UITheme.BackgroundDeep, 0.25
	subtitleLabel.TextStrokeColor3, subtitleLabel.TextStrokeTransparency = UITheme.BackgroundDeep, 0.3
	local spec = {
		text = "X",
		x = 0.905,
		y = 0.005,
		width = 0.065,
		height = 0.078,
		accent = UITheme.DivineGold,
		onClick = onCloseClick,
	}
	ModalKit.addButton(surface, spec, buttonCleanups)
end
local function syncLoadoutAndTier(payload: any): ()
	if typeof(payload.loadout) == "table" then
		LoadoutPresetBar.setLoadout(payload.loadout)
		if onLoadoutCallback then
			onLoadoutCallback(payload.loadout)
		end
	end
	if typeof(payload.equipped) == "string" and payload.equipped ~= lastSyncedEquipped then
		lastSyncedEquipped = payload.equipped
		if onEquipCallback then
			onEquipCallback(payload.equipped)
		end
	end
	if typeof(payload.activePreset) == "number" then
		LoadoutPresetBar.setActivePreset(payload.activePreset)
	end
	if centerRefs and typeof(payload.circleTier) == "number" then
		centerRefs.TierLabel.Text = "CIRCLE TIER "
			.. tostring(payload.circleTier)
			.. (payload.auraUnlocked == true and " · AURA ACTIVE" or " · AURA LOCKED")
	end
end
local function onMasterySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	unlockedMap = typeof(payload.unlocked) == "table" and payload.unlocked or unlockedMap
	masteryMap = typeof(payload.mastery) == "table" and payload.mastery or masteryMap
	syncLoadoutAndTier(payload)
	refreshElementView()
	if typeof(payload.rejectedElement) == "string" and centerRefs then
		centerRefs.LockedTooltip.Visible, centerRefs.LockedTooltip.Text =
			true, GrimoireRankStyle.formatLockedReason(payload.rejectedElement)
	end
end
local function getSelectedElement(): string
	return selectedElement
end
local function mountSpread(surface: Frame): ()
	local handlers = { OnPick = turnToElement, OnStep = onStepPage }
	local folio
	tabBars, tabCaptions, folio =
		GrimoireBodyView.buildRibbonBar(surface, Themes.ELEMENT_ORDER, handlers, buttonCleanups)
	local leftPage, chapter, school, wm
	spreadFrame, centerRefs, leftPage, chapter, school, wm = GrimoireBodyView.buildSpread(surface)
	local actions = { OnSelect = selectBranch, OnEquip = onEquipClick, Cleanups = buttonCleanups }
	local rightPage, lore, pill
	rightPage, branchStrokes, equipCaption, lore, pill = GrimoireBodyView.buildRightPage(spreadFrame, BRANCHES, actions)
	local pages = { leftPage, rightPage, chapter, school, lore, pill, wm }
	pageThemeRefs = GrimoireSpreadLeft.buildThemeRefs(folio, spreadFrame, pages)
	LoadoutPresetBar.mount(rightPage, LoadoutPresetBar.makeDefaultCallbacks(getSelectedElement, buttonCleanups))
end
local SHELL_SIZE, SHELL_BOUNDS = UDim2.fromScale(0.84, 0.84), { Vector2.new(690, 460), Vector2.new(1080, 720) }
local function bindSyncRemote(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("MasteryStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onMasterySync)
	end
end
function GrimoireModal.mount(screenGui: ScreenGui, onEquip: ((string) -> ())?, onLoadout: (({ string }) -> ())?)
	if panel then
		GrimoireModal.destroy()
	end
	onEquipCallback, onLoadoutCallback = onEquip, onLoadout
	local root, surface = ModalKit.createShell(screenGui, "GrimoireModal", SHELL_SIZE, SHELL_BOUNDS)
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio, ratio.Parent = 1.32, root
	GrimoireSpreadLeft.stripShellBackdrop(root, "Surface")
	GrimoireBookStage.mount(root)
	GrimoireSpreadLeft.mountBookArtwork(surface)
	buildChrome(surface)
	mountSpread(surface)
	refreshElementView()
	bindSyncRemote()
	root.Destroying:Once(GrimoireModal.destroy)
	panel = root
	return root
end
function GrimoireModal.setVisible(isOpen: boolean): ()
	if not panel then
		return
	end
	panel.Visible = isOpen
	GrimoireBookStage.setVisible(isOpen)
	if isOpen then
		GrimoireBookStage.playOpen(selectedElement)
		GrimoireRankStyle.playBookOpen(panel, surfaceStroke, selectedElement)
		AudioController.playUiSfx("BookFlip")
		UIAnimator.openModal(panel)
	end
end
function GrimoireModal.destroy(): ()
	for _, c in connections do
		c:Disconnect()
	end
	for _, f in buttonCleanups do
		f()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(tabBars)
	table.clear(tabCaptions)
	table.clear(branchStrokes)
	GrimoireBookStage.destroy()
	GrimoireRankStyle.bindTurningLeaf(nil)
	subtitleLabel, equipCaption, centerRefs, surfaceStroke, spreadFrame, pageThemeRefs = nil, nil, nil, nil, nil, nil
	if panel and panel.Parent then
		panel:Destroy()
	end
	panel = nil
end
return table.freeze(GrimoireModal)
