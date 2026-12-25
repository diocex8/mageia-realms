--!strict
-- Movilidad PvP 8-dir cliente: LinearVelocity Exponential/Out, Stamina 0..100, Endlag, Slide-Jump y Dash-Attack.
local ContextActionService = game:GetService("ContextActionService")
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local MobilityRules = require(ReplicatedStorage.Shared.Logic.MobilityRules)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local LobbyMenuView = require(script.Parent.UI.LobbyMenuView)
local CombatHudSync, VFXController = require(script.Parent.CombatHudSync), require(script.Parent.VFXController)
local AudioController, AnimController =
	require(script.Parent.AudioController), require(script.Parent.CharacterAnimationController)
local ClientCombatState, CombatCameraController =
	require(script.Parent.ClientCombatState), require(script.Parent.CombatCameraController)
local KeybindController = require(script.Parent.KeybindController)
local MobilityInputHelper, MobilityPhysics =
	require(script.Parent.MobilityInputHelper), require(script.Parent.MobilityPhysics)

local MobilityController = {}
local ACTION_SLIDE = "MageiaSlide"
local airCharges, stamina, lastSpendAt, initialized = 1, MobilityRules.MAX_STAMINA, 0, false
local cooldowns: { [string]: number } = { Front = 0, Side = 0, Back = 0, Air = 0, Slide = 0 }
local stunGetter: () -> boolean = function()
	return false
end
local evasiveHandler: (() -> boolean)? = nil
local connections: { RBXScriptConnection }, unsubKeys: (() -> ())? = {}, nil

local function getCharacterParts(): (Model?, Humanoid?, BasePart?)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root or not root:IsA("BasePart") then
		return char, hum, nil
	end
	return char, hum, root
end
local function stopMotion(): ()
	local _, hum = getCharacterParts()
	MobilityPhysics.stop(hum)
	AnimController.stopAction()
end
local function canExecuteDash(kind: string, now: number, airborne: boolean): boolean
	return MobilityRules.canTriggerDash({
		kind = kind,
		now = now,
		cooldownEnd = cooldowns[kind] or 0,
		stamina = stamina,
		airCharges = airCharges,
		isStunned = false,
		isAirborne = airborne,
	})
end
function MobilityController.consumeDashAttackWindow(): boolean
	return MobilityPhysics.consumeDashAttackWindow(os.clock())
end
function MobilityController.getStamina(): number
	return stamina
end
function MobilityController.spendStamina(amount: number): boolean
	if typeof(amount) ~= "number" or amount ~= amount or amount <= 0 or stamina < amount then
		return false
	end
	stamina, lastSpendAt = math.max(0, stamina - amount), os.clock()
	return true
end
local function launchDash(hum: Humanoid, root: BasePart, now: number): boolean
	local look, right, moveVec = MobilityInputHelper.readMoveInput(hum)
	local dir, rawKind, animKey = MobilityRules.resolve8Dir(look, right, moveVec)
	local airborne = hum.FloorMaterial == Enum.Material.Air
	local kind = airborne and "Air" or rawKind
	if not canExecuteDash(kind, now, airborne) then
		return false
	end
	local profile = MobilityRules.getProfile(kind)
	cooldowns[kind], stamina, lastSpendAt = now + profile.cooldown, math.max(0, stamina - profile.staminaCost), now
	if airborne then
		airCharges = 0
	end
	ClientCombatState.enterAction("Dashing", profile.duration, { endlag = profile.endlag, tag = kind })
	MobilityPhysics.startDash(root, hum, dir, kind)
	AnimController.play(airborne and "AirStep" or animKey, profile.duration)
	CombatCameraController.kickFov(kind == "Front" and 5.0 or 3.0)
	VFXController.playPhase({ spellId = "ManaStep", phase = "Release", origin = root.Position - Vector3.new(0, 2.5, 0) })
	AudioController.playUiSfx("Click")
	return true
end
function MobilityController.triggerManaStep(now: number, isStunned: boolean): boolean
	if not CombatHudSync.isLocalAlive() or ModalKit.isOpen() or LobbyMenuView.isOpen() then
		return false
	end
	if isStunned then
		return evasiveHandler ~= nil and evasiveHandler() or false
	end
	if not ClientCombatState.canAct("Dash") then
		ClientCombatState.bufferAction("Dash", nil)
		return false
	end
	local _, hum, root = getCharacterParts()
	return (hum and root) and launchDash(hum, root, now) or false
end
function MobilityController.triggerSlide(): boolean
	local now = os.clock()
	if not CombatHudSync.isLocalAlive() or ModalKit.isOpen() or LobbyMenuView.isOpen() or stunGetter() then
		return false
	end
	local char, hum, root = getCharacterParts()
	if not char or not hum or not root or hum.FloorMaterial == Enum.Material.Air then
		return false
	end
	if not canExecuteDash("Slide", now, false) then
		return false
	end
	local profile = MobilityRules.getProfile("Slide")
	local look, right, moveVec = MobilityInputHelper.readMoveInput(hum)
	local dir = MobilityRules.resolve8Dir(look, right, moveVec)
	cooldowns.Slide, stamina, lastSpendAt = now + profile.cooldown, math.max(0, stamina - profile.staminaCost), now
	local bonus = MobilityInputHelper.isDownhill(char, root, dir) and MobilityRules.SLIDE_DOWNHILL_BONUS or 0
	ClientCombatState.enterAction("Dashing", profile.duration, { endlag = profile.endlag, tag = "Slide" })
	MobilityPhysics.startSlide(root, hum, dir, bonus)
	AnimController.play("Slide", profile.duration)
	VFXController.playPhase({ spellId = "ManaStep", phase = "Release", origin = root.Position - Vector3.new(0, 2.5, 0) })
	AudioController.playUiSfx("Click")
	return true
end
function MobilityController.getState(): { airCharges: number, sliding: boolean, groundReadyAt: number, stamina: number }
	return {
		airCharges = airCharges,
		sliding = MobilityPhysics.isSliding(),
		groundReadyAt = cooldowns.Front,
		stamina = stamina,
	}
end
local function onHeartbeat(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	stamina = MobilityRules.computeStaminaRegen(stamina, os.clock(), lastSpendAt, dt)
	if not CombatHudSync.isLocalAlive() then
		if MobilityPhysics.isActive() then
			stopMotion()
		end
		return
	end
	local _, hum = getCharacterParts()
	if hum and hum.FloorMaterial ~= Enum.Material.Air then
		airCharges = 1
	end
	if MobilityPhysics.isActive() and (ModalKit.isOpen() or stunGetter()) then
		stopMotion()
	end
end
local function onSlideAction(_: string, state: Enum.UserInputState): Enum.ContextActionResult
	if ModalKit.isOpen() or LobbyMenuView.isOpen() then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then
		MobilityController.triggerSlide()
	end
	return Enum.ContextActionResult.Sink
end
local function bindSlideKey(): ()
	ContextActionService:UnbindAction(ACTION_SLIDE)
	local p = Enum.ContextActionPriority.High.Value
	local key = KeybindController.getKey("Slide")
	ContextActionService:BindActionAtPriority(ACTION_SLIDE, onSlideAction, true, p, Enum.KeyCode.LeftControl, key)
end
local function resetAll(): ()
	stopMotion()
	airCharges, stamina, lastSpendAt = 1, MobilityRules.MAX_STAMINA, 0
	for k in cooldowns do
		cooldowns[k] = 0
	end
end
function MobilityController.init(getStunnedFn: (() -> boolean)?, onEvasiveFn: (() -> boolean)?): ()
	if initialized then
		return
	end
	initialized, evasiveHandler = true, onEvasiveFn
	if getStunnedFn then
		stunGetter = getStunnedFn
	end
	bindSlideKey()
	unsubKeys = KeybindController.onChanged(bindSlideKey)
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	connections[#connections + 1] = UserInputService.JumpRequest:Connect(function()
		if ModalKit.isOpen() or LobbyMenuView.isOpen() then
			return
		end
		local _, hum, root = getCharacterParts()
		if hum and root and MobilityPhysics.isSliding() then
			MobilityPhysics.triggerSlideJump(root, hum)
			AnimController.stopAction()
		end
	end)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(resetAll)
	end
	script.Destroying:Once(MobilityController.destroy)
end
function MobilityController.destroy(): ()
	if unsubKeys then
		unsubKeys()
		unsubKeys = nil
	end
	ContextActionService:UnbindAction(ACTION_SLIDE)
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	resetAll()
	MobilityPhysics.destroy()
	initialized = false
end
return table.freeze(MobilityController)
