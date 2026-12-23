--!strict
-- Profundidad cliente: M1 elemental único (4 golpes + finisher), InputBuffer 0.15s, Evasive y Soft-Lock.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local Workspace, UIFolder, ClientFolder = game:GetService("Workspace"), script.Parent.UI, script.Parent
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local ElementRegistry = require(ReplicatedStorage.Shared.ElementRegistry)
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local DojoDebugOverlay, LobbyMenuView = require(UIFolder.DojoDebugOverlay), require(UIFolder.LobbyMenuView)
local ArenaContextBar = require(UIFolder.ArenaContextBar)
local CombatHudSync, VFXController = require(ClientFolder.CombatHudSync), require(ClientFolder.VFXController)
local AudioController, AnimController =
	require(ClientFolder.AudioController), require(ClientFolder.CharacterAnimationController)
local KeybindController, MouseAimResolver =
	require(ClientFolder.KeybindController), require(ClientFolder.MouseAimResolver)
local ClientCombatState, CombatCameraController =
	require(ClientFolder.ClientCombatState), require(ClientFolder.CombatCameraController)
local MobilityController, SoftLockHelper =
	require(ClientFolder.MobilityController), require(ClientFolder.SoftLockHelper)
local CombatDepthController = {}
local EVASIVE_COOLDOWN = 12.0
local attackRemote: RemoteEvent?, evasiveRemote: RemoteEvent? = nil, nil
local statusExpiries: { [string]: number }, connections: { RBXScriptConnection } = {}, {}
local lastM1At, evasiveReadyAt, comboStep, initialized = 0, 0, 0, false

local function isUiBlocked(): boolean
	return ModalKit.isOpen() or LobbyMenuView.isOpen()
end
function CombatDepthController.isStunned(): boolean
	return CombatHudSync.hasActiveStatus(statusExpiries, "Stun")
		or CombatHudSync.hasActiveStatus(statusExpiries, "Freeze")
end
local function getOriginAndAim(): (Vector3, Vector3)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local origin = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	local look = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector
	return origin, (look and look.Magnitude > 1e-4) and look.Unit or Vector3.new(0, 0, -1)
end
function CombatDepthController.toggleSoftLock(): Model?
	local origin, look = getOriginAndAim()
	return SoftLockHelper.toggle(origin, look, not CombatHudSync.isLocalAlive() or isUiBlocked())
end
function CombatDepthController.getLockedTarget(): Model?
	return SoftLockHelper.getTarget()
end
function CombatDepthController.getSoftLockAim(defaultAim: Vector3): Vector3
	local origin, _ = getOriginAndAim()
	return SoftLockHelper.getAim(origin, defaultAim)
end
local function dispatchM1(element: string, stepDef: ElementRegistry.M1StepDef, now: number, isDashAtk: boolean): ()
	local origin, _ = getOriginAndAim()
	local aim = CombatDepthController.getSoftLockAim(MouseAimResolver.resolve(origin))
	local tempo = ElementRegistry.getTempo(element)
	MouseAimResolver.faceDirection(aim)
	ClientCombatState.enterAction("M1ing", stepDef.windup + 0.10, {
		endlag = stepDef.isFinisher and 0.18 or 0.06,
		tag = isDashAtk and "DashAttack" or stepDef.name,
	})
	AnimController.play(isDashAtk and "DashAttack" or stepDef.animKey, stepDef.cooldown, {
		speed = tempo.animSpeed,
		fade = tempo.blendFade,
	})
	local spellKey = string.format("M1_%s_%d", element, stepDef.step)
	VFXController.playPhase({ spellId = spellKey, phase = "Release", origin = origin + aim * 2.4, aimDirection = aim })
	AudioController.playUiSfx("Hit" .. tostring(math.min(3, stepDef.step)))
	if stepDef.isFinisher or isDashAtk then
		CombatCameraController.addTrauma(isDashAtk and 0.22 or 0.32, origin)
		CombatCameraController.kickFov(isDashAtk and 2.5 or 3.5)
	end
	ArenaContextBar.notifyCombatActivity()
	if attackRemote then
		attackRemote:FireServer({ aimDirection = aim, clientTimestamp = now, isDashAttack = isDashAtk })
	end
end
function CombatDepthController.triggerBasicAttack(): boolean
	local now = os.clock()
	if isUiBlocked() or not CombatHudSync.isLocalAlive() or CombatDepthController.isStunned() then
		return false
	end
	if not ClientCombatState.canAct("M1") then
		ClientCombatState.bufferAction("M1", nil)
		return false
	end
	local isDashAtk = MobilityController.consumeDashAttackWindow()
	local element = ClientCombatState.getElement()
	local nextStep, stepDef = ElementRegistry.resolveM1Step(element, comboStep, now, lastM1At)
	if not isDashAtk and lastM1At > 0 and (now - lastM1At) < stepDef.cooldown * 0.85 then
		ClientCombatState.bufferAction("M1", nil)
		return false
	end
	comboStep, lastM1At = nextStep, now
	dispatchM1(element, stepDef, now, isDashAtk)
	return true
end
function CombatDepthController.triggerEvasive(): boolean
	local now = os.clock()
	if isUiBlocked() or not CombatHudSync.isLocalAlive() then
		return false
	end
	if not CombatBalanceMath.canTriggerEvasive(now, evasiveReadyAt, CombatDepthController.isStunned()) then
		AudioController.playUiSfx("Error")
		return false
	end
	evasiveReadyAt = now + EVASIVE_COOLDOWN
	ClientCombatState.enterAction("Dashing", 0.26, { endlag = 0.10, isEvasive = true, tag = "Evasive" })
	AnimController.play("Evasive", 0.32)
	VFXController.playPhase({ spellId = "Evasive_Break", phase = "Release", origin = getOriginAndAim() })
	AudioController.playUiSfx("Parry")
	ArenaContextBar.notifyCombatActivity()
	if evasiveRemote then
		evasiveRemote:FireServer({ clientTimestamp = now })
	end
	return true
end
local function onStateSync(snap: any): ()
	if typeof(snap) ~= "table" then
		return
	end
	if typeof(snap.statuses) == "table" then
		statusExpiries = CombatHudSync.resolveStatusExpiries(snap.statuses)
	end
	local baseNow = (typeof(snap.serverNow) == "number") and snap.serverNow or os.clock()
	if typeof(snap.evasiveReadyAt) == "number" and snap.evasiveReadyAt == snap.evasiveReadyAt then
		evasiveReadyAt = os.clock() + math.max(0, snap.evasiveReadyAt - baseNow)
	end
	if snap.resetCooldowns == true then
		evasiveReadyAt, comboStep = 0, 0
		SoftLockHelper.clear()
	end
end
local function onInputBegan(input: InputObject, processed: boolean): ()
	if processed then
		return
	elseif input.KeyCode == Enum.KeyCode.F3 then
		DojoDebugOverlay.toggle()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
		CombatDepthController.triggerBasicAttack()
	elseif input.KeyCode == KeybindController.getKey("Evasive") or input.KeyCode == Enum.KeyCode.ButtonB then
		CombatDepthController.triggerEvasive()
	elseif
		input.KeyCode == KeybindController.getKey("SoftLock")
		or input.KeyCode == Enum.KeyCode.LeftAlt
		or input.UserInputType == Enum.UserInputType.MouseButton3
		or input.KeyCode == Enum.KeyCode.ButtonR3
	then
		CombatDepthController.toggleSoftLock()
	end
end
local function getRemote(remotes: Instance?, name: string): RemoteEvent?
	local found = remotes and remotes:WaitForChild(name, 8)
	return (found and found:IsA("RemoteEvent")) and found or nil
end
function CombatDepthController.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	attackRemote, evasiveRemote = getRemote(remotes, "BasicAttackRequest"), getRemote(remotes, "EvasiveRequest")
	local sync = getRemote(remotes, "CombatStateSync")
	if sync then
		connections[#connections + 1] = sync.OnClientEvent:Connect(onStateSync)
	end
	connections[#connections + 1] = UserInputService.InputBegan:Connect(onInputBegan)
	connections[#connections + 1] = RunService.Heartbeat:Connect(function()
		local origin, _ = getOriginAndAim()
		SoftLockHelper.validateRange(origin, CombatHudSync.isLocalAlive())
	end)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(function()
			evasiveReadyAt, lastM1At, comboStep = 0, 0, 0
			table.clear(statusExpiries)
			SoftLockHelper.clear()
		end)
	end
	script.Destroying:Once(CombatDepthController.destroy)
end
function CombatDepthController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	SoftLockHelper.clear()
	initialized = false
end
return table.freeze(CombatDepthController)
