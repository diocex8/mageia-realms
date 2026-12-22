--!strict
-- Movilidad Arcane Flow cliente: Air Mana-Step (1 carga aérea + recarga en suelo) y Slide cancelable.
local ContextActionService = game:GetService("ContextActionService")
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ArcaneFlowMath = require(ReplicatedStorage.Shared.Logic.ArcaneFlowMath)
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local LobbyMenuView = require(script.Parent.UI.LobbyMenuView)
local CombatHudSync, VFXController = require(script.Parent.CombatHudSync), require(script.Parent.VFXController)
local AudioController, AnimController =
	require(script.Parent.AudioController), require(script.Parent.CharacterAnimationController)
local KeybindController = require(script.Parent.KeybindController)
local MobilityController = {}
local ACTION_SLIDE, GROUND_STEP_CD, AIR_STEP_CD, SLIDE_CD = "MageiaSlide", 2.0, 0.45, 1.2
local STEP_DURATION, SLIDE_DURATION, STEP_SPEED, AIR_LIFT, SLIDE_SPEED, SLOPE_BOOST = 0.16, 0.50, 68, 18, 42, 14
local SLIDE_CAM_OFFSET = Vector3.new(0, -1.6, 0)
local airCharges, groundReadyAt, airReadyAt, slideReadyAt, sliding, forceToken, initialized =
	1, 0, 0, 0, false, 0, false
local activeForce: LinearVelocity?, activeAttachment: Attachment? = nil, nil
local stunGetter: () -> boolean = function()
	return false
end
local connections: { RBXScriptConnection }, unsubKeys: (() -> ())? = {}, nil

local function getCharacterParts(): (Model?, Humanoid?, BasePart?)
	local character, humanoid = Players.LocalPlayer and Players.LocalPlayer.Character, nil
	if not character then
		return nil, nil, nil
	end
	humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		return character, humanoid, nil
	end
	return character, humanoid, root
end
local function clearForces(): ()
	forceToken += 1
	sliding = false
	if activeForce then
		activeForce:Destroy()
		activeForce = nil
	end
	if activeAttachment then
		activeAttachment:Destroy()
		activeAttachment = nil
	end
	local _, humanoid = getCharacterParts()
	if humanoid and humanoid.Parent then
		humanoid.CameraOffset = Vector3.zero
	end
	AnimController.stopAction()
end
local function getMoveDirection(humanoid: Humanoid): Vector3
	local move = humanoid.MoveDirection
	if move.Magnitude > 0.1 then
		return Vector3.new(move.X, 0, move.Z).Unit
	end
	local cam = Workspace.CurrentCamera
	local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
	local flat = Vector3.new(look.X, 0, look.Z)
	return (flat.Magnitude > 1e-3) and flat.Unit or Vector3.new(0, 0, -1)
end
local function applyVelocity(root: BasePart, velocity: Vector3, duration: number): ()
	clearForces()
	local token, attachment, mover = forceToken, Instance.new("Attachment"), Instance.new("LinearVelocity")
	attachment.Name, attachment.Parent = "MageiaMobilityAttachment", root
	mover.Name, mover.Attachment0, mover.MaxForce = "MageiaMobilityVelocity", attachment, 1e5
	mover.VectorVelocity, mover.RelativeTo, mover.Parent = velocity, Enum.ActuatorRelativeTo.World, root
	activeAttachment, activeForce = attachment, mover
	task.delay(duration, function()
		if forceToken == token then
			clearForces()
		end
	end)
end

local function isDownhill(character: Model, root: BasePart, dir: Vector3): boolean
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { character }
	local here = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	local ahead = workspace:Raycast(root.Position + dir * 4, Vector3.new(0, -8, 0), params)
	return (here ~= nil and ahead ~= nil) and (here.Position.Y - ahead.Position.Y) > 0.35
end

function MobilityController.triggerManaStep(now: number, isStunned: boolean): boolean
	if not CombatHudSync.isLocalAlive() or ModalKit.isOpen() or LobbyMenuView.isOpen() or isStunned then
		return false
	end
	local _, humanoid, root = getCharacterParts()
	if not humanoid or not root then
		return false
	end
	local airborne = humanoid.FloorMaterial == Enum.Material.Air
	if airborne then
		if not CombatBalanceMath.canTriggerAirManaStep(airCharges, now, airReadyAt, isStunned) then
			return false
		end
		airCharges, airReadyAt = 0, now + AIR_STEP_CD
	else
		if not ArcaneFlowMath.canTriggerManaStep(now, groundReadyAt, isStunned) then
			return false
		end
		groundReadyAt = now + GROUND_STEP_CD
	end
	local lift = airborne and AIR_LIFT or 2
	applyVelocity(root, getMoveDirection(humanoid) * STEP_SPEED + Vector3.new(0, lift, 0), STEP_DURATION)
	AnimController.play(airborne and "AirStep" or "Dash", STEP_DURATION)
	VFXController.playPhase({ spellId = "ManaStep", phase = "Release", origin = root.Position - Vector3.new(0, 2.5, 0) })
	AudioController.playUiSfx("Click")
	return true
end

function MobilityController.triggerSlide(): boolean
	local now = os.clock()
	local blocked = not CombatHudSync.isLocalAlive() or ModalKit.isOpen() or LobbyMenuView.isOpen()
	if blocked or stunGetter() or now < slideReadyAt then
		return false
	end
	local character, humanoid, root = getCharacterParts()
	if not character or not humanoid or not root or humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end
	slideReadyAt = now + SLIDE_CD
	local dir = getMoveDirection(humanoid)
	local speed = isDownhill(character, root, dir) and (SLIDE_SPEED + SLOPE_BOOST) or SLIDE_SPEED
	applyVelocity(root, dir * speed, SLIDE_DURATION)
	sliding, humanoid.CameraOffset = true, SLIDE_CAM_OFFSET
	AnimController.play("Slide", SLIDE_DURATION)
	VFXController.playPhase({ spellId = "ManaStep", phase = "Release", origin = root.Position - Vector3.new(0, 2.5, 0) })
	AudioController.playUiSfx("Click")
	return true
end

function MobilityController.getState(): { airCharges: number, sliding: boolean, groundReadyAt: number }
	return { airCharges = airCharges, sliding = sliding, groundReadyAt = groundReadyAt }
end

local function onHeartbeat(): ()
	if not CombatHudSync.isLocalAlive() then
		if activeForce or sliding then
			clearForces()
		end
		return
	end
	local _, humanoid = getCharacterParts()
	if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
		airCharges = 1
	end
	if (activeForce or sliding) and (ModalKit.isOpen() or stunGetter()) then
		clearForces()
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
	ContextActionService:BindActionAtPriority(
		ACTION_SLIDE,
		onSlideAction,
		true,
		p,
		Enum.KeyCode.LeftControl,
		KeybindController.getKey("Slide")
	)
end
function MobilityController.init(getStunnedFn: (() -> boolean)?): ()
	if initialized then
		return
	end
	initialized = true
	if getStunnedFn then
		stunGetter = getStunnedFn
	end
	bindSlideKey()
	unsubKeys = KeybindController.onChanged(bindSlideKey)
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	connections[#connections + 1] = UserInputService.JumpRequest:Connect(function()
		if sliding then
			clearForces()
		end
	end)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(function()
			clearForces()
			airCharges, groundReadyAt, airReadyAt, slideReadyAt = 1, 0, 0, 0
		end)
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
	clearForces()
	initialized = false
end
return table.freeze(MobilityController)
