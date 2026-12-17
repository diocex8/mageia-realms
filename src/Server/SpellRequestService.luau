--!strict
-- Guardia de RemoteEvents: el servidor valida TODO antes de aceptar una solicitud.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local SpellRequestService = {}
local RATE_LIMIT = 12
local WINDOW_SECONDS = 1
local requestCounts: { [number]: { count: number, resetAt: number } } = {}

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < 1e6
end

local function isRateLimited(userId: number): boolean
	local entry = requestCounts[userId]
	local now = os.clock()
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end

local function isValidPayload(payload: any): boolean
	if typeof(payload) ~= "table" then
		return false
	end
	if typeof(payload.spellId) ~= "string" then
		return false
	end
	if typeof(payload.aimDirection) ~= "Vector3" then
		return false
	end
	if typeof(payload.clientTimestamp) ~= "number" then
		return false
	end
	if not isFinite(payload.clientTimestamp) then
		return false
	end
	local magnitude = payload.aimDirection.Magnitude
	if magnitude ~= magnitude or magnitude < 1e-4 or magnitude >= 1e6 then
		return false
	end
	if not SpellDefinitions[payload.spellId] then
		return false
	end
	return true
end

function SpellRequestService.connect(onRequest: (player: Player, payload: any) -> ()): ()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local channel = remotes:WaitForChild("CastSpellRequest")
	local connections = {}

	connections[#connections + 1] = channel.OnServerEvent:Connect(function(player, payload)
		if not isValidPayload(payload) then
			return
		end
		if isRateLimited(player.UserId) then
			return
		end
		onRequest(player, payload)
	end)

	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		requestCounts[player.UserId] = nil
	end)

	script.Destroying:Once(function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end)
end

return SpellRequestService
