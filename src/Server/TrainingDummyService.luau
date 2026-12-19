--!strict
-- Servicio autoritativo de DPS Training Dummies + spawn físico idempotente en Workspace/DojoDummies.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UITheme = require(ReplicatedStorage.Shared.UITheme)

local TrainingDummyService = {}

local DPS_WINDOW_SECONDS, MAX_HISTORY_SAMPLES = 5.0, 128
local AUTO_HEAL_DELAY, HEAL_POLL_INTERVAL = 4.0, 0.5
local DUMMY_FOLDER_NAME, DUMMY_NAME, DUMMY_ID = "DojoDummies", "ArcaneTrainingDummy_1", "DojoDummy_1"
local DUMMY_MAX_HEALTH, DUMMY_SPAWN_POS = 10000, Vector3.new(0, 4, -24)

type HitSample = { at: number, damage: number }
type DummyRecord = { totalDamage: number, stunUntil: number, lastHitAt: number, hits: { HitSample } }
export type DummyStats = { dummyId: string, totalDamage: number, dps: number, stunRemaining: number }

local records: { [string]: DummyRecord } = {}
local dummyModels: { [string]: Model } = {}
local telemetryRemote: RemoteEvent? = nil
local dummyFolder: Folder? = nil
local heartbeatConn: RBXScriptConnection? = nil
local healAccum, initialized = 0, false

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function getRecord(dummyId: string): DummyRecord
	local record = records[dummyId]
	if not record then
		record = { totalDamage = 0, stunUntil = 0, lastHitAt = 0, hits = {} }
		records[dummyId] = record
	end
	return record
end

local function makePart(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color = name, size, color
	part.Anchored, part.TopSurface, part.BottomSurface = true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function buildDummyVisual(model: Model, center: Vector3): (Part, Humanoid)
	local root = makePart("HumanoidRootPart", Vector3.new(2.2, 4.2, 1.4), UITheme.SurfacePanel, model)
	root.CFrame = CFrame.new(center)
	local head = makePart("Head", Vector3.new(1.8, 1.8, 1.8), UITheme.DivineGold, model)
	head.CFrame = CFrame.new(center + Vector3.new(0, 3.1, 0))
	local crest = makePart("ChestCrest", Vector3.new(1.0, 1.0, 0.35), UITheme.RunicCrystal, model)
	crest.Material, crest.CanCollide = Enum.Material.Neon, false
	crest.CFrame = CFrame.new(center + Vector3.new(0, 0.6, 0.78))
	local base = makePart("Pedestal", Vector3.new(3.8, 0.8, 3.8), UITheme.BackgroundDeep, model)
	base.CFrame = CFrame.new(center + Vector3.new(0, -2.5, 0))
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName, humanoid.MaxHealth, humanoid.Health = "Arcane Dummy", DUMMY_MAX_HEALTH, DUMMY_MAX_HEALTH
	humanoid.Parent = model
	model.PrimaryPart = root
	return root, humanoid
end

local function ensureDummyFolder(): Folder
	local existing = Workspace:FindFirstChild(DUMMY_FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		dummyFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = DUMMY_FOLDER_NAME
	folder.Parent = Workspace
	dummyFolder = folder
	return folder
end

local function spawnDefaultDummy(): ()
	local folder = ensureDummyFolder()
	local existing = folder:FindFirstChild(DUMMY_NAME)
	if existing and existing:IsA("Model") then
		existing:SetAttribute("MageiaDummyId", DUMMY_ID)
		dummyModels[DUMMY_ID] = existing
		return
	end
	local model = Instance.new("Model")
	model.Name = DUMMY_NAME
	model:SetAttribute("MageiaDummyId", DUMMY_ID)
	buildDummyVisual(model, DUMMY_SPAWN_POS)
	model.Parent = folder
	dummyModels[DUMMY_ID] = model
end

local function applyDummyHealth(dummyId: string, damage: number): ()
	local model = dummyModels[dummyId]
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.MaxHealth > 0 then
		humanoid.Health = math.max(1, humanoid.Health - damage)
	end
end

local function onHealTick(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	healAccum += dt
	if healAccum < HEAL_POLL_INTERVAL then
		return
	end
	healAccum = 0
	local now = os.clock()
	for dummyId, record in records do
		if record.lastHitAt > 0 and (now - record.lastHitAt) >= AUTO_HEAL_DELAY then
			local model = dummyModels[dummyId]
			local humanoid = model and model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health < humanoid.MaxHealth then
				humanoid.Health = humanoid.MaxHealth
			end
		end
	end
end

local function pruneHits(record: DummyRecord, now: number): number
	local cutoff, windowSum = now - DPS_WINDOW_SECONDS, 0
	local kept: { HitSample } = {}
	for _, sample in record.hits do
		if sample.at >= cutoff then
			kept[#kept + 1] = sample
			windowSum += sample.damage
		end
	end
	record.hits = kept
	return windowSum
end

function TrainingDummyService.getStats(dummyId: string): DummyStats
	if typeof(dummyId) ~= "string" or #dummyId == 0 then
		return { dummyId = "", totalDamage = 0, dps = 0, stunRemaining = 0 }
	end
	local record = records[dummyId]
	if not record then
		return { dummyId = dummyId, totalDamage = 0, dps = 0, stunRemaining = 0 }
	end
	local now = os.clock()
	local windowSum = pruneHits(record, now)
	return {
		dummyId = dummyId,
		totalDamage = record.totalDamage,
		dps = windowSum / DPS_WINDOW_SECONDS,
		stunRemaining = math.max(0, record.stunUntil - now),
	}
end

function TrainingDummyService.recordHit(dummyId: string, damage: number, stunDuration: number?): ()
	if typeof(dummyId) ~= "string" or #dummyId == 0 or not isFinite(damage) or damage <= 0 then
		return
	end
	local record, now = getRecord(dummyId), os.clock()
	local safeDamage = math.clamp(damage, 0, 500)
	record.totalDamage += safeDamage
	record.lastHitAt = now
	if #record.hits >= MAX_HISTORY_SAMPLES then
		table.remove(record.hits, 1)
	end
	record.hits[#record.hits + 1] = { at = now, damage = safeDamage }
	if stunDuration and isFinite(stunDuration) and stunDuration > 0 then
		record.stunUntil = math.max(record.stunUntil, now + math.clamp(stunDuration, 0, 10))
	end
	applyDummyHealth(dummyId, safeDamage)
	if telemetryRemote then
		telemetryRemote:FireAllClients(TrainingDummyService.getStats(dummyId))
	end
end

local function cleanup(): ()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	for _, model in dummyModels do
		if model.Parent then
			model:Destroy()
		end
	end
	table.clear(dummyModels)
	table.clear(records)
	if dummyFolder and dummyFolder.Parent and #dummyFolder:GetChildren() == 0 then
		dummyFolder:Destroy()
	end
	dummyFolder, telemetryRemote, initialized, healAccum = nil, nil, false, 0
end

function TrainingDummyService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local syncObj = remotes:WaitForChild("DummyTelemetrySync")
	if syncObj:IsA("RemoteEvent") then
		telemetryRemote = syncObj
	end
	spawnDefaultDummy()
	heartbeatConn = RunService.Heartbeat:Connect(onHealTick)
	script.Destroying:Once(cleanup)
end

return table.freeze(TrainingDummyService)
