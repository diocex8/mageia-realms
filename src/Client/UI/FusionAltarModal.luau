--!strict
-- Fusion Altar Reference-First (Variant A): rutas bifurcadas Ice/Mist y Storm, coste y afinidad -25%.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local FusionAltarModal = {}

local backdrop: Frame? = nil
local panel: CanvasGroup? = nil
local statusLabel: TextLabel? = nil
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

type CardSpec = {
	id: string,
	label: string,
	parents: string,
	affinity: string,
	accent: Color3,
	y: number,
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

local function buildCardBody(surface: Frame, spec: CardSpec): Frame
	local card = Instance.new("Frame")
	card.Name, card.BackgroundColor3, card.BorderSizePixel = spec.id .. "Card", UITheme.SurfaceElevated, 0
	card.Position, card.Size, card.Parent = UDim2.fromScale(0.02, spec.y), UDim2.fromScale(0.96, 0.245), surface
	styleSurface(card, spec.accent)
	local title = makeLabel(card, "Title", 15)
	title.Position, title.Size, title.FontFace =
		UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.92, 0.20), UITheme.FontDisplay
	title.Text, title.TextColor3 = spec.label, spec.accent
	local parents = makeLabel(card, "Parents", 12)
	parents.Position, parents.Size = UDim2.fromScale(0.04, 0.31), UDim2.fromScale(0.92, 0.17)
	parents.Text = spec.parents
		.. "  ·  BOTH PARENTS LV. "
		.. tostring(MasteryFusionMath.FUSION_MASTERY_REQUIREMENT)
		.. "+"
	local recipe = MasteryFusionMath.FUSION_RECIPES[spec.id]
	local cost = makeLabel(card, "Cost", 12)
	cost.Position, cost.Size = UDim2.fromScale(0.04, 0.50), UDim2.fromScale(0.92, 0.17)
	cost.TextColor3 = UITheme.DivineGold
	cost.Text = tostring(recipe.runeCost) .. " INTERMEDIATE RUNES  ·  " .. tostring(recipe.essenceCost) .. " ESSENCES"
	local badge = makeLabel(card, "Affinity", 11)
	badge.Position, badge.Size = UDim2.fromScale(0.04, 0.68), UDim2.fromScale(0.92, 0.14)
	badge.TextColor3 = UITheme.RunicCrystal
	badge.Text = "-" .. tostring(MasteryFusionMath.AFFINITY_DISCOUNT_RATE * 100) .. "% AFFINITY: " .. spec.affinity
	return card
end

local function buildCard(surface: Frame, spec: CardSpec): ()
	local card = buildCardBody(surface, spec)
	addButton(card, {
		text = "FUSE ELEMENT",
		x = 0.58,
		y = 0.84,
		width = 0.40,
		height = 0.14,
		accent = spec.accent,
		onClick = function()
			fireRemote("FusionUnlockRequest", { recipeId = spec.id })
		end,
	})
end

local function buildChrome(surface: Frame): ()
	local title = makeLabel(surface, "Title", 18)
	title.Position, title.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.72, 0.10)
	title.FontFace, title.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	title.Text = "FUSION ALTAR"
	statusLabel = makeLabel(surface, "FusionStatus", 12)
	statusLabel.Position, statusLabel.Size = UDim2.fromScale(0, 0.115), UDim2.fromScale(0.68, 0.07)
	statusLabel.FontFace, statusLabel.TextColor3 = UITheme.FontLabel, UITheme.RunicCrystal
	statusLabel.Text = "HARD TIER CEILING "
		.. tostring(MasteryFusionMath.HARD_TIER_CEILING)
		.. " · NO COMBINATORIAL EXPLOSION"
	addButton(surface, {
		text = "CLOSE",
		x = 0.74,
		y = 0.01,
		width = 0.26,
		height = 0.10,
		accent = UITheme.TextMuted,
		onClick = function()
			FusionAltarModal.setVisible(false)
		end,
	})
end

local function buildCards(surface: Frame): ()
	buildCard(surface, {
		id = "Ice",
		label = "PATH A · ICE",
		parents = "WATER + WIND",
		affinity = "TACTICAL",
		accent = UITheme.Elements.Ice.Primary,
		y = 0.20,
	})
	buildCard(surface, {
		id = "Mist",
		label = "PATH B · MIST",
		parents = "WATER + WIND",
		affinity = "KINETIC",
		accent = UITheme.Elements.Mist.Primary,
		y = 0.47,
	})
	buildCard(surface, {
		id = "Storm",
		label = "STORM",
		parents = "WATER + LIGHTNING",
		affinity = "OFFENSIVE",
		accent = UITheme.Elements.Storm.Primary,
		y = 0.74,
	})
end

local function onFusionSync(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.recipeId) ~= "string" or not statusLabel then
		return
	end
	statusLabel.Text = "UNLOCKED: " .. string.upper(payload.recipeId)
end

local function bindFusionSync(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("FusionStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onFusionSync)
	end
end

function FusionAltarModal.mount(screenGui: ScreenGui): CanvasGroup
	if panel or backdrop then
		FusionAltarModal.destroy()
	end
	local veil = Instance.new("Frame")
	veil.Name, veil.Size, veil.ZIndex, veil.Active = "FusionBackdrop", UDim2.fromScale(1, 1), 9, true
	veil.BackgroundColor3, veil.BackgroundTransparency = UITheme.BackgroundDeep, 0.35
	veil.Visible, veil.Parent, backdrop = false, screenGui, veil
	local root = Instance.new("CanvasGroup")
	root.Name, root.AnchorPoint, root.ZIndex = "FusionAltarModal", Vector2.new(0.5, 0.5), 10
	root.Position, root.Size = UDim2.fromScale(0.715, 0.45), UDim2.fromScale(0.43, 0.70)
	root.BackgroundTransparency, root.Visible, root.Parent = 1, false, screenGui
	ModalKit.constrain(root, Vector2.new(440, 540), Vector2.new(640, 780))
	local surface = Instance.new("Frame")
	surface.Name, surface.Size, surface.BackgroundColor3 = "Surface", UDim2.fromScale(1, 1), UITheme.SheenLight
	surface.BorderSizePixel, surface.Parent = 0, root
	styleSurface(surface, UITheme.RunicCrystal)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0.05, 0), UDim.new(0.05, 0)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0.04, 0), UDim.new(0.04, 0)
	padding.Parent = surface
	buildChrome(surface)
	buildCards(surface)
	bindFusionSync()
	root.Destroying:Once(FusionAltarModal.destroy)
	panel = root
	return root
end

function FusionAltarModal.setVisible(isOpen: boolean): ()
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

function FusionAltarModal.destroy(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	statusLabel = nil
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

return table.freeze(FusionAltarModal)
