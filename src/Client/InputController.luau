--!strict
-- Entrada cliente con ContextActionService (1..5, Q ManaStep, F Guard) y predicción local.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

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

local hudHandle: any = nil
local castRemote: RemoteEvent? = nil
local connections: { RBXScriptConnection } = {}
local currentMana = 100
local maxMana = 100
local cooldownEnds: { [string]: number } = {}
local activeStatuses: { [string]: any } = {}
local manaStepReadyAt = 0
local castCounter = 0
local initialized = false

local function getSpellIdForSlot(slotIndex: number): string?
	local element = "Fire"
	if hudHandle and typeof(hudHandle.Element) == "string" then
		element = hudHandle.Element
	end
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
	local origin = Vector3.zero
	if root and root:IsA("BasePart") then
		origin = root.Position
	end
	local camera = Workspace.CurrentCamera
	local aim = Vector3.new(0, 0, -1)
	if camera and camera.CFrame.LookVector.Magnitude > 1e-4 then
		aim = camera.CFrame.LookVector.Unit
	end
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
	local now = os.clock()
	local stunned = activeStatuses.Stun ~= nil or activeStatuses.Freeze ~= nil
	local allowed = CombatRules.canCast({
		mana = currentMana,
		manaCost = def.ManaCost,
		now = now,
		cooldownEnd = cooldownEnds[spellId] or 0,
		isStunned = stunned,
	})
	if not allowed then
		rejectLocal(slotIndex)
		return
	end
	local origin, aim = getOriginAndAim()
	sendCastRequest(spellId, origin, aim, now)
end

local function tryManaStep(): ()
	local now = os.clock()
	local stunned = activeStatuses.Stun ~= nil or activeStatuses.Freeze ~= nil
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
	local now = os.clock()
	for slotIndex = 1, 5 do
		local spellId = getSpellIdForSlot(slotIndex)
		local remaining = (spellId and cooldownEnds[spellId] or 0) - now
		if hudHandle and remaining > 0 then
			HUDView.triggerCooldown(hudHandle, slotIndex, remaining)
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

local function bindSlotAction(slotIndex: number, keyCode: Enum.KeyCode): ()
	ContextActionService:BindAction(ACTION_SPELLS[slotIndex], function(_, state)
		if state == Enum.UserInputState.Begin then
			tryCastSlot(slotIndex)
		end
		return Enum.ContextActionResult.Pass
	end, true, keyCode)
end

local function bindActionControls(): ()
	local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five }
	for index = 1, 5 do
		bindSlotAction(index, keys[index])
	end
	ContextActionService:BindAction(ACTION_MANA_STEP, function(_, state)
		if state == Enum.UserInputState.Begin then
			tryManaStep()
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2)
	ContextActionService:BindAction(ACTION_GUARD, function(_, state)
		if state == Enum.UserInputState.Begin then
			tryCastSlot(4)
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.F, Enum.KeyCode.ButtonL1)
	if hudHandle and typeof(hudHandle.Slots) == "table" then
		for index = 1, 5 do
			local slot = hudHandle.Slots[index]
			local btn = slot and slot:FindFirstChild("Button")
			if btn and btn:IsA("GuiButton") then
				connections[#connections + 1] = btn.Activated:Connect(function()
					tryCastSlot(index)
				end)
			end
		end
	end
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
	bindActionControls()
end

function InputController.destroy(): ()
	for _, actionName in ACTION_SPELLS do
		ContextActionService:UnbindAction(actionName)
	end
	ContextActionService:UnbindAction(ACTION_MANA_STEP)
	ContextActionService:UnbindAction(ACTION_GUARD)
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	initialized = false
end

script.Destroying:Once(InputController.destroy)

return table.freeze(InputController)
