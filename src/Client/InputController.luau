--!strict
-- Entrada cliente: CAS High, F exclusivo Block/Parry, InputBuffer 0.15s y apuntado cursor/Shift-Lock.
local ContextActionService = game:GetService("ContextActionService")
local RunService, ReplicatedStorage = game:GetService("RunService"), game:GetService("ReplicatedStorage")
local UIFolder, Parent = script.Parent.UI, script.Parent
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local HUDView, LobbyMenuView = require(UIFolder.HUDView), require(UIFolder.LobbyMenuView)
local CombatHudSync, AudioController, VFXController =
	require(Parent.CombatHudSync), require(Parent.AudioController), require(Parent.VFXController)
local MobilityController, CombatDepthController =
	require(Parent.MobilityController), require(Parent.CombatDepthController)
local KeybindController, ClientCombatState = require(Parent.KeybindController), require(Parent.ClientCombatState)
local DefenseCtrl, CastHelper = require(Parent.InputDefenseController), require(Parent.InputCastHelper)
local InputController = {}
local ACTION_SPELLS = { "MageiaSpell1", "MageiaSpell2", "MageiaSpell3", "MageiaSpell4", "MageiaSpell5" }
local ACTION_MANA_STEP, ACTION_GUARD = "MageiaManaStep", "MageiaArcaneGuard"
local MANA_STEP_COOLDOWN, SLOT_DEBOUNCE, HIGH_PRIORITY = 2.0, 0.10, Enum.ContextActionPriority.High.Value
local hudHandle: any = nil
local connections: { RBXScriptConnection }, unsubKeys: (() -> ())? = {}, nil
local cooldownEnds: { [string]: number }, statusExpiries: { [string]: number } = {}, {}
local lastSlotAttempt: { [number]: number }, currentMana, maxMana, manaRegenRate = {}, 100, 100, 12
local manaStepReadyAt, hudSyncAccum, wasAlive, initialized = 0, 0, true, false

local function isUiBlocking(): boolean
	return ModalKit.isOpen() or LobbyMenuView.isOpen()
end
local function isStunnedNow(): boolean
	return CombatHudSync.hasActiveStatus(statusExpiries, "Stun")
		or CombatHudSync.hasActiveStatus(statusExpiries, "Freeze")
end
local function dispatchSlot(slotIndex: number, spellId: string, def: any, now: number): ()
	local ctx = {
		mana = currentMana,
		manaCost = def.ManaCost,
		now = now,
		cooldownEnd = cooldownEnds[spellId] or 0,
		isStunned = isStunnedNow(),
	}
	if not CombatRules.canCast(ctx) then
		CombatHudSync.rejectSlot(hudHandle, slotIndex)
		AudioController.playUiSfx("Error")
		return
	end
	lastSlotAttempt[slotIndex], cooldownEnds[spellId] = now, now + def.Cooldown
	CombatHudSync.syncCooldowns(hudHandle, cooldownEnds, false)
	CastHelper.execute(spellId, def, now)
end
local function tryCastSlot(slotIndex: number): ()
	local now = os.clock()
	local debounced = (now - (lastSlotAttempt[slotIndex] or 0)) < SLOT_DEBOUNCE
	if not CombatHudSync.isLocalAlive() or isUiBlocking() or debounced then
		return
	end
	if not ClientCombatState.canAct("Spell") then
		return ClientCombatState.bufferAction("Spell", slotIndex)
	end
	local spellId = CombatHudSync.getSpellIdForSlot(hudHandle, slotIndex)
	local def = spellId and SpellDefinitions[spellId]
	if spellId and def then
		dispatchSlot(slotIndex, spellId, def, now)
	end
end
local function tryManaStep(): ()
	if not CombatHudSync.isLocalAlive() or isUiBlocking() then
		return
	end
	local now, stunned = os.clock(), isStunnedNow()
	if MobilityController.triggerManaStep(now, stunned) then
		manaStepReadyAt = now + MANA_STEP_COOLDOWN
	elseif not ArcaneFlowMath.canTriggerManaStep(now, manaStepReadyAt, stunned) then
		AudioController.playUiSfx("Error")
	end
end
local function onStateSync(snap: any): ()
	if typeof(snap) ~= "table" then
		return
	end
	maxMana = (typeof(snap.maxMana) == "number" and snap.maxMana > 0) and snap.maxMana or maxMana
	manaRegenRate = (typeof(snap.manaRegen) == "number" and snap.manaRegen >= 0) and snap.manaRegen or manaRegenRate
	if typeof(snap.mana) == "number" and snap.mana == snap.mana then
		currentMana = math.clamp(snap.mana, 0, maxMana)
		CombatHudSync.updateMana(hudHandle, currentMana / maxMana, maxMana)
	end
	if typeof(snap.cooldownEnds) == "table" then
		cooldownEnds = CombatHudSync.resolveCooldowns(snap.cooldownEnds, snap.serverNow)
		if snap.resetCooldowns == true then
			manaStepReadyAt = 0
			table.clear(statusExpiries)
			ClientCombatState.reset()
		end
		CombatHudSync.syncCooldowns(hudHandle, cooldownEnds, snap.resetCooldowns == true)
	end
	if typeof(snap.statuses) == "table" then
		statusExpiries = CombatHudSync.resolveStatusExpiries(snap.statuses)
	end
end
local function stepManaRegen(dt: number): ()
	if currentMana < maxMana then
		currentMana = CombatRules.computeManaRegen(currentMana, maxMana, manaRegenRate, dt)
		hudSyncAccum += dt
		if hudSyncAccum >= 0.08 or currentMana >= maxMana then
			hudSyncAccum = 0
			CombatHudSync.updateMana(hudHandle, currentMana / maxMana, maxMana)
		end
	end
end
local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	if not CombatHudSync.isLocalAlive() then
		if wasAlive then
			DefenseCtrl.setBlocking(false, false)
			CombatHudSync.updateMana(hudHandle, currentMana / maxMana, maxMana)
		end
		table.clear(statusExpiries)
		ClientCombatState.reset()
		wasAlive = false
		return
	end
	wasAlive = true
	ClientCombatState.stepAndConsume({
		onM1 = function()
			CombatDepthController.triggerBasicAttack()
		end,
		onSpell = tryCastSlot,
		onBlock = function()
			DefenseCtrl.setBlocking(true, isUiBlocking() or isStunnedNow())
		end,
		onDash = tryManaStep,
	})
	stepManaRegen(dt)
end
local function bindPress(actionName: string, onBegin: () -> (), onEnd: (() -> ())?, ...: Enum.KeyCode): ()
	local function handler(_: string, state: Enum.UserInputState): Enum.ContextActionResult
		if isUiBlocking() then
			return Enum.ContextActionResult.Pass
		end
		if state == Enum.UserInputState.Begin then
			onBegin()
		elseif (state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel) and onEnd then
			onEnd()
		end
		return Enum.ContextActionResult.Sink
	end
	ContextActionService:UnbindAction(actionName)
	ContextActionService:BindActionAtPriority(actionName, handler, true, HIGH_PRIORITY, ...)
end
local function bindKeyboardActions(): ()
	for index = 1, 5 do
		local actionKey = "Spell" .. tostring(index)
		bindPress(ACTION_SPELLS[index], function()
			tryCastSlot(index)
		end, nil, KeybindController.getKey(actionKey))
		if hudHandle then
			HUDView.setKeyLabel(hudHandle, index, KeybindController.getDisplayName(actionKey))
		end
	end
	bindPress(ACTION_MANA_STEP, tryManaStep, nil, KeybindController.getKey("ManaStep"), Enum.KeyCode.ButtonL2)
	local bStart = function()
		DefenseCtrl.setBlocking(true, isUiBlocking() or isStunnedNow())
	end
	local bEnd = function()
		DefenseCtrl.setBlocking(false, false)
	end
	bindPress(ACTION_GUARD, bStart, bEnd, KeybindController.getKey("Guard"), Enum.KeyCode.ButtonL1)
	VFXController.init()
end
local function bindSlotButtons(): ()
	for index = 1, 5 do
		local slot = hudHandle and typeof(hudHandle.Slots) == "table" and hudHandle.Slots[index]
		local btn = slot and slot:FindFirstChild("Button")
		if btn and btn:IsA("GuiButton") then
			connections[#connections + 1] = btn.Activated:Connect(function()
				tryCastSlot(index)
			end)
		end
	end
end
function InputController.init(hudController: any): ()
	if initialized then
		return
	end
	initialized, hudHandle = true, hudController
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	local castObj = remotes and remotes:WaitForChild("CastSpellRequest", 8)
	local blockObj = remotes and remotes:WaitForChild("BlockStateRequest", 8)
	local syncObj = remotes and remotes:WaitForChild("CombatStateSync", 8)
	CastHelper.setRemote((castObj and castObj:IsA("RemoteEvent")) and castObj or nil)
	DefenseCtrl.setRemote((blockObj and blockObj:IsA("RemoteEvent")) and blockObj or nil)
	if syncObj and syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onStateSync)
	end
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	bindSlotButtons()
	bindKeyboardActions()
	unsubKeys = KeybindController.onChanged(bindKeyboardActions)
end
function InputController.destroy(): ()
	if unsubKeys then
		unsubKeys()
		unsubKeys = nil
	end
	for _, name in { ACTION_MANA_STEP, ACTION_GUARD, table.unpack(ACTION_SPELLS) } do
		ContextActionService:UnbindAction(name)
	end
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	initialized = false
end
script.Destroying:Once(InputController.destroy)
return table.freeze(InputController)
