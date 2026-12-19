--!strict
-- Estados alterados autoritativos: Burn, Stun, Freeze y Knockback con DR persistente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)

local StatusEffectService = {}
local StatusKinds = { Burn = true, Stun = true, Freeze = true, Knockback = true, ["Wet"] = true }

type DREntry = {
	stacks: number,
	lastHit: number,
	immuneUntil: number,
}

type PlayerStatusRecord = {
	active: { [string]: number },
	dr: { [string]: DREntry },
	burnToken: number,
}

export type StatusOptions = {
	power: number?,
	direction: Vector3?,
}

local records: { [number]: PlayerStatusRecord } = {}

local function getRecord(userId: number): PlayerStatusRecord
	local record = records[userId]
	if not record then
		record = { active = {}, dr = {}, burnToken = 0 }
		records[userId] = record
	end
	return record
end

local function applyDiminishing(record: PlayerStatusRecord, kind: string, duration: number, now: number): number
	local entry = record.dr[kind]
	if not entry then
		entry = { stacks = 0, lastHit = 0, immuneUntil = 0 }
		record.dr[kind] = entry
	end
	local result = CombatRules.computeDiminishingReturn(entry.stacks, entry.lastHit, now, entry.immuneUntil)
	entry.stacks = result.nextStacks
	entry.lastHit = now
	entry.immuneUntil = result.immuneUntil
	return duration * result.factor
end

local function burnOverTime(player: Player, token: number, duration: number, power: number): ()
	local endTime = os.clock() + duration
	local tickDamage = math.clamp(power, 0, 25)
	while os.clock() < endTime do
		local record = records[player.UserId]
		if not record or record.burnToken ~= token then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid:TakeDamage(tickDamage)
		end
		task.wait(0.5)
	end
end

local function applyKnockback(player: Player, options: StatusOptions?): ()
	if not options or not options.direction then
		return
	end
	local magnitude = options.direction.Magnitude
	if magnitude ~= magnitude or magnitude < 1e-4 then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local force = math.clamp(options.power or 0, 0, 60)
		local impulse = options.direction.Unit * force
		if impulse == impulse then
			root.AssemblyLinearVelocity += impulse
		end
	end
end

function StatusEffectService.applyStatus(player: Player, kind: string, duration: number, options: StatusOptions?): ()
	if not StatusKinds[kind] or not player then
		return
	end
	if duration <= 0 or duration ~= duration or duration >= 1e6 then
		return
	end
	local record = getRecord(player.UserId)
	local now = os.clock()
	local effectiveDuration = duration
	if kind == "Stun" or kind == "Freeze" then
		effectiveDuration = applyDiminishing(record, kind, duration, now)
		if effectiveDuration <= 0 then
			return
		end
	end
	record.active[kind] = now + effectiveDuration
	if kind == "Burn" then
		record.burnToken += 1
		local power = (options and options.power) or 4
		task.spawn(burnOverTime, player, record.burnToken, effectiveDuration, power)
	elseif kind == "Knockback" then
		applyKnockback(player, options)
	end
end

function StatusEffectService.isStunned(player: Player): boolean
	local record = records[player.UserId]
	if not record then
		return false
	end
	local now = os.clock()
	local stunUntil = record.active.Stun
	local freezeUntil = record.active.Freeze
	return (stunUntil ~= nil and stunUntil > now) or (freezeUntil ~= nil and freezeUntil > now)
end

function StatusEffectService.getActiveStatuses(player: Player): { [string]: number }
	local result: { [string]: number } = {}
	local record = records[player.UserId]
	if not record then
		return result
	end
	local now = os.clock()
	for kind, untilTime in record.active do
		if untilTime > now then
			result[kind] = untilTime - now
		end
	end
	return result
end

function StatusEffectService.resolveIncomingReaction(player: Player, incomingElement: string)
	local record = records[player.UserId]
	if typeof(incomingElement) ~= "string" or not record then
		return nil
	end
	local now = os.clock()
	for kind, untilTime in record.active do
		if untilTime > now then
			local reaction = CombatRules.resolveReaction(kind, incomingElement)
			if reaction then
				return reaction
			end
		end
	end
	return nil
end

function StatusEffectService.clearPlayer(player: Player): ()
	local record = records[player.UserId]
	if record then
		record.burnToken += 1
		records[player.UserId] = nil
	end
end

local connections: { RBXScriptConnection } = {}
connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
	StatusEffectService.clearPlayer(player)
end)
script.Destroying:Once(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(records)
end)

return table.freeze(StatusEffectService)
