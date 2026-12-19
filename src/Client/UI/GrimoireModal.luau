--!strict
-- Grimorio Vivo Reference-First (Variant A): 7 elementos, maestría 1..50, 3 ramas y círculo evolutivo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local GrimoireModal = {}

local backdrop: Frame? = nil
local panel: CanvasGroup? = nil
local levelLabel: TextLabel? = nil
local tierLabel: TextLabel? = nil
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

local ELEMENTS = { "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" }
local BRANCHES = {
	{ Label = "OFFENSIVE", Id = "Offensive" },
	{ Label = "TACTICAL", Id = "Tactical" },
	{ Label = "KINETIC", Id = "Kinetic" },
}

local function fireRemote(name: string, payload: any): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(payload)
	end
end

local function makeLabel(parent: GuiObject, name: string, maxPx: number): TextLabel
	return ModalKit.makeLabel(parent, name, maxPx)
end

local function styleSurface(target: GuiObject, accent: Color3): ()
	ModalKit.styleSurface(target, accent)
end

local function addButton(parent: GuiObject, spec: ModalKit.ButtonSpec): ()
	ModalKit.addButton(parent, spec, buttonCleanups)
end

local function buildElementList(surface: Frame): ()
	local header = makeLabel(surface, "ElementsHeader", 12)
	header.Position, header.Size = UDim2.fromScale(0.03, 0.32), UDim2.fromScale(0.44, 0.06)
	header.FontFace, header.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	header.Text = "ELEMENT GRIMOIRE  ·  7 KITS"
	for index, element in ELEMENTS do
		local accent = UITheme.getElementPalette(element).Primary
		addButton(surface, {
			text = "EQUIP " .. string.upper(element),
			x = 0.03,
			y = 0.39 + (index - 1) * 0.083,
			width = 0.44,
			height = 0.071,
			accent = accent,
			onClick = function()
				fireRemote("SelectElementRequest", { elementId = element })
			end,
		})
	end
end

local function buildBranches(surface: Frame): ()
	local header = makeLabel(surface, "BranchesHeader", 12)
	header.Position, header.Size = UDim2.fromScale(0.53, 0.32), UDim2.fromScale(0.44, 0.06)
	header.FontFace, header.TextColor3 = UITheme.FontLabel, UITheme.DivineGold
	header.Text = "MASTERY PATHS"
	for index, branch in BRANCHES do
		addButton(surface, {
			text = branch.Label,
			x = 0.53,
			y = 0.39 + (index - 1) * 0.135,
			width = 0.44,
			height = 0.11,
			accent = UITheme.DivineGold,
			onClick = function()
				fireRemote("MasteryUpgradeRequest", { branch = branch.Id, element = "Fire" })
			end,
		})
	end
end

local function buildChrome(surface: Frame): ()
	local title = makeLabel(surface, "Title", 18)
	title.Position, title.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.72, 0.10)
	title.FontFace, title.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	title.Text = "GRIMOIRE · MASTERY"
	levelLabel = makeLabel(surface, "MasteryLevel", 13)
	levelLabel.Position, levelLabel.Size = UDim2.fromScale(0, 0.115), UDim2.fromScale(0.58, 0.07)
	levelLabel.FontFace, levelLabel.TextColor3 = UITheme.FontLabel, UITheme.TextPrimary
	levelLabel.Text = "MASTERY LV. 1 / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	tierLabel = makeLabel(surface, "CircleTier", 12)
	tierLabel.Position, tierLabel.Size = UDim2.fromScale(0, 0.188), UDim2.fromScale(0.72, 0.065)
	tierLabel.FontFace, tierLabel.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	tierLabel.Text = "CIRCLE TIER 1 · AURA LOCKED"
	addButton(surface, {
		text = "CLOSE",
		x = 0.76,
		y = 0.01,
		width = 0.24,
		height = 0.10,
		accent = UITheme.TextMuted,
		onClick = function()
			GrimoireModal.setVisible(false)
		end,
	})
end

local function onMasterySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if typeof(payload.level) == "number" and levelLabel then
		local level = math.clamp(math.floor(payload.level), 1, MasteryFusionMath.MAX_MASTERY_LEVEL)
		levelLabel.Text = "MASTERY LV. " .. tostring(level) .. " / " .. tostring(MasteryFusionMath.MAX_MASTERY_LEVEL)
	end
	if typeof(payload.circleTier) == "number" and tierLabel then
		local aura = " · AURA LOCKED"
		if payload.auraUnlocked == true then
			aura = " · AURA ACTIVE"
		end
		tierLabel.Text = "CIRCLE TIER " .. tostring(payload.circleTier) .. aura
	end
end

local function bindMasterySync(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("MasteryStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onMasterySync)
	end
end

function GrimoireModal.mount(screenGui: ScreenGui): CanvasGroup
	if panel or backdrop then
		GrimoireModal.destroy()
	end
	local veil = Instance.new("Frame")
	veil.Name, veil.Size, veil.ZIndex, veil.Active = "GrimoireBackdrop", UDim2.fromScale(1, 1), 9, true
	veil.BackgroundColor3, veil.BackgroundTransparency = UITheme.BackgroundDeep, 0.35
	veil.Visible, veil.Parent, backdrop = false, screenGui, veil
	local root = Instance.new("CanvasGroup")
	root.Name, root.AnchorPoint, root.ZIndex = "GrimoireModal", Vector2.new(0.5, 0.5), 10
	root.Position, root.Size = UDim2.fromScale(0.285, 0.45), UDim2.fromScale(0.43, 0.70)
	root.BackgroundTransparency, root.Visible, root.Parent = 1, false, screenGui
	ModalKit.constrain(root, Vector2.new(440, 540), Vector2.new(640, 780))
	local surface = Instance.new("Frame")
	surface.Name, surface.Size, surface.BackgroundColor3 = "Surface", UDim2.fromScale(1, 1), UITheme.SheenLight
	surface.BorderSizePixel, surface.Parent = 0, root
	styleSurface(surface, UITheme.DivineGold)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0.05, 0), UDim.new(0.05, 0)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0.04, 0), UDim.new(0.04, 0)
	padding.Parent = surface
	buildChrome(surface)
	buildElementList(surface)
	buildBranches(surface)
	bindMasterySync()
	root.Destroying:Once(GrimoireModal.destroy)
	panel = root
	return root
end

function GrimoireModal.setVisible(isOpen: boolean): ()
	if backdrop then
		backdrop.Visible = isOpen
	end
	if panel then
		panel.Visible = isOpen
		if isOpen then
			UIAnimator.openModal(panel)
		end
	end
end

function GrimoireModal.destroy(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	levelLabel, tierLabel = nil, nil
	if backdrop then
		backdrop:Destroy()
		backdrop = nil
	end
	if panel then
		local target = panel
		panel = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(GrimoireModal)
