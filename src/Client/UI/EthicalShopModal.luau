--!strict
-- Modal independiente de la Tienda Ética (ARCANE SHOP): 4 categorías, sello Zero P2W y compra segura.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EthicalShopCatalog = require(ReplicatedStorage.Shared.EthicalShopCatalog)
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit, MagitecKit =
	require(ReplicatedStorage.Shared.UI.ModalKit), require(ReplicatedStorage.Shared.UI.MagitecKit)
local CardBuilder = require(script.Parent.EthicalShopCardBuilder)
local AudioController = require(script.Parent.Parent.AudioController)

local EthicalShopModal = {}
local modalGroup: CanvasGroup?, gridFrame: Frame? = nil, nil
local essenceLabel: TextLabel?, statusLabel: TextLabel? = nil, nil
local tabStrokes: { [string]: UIStroke } = {}
local selectedCategory = "Cosmetics"
local ownedMap: { [string]: boolean }, equippedAura, essences = {}, "", 100
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () }, cardCleanups: { () -> () } = {}, {}, {}

local function clearCards(): ()
	for _, fn in cardCleanups do
		fn()
	end
	table.clear(cardCleanups)
	if gridFrame then
		for _, ch in gridFrame:GetChildren() do
			ch:Destroy()
		end
	end
end

local function setStatus(text: string, isError: boolean): ()
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = isError and UITheme.HealthGlow or UITheme.ShopEmerald
	end
end

local function onCardAction(item: EthicalShopCatalog.ShopItem): ()
	AudioController.playUiSfx("Click")
	if ownedMap[item.Id] == true then
		local target = equippedAura == item.Id and "" or item.Id
		ModalKit.fireRemote("ShopEquipCosmeticRequest", { itemId = target })
		return
	end
	ModalKit.fireRemote("ShopPurchaseRequest", { itemId = item.Id })
end

local function rebuildGrid(): ()
	clearCards()
	if not gridFrame then
		return
	end
	for id, stroke in tabStrokes do
		stroke.Color = (id == selectedCategory) and UITheme.ShopEmerald or UITheme.StrokeNeutral
		stroke.Thickness = (id == selectedCategory) and 2.2 or 1.4
	end
	local list = EthicalShopCatalog.getByCategory(selectedCategory)
	local actions: CardBuilder.CardActions = {
		Owned = ownedMap,
		EquippedAura = equippedAura,
		OnAction = onCardAction,
		Cleanups = cardCleanups,
	}
	for idx, item in list do
		CardBuilder.buildCard(gridFrame, idx, item, actions)
	end
end

local function onShopSync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if typeof(payload.Owned) == "table" then
		ownedMap = payload.Owned
	end
	if typeof(payload.EquippedAura) == "string" then
		equippedAura = payload.EquippedAura
	end
	if typeof(payload.Essences) == "number" and essenceLabel then
		essences = math.floor(payload.Essences)
		essenceLabel.Text = string.format("ESSENCES: %d", essences)
	end
	if typeof(payload.Status) == "string" and #payload.Status > 0 then
		setStatus(payload.Status, payload.IsError == true)
	end
	rebuildGrid()
end

local function makePill(surface: Frame, name: string, spec: { any }, col: Color3): TextLabel
	local pill = ModalKit.makeLabel(surface, name, 10)
	pill.Position, pill.Size = UDim2.fromScale(spec[1], 0.015), UDim2.fromScale(spec[2], 0.058)
	pill.FontFace, pill.Text, pill.TextColor3 = UITheme.FontDisplay, spec[3], col
	pill.TextXAlignment = Enum.TextXAlignment.Center
	pill.BackgroundColor3, pill.BackgroundTransparency = UITheme.BackgroundDeep, 0.15
	MagitecKit.applyBevelStroke(pill, col, 1.2, nil)
	return pill
end
local function onCloseShop(): ()
	EthicalShopModal.setVisible(false)
	ModalKit.notifyClosed("SHOP")
end
local CLOSE_SPEC = { text = "X", x = 0.925, y = 0, width = 0.075, height = 0.082, onClick = onCloseShop }
local function buildHeader(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "ShopTitle", 22)
	title.Position, title.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.36, 0.085)
	title.FontFace, title.Text, title.TextColor3 = UITheme.FontDisplay, "ARCANE SHOP", UITheme.DivineGold
	makePill(surface, "EthicalBadge", { 0.35, 0.36, "ZERO P2W · RANKED SAFE" }, UITheme.ShopEmerald)
	essenceLabel = makePill(surface, "EssencePill", { 0.73, 0.18, "ESSENCES: " .. essences }, UITheme.DivineGold)
	CLOSE_SPEC.accent = UITheme.DivineGold
	ModalKit.addButton(surface, CLOSE_SPEC, buttonCleanups)
end

local function buildTabs(surface: Frame): ()
	local bar = Instance.new("Frame")
	bar.Name, bar.BackgroundTransparency = "CategoryTabs", 1
	bar.Position, bar.Size, bar.Parent = UDim2.fromScale(0, 0.112), UDim2.fromScale(1, 0.082), surface
	for idx, cat in EthicalShopCatalog.CATEGORIES do
		local btn = Instance.new("TextButton")
		btn.Name, btn.AutoButtonColor, btn.Text = cat.Id .. "Tab", false, ""
		btn.Position, btn.Size = UDim2.fromScale((idx - 1) * 0.254, 0), UDim2.fromScale(0.238, 1)
		btn.BackgroundColor3, btn.BorderSizePixel, btn.Parent = UITheme.SheenLight, 0, bar
		ModalKit.styleSurface(btn, UITheme.StrokeNeutral)
		local stroke = btn:FindFirstChildOfClass("UIStroke")
		if stroke then
			tabStrokes[cat.Id] = stroke
		end
		local cap = ModalKit.makeLabel(btn, "Label", 11)
		cap.Position, cap.Size = UDim2.fromScale(0.06, 0.12), UDim2.fromScale(0.88, 0.76)
		cap.FontFace, cap.Text, cap.TextColor3 = UITheme.FontDisplay, cat.Label, UITheme.TextPrimary
		cap.TextXAlignment = Enum.TextXAlignment.Center
		buttonCleanups[#buttonCleanups + 1] = CardBuilder.bindTab(btn, UITheme.ShopEmerald, function()
			selectedCategory = cat.Id
			AudioController.playUiSfx("BookFlip")
			rebuildGrid()
		end)
	end
end

local function connectShopRemotes(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("ShopStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onShopSync)
	end
	local ecoObj = remotes and remotes:FindFirstChild("EconomyStateSync")
	if ecoObj and ecoObj:IsA("RemoteEvent") then
		connections[#connections + 1] = ecoObj.OnClientEvent:Connect(function(payload)
			if typeof(payload) == "table" and typeof(payload.Essences) == "number" and essenceLabel then
				essences = math.floor(payload.Essences)
				essenceLabel.Text = string.format("ESSENCES: %d", essences)
			end
		end)
	end
end
function EthicalShopModal.mount(screenGui: ScreenGui): CanvasGroup
	if modalGroup then
		EthicalShopModal.destroy()
	end
	local bounds = { Vector2.new(600, 360), Vector2.new(860, 500) }
	local root, surface = ModalKit.createShell(screenGui, "EthicalShopModal", UDim2.fromScale(0.64, 0.58), bounds)
	buildHeader(surface)
	buildTabs(surface)
	local grid = Instance.new("Frame")
	grid.Name, grid.BackgroundTransparency = "ItemGrid", 1
	grid.Position, grid.Size, grid.Parent = UDim2.fromScale(0, 0.22), UDim2.fromScale(1, 0.68), surface
	gridFrame = grid
	local st = ModalKit.makeLabel(surface, "ShopStatus", 11)
	st.Position, st.Size, st.FontFace, st.TextColor3 =
		UDim2.fromScale(0, 0.918), UDim2.fromScale(1, 0.068), UITheme.FontLabel, UITheme.ShopEmerald
	st.Text = "Cosmetics, QoL & Gifting only — every element stays 100% unlockable through gameplay."
	st.TextXAlignment = Enum.TextXAlignment.Center
	MagitecKit.applyBevelStroke(st, UITheme.ShopEmeraldDark, 1, UITheme.BackgroundDeep)
	statusLabel = st
	rebuildGrid()
	connectShopRemotes()
	root.Destroying:Once(EthicalShopModal.destroy)
	modalGroup = root
	return root
end

function EthicalShopModal.setVisible(isOpen: boolean): ()
	if modalGroup then
		modalGroup.Visible = isOpen
		if isOpen then
			rebuildGrid()
			UIAnimator.openModal(modalGroup)
		end
	end
end

function EthicalShopModal.destroy(): ()
	clearCards()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, fn in buttonCleanups do
		fn()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(tabStrokes)
	gridFrame, essenceLabel, statusLabel = nil, nil, nil
	if modalGroup and modalGroup.Parent then
		modalGroup:Destroy()
	end
	modalGroup = nil
end

return table.freeze(EthicalShopModal)
