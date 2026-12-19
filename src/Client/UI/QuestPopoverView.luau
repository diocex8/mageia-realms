--!strict
-- Popover compacto de misiones diarias/semanales y racha diaria (conectado a QuestStateSync/QuestClaimRequest).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local QuestPopoverView = {}

type QuestRowDef = { id: string, category: string, title: string, target: number, reward: string }
type QuestRowRefs = { label: TextLabel, fill: Frame, buttonText: TextLabel }

local QUEST_ROWS: { QuestRowDef } = {
	{
		id = "DailyDamage",
		category = "Daily",
		title = "DAILY · DEAL 500 DAMAGE",
		target = 500,
		reward = "+60E / +15B",
	},
	{ id = "DailyCasts", category = "Daily", title = "DAILY · CAST 15 SPELLS", target = 15, reward = "+45E / +10B" },
	{
		id = "WeeklyReactions",
		category = "Weekly",
		title = "WEEKLY · 20 REACTIONS",
		target = 20,
		reward = "+180E / +40B",
	},
}

local panel: CanvasGroup? = nil
local streakLabel: TextLabel? = nil
local streakBtnText: TextLabel? = nil
local rowRefs: { [string]: QuestRowRefs } = {}
local connections: { RBXScriptConnection } = {}
local buttonCleanups: { () -> () } = {}

local function onCloseClick(): ()
	QuestPopoverView.setVisible(false)
	ModalKit.notifyClosed("QUESTS")
end

local function makeRowCard(parent: Frame, index: number, spec: QuestRowDef): ()
	local card = Instance.new("Frame")
	card.Name = spec.id .. "Row"
	card.BorderSizePixel = 0
	card.BackgroundColor3 = UITheme.SheenLight
	card.Position = UDim2.fromScale(0, 0.21 + (index - 1) * 0.20)
	card.Size = UDim2.fromScale(1, 0.175)
	card.Parent = parent
	ModalKit.styleSurface(card, UITheme.StrokeNeutral)
	local title = ModalKit.makeLabel(card, "Title", 12)
	title.Position, title.Size = UDim2.fromScale(0.03, 0.10), UDim2.fromScale(0.68, 0.38)
	title.FontFace, title.Text = UITheme.FontLabel, spec.title .. " · " .. spec.reward
	local fill = ModalKit.makeBar(card, UDim2.fromScale(0.03, 0.58), UDim2.fromScale(0.68, 0.24), UITheme.DivineGold)
	fill.Size = UDim2.fromScale(0, 1)
	local btn = ModalKit.addButton(card, {
		text = "CLAIM",
		x = 0.75,
		y = 0.16,
		width = 0.22,
		height = 0.68,
		accent = UITheme.RunicCrystal,
		onClick = function()
			ModalKit.fireRemote("QuestClaimRequest", spec.id)
		end,
	}, buttonCleanups)
	local cap = btn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		rowRefs[spec.id] = { label = title, fill = fill, buttonText = cap }
	end
end

local function buildStreakRow(surface: Frame): ()
	local card = Instance.new("Frame")
	card.Name = "LoginStreakRow"
	card.BorderSizePixel = 0
	card.BackgroundColor3 = UITheme.SheenLight
	card.Position = UDim2.fromScale(0, 0.82)
	card.Size = UDim2.fromScale(1, 0.165)
	card.Parent = surface
	ModalKit.styleSurface(card, UITheme.DivineGoldDark)
	local lbl = ModalKit.makeLabel(card, "StreakLabel", 12)
	lbl.Position, lbl.Size = UDim2.fromScale(0.03, 0.22), UDim2.fromScale(0.68, 0.56)
	lbl.FontFace, lbl.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	lbl.Text = "DAILY LOGIN STREAK · DAY 1 / 7"
	streakLabel = lbl
	local btn = ModalKit.addButton(card, {
		text = "CLAIM DAY",
		x = 0.75,
		y = 0.16,
		width = 0.22,
		height = 0.68,
		accent = UITheme.DivineGold,
		onClick = function()
			ModalKit.fireRemote("QuestClaimRequest", "LoginStreak")
		end,
	}, buttonCleanups)
	local cap = btn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		streakBtnText = cap
	end
end

local function buildChrome(surface: Frame): ()
	local title = ModalKit.makeLabel(surface, "Title", 18)
	title.Size = UDim2.fromScale(0.84, 0.12)
	title.FontFace, title.TextColor3 = UITheme.FontDisplay, UITheme.DivineGold
	title.Text = "ARENA QUESTS & STREAK"
	ModalKit.addButton(surface, {
		text = "X",
		x = 0.90,
		y = 0.01,
		width = 0.10,
		height = 0.11,
		accent = UITheme.DivineGold,
		onClick = onCloseClick,
	}, buttonCleanups)
	local rule = Instance.new("Frame")
	rule.Name, rule.BorderSizePixel = "HeaderRule", 0
	rule.Position, rule.Size = UDim2.fromScale(0, 0.16), UDim2.fromScale(1, 0.006)
	rule.BackgroundColor3, rule.Parent = UITheme.DivineGoldDark, surface
end

local function updateStreakDisplay(streak: any): ()
	if typeof(streak) ~= "table" or not streakLabel then
		return
	end
	local days = math.clamp(math.floor(streak.Days or 1), 1, 7)
	streakLabel.Text = string.format("DAILY LOGIN STREAK · DAY %d / 7", days)
	if streakBtnText then
		local today = math.floor(os.time() / 86400)
		if (streak.LastClaimDay or 0) >= today then
			streakBtnText.Text = "CLAIMED"
		else
			streakBtnText.Text = "CLAIM DAY"
		end
	end
end

local function onQuestSync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	local claimed = typeof(payload.Claimed) == "table" and payload.Claimed or {}
	for _, spec in QUEST_ROWS do
		local refs = rowRefs[spec.id]
		local bucket = payload[spec.category]
		local value = (typeof(bucket) == "table" and typeof(bucket[spec.id]) == "number") and bucket[spec.id] or 0
		if refs then
			local clamped = math.clamp(value, 0, spec.target)
			refs.label.Text = string.format("%s · %d/%d", spec.title, math.floor(clamped), spec.target)
			UIAnimator.tweenBarFill(refs.fill, clamped / spec.target, 0.18, UITheme.DivineGold)
			if claimed[spec.id] == true then
				refs.buttonText.Text = "CLAIMED"
			elseif clamped >= spec.target then
				refs.buttonText.Text = "CLAIM!"
			else
				refs.buttonText.Text = "IN PROG"
			end
		end
	end
	updateStreakDisplay(payload.LoginStreak)
end

function QuestPopoverView.mount(screenGui: ScreenGui): CanvasGroup
	if panel then
		QuestPopoverView.destroy()
	end
	local bounds = { Vector2.new(480, 320), Vector2.new(660, 420) }
	local root, surface = ModalKit.createShell(screenGui, "QuestPopoverView", UDim2.fromScale(0.46, 0.48), bounds)
	buildChrome(surface)
	for index, spec in QUEST_ROWS do
		makeRowCard(surface, index, spec)
	end
	buildStreakRow(surface)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncObj = remotes and remotes:FindFirstChild("QuestStateSync")
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onQuestSync)
	end
	root.Destroying:Once(QuestPopoverView.destroy)
	panel = root
	return root
end

function QuestPopoverView.setVisible(isOpen: boolean): ()
	if not panel then
		return
	end
	if isOpen then
		panel.Visible = true
		UIAnimator.openModal(panel)
	else
		panel.Visible = false
	end
end

function QuestPopoverView.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, cleanup in buttonCleanups do
		cleanup()
	end
	table.clear(connections)
	table.clear(buttonCleanups)
	table.clear(rowRefs)
	streakLabel, streakBtnText = nil, nil
	if panel then
		local target = panel
		panel = nil
		if target.Parent then
			target:Destroy()
		end
	end
end

return table.freeze(QuestPopoverView)
