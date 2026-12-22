--!strict
-- Entrada cliente (CAS High priority + Sink en Arena, Keybinds IAS, debounce 0.12s y predicción fluida).
local ContextActionService = game:GetService("ContextActionService")
local Players, RunService, ReplicatedStorage =
	game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local UIFolder, Parent = script.Parent.UI, script.Parent
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local HUDView, LobbyMenuView, ArenaContextBar =
	require(UIFolder.HUDView), require(UIFolder.LobbyMenuView), require(UIFolder.ArenaContextBar)
local CombatHudSync, VFXController = require(Parent.CombatHudSync), require(Parent.VFXController)
local AudioController, MobilityController = require(Parent.AudioController), require(Parent.MobilityController)
local CombatDepthController, AnimController =
	require(Parent.CombatDepthController), require(Parent.CharacterAnimationController)
local KeybindController, MouseAimResolver = require(Parent.KeybindController), require(Parent.MouseAimResolver)
local InputController = {}
local ACTION_SPELLS = { "MageiaSpell1", "MageiaSpell2", "MageiaSpell3", "MageiaSpell4", "MageiaSpell5" }
local ACTION_MANA_STEP, ACTION_GUARD = "MageiaManaStep", "MageiaArcaneGuard"
local MANA_STEP_COOLDOWN, SLOT_DEBOUNCE = 2.0, 0.12
local HIGH_PRIORITY = Enum.ContextActionPriority.High.Value
local hudHandle: any, castRemote: RemoteEvent? = nil, nil
local connections: { RBXScriptConnection }, unsubKeys: (() -> ())? = {}, nil
local cooldownEnds: { [string]: number }, statusExpiries: { [string]: number } = {}, {}
local lastSlotAttempt: { [number]: number }, currentMana, maxMana, manaRegenRate = {}, 100, 100, 12
local manaStepReadyAt, hudSyncAccum, castCounter, wasAlive, initialized = 0, 0, 0, true, false

local function isUiBlocking(): boolean
	return ModalKit.isOpen() or LobbyMenuView.isOpen()
end
local function getOriginAndAim(): (Vector3, Vector3)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local orig = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	return orig, CombatDepthController.getSoftLockAim(MouseAimResolver.resolve(orig))
end
local function sendCastRequest(spellId: string, origin: Vector3, aim: Vector3, now: number): ()
	castCounter += 1
	VFXController.playPhase({ spellId = spellId, phase = "Windup", origin = origin, aimDirection = aim })
	AudioController.playUiSfx("Click")
	if SpellDefinitions[spellId] and SpellDefinitions[spellId].Delivery ~= "Shield" then
		ArenaContextBar.notifyCombatActivity()
	end
	if castRemote then
		local castId = string.format("c_%d_%d", math.floor(now * 1000), castCounter)
		castRemote:FireServer({ spellId = spellId, aimDirection = aim, castId = castId, clientTimestamp = now })
	end
end
local function isStunnedNow(): boolean
	return CombatHudSync.hasActiveStatus(statusExpiries, "Stun")
		or CombatHudSync.hasActiveStatus(statusExpiries, "Freeze")
end
local function canCastSpell(spellId: string, manaCost: number, now: number): boolean
	local ctx = {
		mana = currentMana,
		manaCost = manaCost,
		now = now,
		cooldownEnd = cooldownEnds[spellId] or 0,
		isStunned = isStunnedNow(),
	}
	return CombatRules.canCast(ctx)
end
local function tryCastSlot(slotIndex: number): ()
	local now = os.clock()
	local blocked = not CombatHudSync.isLocalAlive() or isUiBlocking()
	if blocked or (now - (lastSlotAttempt[slotIndex] or 0)) < SLOT_DEBOUNCE then
		return
	end
	local spellId = CombatHudSync.getSpellIdForSlot(hudHandle, slotIndex)
	local def = spellId and SpellDefinitions[spellId]
	if not spellId or not def then
		return
	end
	if not canCastSpell(spellId, def.ManaCost, now) then
		CombatHudSync.rejectSlot(hudHandle, slotIndex)
		AudioController.playUiSfx("Error")
		return
	end
	lastSlotAttempt[slotIndex] = now
	local origin, aim = getOriginAndAim()
	if def.Delivery ~= "Shield" and def.Delivery ~= "Dash" then
		MouseAimResolver.faceDirection(aim)
	end
	AnimController.playSpell(spellId, function()
		AudioController.playSpellPhase(def.Element, "Release", origin)
	end)
	sendCastRequest(spellId, origin, aim, now)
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
		end
		CombatHudSync.syncCooldowns(hudHandle, cooldownEnds, snap.resetCooldowns == true)
	end
	if typeof(snap.statuses) == "table" then
		statusExpiries = CombatHudSync.resolveStatusExpiries(snap.statuses)
	end
end
local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	if not CombatHudSync.isLocalAlive() then
		if wasAlive then
			CombatHudSync.updateMana(hudHandle, currentMana / maxMana, maxMana)
		end
		table.clear(statusExpiries)
		wasAlive = false
		return
	end
	wasAlive = true
	if currentMana < maxMana then
		currentMana = CombatRules.computeManaRegen(currentMana, maxMana, manaRegenRate, dt)
		hudSyncAccum += dt
		if hudSyncAccum >= 0.08 or currentMana >= maxMana then
			hudSyncAccum = 0
			CombatHudSync.updateMana(hudHandle, currentMana / maxMana, maxMana)
		end
	end
end
local function bindPress(actionName: string, callback: () -> (), ...: Enum.KeyCode): ()
	local function handler(_: string, state: Enum.UserInputState): Enum.ContextActionResult
		if isUiBlocking() then
			return Enum.ContextActionResult.Pass
		end
		if state == Enum.UserInputState.Begin then
			callback()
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
		end, KeybindController.getKey(actionKey))
		if hudHandle then
			HUDView.setKeyLabel(hudHandle, index, KeybindController.getDisplayName(actionKey))
		end
	end
	bindPress(ACTION_MANA_STEP, tryManaStep, KeybindController.getKey("ManaStep"), Enum.KeyCode.ButtonL2)
	local guardCb = function()
		tryCastSlot(4)
	end
	bindPress(ACTION_GUARD, guardCb, KeybindController.getKey("Guard"), Enum.KeyCode.ButtonL1)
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
	local remotes, castObj, syncObj = ReplicatedStorage:WaitForChild("Remotes", 8), nil, nil
	castObj, syncObj =
		remotes and remotes:WaitForChild("CastSpellRequest", 8), remotes and remotes:WaitForChild("CombatStateSync", 8)
	castRemote = (castObj and castObj:IsA("RemoteEvent")) and castObj or nil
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
