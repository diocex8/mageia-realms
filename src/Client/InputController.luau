--!strict
-- Entrada cliente (CAS 1..5, Q ManaStep, F Guard, clicks Hotbar) + predicción fluida de recarga de maná.
local ContextActionService = game:GetService("ContextActionService")
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage, Workspace = game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local CombatRules = require(ReplicatedStorage.Shared.Logic.CombatRules)
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local HUDView = require(script.Parent.UI.HUDView)
local VFXController = require(script.Parent.VFXController)
local AudioController = require(script.Parent.AudioController)
local InputController = {}
local ACTION_SPELLS = { "MageiaSpell1", "MageiaSpell2", "MageiaSpell3", "MageiaSpell4", "MageiaSpell5" }
local ACTION_MANA_STEP, ACTION_GUARD, MANA_STEP_COOLDOWN = "MageiaManaStep", "MageiaArcaneGuard", 2.0
local hudHandle: any, castRemote: RemoteEvent? = nil, nil
local connections: { RBXScriptConnection } = {}
local cooldownEnds: { [string]: number }, activeStatuses: { [string]: any } = {}, {}
local currentMana, maxMana, manaRegenRate = 100, 100, 12
local manaStepReadyAt, hudSyncAccum, castCounter, initialized = 0, 0, 0, false

local function getSpellIdForSlot(slotIndex: number): string?
	local element: string = (hudHandle and typeof(hudHandle.Element) == "string") and hudHandle.Element or "Fire"
	for spellId, def in SpellDefinitions do
		if def.Element == element and def.Slot == slotIndex then
			return spellId
		end
	end
	return nil
end

local function getOriginAndAim(): (Vector3, Vector3)
	local player = Players.LocalPlayer
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local origin = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	local camera = Workspace.CurrentCamera
	local look = camera and camera.CFrame.LookVector
	local aim = (look and look.Magnitude > 1e-4) and look.Unit or Vector3.new(0, 0, -1)
	return origin, aim
end

local function rejectLocal(slotIndex: number): ()
	if hudHandle then
		HUDView.showInsufficientMana(hudHandle, slotIndex)
		local slot = hudHandle.Slots and hudHandle.Slots[slotIndex]
		if slot then
			UIAnimator.shakeRejected(slot)
		end
	end
	AudioController.playUiSfx("Error")
end

local function sendCastRequest(spellId: string, origin: Vector3, aim: Vector3, now: number): ()
	castCounter += 1
	VFXController.playPhase({ spellId = spellId, phase = "Windup", origin = origin, aimDirection = aim })
	AudioController.playUiSfx("Click")
	if castRemote then
		local castId = string.format("c_%d_%d", math.floor(now * 1000), castCounter)
		castRemote:FireServer({ spellId = spellId, aimDirection = aim, castId = castId, clientTimestamp = now })
	end
end

local function tryCastSlot(slotIndex: number): ()
	local spellId = getSpellIdForSlot(slotIndex)
	local def = spellId and SpellDefinitions[spellId]
	if not spellId or not def then
		return
	end
	local now, stunned = os.clock(), activeStatuses.Stun ~= nil or activeStatuses.Freeze ~= nil
	local cdEnd = cooldownEnds[spellId] or 0
	local ctx = { mana = currentMana, manaCost = def.ManaCost, now = now, cooldownEnd = cdEnd, isStunned = stunned }
	if not CombatRules.canCast(ctx) then
		rejectLocal(slotIndex)
		return
	end
	local origin, aim = getOriginAndAim()
	sendCastRequest(spellId, origin, aim, now)
end

local function tryManaStep(): ()
	local now, stunned = os.clock(), activeStatuses.Stun ~= nil or activeStatuses.Freeze ~= nil
	if not ArcaneFlowMath.canTriggerManaStep(now, manaStepReadyAt, stunned) then
		AudioController.playUiSfx("Error")
		return
	end
	manaStepReadyAt = now + MANA_STEP_COOLDOWN
	tryCastSlot(3)
end

local function syncCooldowns(snapshot: any): ()
	if typeof(snapshot.cooldownEnds) ~= "table" then
		return
	end
	cooldownEnds = snapshot.cooldownEnds
	local now, resetAll = os.clock(), snapshot.resetCooldowns == true
	if resetAll then
		manaStepReadyAt = 0
	end
	if not hudHandle then
		return
	end
	for slotIndex = 1, 5 do
		local spellId = getSpellIdForSlot(slotIndex)
		local remaining = (spellId and cooldownEnds[spellId] or 0) - now
		if remaining > 0 then
			HUDView.triggerCooldown(hudHandle, slotIndex, remaining)
		elseif resetAll then
			HUDView.triggerCooldown(hudHandle, slotIndex, 0)
		end
	end
end

local function onStateSync(snapshot: any): ()
	if typeof(snapshot) ~= "table" then
		return
	end
	if typeof(snapshot.maxMana) == "number" and snapshot.maxMana > 0 then
		maxMana = snapshot.maxMana
	end
	if typeof(snapshot.manaRegen) == "number" and snapshot.manaRegen >= 0 then
		manaRegenRate = snapshot.manaRegen
	end
	if typeof(snapshot.mana) == "number" and snapshot.mana == snapshot.mana then
		currentMana = math.clamp(snapshot.mana, 0, maxMana)
		if hudHandle then
			HUDView.updateMana(hudHandle, currentMana / maxMana)
		end
	end
	syncCooldowns(snapshot)
	if typeof(snapshot.statuses) == "table" then
		activeStatuses = snapshot.statuses
	end
end

local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt or currentMana >= maxMana then
		return
	end
	currentMana = CombatRules.computeManaRegen(currentMana, maxMana, manaRegenRate, dt)
	hudSyncAccum += dt
	if hudHandle and (hudSyncAccum >= 0.08 or currentMana >= maxMana) then
		hudSyncAccum = 0
		HUDView.updateMana(hudHandle, currentMana / maxMana)
	end
end

local function bindPress(actionName: string, callback: () -> (), keyA: Enum.KeyCode, keyB: Enum.KeyCode?): ()
	local function handler(_: string, state: Enum.UserInputState): Enum.ContextActionResult
		if state == Enum.UserInputState.Begin then
			callback()
		end
		return Enum.ContextActionResult.Pass
	end
	if keyB then
		ContextActionService:BindAction(actionName, handler, true, keyA, keyB)
	else
		ContextActionService:BindAction(actionName, handler, true, keyA)
	end
end

local function bindActionControls(): ()
	local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five }
	for index = 1, 5 do
		local function castSlot()
			tryCastSlot(index)
		end
		bindPress(ACTION_SPELLS[index], castSlot, keys[index], nil)
		local slot = hudHandle and typeof(hudHandle.Slots) == "table" and hudHandle.Slots[index]
		local btn = slot and slot:FindFirstChild("Button")
		if btn and btn:IsA("GuiButton") then
			connections[#connections + 1] = btn.Activated:Connect(castSlot)
		end
	end
	local function castGuard()
		tryCastSlot(4)
	end
	bindPress(ACTION_MANA_STEP, tryManaStep, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2)
	bindPress(ACTION_GUARD, castGuard, Enum.KeyCode.F, Enum.KeyCode.ButtonL1)
end

function InputController.init(hudController: any): ()
	if initialized then
		return
	end
	initialized, hudHandle = true, hudController
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local castObj, syncObj = remotes:WaitForChild("CastSpellRequest"), remotes:WaitForChild("CombatStateSync")
	if castObj:IsA("RemoteEvent") then
		castRemote = castObj
	end
	if syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onStateSync)
	end
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	bindActionControls()
end

function InputController.destroy(): ()
	for _, actionName in { ACTION_MANA_STEP, ACTION_GUARD, table.unpack(ACTION_SPELLS) } do
		ContextActionService:UnbindAction(actionName)
	end
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	initialized = false
end

script.Destroying:Once(InputController.destroy)
return table.freeze(InputController)
