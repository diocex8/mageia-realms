--!strict
-- Barra contextual in-game Top-Left: SAFEZONE/IN COMBAT, botón MENU (bloqueado en combate) y QuestProg.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local AudioController = require(script.Parent.Parent.AudioController)

local ArenaContextBar = {}

export type ContextCallbacks = {
	OnReturnMenu: () -> (),
	OnOpenQuests: () -> (),
	OnCombatStateChanged: ((boolean) -> ())?,
}

local SPAWN_ORIGIN = Vector3.new(0, 1, 0)
local SAFEZONE_RADIUS = 32.0
local COMBAT_TIMEOUT = 5.0
local POLL_INTERVAL = 0.25

local rootFrame: Frame?, zoneBadge: TextLabel?, menuCaption: TextLabel? = nil, nil, nil
local questProgLabel: TextLabel?, questBarFill: Frame? = nil, nil
local lastCombatAt = -100
local inCombatState = false
local inSafeZoneState = true
local pollAccum = 0
local callbacksRef: ContextCallbacks? = nil
local connections: { RBXScriptConnection }, buttonCleanups: { () -> () } = {}, {}

local function computeDistanceToSpawn(): number
	local player = Players.LocalPlayer
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return 0
	end
	return (root.Position - SPAWN_ORIGIN).Magnitude
end

local function refreshZoneVisual(): ()
	local now = os.clock()
	local combat = (now - lastCombatAt) < COMBAT_TIMEOUT
	local safe = (not combat) and (computeDistanceToSpawn() <= SAFEZONE_RADIUS)
	if zoneBadge then
		if combat then
			zoneBadge.Text = "IN COMBAT"
			zoneBadge.TextColor3 = UITheme.HealthFill
		elseif safe then
			zoneBadge.Text = "SAFEZONE"
			zoneBadge.TextColor3 = UITheme.RunicCrystal
		else
			zoneBadge.Text = "ARENA"
			zoneBadge.TextColor3 = UITheme.DivineGold
		end
	end
	if combat ~= inCombatState then
		inCombatState = combat
		if callbacksRef and callbacksRef.OnCombatStateChanged then
			callbacksRef.OnCombatStateChanged(combat)
		end
	end
	inSafeZoneState = safe
end

local function onMenuButtonClick(): ()
	refreshZoneVisual()
	if inCombatState then
		AudioController.playUiSfx("Error")
		if menuCaption then
			menuCaption.Text = "IN COMBAT · WAIT"
			task.delay(1.2, function()
				if menuCaption then
					menuCaption.Text = "MENU"
				end
			end)
		end
		return
	end
	AudioController.playUiSfx("ReturnMenu")
	if callbacksRef then
		callbacksRef.OnReturnMenu()
	end
end

local function onQuestSync(payload: any): ()
	if typeof(payload) ~= "table" or not questProgLabel then
		return
	end
	local daily = typeof(payload.Daily) == "table" and payload.Daily or {}
	local casts = math.floor(daily.DailyCasts or 0)
	local dmg = math.floor(daily.DailyDamage or 0)
	questProgLabel.Text = string.format("QUESTS · %d/15 Casts · %d/500 Dmg", casts, dmg)
	if questBarFill then
		local ratio = math.clamp((math.min(casts / 15, 1) + math.min(dmg / 500, 1)) * 0.5, 0.04, 1)
		questBarFill.Size = UDim2.fromScale(ratio, 1)
	end
end

local function buildTopRow(root: Frame): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "TopRow", 1
	row.Size, row.Parent = UDim2.fromScale(1, 0.48), root
	local badgeBox = Instance.new("Frame")
	badgeBox.Name, badgeBox.BackgroundColor3, badgeBox.BorderSizePixel = "ZoneBadgeBox", UITheme.SheenLight, 0
	badgeBox.Size, badgeBox.Parent = UDim2.fromScale(0.56, 1), row
	ModalKit.styleSurface(badgeBox, UITheme.DivineGoldDark)
	local badge = ModalKit.makeLabel(badgeBox, "ZoneBadge", 12)
	badge.Position, badge.Size = UDim2.fromScale(0.06, 0.14), UDim2.fromScale(0.88, 0.72)
	badge.FontFace, badge.TextXAlignment = UITheme.FontDisplay, Enum.TextXAlignment.Center
	badge.TextColor3, badge.Text = UITheme.RunicCrystal, "SAFEZONE"
	zoneBadge = badge
	local menuBtn = ModalKit.addButton(row, {
		text = "MENU",
		x = 0.60,
		y = 0,
		width = 0.40,
		height = 1,
		accent = UITheme.DivineGold,
		onClick = onMenuButtonClick,
	}, buttonCleanups)
	menuBtn.Name = "ReturnMenuButton"
	local cap = menuBtn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		menuCaption = cap
	end
end

local function buildQuestTracker(root: Frame): ()
	local btn = Instance.new("TextButton")
	btn.Name, btn.AutoButtonColor, btn.Text = "QuestProg", false, ""
	btn.Position, btn.Size = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46)
	btn.BackgroundColor3, btn.BorderSizePixel, btn.Parent = UITheme.SheenLight, 0, root
	ModalKit.styleSurface(btn, UITheme.DivineGoldDark)
	local lbl = ModalKit.makeLabel(btn, "TrackerLabel", 10)
	lbl.Position, lbl.Size = UDim2.fromScale(0.04, 0.10), UDim2.fromScale(0.92, 0.52)
	lbl.FontFace, lbl.TextColor3 = UITheme.FontLabel, UITheme.TextPrimary
	lbl.Text = "QUESTS · 0/15 Casts · 0/500 Dmg"
	questProgLabel = lbl
	questBarFill = ModalKit.makeBar(btn, UDim2.fromScale(0.04, 0.70), UDim2.fromScale(0.92, 0.18), UITheme.DivineGold)
	questBarFill.Size = UDim2.fromScale(0.04, 1)
	buttonCleanups[#buttonCleanups + 1] = UIAnimator.bindInteractiveButton(btn, UITheme.RunicCrystal, function()
		if callbacksRef then
			callbacksRef.OnOpenQuests()
		end
	end)
end

function ArenaContextBar.notifyCombatActivity(): ()
	lastCombatAt = os.clock()
	refreshZoneVisual()
end

function ArenaContextBar.isInCombat(): boolean
	return inCombatState
end

function ArenaContextBar.isInSafeZone(): boolean
	return inSafeZoneState
end

function ArenaContextBar.setVisible(visible: boolean): ()
	if rootFrame then
		rootFrame.Visible = visible
	end
end

function ArenaContextBar.mount(screenGui: ScreenGui, callbacks: ContextCallbacks): Frame
	if rootFrame then
		ArenaContextBar.destroy()
	end
	callbacksRef = callbacks
	local root = Instance.new("Frame")
	root.Name, root.BackgroundTransparency, root.ZIndex = "ArenaContextBar", 1, 20
	root.Position, root.Size = UDim2.fromScale(0.015, 0.15), UDim2.fromScale(0.24, 0.095)
	root.Visible, root.Parent = false, screenGui
	ModalKit.constrain(root, Vector2.new(272, 70), Vector2.new(360, 86))
	buildTopRow(root)
	buildQuestTracker(root)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("QuestStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onQuestSync)
	end
	connections[#connections + 1] = RunService.Heartbeat:Connect(function(dt)
		pollAccum += dt
		if pollAccum >= POLL_INTERVAL then
			pollAccum = 0
			refreshZoneVisual()
		end
	end)
	root.Destroying:Once(ArenaContextBar.destroy)
	rootFrame = root
	refreshZoneVisual()
	return root
end

function ArenaContextBar.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	zoneBadge, menuCaption, questProgLabel, questBarFill, callbacksRef = nil, nil, nil, nil, nil
	inCombatState, inSafeZoneState, pollAccum = false, true, 0
	if rootFrame and rootFrame.Parent then
		rootFrame:Destroy()
	end
	rootFrame = nil
end

return table.freeze(ArenaContextBar)
