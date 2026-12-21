--!strict
-- Puente autoritativo Combate -> Progresión: SelectElementRequest, Mastery XP, Quests, Boons y reacciones.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local EconomyForgeMath = require(ReplicatedStorage.Shared.Logic.EconomyForgeMath)
local MasteryFusionMath = require(ReplicatedStorage.Shared.Logic.MasteryFusionMath)
local PlayerDataService = require(script.Parent.PlayerDataService)
local LoadoutPresetService = require(script.Parent.LoadoutPresetService)
local MasteryService = require(script.Parent.MasteryService)
local QuestService = require(script.Parent.QuestService)
local SurgeBoonService = require(script.Parent.SurgeBoonService)

local CombatProgressionBridge = {}
local RATE_LIMIT, WINDOW_SECONDS, BOON_DAMAGE_THRESHOLD, BOON_HIT_THRESHOLD = 8, 1.0, 150, 3
local DUMMY_AURA_DURATION = 6.0
local REACTION_LABELS: { [string]: string } = {
	Firestorm = "FIRESTORM!",
	VaporBurst = "VAPOR BURST!",
	Superconduct = "SUPERCONDUCT!",
	Shatter = "SHATTER!",
}
local ELEMENT_AURA: { [string]: string } = { Fire = "Burn", Water = "Wet", Ice = "Freeze", Mist = "Wet" }
local TRAIT_POWER_MAP: { [string]: number } = {
	CelestialApex = 0.10,
	AstralEcho = 0.08,
	ArcaneEdge = 0.05,
	SteadyFocus = 0.02,
}
type DummyAura = { kind: string, expiresAt: number }
local equippedByUser: { [number]: string }, damageStreak: { [number]: number } = {}, {}
local hitStreak: { [number]: number }, dummyAuras: { [string]: DummyAura } = {}, {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local connections: { RBXScriptConnection }, initialized = {}, false

local function isRateLimited(userId: number): boolean
	local now, entry = os.clock(), requestCounts[userId]
	if not entry or now >= entry.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	entry.count += 1
	return entry.count > RATE_LIMIT
end

local function extractElementId(payload: any): string?
	local raw: any = (typeof(payload) == "table") and payload.elementId or payload
	if typeof(raw) ~= "string" then
		return nil
	end
	local magnitude = #raw
	if magnitude ~= magnitude or magnitude == 0 or magnitude > 24 then
		return nil
	end
	return raw
end

local function handleSelectElement(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not PlayerDataService.isLoaded(player) then
		return
	end
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return
	end
	if typeof(payload) == "table" and typeof(payload.action) == "string" then
		local ok, lockedElem = LoadoutPresetService.handleAction(player, payload)
		MasteryService.syncFullSnapshot(player, equippedByUser[player.UserId] or "Fire", ok and nil or lockedElem)
		return
	end
	local elementId = extractElementId(payload)
	if not elementId then
		return
	end
	if profile.UnlockedElements[elementId] ~= true then
		MasteryService.syncFullSnapshot(player, equippedByUser[player.UserId] or "Fire", elementId)
		return
	end
	equippedByUser[player.UserId] = elementId
	LoadoutPresetService.setFullElement(player, elementId)
	MasteryService.syncFullSnapshot(player, elementId, nil)
	PlayerDataService.syncClient(player)
end

function CombatProgressionBridge.getEquippedElement(player: Player): string
	return equippedByUser[player.UserId] or "Fire"
end

function CombatProgressionBridge.forceEquipElement(player: Player, elementId: string): ()
	equippedByUser[player.UserId] = elementId
	LoadoutPresetService.setFullElement(player, elementId)
	MasteryService.syncFullSnapshot(player, elementId, nil)
	PlayerDataService.syncClient(player)
end

function CombatProgressionBridge.isElementUnlocked(player: Player, element: string): boolean
	local profile = PlayerDataService.getProfile(player)
	if not profile then
		return element == "Fire"
	end
	return profile.UnlockedElements[element] == true
end

function CombatProgressionBridge.computeCombatMultipliers(player: Player, element: string)
	local profile = PlayerDataService.getProfile(player)
	local level = MasteryFusionMath.computeMasteryLevel((profile and profile.Mastery[element]) or 1)
	local mods = MasteryFusionMath.computeBranchModifiers(MasteryService.getDominantBranch(player.UserId), level)
	local traitPower = (profile and TRAIT_POWER_MAP[profile.EquippedTrait]) or 0
	local cap = EconomyForgeMath.MAX_TRAIT_POWER_DELTA
	local permanentDmg = math.clamp(mods.damageMultiplier + traitPower, 1 - cap, 1 + cap)
	return {
		damageScale = permanentDmg * SurgeBoonService.getActiveMultiplier(player),
		cooldownScale = math.clamp(mods.cooldownScale, 1 - cap, 1 + cap),
		speedScale = math.clamp(mods.mobilityScale, 1 - cap, 1 + cap),
	}
end

function CombatProgressionBridge.resolveDummyReaction(dummyId: string, element: string): (string?, number)
	local now, aura, popup, mult = os.clock(), dummyAuras[dummyId], nil, 1.0
	if aura and aura.expiresAt > now then
		local reaction = CombatRules.resolveReaction(aura.kind, element)
		if reaction then
			popup, mult, dummyAuras[dummyId] =
				REACTION_LABELS[reaction.kind] or string.upper(reaction.kind) .. "!", reaction.bonusMultiplier, nil
		end
	end
	local nextAura = ELEMENT_AURA[element]
	if nextAura and not popup then
		dummyAuras[dummyId] = { kind = nextAura, expiresAt = now + DUMMY_AURA_DURATION }
	end
	return popup, mult
end

function CombatProgressionBridge.onSpellCast(player: Player, element: string): ()
	if typeof(element) == "string" then
		MasteryService.awardMasteryXp(player, element, 6)
		QuestService.recordAction(player, "Cast", 1)
	end
end

function CombatProgressionBridge.onDamageDealt(
	player: Player,
	element: string,
	damage: number,
	reactionName: string?
): ()
	if typeof(damage) ~= "number" or damage ~= damage or damage <= 0 then
		return
	end
	MasteryService.awardMasteryXp(player, element, math.max(4, math.floor(damage * 0.4)))
	QuestService.recordAction(player, "Damage", damage)
	if reactionName and #reactionName > 0 then
		QuestService.recordAction(player, "Reaction", 1)
	end
	local userId = player.UserId
	damageStreak[userId], hitStreak[userId] = (damageStreak[userId] or 0) + damage, (hitStreak[userId] or 0) + 1
	if damageStreak[userId] >= BOON_DAMAGE_THRESHOLD or hitStreak[userId] >= BOON_HIT_THRESHOLD then
		damageStreak[userId], hitStreak[userId] = 0, 0
		SurgeBoonService.offerBoons(player, "FreeArena")
	end
end

local function scheduleInitialSync(player: Player): ()
	task.spawn(function()
		for _ = 1, 12 do
			if not player.Parent then
				return
			end
			if PlayerDataService.isLoaded(player) then
				MasteryService.syncFullSnapshot(player, equippedByUser[player.UserId] or "Fire", nil)
				QuestService.syncPlayer(player)
				return
			end
			task.wait(0.25)
		end
	end)
end

local function cleanup(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(equippedByUser)
	table.clear(damageStreak)
	table.clear(hitStreak)
	table.clear(requestCounts)
	table.clear(dummyAuras)
	initialized = false
end

function CombatProgressionBridge.init(): ()
	if initialized then
		return
	end
	initialized = true
	local selectRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SelectElementRequest")
	if selectRemote:IsA("RemoteEvent") then
		connections[#connections + 1] = selectRemote.OnServerEvent:Connect(function(player, payload)
			if typeof(payload) ~= "string" and typeof(payload) ~= "table" then
				return
			end
			handleSelectElement(player, payload)
		end)
	end
	for _, player in Players:GetPlayers() do
		scheduleInitialSync(player)
	end
	connections[#connections + 1] = Players.PlayerAdded:Connect(scheduleInitialSync)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(function(player)
		local uid = player.UserId
		equippedByUser[uid], damageStreak[uid], hitStreak[uid], requestCounts[uid] = nil, nil, nil, nil
		LoadoutPresetService.clearPlayer(uid)
	end)
	script.Destroying:Once(cleanup)
end

return table.freeze(CombatProgressionBridge)
