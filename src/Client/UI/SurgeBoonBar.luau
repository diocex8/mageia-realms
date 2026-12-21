--!strict
-- Micro-barra no bloqueante de Arcane Surge Boons (3 cartas seleccionables con Z/X/C o click).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local CombatHudSync = require(script.Parent.Parent.CombatHudSync)

local SurgeBoonBar = {}

local BOON_META: { [number]: { name: string, stat: string } } = {
	[1] = { name = "SOLAR FOCUS", stat = "+8% DMG" },
	[2] = { name = "ARCANE TEMPO", stat = "+6% DMG" },
	[3] = { name = "EMBER RESONANCE", stat = "+10% DMG" },
	[4] = { name = "GALE STRIDE", stat = "+5% DMG" },
	[5] = { name = "STORM PRECISION", stat = "+9% DMG" },
	[6] = { name = "CRYSTAL SURGE", stat = "+12% DMG" },
}
local KEY_MAP: { [Enum.KeyCode]: number } = {
	[Enum.KeyCode.Z] = 1,
	[Enum.KeyCode.X] = 2,
	[Enum.KeyCode.C] = 3,
}
local KEY_NAMES = { "Z", "X", "C" }

type CardRefs = { title: TextLabel, stat: TextLabel }

local stripFrame: Frame? = nil
local selectRemote: RemoteEvent? = nil
local cardRefs: { CardRefs } = {}
local currentOffer: { number } = {}
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}
local isBlockedFn: (() -> boolean)? = nil

local function hideBar(): ()
	table.clear(currentOffer)
	if stripFrame then
		stripFrame.Visible = false
	end
end

local function pickSlot(slotIndex: number): ()
	if not stripFrame or not stripFrame.Visible then
		return
	end
	if ModalKit.isOpen() or not CombatHudSync.isLocalAlive() or (isBlockedFn and isBlockedFn()) then
		return
	end
	local boonId = currentOffer[slotIndex]
	if typeof(boonId) ~= "number" or not selectRemote then
		return
	end
	selectRemote:FireServer(boonId)
	hideBar()
end

local function buildCard(parent: Frame, index: number): ()
	local btn = Instance.new("TextButton")
	btn.Name = "BoonCard" .. tostring(index)
	btn.AutoButtonColor, btn.Text = false, ""
	btn.Position = UDim2.fromScale((index - 1) * 0.34, 0)
	btn.Size = UDim2.fromScale(0.32, 1)
	btn.BackgroundColor3, btn.BorderSizePixel = UITheme.SheenLight, 0
	btn.Parent = parent
	ModalKit.styleSurface(btn, UITheme.DivineGold)
	local keyLbl = ModalKit.makeLabel(btn, "KeyCap", 11)
	keyLbl.Position, keyLbl.Size = UDim2.fromScale(0.06, 0.10), UDim2.fromScale(0.24, 0.34)
	keyLbl.FontFace, keyLbl.TextColor3 = UITheme.FontDisplay, UITheme.RunicCrystal
	keyLbl.Text = "[" .. KEY_NAMES[index] .. "]"
	local title = ModalKit.makeLabel(btn, "BoonName", 11)
	title.Position, title.Size = UDim2.fromScale(0.28, 0.10), UDim2.fromScale(0.68, 0.40)
	title.FontFace, title.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	title.TextXAlignment = Enum.TextXAlignment.Left
	local stat = ModalKit.makeLabel(btn, "BoonStat", 11)
	stat.Position, stat.Size = UDim2.fromScale(0.06, 0.54), UDim2.fromScale(0.88, 0.36)
	stat.FontFace, stat.TextColor3 = UITheme.FontLabel, UITheme.TextPrimary
	stat.TextXAlignment = Enum.TextXAlignment.Center
	cardRefs[index] = { title = title, stat = stat }
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.DivineGold, function()
		pickSlot(index)
	end)
end

local function onOfferReceived(payload: any): ()
	if typeof(payload) ~= "table" or not stripFrame or not CombatHudSync.isLocalAlive() then
		return
	end
	table.clear(currentOffer)
	local shown = 0
	for index = 1, 3 do
		local boonId = payload[index]
		local refs = cardRefs[index]
		local meta = typeof(boonId) == "number" and BOON_META[boonId] or nil
		if refs and meta then
			currentOffer[index] = boonId
			refs.title.Text = meta.name
			refs.stat.Text = meta.stat .. " · FREE ARENA"
			shown += 1
		end
	end
	stripFrame.Visible = shown > 0
end

local function onInputBegan(input: InputObject, processed: boolean): ()
	if processed or not stripFrame or not stripFrame.Visible then
		return
	end
	local slotIndex = KEY_MAP[input.KeyCode]
	if slotIndex then
		pickSlot(slotIndex)
	end
end

local function onCombatSync(payload: any): ()
	if typeof(payload) == "table" and typeof(payload.hp) == "number" and payload.hp <= 0 then
		hideBar()
	end
end

local function bindRemotes(): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local offerObj = remotes and remotes:FindFirstChild("SurgeBoonOffer")
	local selectObj = remotes and remotes:FindFirstChild("SurgeBoonSelect")
	local syncObj = remotes and remotes:FindFirstChild("CombatStateSync")
	if selectObj and selectObj:IsA("RemoteEvent") then
		selectRemote = selectObj
	end
	if offerObj and offerObj:IsA("RemoteEvent") then
		connections[#connections + 1] = offerObj.OnClientEvent:Connect(onOfferReceived)
	end
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onCombatSync)
	end
	connections[#connections + 1] = UserInputService.InputBegan:Connect(onInputBegan)
end

function SurgeBoonBar.mount(screenGui: ScreenGui, blockedCheck: (() -> boolean)?): Frame
	if stripFrame then
		SurgeBoonBar.destroy()
	end
	isBlockedFn = blockedCheck
	local bar = Instance.new("Frame")
	bar.Name, bar.AnchorPoint = "SurgeBoonBar", Vector2.new(0.5, 0)
	bar.Position, bar.Size = UDim2.fromScale(0.5, 0.145), UDim2.fromScale(0.36, 0.11)
	bar.BackgroundTransparency, bar.Visible, bar.ZIndex, bar.Parent = 1, false, 18, screenGui
	ModalKit.constrain(bar, Vector2.new(360, 72), Vector2.new(500, 88))
	local header = ModalKit.makeLabel(bar, "SurgeHeader", 12)
	header.Position, header.Size = UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.25)
	header.FontFace, header.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	header.TextXAlignment, header.Text = Enum.TextXAlignment.Center, "ARCANE SURGE · PICK 1 [Z / X / C]"
	local cardsRow = Instance.new("Frame")
	cardsRow.Name, cardsRow.BackgroundTransparency = "CardsRow", 1
	cardsRow.Position, cardsRow.Size, cardsRow.Parent = UDim2.fromScale(0, 0.28), UDim2.fromScale(1, 0.72), bar
	for index = 1, 3 do
		buildCard(cardsRow, index)
	end
	bindRemotes()
	bar.Destroying:Once(SurgeBoonBar.destroy)
	stripFrame = bar
	return bar
end

function SurgeBoonBar.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(cardRefs)
	table.clear(currentOffer)
	selectRemote = nil
	if stripFrame then
		local target = stripFrame
		stripFrame = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(SurgeBoonBar)
