--!strict
-- Spawner periódico de drops físicos en el Dojo/Arena (tope 4 simultáneos, cada 12s).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local ArenaDropService = require(script.Parent.ArenaDropService)

local ArenaDropSpawner = {}

local SPAWN_INTERVAL = 12.0
local INITIAL_DELAY = 2.0
local MAX_ACTIVE_DROPS = 4
local ARENA_CENTER = Vector3.new(0, 2.2, -12)

type DropSpec = { dropType: string, amount: number }
local ROTATION: { DropSpec } = {
	{ dropType = "Essences", amount = 25 },
	{ dropType = "BasicRune", amount = 5 },
	{ dropType = "ManaCrystal", amount = 20 },
}

local active = false
local initialized = false
local cursor = 0

local function getDropTint(dropType: string): Color3
	if dropType == "Essences" then
		return UITheme.DivineGold
	elseif dropType == "BasicRune" then
		return UITheme.RunicCrystal
	end
	return UITheme.HealthFill
end

local function styleDropPart(dropId: string, dropType: string): ()
	local folder = Workspace:FindFirstChild("Drops")
	if not folder then
		return
	end
	for _, child in folder:GetChildren() do
		if child:IsA("BasePart") and child:GetAttribute("DropId") == dropId then
			child.Shape = Enum.PartType.Ball
			child.Size = Vector3.new(1.5, 1.5, 1.5)
			child.Color = getDropTint(dropType)
			child:SetAttribute("MageiaDropId", dropId)
			child:SetAttribute("MageiaDropType", dropType)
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
	local angle = math.random() * math.pi * 2
	local radius = 12 + math.random() * 14
	local pos = ARENA_CENTER + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
	local dropId = ArenaDropService.spawnDrop(spec.dropType, spec.amount, pos)
	if dropId then
		styleDropPart(dropId, spec.dropType)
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
	active = false
	initialized = false
	cursor = 0
end

function ArenaDropSpawner.init(): ()
	if initialized then
		return
	end
	initialized = true
	active = true
	task.spawn(spawnLoop)
	script.Destroying:Once(cleanup)
end

return table.freeze(ArenaDropSpawner)
