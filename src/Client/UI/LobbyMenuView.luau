--!strict
-- Menú Principal / Lobby Horizontal Magitec (IDEA-131): siluetas coronadas con crestas reales (0 addDiamond).
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local AudioController = require(script.Parent.Parent.AudioController)
local LobbyMenuView = {}

export type LobbyCallbacks = {
	OnPlayArena: () -> (), OnOpenGrimoire: () -> (), OnOpenAltar: () -> (), OnOpenShop: () -> (), OnOpenKeys: () -> (),
}
-- { id, title, subtitle, cta, accentKey, tag }
local CARDS: { { string } } = {
	{ "PLAY", "PLAY / ARENA", "ENTER THE DOJO & ELEMENTAL ARENA", "ENTER ARENA", "Gold", "COMBAT REALM" },
	{ "GRIMOIRE", "GRIMOIRE", "7 ELEMENTS · MASTERY PATHS · PRESETS", "OPEN GRIMOIRE", "Crystal", "LIVING TOME" },
	{ "ALTAR", "FUSION ALTAR", "AWAKEN ICE, MIST & STORM", "OPEN ALTAR", "Storm", "HIGHER ARCANUM" },
	{ "SHOP", "RUNE FORGE", "FORGE 5→1 · RELIC TRAIT ROLLS", "OPEN FORGE", "Fire", "TRANSMUTATION" },
}
local rootFrame: Frame?, trackFrame: Frame?, activeTween: Tween? = nil, nil, nil
local dotFrames: { Frame }, connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}, {}
local currentIndex, isOpenFlag = 1, false

local function getPalette(key: string): (Color3, Color3)
	local map: { [string]: { Color3 } } = {
		Crystal = { UITheme.RunicCrystal, UITheme.Elements.Ice.DarkShade },
		Storm = { UITheme.Elements.Storm.Primary, UITheme.Elements.Storm.DarkShade },
		Fire = { UITheme.Elements.Fire.SecondaryGlow, UITheme.Elements.Fire.DarkShade },
	}
	local entry = map[key]
	return entry and entry[1] or UITheme.DivineGold, entry and entry[2] or UITheme.BackgroundDeep
end
local function updateCarouselVisual(animate: boolean): ()
	if trackFrame then
		local targetPos = UDim2.fromScale(-(currentIndex - 1), 0)
		if activeTween then
			activeTween:Cancel()
		end
		if animate then
			local info = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			activeTween = TweenService:Create(trackFrame, info, { Position = targetPos })
			activeTween:Play()
		else
			trackFrame.Position = targetPos
		end
	end
	for idx, dot in dotFrames do
		dot.BackgroundColor3 = (idx == currentIndex) and UITheme.DivineGold or UITheme.StrokeNeutral
	end
end
function LobbyMenuView.scrollBy(delta: number): ()
	if not isOpenFlag then
		return
	end
	currentIndex = ((currentIndex - 1 + delta) % #CARDS) + 1
	AudioController.playUiSfx("BookFlip")
	updateCarouselVisual(true)
end
local function invokeCardAction(cardId: string, callbacks: LobbyCallbacks): ()
	AudioController.playUiSfx("Click")
	local map: { [string]: () -> () } = {
		GRIMOIRE = callbacks.OnOpenGrimoire,
		ALTAR = callbacks.OnOpenAltar,
		SHOP = callbacks.OnOpenShop,
	}
	if cardId == "PLAY" then
		LobbyMenuView.setOpen(false)
		callbacks.OnPlayArena()
	elseif map[cardId] then
		map[cardId]()
	end
end
local function addBtn(parent: Frame, label: string, box: { number }, onClick: () -> ()): ()
	local accent = (label == "KEYS") and UITheme.RunicCrystal or UITheme.DivineGold
	local spec = { text = label, x = box[1], y = box[2], width = box[3], height = box[4], accent = accent, onClick = onClick }
	ModalKit.addButton(parent, spec, buttonCleanups)
end
local function decorateCardSilhouette(card: Frame, accent: Color3, darkShade: Color3, tagText: string): ()
	MagitecKit.applyRunicPanel(card, accent, UDim.new(0, 8), darkShade)
	local inner = Instance.new("Frame")
	inner.Name, inner.BackgroundTransparency = "InnerBevel", 1
	inner.Position, inner.Size, inner.Parent = UDim2.fromScale(0.03, 0.05), UDim2.fromScale(0.94, 0.90), card
	MagitecKit.applyBevelStroke(inner, UITheme.DivineGoldDark, 1.0, nil)
	local arch = Instance.new("Frame")
	arch.Name, arch.AnchorPoint = "CrownArch", Vector2.new(0.5, 0.5)
	arch.Position, arch.Size = UDim2.fromScale(0.5, 0.02), UDim2.fromScale(0.36, 0.14)
	arch.BackgroundColor3, arch.BorderSizePixel, arch.Parent = UITheme.SurfacePanel, 0, card
	MagitecKit.applyRunicPanel(arch, UITheme.DivineGold, UDim.new(0, 6), UITheme.BackgroundDeep)
	local tag = ModalKit.makeLabel(arch, "RealmTag", 11)
	tag.Size, tag.FontFace, tag.TextColor3, tag.TextXAlignment, tag.Text =
		UDim2.fromScale(1, 1), UITheme.FontLabel, accent, Enum.TextXAlignment.Center, tagText
	MagitecKit.createCrestBadge(card, accent, UDim2.fromScale(0.5, 0.24), 0.20)
end
local function buildCard(track: Frame, index: number, spec: { string }, callbacks: LobbyCallbacks): ()
	local accent, darkShade = getPalette(spec[5])
	local page = Instance.new("Frame")
	page.Name, page.BackgroundTransparency, page.ClipsDescendants = spec[1] .. "Page", 1, false
	page.Position, page.Size, page.Parent = UDim2.fromScale(index - 1, 0), UDim2.fromScale(1, 1), track
	local card = Instance.new("Frame")
	card.Name, card.AnchorPoint, card.ClipsDescendants = spec[1] .. "Card", Vector2.new(0.5, 0.5), false
	card.Position, card.Size = UDim2.fromScale(0.5, 0.52), UDim2.fromScale(0.86, 0.80)
	card.BackgroundColor3, card.BorderSizePixel, card.Parent = UITheme.SheenLight, 0, page
	decorateCardSilhouette(card, accent, darkShade, spec[6])
	local title = ModalKit.makeLabel(card, "CardTitle", 30)
	title.Position, title.Size = UDim2.fromScale(0.08, 0.39), UDim2.fromScale(0.84, 0.18)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text =
		UITheme.FontDisplay, accent, Enum.TextXAlignment.Center, spec[2]
	local sub = ModalKit.makeLabel(card, "CardSubtitle", 13)
	sub.Position, sub.Size = UDim2.fromScale(0.08, 0.59), UDim2.fromScale(0.84, 0.10)
	sub.FontFace, sub.TextColor3, sub.TextXAlignment, sub.Text =
		UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center, spec[3]
	addBtn(card, spec[4], { 0.25, 0.75, 0.50, 0.16 }, function()
		invokeCardAction(spec[1], callbacks)
	end)
end
local function buildChrome(root: Frame, callbacks: LobbyCallbacks): ()
	local heading = MagitecKit.applyRuneHeader(root, "MAGEIA REALMS", UITheme.DivineGold, 0.19)
	heading.AnchorPoint, heading.TextXAlignment = Vector2.new(0.5, 0), Enum.TextXAlignment.Center
	heading.Position, heading.Size = UDim2.new(0.5, 0, 0.015, 54), UDim2.fromScale(0.46, 0.085)
	local titleUri = AssetManifest.Wordmarks.Title
	if typeof(titleUri) == "string" and titleUri ~= "" and titleUri ~= "rbxassetid://0" then
		heading.Visible = false
		local logo = Instance.new("ImageLabel")
		logo.Name, logo.BackgroundTransparency, logo.ScaleType = "TitleWordmark", 1, Enum.ScaleType.Fit
		logo.AnchorPoint, logo.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.105)
		logo.Size, logo.Image, logo.ZIndex, logo.Parent = UDim2.fromScale(0.28, 0.17), titleUri, 8, root
	end
	addBtn(root, "KEYS", { 0.87, 0.115, 0.09, 0.055 }, callbacks.OnOpenKeys)
	addBtn(root, "<", { 0.12, 0.47, 0.055, 0.10 }, function()
		LobbyMenuView.scrollBy(-1)
	end)
	addBtn(root, ">", { 0.825, 0.47, 0.055, 0.10 }, function()
		LobbyMenuView.scrollBy(1)
	end)
end
local function buildDots(root: Frame): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.AnchorPoint = "CarouselDots", 1, Vector2.new(0.5, 0)
	row.Position, row.Size, row.Parent = UDim2.fromScale(0.5, 0.83), UDim2.fromScale(0.18, 0.025), root
	for idx = 1, #CARDS do
		local dot = Instance.new("Frame")
		dot.Name, dot.BorderSizePixel = "Dot" .. tostring(idx), 0
		dot.Position, dot.Size = UDim2.fromScale((idx - 1) * 0.27, 0.15), UDim2.fromScale(0.19, 0.7)
		dot.BackgroundColor3, dot.Parent = UITheme.StrokeNeutral, row
		MagitecKit.applyCorner(dot, UDim.new(0.5, 0))
		dotFrames[idx] = dot
	end
end
local function onLobbyInput(input: InputObject, processed: boolean): ()
	if processed or not isOpenFlag or ModalKit.isOpen() then
		return
	end
	if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
		LobbyMenuView.scrollBy(-1)
	elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
		LobbyMenuView.scrollBy(1)
	end
end
function LobbyMenuView.mount(screenGui: ScreenGui, callbacks: LobbyCallbacks): Frame
	if rootFrame then
		LobbyMenuView.destroy()
	end
	local root = Instance.new("Frame")
	root.Name, root.Size, root.BorderSizePixel = "LobbyMenuView", UDim2.fromScale(1, 1), 0
	root.BackgroundColor3, root.BackgroundTransparency, root.ZIndex, root.Visible, root.Parent =
		UITheme.BackgroundDeep, 0.18, 7, false, screenGui
	buildChrome(root, callbacks)
	local viewport = Instance.new("Frame")
	viewport.Name, viewport.BackgroundTransparency, viewport.ClipsDescendants = "CarouselViewport", 1, true
	viewport.AnchorPoint, viewport.Position, viewport.Size, viewport.Parent =
		Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.52), UDim2.fromScale(0.60, 0.62), root
	local track = Instance.new("Frame")
	track.Name, track.BackgroundTransparency, track.Size, track.Parent =
		"CarouselTrack", 1, UDim2.fromScale(1, 1), viewport
	for idx, spec in CARDS do
		buildCard(track, idx, spec, callbacks)
	end
	buildDots(root)
	connections[#connections + 1] = UserInputService.InputBegan:Connect(onLobbyInput)
	root.Destroying:Once(LobbyMenuView.destroy)
	rootFrame, trackFrame = root, track
	updateCarouselVisual(false)
	return root
end
function LobbyMenuView.setOpen(open: boolean): ()
	isOpenFlag = open
	if rootFrame then
		rootFrame.Visible = open
		if open then
			updateCarouselVisual(false)
		end
	end
end
function LobbyMenuView.isOpen(): boolean
	return isOpenFlag
end
function LobbyMenuView.destroy(): ()
	if activeTween then
		activeTween:Cancel()
	end
	activeTween, isOpenFlag, trackFrame = nil, false, nil
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(dotFrames)
	if rootFrame and rootFrame.Parent then
		rootFrame:Destroy()
	end
	rootFrame = nil
end
return table.freeze(LobbyMenuView)
