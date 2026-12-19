--!strict
-- Spawner periódico de drops físicos en el Dojo/Arena (tope 4 simultáneos, cada 12s, BillboardGui limpio).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local ArenaDropService = require(script.Parent.ArenaDropService)

local ArenaDropSpawner = {}

local SPAWN_INTERVAL, INITIAL_DELAY, MAX_ACTIVE_DROPS = 12.0, 2.0, 4
local ARENA_CENTER = Vector3.new(0, 2.2, -12)

type DropSpec = { dropType: string, amount: number, label: string }
local ROTATION: { DropSpec } = {
	{ dropType = "Essences", amount = 25, label = "ESSENCES +25" },
	{ dropType = "BasicRune", amount = 5, label = "BASIC RUNE +5" },
	{ dropType = "ManaCrystal", amount = 20, label = "MANA ORB" },
}

local active, initialized, cursor = false, false, 0

local function getDropTint(dropType: string): Color3
	if dropType == "Essences" then
		return UITheme.DivineGold
	elseif dropType == "BasicRune" then
		return UITheme.RunicCrystal
	end
	return UITheme.HealthFill
end

local function attachDropLabel(part: BasePart, text: string, color: Color3): ()
	local board = Instance.new("BillboardGui")
	board.Name = "DropLabel"
	board.AlwaysOnTop = false
	board.MaxDistance = 45
	board.StudsOffset = Vector3.new(0, 1.9, 0)
	board.Size = UDim2.fromScale(4.6, 1.0)
	board.Adornee = part
	board.Parent = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = UITheme.FontDisplay
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeColor3 = UITheme.BackgroundDeep
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = board
end

local function styleDropPart(dropId: string, spec: DropSpec): ()
	local folder = Workspace:FindFirstChild("Drops")
	if not folder then
		return
	end
	for _, child in folder:GetChildren() do
		if child:IsA("BasePart") and child:GetAttribute("DropId") == dropId then
			local tint = getDropTint(spec.dropType)
			child.Shape, child.Size, child.Color = Enum.PartType.Ball, Vector3.new(1.5, 1.5, 1.5), tint
			child:SetAttribute("MageiaDropId", dropId)
			child:SetAttribute("MageiaDropType", spec.dropType)
			attachDropLabel(child, spec.label, tint)
			break
		end
	end
end

local function trySpawnDrop(): ()
	local folder = Workspace:FindFirstChild("Drops")
	if folder and #folder:GetChildren() >= MAX_ACTIVE_DROPS then
		return
	end
	cursor = (cursor % #ROTATION) + 1
	local spec = ROTATION[cursor]
	local angle, radius = math.random() * math.pi * 2, 12 + math.random() * 14
	local pos = ARENA_CENTER + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
	local dropId = ArenaDropService.spawnDrop(spec.dropType, spec.amount, pos)
	if dropId then
		styleDropPart(dropId, spec)
	end
end

local function spawnLoop(): ()
	task.wait(INITIAL_DELAY)
	while active do
		trySpawnDrop()
		task.wait(SPAWN_INTERVAL)
	end
end

local function cleanup(): ()
	active, initialized, cursor = false, false, 0
end

function ArenaDropSpawner.init(): ()
	if initialized then
		return
	end
	initialized, active = true, true
	task.spawn(spawnLoop)
	script.Destroying:Once(cleanup)
end

return table.freeze(ArenaDropSpawner)
