--!strict
-- Autoridad servidor de CombatStateMachine (8 estados), Block/Perfect Parry/Posture y Guard-Break.
local Players, RunService, ReplicatedStorage =
	game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local CombatStateMachine = require(ReplicatedStorage.Shared.Logic.CombatStateMachine)
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local CombatProgressionBridge = require(script.Parent.CombatProgressionBridge)
local CombatDefenseHelper = require(script.Parent.CombatDefenseHelper)
local StatusEffectService = require(script.Parent.StatusEffectService)

local CombatStateService = {}
local MAX_POSTURE, POSTURE_REGEN, POSTURE_REGEN_DELAY, RATE_LIMIT, WINDOW_SECONDS = 100, 18, 2.0, 12, 1.0
type PlayerFSM = {
	fsm: CombatStateMachine.Machine,
	isBlocking: boolean,
	blockStartedAt: number,
	posture: number,
	lastPostureHitAt: number,
}
export type DefenseSnapshot = { isBlocking: boolean, blockElapsed: number, posture: number, lookVector: Vector3 }
local states: { [number]: PlayerFSM } = {}
local requestCounts: { [number]: { count: number, resetAt: number } } = {}
local respawnConns: { [number]: RBXScriptConnection }, connections: { RBXScriptConnection } = {}, {}
local vfxChannel: UnreliableRemoteEvent?, initialized = nil, false

local function getEntry(player: Player): PlayerFSM
	local entry = states[player.UserId]
	if not entry then
		entry = {
			fsm = CombatStateMachine.new(),
			isBlocking = false,
			blockStartedAt = 0,
			posture = MAX_POSTURE,
			lastPostureHitAt = 0,
		}
		states[player.UserId] = entry
	end
	return entry
end
local function isRateLimited(userId: number): boolean
	local now, bucket = os.clock(), requestCounts[userId]
	if not bucket or now >= bucket.resetAt then
		requestCounts[userId] = { count = 1, resetAt = now + WINDOW_SECONDS }
		return false
	end
	bucket.count += 1
	return bucket.count > RATE_LIMIT
end
local function getLiveRoot(player: Player): BasePart?
	local char = player.Character
	local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
		return nil
	end
	return (root and root:IsA("BasePart")) and root or nil
end
function CombatStateService.isBlocking(player: Player): boolean
	local entry = getEntry(player)
	return entry.isBlocking and entry.fsm.state == "Blocking"
end
function CombatStateService.getDefenseSnapshot(player: Player): DefenseSnapshot
	local entry, root = getEntry(player), getLiveRoot(player)
	CombatStateMachine.step(entry.fsm, os.clock())
	local blocking = entry.isBlocking and entry.fsm.state == "Blocking"
	return {
		isBlocking = blocking,
		blockElapsed = blocking and (os.clock() - entry.blockStartedAt) or 99,
		posture = entry.posture,
		lookVector = root and root.CFrame.LookVector or Vector3.new(0, 0, -1),
	}
end
function CombatStateService.canAct(player: Player, actionKind: string): boolean
	if StatusEffectService.isStunned(player) and actionKind ~= "Evasive" then
		return false
	end
	return CombatStateMachine.canAct(getEntry(player).fsm, actionKind, os.clock())
end
function CombatStateService.enterAction(
	player: Player,
	targetState: CombatStateMachine.CombatState,
	duration: number,
	opts: { endlag: number?, isEvasive: boolean?, tag: string? }?
): boolean
	local entry = getEntry(player)
	entry.isBlocking = targetState == "Blocking"
	return CombatStateMachine.transition(entry.fsm, targetState, {
		now = os.clock(),
		duration = duration,
		endlag = opts and opts.endlag or 0,
		isEvasive = opts and opts.isEvasive or false,
		tag = opts and opts.tag or nil,
	})
end
function CombatStateService.commitDefenseOutcome(
	defender: Player,
	attacker: Player?,
	result: CombatRules.DefenseResult,
	element: string
): ()
	local entry, root = getEntry(defender), getLiveRoot(defender)
	entry.posture = result.nextPosture
	local pos = root and root.Position or Vector3.zero
	local info = { origin = pos, casterUserId = defender.UserId }
	if result.outcome == "PerfectParry" then
		CombatDefenseHelper.emitVfx(vfxChannel, "Parry_Success", "Impact", info)
	elseif result.outcome == "GuardBreak" then
		entry.isBlocking, entry.lastPostureHitAt = false, os.clock()
		CombatDefenseHelper.emitVfx(vfxChannel, "Block_" .. element, "Interrupted", info)
		CombatDefenseHelper.emitVfx(vfxChannel, "GuardBreak_" .. element, "Impact", info)
	elseif result.outcome == "Blocked" then
		entry.lastPostureHitAt = os.clock()
		CombatDefenseHelper.emitVfx(vfxChannel, "Block_" .. element, "Impact", info)
	end
	CombatDefenseHelper.applyPostOutcome(result, defender, attacker, CombatStateService.enterAction)
end
local function emitBlock(player: Player, phase: string, origin: Vector3): ()
	local elem = CombatProgressionBridge.getEquippedElement(player)
	CombatDefenseHelper.emitVfx(vfxChannel, "Block_" .. elem, phase, { origin = origin, casterUserId = player.UserId })
end
local function handleBlockRequest(player: Player, payload: any): ()
	if isRateLimited(player.UserId) or not CombatDefenseHelper.isValidBlockPayload(payload) then
		return
	end
	local root = getLiveRoot(player)
	if not root then
		return
	end
	local entry, now = getEntry(player), os.clock()
	if payload.blocking then
		local ok = not StatusEffectService.isStunned(player)
			and CombatStateMachine.transition(entry.fsm, "Blocking", { now = now, tag = "Block" })
		if ok then
			entry.isBlocking, entry.blockStartedAt = true, now
			emitBlock(player, "Windup", root.Position)
		end
	elseif entry.isBlocking then
		entry.isBlocking = false
		CombatStateMachine.transition(entry.fsm, "Idle", { now = now })
		emitBlock(player, "Interrupted", root.Position)
	end
end
function CombatStateService.clearPlayer(player: Player): ()
	states[player.UserId], requestCounts[player.UserId] = nil, nil
end
local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	local now = os.clock()
	for _, entry in states do
		CombatStateMachine.step(entry.fsm, now)
		if
			not entry.isBlocking
			and entry.posture < MAX_POSTURE
			and (now - entry.lastPostureHitAt) >= POSTURE_REGEN_DELAY
		then
			entry.posture = math.min(MAX_POSTURE, entry.posture + POSTURE_REGEN * dt)
		end
	end
end
local function cleanup(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, conn in respawnConns do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(respawnConns)
	table.clear(states)
	table.clear(requestCounts)
	initialized = false
end
local function bindPlayerLifecycle(plr: Player): ()
	respawnConns[plr.UserId] = plr.CharacterAdded:Connect(function()
		CombatStateService.clearPlayer(plr)
	end)
end
local function onPlayerLeaving(plr: Player): ()
	if respawnConns[plr.UserId] then
		respawnConns[plr.UserId]:Disconnect()
		respawnConns[plr.UserId] = nil
	end
	CombatStateService.clearPlayer(plr)
end
function CombatStateService.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local blockRemote, vfxObj = remotes:WaitForChild("BlockStateRequest"), remotes:WaitForChild("ReplicateSpellVFX")
	vfxChannel = vfxObj:IsA("UnreliableRemoteEvent") and vfxObj or nil
	if blockRemote:IsA("RemoteEvent") then
		connections[#connections + 1] = blockRemote.OnServerEvent:Connect(function(player, payload)
			if typeof(payload) ~= "table" then
				return
			end
			if
				payload.facing ~= nil
				and (typeof(payload.facing) ~= "Vector3" or payload.facing.Magnitude ~= payload.facing.Magnitude)
			then
				return
			end
			handleBlockRequest(player, payload)
		end)
	end
	for _, plr in Players:GetPlayers() do
		bindPlayerLifecycle(plr)
	end
	connections[#connections + 1] = Players.PlayerAdded:Connect(bindPlayerLifecycle)
	connections[#connections + 1] = Players.PlayerRemoving:Connect(onPlayerLeaving)
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	script.Destroying:Once(cleanup)
end
return table.freeze(CombatStateService)
