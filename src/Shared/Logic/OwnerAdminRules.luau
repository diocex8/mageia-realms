--!strict
-- Reglas puras (Lune) de autorización y validación del Owner Admin Panel (0 game:GetService).
local OwnerAdminRules = {}

OwnerAdminRules.OWNER_USER_IDS = table.freeze({
	[11951841447] = true,
})

OwnerAdminRules.ELEMENTS = table.freeze({
	"Fire",
	"Water",
	"Wind",
	"Lightning",
	"Ice",
	"Mist",
	"Storm",
})

OwnerAdminRules.VALID_ELEMENTS = table.freeze({
	Fire = true,
	Water = true,
	Wind = true,
	Lightning = true,
	Ice = true,
	Mist = true,
	Storm = true,
})

OwnerAdminRules.ALLOWED_ACTIONS = table.freeze({
	UnlockAllElements = true,
	EquipElement = true,
	GrantResources = true,
	SetPityNearGuarantee = true,
	MaxMasteryCurrent = true,
	StepMasteryRank = true,
	RefillVitals = true,
	ToggleGodMode = true,
	TriggerSurgeBoon = true,
	ApplyTestStun = true,
	SpawnAllDrops = true,
	CompleteQuests = true,
})

local RANK_THRESHOLDS = table.freeze({ 10, 20, 35, 50 })

local function isValidId(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return false
	end
	return value > 0 and math.floor(value) == value
end

function OwnerAdminRules.isAuthorized(userId: any, creatorId: any, isStudio: boolean): boolean
	if isStudio == true then
		return true
	end
	if not isValidId(userId) then
		return false
	end
	if OwnerAdminRules.OWNER_USER_IDS[userId] == true then
		return true
	end
	if isValidId(creatorId) and userId == creatorId then
		return true
	end
	return false
end

function OwnerAdminRules.validateCommand(action: any, arg: any): (boolean, string?)
	if typeof(action) ~= "string" or not OwnerAdminRules.ALLOWED_ACTIONS[action] then
		return false, "Invalid action"
	end
	if action == "EquipElement" then
		if typeof(arg) ~= "string" or not OwnerAdminRules.VALID_ELEMENTS[arg] then
			return false, "Invalid element"
		end
	end
	return true, nil
end

function OwnerAdminRules.nextMasteryRankXp(currentLevel: number): number
	local level = 1
	if typeof(currentLevel) == "number" and currentLevel == currentLevel then
		level = math.clamp(math.floor(currentLevel), 1, 50)
	end
	for _, target in RANK_THRESHOLDS do
		if level < target then
			return (target - 1) * 100
		end
	end
	return 0
end

return table.freeze(OwnerAdminRules)
