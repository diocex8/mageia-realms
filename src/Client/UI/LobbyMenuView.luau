--!strict
-- Menú Principal / Lobby Horizontal tipo Shindo Life (IDEA-131): 1 sola fuente de verdad UI (cero old*).
local ReplicatedStorage, TweenService = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local AudioController = require(script.Parent.Parent.AudioController)
local LobbyMenuView = {}

export type LobbyCallbacks = {
	OnPlayArena: () -> (),
	OnOpenGrimoire: () -> (),
	OnOpenAltar: () -> (),
	OnOpenShop: () -> (),
	OnOpenKeys: () -> (),
}
-- { id, title, subtitle, cta, accentKey }
local CARDS: { { string } } = {
	{ "PLAY", "PLAY / ARENA", "ENTER THE DOJO & ELEMENTAL ARENA", "ENTER ARENA", "Gold" },
	{ "GRIMOIRE", "GRIMOIRE", "7 ELEMENTS · MASTERY PATHS · PRESETS", "OPEN GRIMOIRE", "Crystal" },
	{ "ALTAR", "FUSION ALTAR", "AWAKEN ICE, MIST & STORM", "OPEN ALTAR", "Storm" },
	{ "SHOP", "RUNE FORGE", "FORGE 5→1 · RELIC TRAIT ROLLS", "OPEN FORGE", "Fire" },
}
local rootFrame: Frame?, trackFrame: Frame?, activeTween: Tween? = nil, nil, nil
local dotFrames: { Frame }, connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}, {}
local currentIndex, isOpenFlag = 1, false

local function getAccent(key: string): Color3
	if key == "Crystal" then
		return UITheme.RunicCrystal
	elseif key == "Storm" then
		return UITheme.Elements.Storm.Primary
	elseif key == "Fire" then
		return UITheme.Elements.Fire.SecondaryGlow
	end
	return UITheme.DivineGold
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
	if cardId == "PLAY" then
		LobbyMenuView.setOpen(false)
		callbacks.OnPlayArena()
	elseif cardId == "GRIMOIRE" then
		callbacks.OnOpenGrimoire()
	elseif cardId == "ALTAR" then
		callbacks.OnOpenAltar()
	elseif cardId == "SHOP" then
		callbacks.OnOpenShop()
	end
end
local function addBtn(parent: Frame, label: string, box: { number }, onClick: () -> ()): ()
	local accent = (label == "KEYS") and UITheme.RunicCrystal or UITheme.DivineGold
	ModalKit.addButton(parent, {
		text = label,
		x = box[1],
		y = box[2],
		width = box[3],
		height = box[4],
		accent = accent,
		onClick = onClick,
	}, buttonCleanups)
end
local function makeCardHandler(cardId: string, callbacks: LobbyCallbacks): () -> ()
	return function()
		invokeCardAction(cardId, callbacks)
	end
end
local function buildCard(track: Frame, index: number, spec: { string }, callbacks: LobbyCallbacks): ()
	local accent = getAccent(spec[5])
	local page = Instance.new("Frame")
	page.Name, page.BackgroundTransparency = spec[1] .. "Page", 1
	page.Position, page.Size, page.Parent = UDim2.fromScale(index - 1, 0), UDim2.fromScale(1, 1), track
	local card = Instance.new("Frame")
	card.Name, card.AnchorPoint = spec[1] .. "Card", Vector2.new(0.5, 0.5)
	card.Position, card.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.84)
	card.BackgroundColor3, card.BorderSizePixel, card.Parent = UITheme.SheenLight, 0, page
	ModalKit.styleSurface(card, accent)
	ModalKit.addDiamond(card, accent, UDim2.fromScale(0.5, 0.22), 0.16)
	local title = ModalKit.makeLabel(card, "CardTitle", 28)
	title.Position, title.Size = UDim2.fromScale(0.08, 0.36), UDim2.fromScale(0.84, 0.18)
	title.FontFace, title.TextColor3, title.TextXAlignment, title.Text =
		UITheme.FontDisplay, accent, Enum.TextXAlignment.Center, spec[2]
	local sub = ModalKit.makeLabel(card, "CardSubtitle", 13)
	sub.Position, sub.Size = UDim2.fromScale(0.08, 0.56), UDim2.fromScale(0.84, 0.11)
	sub.FontFace, sub.TextColor3, sub.TextXAlignment, sub.Text =
		UITheme.FontLabel, UITheme.TextMuted, Enum.TextXAlignment.Center, spec[3]
	addBtn(card, spec[4], { 0.26, 0.74, 0.48, 0.17 }, makeCardHandler(spec[1], callbacks))
end
local function buildChrome(root: Frame, callbacks: LobbyCallbacks): ()
	local heading = ModalKit.makeLabel(root, "LobbyTitle", 26)
	heading.Position, heading.Size = UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.45, 0.08)
	heading.FontFace, heading.TextColor3, heading.Text = UITheme.FontDisplay, UITheme.DivineGold, "MAGEIA REALMS"
	addBtn(root, "KEYS", { 0.87, 0.085, 0.09, 0.055 }, callbacks.OnOpenKeys)
	addBtn(root, "<", { 0.12, 0.46, 0.055, 0.10 }, function()
		LobbyMenuView.scrollBy(-1)
	end)
	addBtn(root, ">", { 0.825, 0.46, 0.055, 0.10 }, function()
		LobbyMenuView.scrollBy(1)
	end)
end
local function buildDots(root: Frame): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.AnchorPoint = "CarouselDots", 1, Vector2.new(0.5, 0)
	row.Position, row.Size, row.Parent = UDim2.fromScale(0.5, 0.82), UDim2.fromScale(0.18, 0.025), root
	for idx = 1, #CARDS do
		local dot = Instance.new("Frame")
		dot.Name, dot.BorderSizePixel = "Dot" .. tostring(idx), 0
		dot.Position, dot.Size = UDim2.fromScale((idx - 1) * 0.27, 0.15), UDim2.fromScale(0.19, 0.7)
		dot.BackgroundColor3, dot.Parent = UITheme.StrokeNeutral, row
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
		Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.51), UDim2.fromScale(0.60, 0.58), root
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
		activeTween = nil
	end
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(dotFrames)
	isOpenFlag, trackFrame = false, nil
	if rootFrame and rootFrame.Parent then
		rootFrame:Destroy()
	end
	rootFrame = nil
end
return table.freeze(LobbyMenuView)
