--!strict
-- Profundidad cliente: M1 (click izq), Evasive (R), Soft-Lock (LeftAlt/G/MB3) y toggle F3 del Dojo.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)
local DojoDebugOverlay = require(script.Parent.UI.DojoDebugOverlay)
local CombatHudSync, VFXController = require(script.Parent.CombatHudSync), require(script.Parent.VFXController)
local AudioController = require(script.Parent.AudioController)
local AnimController = require(script.Parent.CharacterAnimationController)
local CombatDepthController = {}
local M1_DEBOUNCE, EVASIVE_COOLDOWN, SOFT_LOCK_RANGE, SOFT_LOCK_MAX_DEG = 0.28, 12.0, 70.0, 28.0
local attackRemote: RemoteEvent?, evasiveRemote: RemoteEvent? = nil, nil
local statusExpiries: { [string]: number }, connections: { RBXScriptConnection } = {}, {}
local lastM1At, evasiveReadyAt, comboStep, initialized = 0, 0, 0, false
local lockedModel: Model?, lockHighlight: Highlight? = nil, nil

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
local function clearSoftLock(): ()
	lockedModel = nil
	if lockHighlight then
		lockHighlight:Destroy()
		lockHighlight = nil
	end
end
local function getAliveRoot(model: Model): BasePart?
	local hum, root = model:FindFirstChildOfClass("Humanoid"), model:FindFirstChild("HumanoidRootPart")
	if not hum or not root or not root:IsA("BasePart") or hum.Health <= 0 then
		return nil
	end
	return hum:GetState() ~= Enum.HumanoidStateType.Dead and root or nil
end
local function pickBestTarget(origin: Vector3, look: Vector3): Model?
	local bestModel: Model?, bestWeight = nil, 0
	local function check(model: Model): ()
		local root = getAliveRoot(model)
		local offset = root and (root.Position - origin)
		if not offset or offset.Magnitude > SOFT_LOCK_RANGE or offset.Magnitude <= 1e-3 then
			return
		end
		local deg = math.deg(math.acos(math.clamp(offset.Unit:Dot(look), -1, 1)))
		local weight = CombatBalanceMath.computeSoftLockWeight(deg, SOFT_LOCK_MAX_DEG)
		if weight > bestWeight then
			bestModel, bestWeight = model, weight
		end
	end
	for _, plr in Players:GetPlayers() do
		if plr ~= Players.LocalPlayer and plr.Character then
			check(plr.Character)
		end
	end
	local dummies = Workspace:FindFirstChild("DojoDummies")
	for _, child in dummies and dummies:GetChildren() or {} do
		if child:IsA("Model") then
			check(child)
		end
	end
	return bestModel
end
function CombatDepthController.toggleSoftLock(): Model?
	if not CombatHudSync.isLocalAlive() or ModalKit.isOpen() or lockedModel then
		clearSoftLock()
		return nil
	end
	local target = pickBestTarget(getOriginAndAim())
	if target then
		lockedModel = target
		local hl = Instance.new("Highlight")
		hl.Name, hl.Adornee, hl.FillColor = "SoftLockHighlight", target, UITheme.DivineGold
		hl.OutlineColor, hl.FillTransparency, hl.OutlineTransparency = UITheme.RunicCrystal, 0.85, 0.15
		hl.Parent = target
		lockHighlight = hl
	end
	return lockedModel
end
function CombatDepthController.getLockedTarget(): Model?
	return lockedModel
end
function CombatDepthController.getSoftLockAim(defaultAim: Vector3): Vector3
	local root = lockedModel and lockedModel.Parent and getAliveRoot(lockedModel)
	local offset = root and (root.Position - getOriginAndAim())
	if not offset or offset.Magnitude > SOFT_LOCK_RANGE or offset.Magnitude <= 1e-3 then
		if lockedModel then
			clearSoftLock()
		end
		return defaultAim
	end
	return defaultAim:Lerp(offset.Unit, 0.35).Unit
end
function CombatDepthController.triggerBasicAttack(): boolean
	local now = os.clock()
	if ModalKit.isOpen() or not CombatHudSync.isLocalAlive() or CombatDepthController.isStunned() then
		return false
	end
	if (now - lastM1At) < M1_DEBOUNCE then
		return false
	end
	comboStep = CombatBalanceMath.computeM1Step(comboStep, now, lastM1At)
	lastM1At = now
	local origin, defaultAim = getOriginAndAim()
	local aim = CombatDepthController.getSoftLockAim(defaultAim)
	AnimController.play("M1_" .. tostring(comboStep), 0.24)
	VFXController.playPhase({ spellId = "M1_Hit", phase = "Release", origin = origin + aim * 2.4, aimDirection = aim })
	AudioController.playUiSfx("Click")
	if attackRemote then
		attackRemote:FireServer({ aimDirection = aim, clientTimestamp = now })
	end
	return true
end
function CombatDepthController.triggerEvasive(): boolean
	local now = os.clock()
	if ModalKit.isOpen() or not CombatHudSync.isLocalAlive() then
		return false
	end
	if not CombatBalanceMath.canTriggerEvasive(now, evasiveReadyAt, CombatDepthController.isStunned()) then
		AudioController.playUiSfx("Error")
		return false
	end
	evasiveReadyAt = now + EVASIVE_COOLDOWN
	AnimController.play("Evasive", 0.32)
	VFXController.playPhase({ spellId = "Evasive_Break", phase = "Release", origin = getOriginAndAim() })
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
	if typeof(snap.evasiveReadyAt) == "number" and snap.evasiveReadyAt == snap.evasiveReadyAt then
		local serverNow = typeof(snap.serverNow) == "number" and snap.serverNow or os.clock()
		evasiveReadyAt = os.clock() + math.max(0, snap.evasiveReadyAt - serverNow)
	end
	if snap.resetCooldowns == true then
		evasiveReadyAt, comboStep = 0, 0
		clearSoftLock()
	end
end
local function isSoftLockInput(code: Enum.KeyCode, kind: Enum.UserInputType): boolean
	return code == Enum.KeyCode.LeftAlt
		or code == Enum.KeyCode.G
		or kind == Enum.UserInputType.MouseButton3
		or code == Enum.KeyCode.ButtonR3
end
local function onInputBegan(input: InputObject, gameProcessedEvent: boolean): ()
	if gameProcessedEvent then
		return
	end
	local code, kind = input.KeyCode, input.UserInputType
	if code == Enum.KeyCode.F3 then
		DojoDebugOverlay.toggle()
	elseif kind == Enum.UserInputType.MouseButton1 or code == Enum.KeyCode.ButtonR2 then
		CombatDepthController.triggerBasicAttack()
	elseif code == Enum.KeyCode.R or code == Enum.KeyCode.ButtonB then
		CombatDepthController.triggerEvasive()
	elseif isSoftLockInput(code, kind) then
		CombatDepthController.toggleSoftLock()
	end
end
local function onHeartbeat(): ()
	if lockedModel then
		local root = lockedModel.Parent and getAliveRoot(lockedModel)
		if
			not CombatHudSync.isLocalAlive()
			or not root
			or (root.Position - getOriginAndAim()).Magnitude > SOFT_LOCK_RANGE
		then
			clearSoftLock()
		end
	end
end
function CombatDepthController.init(): ()
	if initialized then
		return
	end
	initialized = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local atk, eva = remotes:WaitForChild("BasicAttackRequest"), remotes:WaitForChild("EvasiveRequest")
	local sync = remotes:WaitForChild("CombatStateSync")
	attackRemote = atk:IsA("RemoteEvent") and atk or nil
	evasiveRemote = eva:IsA("RemoteEvent") and eva or nil
	if sync:IsA("RemoteEvent") then
		connections[#connections + 1] = sync.OnClientEvent:Connect(onStateSync)
	end
	connections[#connections + 1] = UserInputService.InputBegan:Connect(onInputBegan)
	connections[#connections + 1] = RunService.Heartbeat:Connect(onHeartbeat)
	if Players.LocalPlayer then
		connections[#connections + 1] = Players.LocalPlayer.CharacterAdded:Connect(function()
			evasiveReadyAt, lastM1At, comboStep = 0, 0, 0
			table.clear(statusExpiries)
			clearSoftLock()
		end)
	end
	script.Destroying:Once(CombatDepthController.destroy)
end
function CombatDepthController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	clearSoftLock()
	initialized = false
end
return table.freeze(CombatDepthController)
