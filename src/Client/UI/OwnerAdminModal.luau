--!strict
-- Panel QA / Admin del Dueño (solo visible con atributo autoritativo MageiaIsAdmin; 100% MagitecKit).
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local OwnerAdminRules = require(ReplicatedStorage.Shared.Logic.OwnerAdminRules)
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)

local OwnerAdminModal = {}
type ActionItem = { label: string, action: string, accent: Color3 }

local rootGui: CanvasGroup?, toggleButton: TextButton? = nil, nil
local godCaption: TextLabel?, statusLabel: TextLabel? = nil, nil
local cleanups: { () -> () }, connections: { RBXScriptConnection } = {}, {}
local isMounted, launcherVisible = false, false

local function fireAdmin(action: string, arg: any?): ()
	local folder = ReplicatedStorage:FindFirstChild("AdminRemotes")
	local remote = folder and folder:FindFirstChild("AdminCommandRequest")
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer({ action = action, arg = arg })
		if statusLabel then
			local detail = typeof(arg) == "string" and (action .. " (" .. arg .. ")") or action
			statusLabel.Text = "SENT: " .. detail
		end
	end
end

local function makeSectionLabel(parent: GuiObject, text: string, yPos: number): ()
	local lbl = ModalKit.makeLabel(parent, "Section_" .. text, 11)
	lbl.Position, lbl.Size = UDim2.fromScale(0, yPos), UDim2.fromScale(1, 0.055)
	lbl.FontFace, lbl.TextColor3, lbl.Text = UITheme.FontDisplay, UITheme.DivineGold, text
end

local function buildElementRow(content: Frame): ()
	makeSectionLabel(content, "ELEMENTS · INSTANT EQUIP & LOGO TEST", 0.145)
	ModalKit.addButton(content, {
		text = "UNLOCK ALL 7 ELEMENTS",
		x = 0,
		y = 0.205,
		width = 1,
		height = 0.082,
		accent = UITheme.RunicCrystal,
		onClick = function()
			fireAdmin("UnlockAllElements", nil)
		end,
	}, cleanups)
	local elements = OwnerAdminRules.ELEMENTS
	local gap, width = 0.012, (1 - 0.012 * (#elements - 1)) / #elements
	for idx, elem in elements do
		local palette = UITheme.getElementPalette(elem)
		ModalKit.addButton(content, {
			text = string.upper(elem),
			x = (idx - 1) * (width + gap),
			y = 0.30,
			width = width,
			height = 0.088,
			accent = palette.Primary,
			onClick = function()
				fireAdmin("EquipElement", elem)
			end,
		}, cleanups)
	end
end

local function addActionGrid(content: Frame, items: { ActionItem }, startY: number): TextLabel?
	local foundGod: TextLabel? = nil
	local cols, gapX, gapY, btnH = 2, 0.02, 0.014, 0.068
	local width = (1 - gapX) / cols
	for idx, item in items do
		local row, col = math.floor((idx - 1) / cols), (idx - 1) % cols
		local spec = {
			text = item.label,
			x = col * (width + gapX),
			y = startY + row * (btnH + gapY),
			width = width,
			height = btnH,
			accent = item.accent,
			onClick = function()
				fireAdmin(item.action, nil)
			end,
		}
		local btn = ModalKit.addButton(content, spec, cleanups)
		if item.action == "ToggleGodMode" then
			local cap = btn:FindFirstChild("Caption")
			foundGod = (cap and cap:IsA("TextLabel")) and cap or foundGod
		end
	end
	return foundGod
end

local function buildToggleLauncher(screenGui: ScreenGui): ()
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = "OwnerAdminToggle", false, ""
	btn.AnchorPoint, btn.Position = Vector2.new(1, 1), UDim2.fromScale(0.988, 0.976)
	btn.Size = UDim2.fromScale(0.084, 0.036)
	btn.BackgroundColor3, btn.BorderSizePixel, btn.ZIndex = UITheme.SheenLight, 0, 20
	btn.Visible, btn.Parent = launcherVisible, screenGui
	ModalKit.constrain(btn, Vector2.new(96, 26), Vector2.new(124, 32))
	MagitecKit.applyRunicPanel(btn, UITheme.RunicCrystal, UDim.new(0, 4), UITheme.BackgroundDeep)
	local cap = ModalKit.makeLabel(btn, "Caption", 11)
	cap.Position, cap.Size = UDim2.fromScale(0.06, 0.12), UDim2.fromScale(0.88, 0.76)
	cap.FontFace, cap.TextColor3 = UITheme.FontDisplay, UITheme.RunicCrystal
	cap.TextXAlignment, cap.Text = Enum.TextXAlignment.Center, "ADMIN [F8]"
	cleanups[#cleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.DivineGold, function()
		ModalKit.toggleModal("ADMIN")
	end)
	toggleButton = btn
end

local function buildUtilitySections(content: Frame): ()
	makeSectionLabel(content, "PROGRESSION & ECONOMY", 0.405)
	addActionGrid(content, {
		{ label = "+10K ESS / +50 RUNES", action = "GrantResources", accent = UITheme.DivineGold },
		{ label = "STEP RANK (1 -> 50)", action = "StepMasteryRank", accent = UITheme.DivineGold },
		{ label = "MAX LV.50 CELESTIAL", action = "MaxMasteryCurrent", accent = UITheme.RunicCrystal },
		{ label = "PITY 9/10 MYTHIC", action = "SetPityNearGuarantee", accent = UITheme.DivineGold },
	}, 0.460)
	makeSectionLabel(content, "COMBAT & QA TOOLS", 0.635)
	godCaption = addActionGrid(content, {
		{ label = "REFILL HP / MP / CD", action = "RefillVitals", accent = UITheme.HealthFill },
		{ label = "GOD MODE: OFF", action = "ToggleGodMode", accent = UITheme.RunicCrystal },
		{ label = "SURGE BOON [Z/X/C]", action = "TriggerSurgeBoon", accent = UITheme.DivineGold },
		{ label = "SPAWN DROPS", action = "SpawnAllDrops", accent = UITheme.ManaGlow },
		{ label = "TEST STUN (1.5s)", action = "ApplyTestStun", accent = UITheme.Elements.Lightning.Primary },
		{ label = "COMPLETE QUESTS", action = "CompleteQuests", accent = UITheme.DivineGold },
	}, 0.690)
end

local function buildModalContents(screenGui: ScreenGui): ()
	local bounds = { Vector2.new(600, 420), Vector2.new(780, 520) }
	local root, content = ModalKit.createShell(screenGui, "OwnerAdminModal", UDim2.fromScale(0.56, 0.62), bounds)
	root.ZIndex = 26
	MagitecKit.applyRuneHeader(content, "OWNER QA ADMIN · MAGEIA REALMS", UITheme.RunicCrystal, 0.115)
	ModalKit.addButton(content, {
		text = "CLOSE",
		x = 0.84,
		y = 0,
		width = 0.16,
		height = 0.088,
		accent = UITheme.TextMuted,
		onClick = ModalKit.closeAll,
	}, cleanups)
	buildElementRow(content)
	buildUtilitySections(content)
	local status = ModalKit.makeLabel(content, "AdminStatus", 10)
	status.Position, status.Size = UDim2.fromScale(0, 0.945), UDim2.fromScale(1, 0.045)
	status.TextColor3, status.Text, statusLabel, rootGui =
		UITheme.TextMuted, "Server-Authoritative Owner QA Ready (F8)", status, root
end

local function mountAuthorized(screenGui: ScreenGui): ()
	if isMounted then
		return
	end
	isMounted = true
	buildToggleLauncher(screenGui)
	buildModalContents(screenGui)
	local player = Players.LocalPlayer
	connections[#connections + 1] = player:GetAttributeChangedSignal("MageiaAdminGodMode"):Connect(function()
		if godCaption then
			local on = player:GetAttribute("MageiaAdminGodMode") == true
			godCaption.Text = on and "GOD MODE: ON" or "GOD MODE: OFF"
		end
	end)
	connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.F8 then
			ModalKit.toggleModal("ADMIN")
		end
	end)
end

function OwnerAdminModal.setLauncherVisible(visible: boolean): ()
	launcherVisible = visible
	if toggleButton then
		toggleButton.Visible = visible
	end
end
function OwnerAdminModal.setVisible(visible: boolean): ()
	if rootGui then
		rootGui.Visible = visible
		if visible then
			UIAnimator.openModal(rootGui)
		end
	end
end

function OwnerAdminModal.mount(screenGui: ScreenGui): ()
	local player = Players.LocalPlayer
	if player:GetAttribute("MageiaIsAdmin") == true then
		mountAuthorized(screenGui)
	else
		connections[#connections + 1] = player:GetAttributeChangedSignal("MageiaIsAdmin"):Connect(function()
			if player:GetAttribute("MageiaIsAdmin") == true then
				mountAuthorized(screenGui)
			end
		end)
	end
	screenGui.Destroying:Once(OwnerAdminModal.destroy)
end

function OwnerAdminModal.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, fn in cleanups do
		fn()
	end
	table.clear(connections)
	table.clear(cleanups)
	if toggleButton and toggleButton.Parent then
		toggleButton:Destroy()
	end
	if rootGui and rootGui.Parent then
		rootGui:Destroy()
	end
	toggleButton, rootGui, godCaption, statusLabel, isMounted, launcherVisible = nil, nil, nil, nil, false, false
end
return table.freeze(OwnerAdminModal)
