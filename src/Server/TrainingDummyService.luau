--!strict
-- Servicio autoritativo de DPS Training Dummies para el Arcane Dojo (ventana móvil de 5s + Stun).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TrainingDummyService = {}

local DPS_WINDOW_SECONDS = 5.0
local MAX_HISTORY_SAMPLES = 128

type HitSample = { at: number, damage: number }
type DummyRecord = {
	totalDamage: number,
	stunUntil: number,
	hits: { HitSample },
}

export type DummyStats = {
	dummyId: string,
	totalDamage: number,
	dps: number,
	stunRemaining: number,
}

local records: { [string]: DummyRecord } = {}
local telemetryRemote: RemoteEvent? = nil
local initialized = false

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function getRecord(dummyId: string): DummyRecord
	local record = records[dummyId]
	if not record then
		record = { totalDamage = 0, stunUntil = 0, hits = {} }
		records[dummyId] = record
	end
	return record
end

local function pruneHits(record: DummyRecord, now: number): number
	local cutoff = now - DPS_WINDOW_SECONDS
	local kept: { HitSample } = {}
	local windowSum = 0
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
	local stunLeft = math.max(0, record.stunUntil - now)
	return {
		dummyId = dummyId,
		totalDamage = record.totalDamage,
		dps = windowSum / DPS_WINDOW_SECONDS,
		stunRemaining = stunLeft,
	}
end

function TrainingDummyService.recordHit(dummyId: string, damage: number, stunDuration: number?): ()
	if typeof(dummyId) ~= "string" or #dummyId == 0 then
		return
	end
	if not isFinite(damage) or damage <= 0 then
		return
	end
	local record = getRecord(dummyId)
	local now = os.clock()
	local safeDamage = math.clamp(damage, 0, 500)
	record.totalDamage += safeDamage
	if #record.hits >= MAX_HISTORY_SAMPLES then
		table.remove(record.hits, 1)
	end
	record.hits[#record.hits + 1] = { at = now, damage = safeDamage }
	if stunDuration and isFinite(stunDuration) and stunDuration > 0 then
		local candidate = now + math.clamp(stunDuration, 0, 10)
		if candidate > record.stunUntil then
			record.stunUntil = candidate
		end
	end
	if telemetryRemote then
		telemetryRemote:FireAllClients(TrainingDummyService.getStats(dummyId))
	end
end

local function cleanup(): ()
	table.clear(records)
	telemetryRemote = nil
	initialized = false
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
	script.Destroying:Once(cleanup)
end

return table.freeze(TrainingDummyService)
