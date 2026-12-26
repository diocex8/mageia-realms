--!strict
-- Servicio Server-Authoritative de la Tienda Ética (0% P2W, compra con Essences + ProcessReceipt idempotente).
local MarketplaceService = game:GetService("MarketplaceService")
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local EthicalShopCatalog = require(ReplicatedStorage.Shared.EthicalShopCatalog)
local ProfileSchema = require(ReplicatedStorage.Shared.Logic.ProfileSchema)
local PlayerDataService = require(script.Parent.PlayerDataService)

local EthicalShopService = {}
local RATE_LIMIT_SEC, MAX_ID_LEN = 0.6, 64
local lastRequestAt: { [number]: number }, processedReceipts: { [string]: boolean } = {}, {}
local connections: { RBXScriptConnection }, syncRemote: RemoteEvent?, initialized = {}, nil, false

local function checkRateLimit(userId: number): boolean
	local now = os.clock()
	local prev = lastRequestAt[userId]
	if prev and (now - prev) < RATE_LIMIT_SEC then
		return false
	end
	lastRequestAt[userId] = now
	return true
end
local function isFiniteNonNeg(val: any): boolean
	return typeof(val) == "number" and val == val and math.abs(val) ~= math.huge and val >= 0
end
local function sendSync(player: Player, statusText: string?, isError: boolean?): ()
	local profile = PlayerDataService.getProfile(player)
	if not (syncRemote and profile) then
		return
	end
	syncRemote:FireClient(player, {
		Owned = profile.Auras,
		EquippedAura = profile.EquippedAura,
		Essences = profile.Essences,
		Status = statusText or "",
		IsError = isError == true,
	})
end
local function purchaseWithEssences(player: Player, item: EthicalShopCatalog.ShopItem): ()
	local profile = PlayerDataService.getProfile(player)
	if not profile or not isFiniteNonNeg(profile.Essences) or not isFiniteNonNeg(item.Price) then
		sendSync(player, "Profile not ready", true)
		return
	end
	if profile.Auras[item.Id] == true then
		sendSync(player, "Already owned", false)
		return
	end
	local ok, nextBal = ProfileSchema.validateCurrencyDelta(profile.Essences, -item.Price)
	if not ok then
		sendSync(player, string.format("Need %d Essences", item.Price), true)
		return
	end
	profile.Essences, profile.Auras[item.Id] = nextBal, true
	if profile.EquippedAura == "" then
		profile.EquippedAura = item.Id
	end
	PlayerDataService.syncClient(player)
	sendSync(player, "Unlocked: " .. item.Name, false)
end
local function onPurchaseRequest(player: Player, payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.itemId) ~= "string" or #payload.itemId > MAX_ID_LEN then
		return
	end
	if not checkRateLimit(player.UserId) then
		return
	end
	local item = EthicalShopCatalog.getItem(payload.itemId)
	if not EthicalShopCatalog.isEthicalItem(item) or not item then
		sendSync(player, "Invalid catalog item", true)
		return
	end
	if item.Currency == "Essences" then
		purchaseWithEssences(player, item)
	elseif item.GamePassId <= 0 then
		sendSync(player, "Preview only — configure live GamePassId before publish", false)
	else
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, item.GamePassId)
		end)
	end
end
local function onEquipRequest(player: Player, payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.itemId) ~= "string" or #payload.itemId > MAX_ID_LEN then
		return
	end
	local profile = checkRateLimit(player.UserId) and PlayerDataService.getProfile(player) or nil
	if not profile then
		return
	end
	if payload.itemId == "" then
		profile.EquippedAura = ""
		sendSync(player, "Unequipped cosmetic", false)
	elseif profile.Auras[payload.itemId] == true then
		profile.EquippedAura = payload.itemId
		PlayerDataService.syncClient(player)
		sendSync(player, "Equipped cosmetic", false)
	else
		sendSync(player, "Cosmetic not owned", true)
	end
end
local function findItemByProductId(productId: number): EthicalShopCatalog.ShopItem?
	for _, item in EthicalShopCatalog.getAll() do
		if item.Currency == "Robux" and item.GamePassId == productId and productId > 0 then
			return item
		end
	end
	return nil
end
local function processReceipt(receiptInfo: any): Enum.ProductPurchaseDecision
	if typeof(receiptInfo) ~= "table" or typeof(receiptInfo.PurchaseId) ~= "string" then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if processedReceipts[receiptInfo.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	local item = findItemByProductId(receiptInfo.ProductId)
	local profile = player and PlayerDataService.getProfile(player) or nil
	if not (player and item and profile and EthicalShopCatalog.isEthicalItem(item)) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	profile.Auras[item.Id], processedReceipts[receiptInfo.PurchaseId] = true, true
	PlayerDataService.syncClient(player)
	sendSync(player, "Unlocked: " .. item.Name, false)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
local function isValidShopPayload(plr: any, data: any): boolean
	if typeof(plr) ~= "Instance" or not plr:IsA("Player") or typeof(data) ~= "table" then
		return false
	end
	local nonce = typeof(data.ts) == "number" and data.ts or 0
	if nonce ~= nonce or math.abs(nonce) == math.huge then
		return false
	end
	-- Guardia de magnitud finita para vectores opcionales del cliente
	local magnitude = typeof(data.origin) == "Vector3" and data.origin.Magnitude or 0
	if magnitude ~= magnitude or magnitude == math.huge or magnitude > 1e4 then
		return false
	end
	return true
end
local function bindShopRemote(remote: Instance?, handler: (Player, any) -> ()): ()
	if not (remote and remote:IsA("RemoteEvent")) then
		return
	end
	connections[#connections + 1] = remote.OnServerEvent:Connect(function(plr, data)
		if isValidShopPayload(plr, data) then
			handler(plr, data)
		end
	end)
end
local function connectRemotes(remotes: Instance): ()
	local sync = remotes:FindFirstChild("ShopStateSync")
	syncRemote = (sync and sync:IsA("RemoteEvent")) and sync or nil
	bindShopRemote(remotes:FindFirstChild("ShopPurchaseRequest"), onPurchaseRequest)
	bindShopRemote(remotes:FindFirstChild("ShopEquipCosmeticRequest"), onEquipRequest)
end
function EthicalShopService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
	if not remotes then
		return
	end
	connectRemotes(remotes)
	connections[#connections + 1] = Players.PlayerAdded:Connect(function(plr)
		task.delay(1.2, function()
			if plr.Parent then
				sendSync(plr, "", false)
			end
		end)
	end)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(plr)
		lastRequestAt[plr.UserId] = nil
	end)
	MarketplaceService.ProcessReceipt = processReceipt
end
function EthicalShopService.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(lastRequestAt)
	syncRemote, initialized = nil, false
end

script.Destroying:Once(EthicalShopService.destroy)
return table.freeze(EthicalShopService)
