--!strict
-- Segundo Gólem del Dojo (DojoDummy_Guard): emite Stun telegrafiado cada 6s para entrenar R/F (IDEA-138).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CombatDepthService = require(script.Parent.CombatDepthService)
local CombatService = require(script.Parent.CombatService)
local DummyRigBuilder = require(script.Parent.DummyRigBuilder)
local StatusEffectService = require(script.Parent.StatusEffectService)

local DojoGuardDummy = {}

local FOLDER_NAME = "DojoDummies"
local DUMMY_NAME = "ArcaneGuardDummy_2"
local DUMMY_ID = "DojoDummy_Guard"
local SPAWN_POS = Vector3.new(16, 4, -24)
local MAX_HEALTH = 10000
local PULSE_INTERVAL = 6.0
local TELEGRAPH_SECONDS = 0.8
local PULSE_RADIUS = 14.0
local STUN_DURATION = 1.5

local guardModel: Model? = nil
local vfxChannel: UnreliableRemoteEvent? = nil
local active = false
local initialized = false

local function ensureFolder(): Folder
	local existing = Workspace:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = Workspace
	return folder
end

local function spawnGuard(): ()
	local folder = ensureFolder()
	local existing = folder:FindFirstChild(DUMMY_NAME)
	if existing and existing:IsA("Model") then
		existing:SetAttribute("MageiaDummyId", DUMMY_ID)
		guardModel = existing
		return
	end
	local model = DummyRigBuilder.build(SPAWN_POS, DUMMY_NAME, DUMMY_ID, MAX_HEALTH)
	model:SetAttribute("GolemTitle", "GUARD GOLEM · STUN PULSE (6s)")
	local head = model:FindFirstChild("Head")
	local label = head and head:FindFirstChild("HpLabel", true)
	if label and label:IsA("TextLabel") then
		label.Text = "GUARD GOLEM · STUN PULSE (6s)"
	end
	model.Parent = folder
	guardModel = model
end

local function emitVfx(spellId: string, phase: string, origin: Vector3): ()
	if not vfxChannel then
		return
	end
	vfxChannel:FireAllClients({
		castId = "guard_pulse",
		spellId = spellId,
		phase = phase,
		origin = origin,
		aimDirection = Vector3.new(0, 0, 1),
	})
end

local function isAlive(player: Player): boolean
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end

local function applyPulseToPlayers(): ()
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not isAlive(player) or not root or not root:IsA("BasePart") then
			continue
		end
		if (root.Position - SPAWN_POS).Magnitude > PULSE_RADIUS then
			continue
		end
		if CombatDepthService.isInvulnerable(player) or CombatService.isGuarding(player) then
			emitVfx("Evasive_Break", "Release", root.Position)
			continue
		end
		StatusEffectService.applyStatus(player, "Stun", STUN_DURATION)
		CombatService.syncPlayerState(player)
	end
end

local function pulseLoop(): ()
	while active do
		task.wait(PULSE_INTERVAL)
		if not active then
			break
		end
		emitVfx("Lightning_3", "Windup", SPAWN_POS)
		task.wait(TELEGRAPH_SECONDS)
		if not active then
			break
		end
		emitVfx("Lightning_3", "Impact", SPAWN_POS)
		applyPulseToPlayers()
	end
end

local function cleanup(): ()
	active = false
	initialized = false
	if guardModel and guardModel.Parent then
		guardModel:Destroy()
	end
	guardModel = nil
	vfxChannel = nil
end

function DojoGuardDummy.init(): ()
	if initialized then
		return
	end
	initialized = true
	active = true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local vfxObj = remotes:WaitForChild("ReplicateSpellVFX")
	if vfxObj:IsA("UnreliableRemoteEvent") then
		vfxChannel = vfxObj
	end
	spawnGuard()
	task.spawn(pulseLoop)
	script.Destroying:Once(cleanup)
end

return table.freeze(DojoGuardDummy)
