--!strict
-- Drops físicos autoritativos en Workspace/Drops con TTL, distancia, anti-doble-claim y escala anti-AFK.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ArenaDropService = {}

local DROP_TTL_SECONDS = 30
local MAX_PICKUP_DISTANCE = 14
local RATE_LIMIT = 8
local WINDOW_SECONDS = 1
local MAX_PICKUPS_PER_MINUTE = 24

type DropEntry = {
	id: string,
	dropType: string,
	amount: number,
	position: Vector3,
	expiresAt: number,
	part: BasePart,
}

local VALID_TYPES: { [string]: boolean } = {
	Essences = true,
	ManaCrystal = true,
	BasicRune = true,
}

local activeDrops: { [string]: DropEntry } = {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local minutePickups: { [number]: { count: number, resetAt: number } } = {}
local connections: { RBXScriptConnection } = {}
local dropsFolder: Folder? = nil
local initialized = false

local function ensureDropsFolder(): Folder
	if dropsFolder and dropsFolder.Parent then
		return dropsFolder
	end
	local existing = Workspace:FindFirstChild("Drops")
	if existing and existing:IsA("Folder") then
		dropsFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "Drops"
	folder.Parent = Workspace
	dropsFolder = folder
	return folder
end

local function isRateLimited(userId: number): boolean
	local now = os.clock()
	local entry = requestCounts[userId]
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end

local function consumeAfkScale(userId: number): number
	local now = os.clock()
	local entry = minutePickups[userId]
	if not entry or now >= entry.resetAt then
		entry = { count = 0, resetAt = now + 60 }
		minutePickups[userId] = entry
	end
	local scale = EconomyForgeMath.computeAfkRewardScale(entry.count, MAX_PICKUPS_PER_MINUTE)
	entry.count += 1
	return scale
end

local function removeDrop(dropId: string): ()
	local drop = activeDrops[dropId]
	if not drop then
		return
	end
	activeDrops[dropId] = nil
	if drop.part.Parent then
		drop.part:Destroy()
	end
end

local function creditDrop(player: Player, drop: DropEntry, scale: number): ()
	local scaledAmount = math.floor(drop.amount * scale + 0.5)
	if scaledAmount <= 0 then
		return
	end
	if drop.dropType == "BasicRune" then
		PlayerDataService.addRunes(player, "Basic", scaledAmount)
	elseif drop.dropType == "Essences" then
		PlayerDataService.addEssences(player, scaledAmount)
	elseif drop.dropType == "ManaCrystal" then
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + scaledAmount)
		end
	end
	PlayerDataService.syncClient(player)
end

local function handlePickupRequest(player: Player, dropId: any): ()
	if isRateLimited(player.UserId) then
		return
	end
	if typeof(dropId) ~= "string" or not PlayerDataService.isLoaded(player) then
		return
	end
	local drop = activeDrops[dropId]
	if not drop or os.clock() > drop.expiresAt then
		removeDrop(dropId)
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local magnitude = (drop.position - root.Position).Magnitude
	if magnitude ~= magnitude or magnitude > MAX_PICKUP_DISTANCE then
		return
	end
	removeDrop(dropId)
	local scale = consumeAfkScale(player.UserId)
	creditDrop(player, drop, scale)
end

local function createDropPart(dropId: string, dropType: string, position: Vector3): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Position = "Drop_" .. dropType, Vector3.new(1.2, 1.2, 1.2), position
	part.Anchored, part.CanCollide, part.Material = true, false, Enum.Material.Neon
	part:SetAttribute("DropId", dropId)
	part:SetAttribute("DropType", dropType)
	part.Parent = ensureDropsFolder()
	return part
end

function ArenaDropService.spawnDrop(dropType: string, amount: number, position: Vector3): string?
	if not VALID_TYPES[dropType] or typeof(amount) ~= "number" or amount ~= amount then
		return nil
	end
	if amount <= 0 or typeof(position) ~= "Vector3" then
		return nil
	end
	local posMagnitude = position.Magnitude
	if posMagnitude ~= posMagnitude or posMagnitude == math.huge then
		return nil
	end
	local dropId = HttpService:GenerateGUID(false)
	local part = createDropPart(dropId, dropType, position)
	activeDrops[dropId] = {
		id = dropId,
		dropType = dropType,
		amount = math.floor(amount),
		position = position,
		expiresAt = os.clock() + DROP_TTL_SECONDS,
		part = part,
	}
	task.delay(DROP_TTL_SECONDS, function()
		removeDrop(dropId)
	end)
	return dropId
end

local function cleanup(): ()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for dropId in activeDrops do
		removeDrop(dropId)
	end
	table.clear(requestCounts)
	table.clear(minutePickups)
	initialized = false
end

function ArenaDropService.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensureDropsFolder()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local pickupObj = remotes:WaitForChild("DropPickupRequest")
	if pickupObj:IsA("RemoteEvent") then
		connections[#connections + 1] = pickupObj.OnServerEvent:Connect(function(player, dropId)
			if typeof(dropId) ~= "string" then
				return
			end
			handlePickupRequest(player, dropId)
		end)
	end
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		requestCounts[player.UserId] = nil
		minutePickups[player.UserId] = nil
	end)
	script.Destroying:Once(cleanup)
end

return table.freeze(ArenaDropService)
