--!strict
-- Estados alterados autoritativos: Burn, Stun, Freeze y Knockback con DR centralizado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)

local StatusEffectService = {}
local StatusKinds = { Burn = true, Stun = true, Freeze = true, Knockback = true }
local states: { [number]: any } = {}
local tokens: { [number]: number } = {}

type StatusOptions = {
	power: number?,
	direction: Vector3?,
}

local function getState(userId: number): any
	local state = states[userId]
	if not state then
		state = {}
		states[userId] = state
	end
	return state
end

local function applyDiminishing(state: any, kind: string, duration: number, now: number): number
	local entry = state[kind]
	if not entry then
		entry = { stacks = 0, lastHit = 0, immuneUntil = 0 }
		state[kind] = entry
	end
	local result = CombatRules.computeDiminishingReturn(entry.stacks, entry.lastHit, now, entry.immuneUntil)
	entry.stacks = result.nextStacks
	entry.lastHit = now
	entry.immuneUntil = result.immuneUntil
	return duration * result.factor
end

local function burnOverTime(player: Player, token: number, duration: number, power: number): ()
	local endTime = os.clock() + duration
	while os.clock() < endTime and token == tokens[player.UserId] do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid:TakeDamage(math.clamp(power, 0, 25))
		end
		task.wait(0.5)
	end
end

local function applyKnockback(player: Player, options: StatusOptions?): ()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") and options and options.direction then
		local impulse = options.direction.Unit * math.clamp(options.power or 0, 0, 60)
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
	local state = getState(player.UserId)
	local now = os.clock()
	local token = (tokens[player.UserId] or 0) + 1
	tokens[player.UserId] = token
	if kind == "Stun" or kind == "Freeze" then
		duration = applyDiminishing(state, kind, duration, now)
		if duration <= 0 then
			return
		end
	end
	state[kind] = { untilTime = now + duration, token = token }
	if kind == "Burn" then
		task.spawn(burnOverTime, player, token, duration, options and options.power or 4)
	elseif kind == "Knockback" then
		applyKnockback(player, options)
	end
end

function StatusEffectService.isStunned(player: Player): boolean
	local state = states[player.UserId]
	local stun = state and state.Stun
	return stun ~= nil and stun.untilTime > os.clock()
end

function StatusEffectService.getActiveStatuses(player: Player): { [string]: number }
	local result = {}
	local state = states[player.UserId]
	if not state then
		return result
	end
	for kind, entry in state do
		if type(entry) == "table" and entry.untilTime and entry.untilTime > os.clock() then
			result[kind] = math.max(0, entry.untilTime - os.clock())
		end
	end
	return result
end

function StatusEffectService.clearPlayer(player: Player): ()
	states[player.UserId] = nil
	tokens[player.UserId] = (tokens[player.UserId] or 0) + 1
end

local connections = {}
connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
	StatusEffectService.clearPlayer(player)
end)
script.Destroying:Once(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(states)
	table.clear(tokens)
end)

return StatusEffectService
