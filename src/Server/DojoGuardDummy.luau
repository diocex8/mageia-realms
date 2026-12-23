--!strict
-- Gólem del Dojo (DojoDummy_Guard): alterna Guardia (3s) y pulso Stun telegrafiado cada 6s (prueba Block/Parry/Break).
local Players, ReplicatedStorage, Workspace =
	game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local CombatDepthService = require(script.Parent.CombatDepthService)
local CombatService = require(script.Parent.CombatService)
local DummyRigBuilder = require(script.Parent.DummyRigBuilder)
local StatusEffectService = require(script.Parent.StatusEffectService)

local DojoGuardDummy = {}

local FOLDER_NAME, DUMMY_NAME, DUMMY_ID = "DojoDummies", "ArcaneGuardDummy_2", "DojoDummy_Guard"
local SPAWN_POS, MAX_HEALTH = Vector3.new(16, 4, -24), 10000
local PULSE_INTERVAL, GUARD_WINDOW, TELEGRAPH_SECONDS, PULSE_RADIUS, STUN_DURATION = 6.0, 3.0, 0.8, 14.0, 1.5

local guardModel: Model?, vfxChannel: UnreliableRemoteEvent? = nil, nil
local active, initialized = false, false

local function ensureFolder(): Folder
	local existing = Workspace:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = FOLDER_NAME, Workspace
	return folder
end

local function setDummyLabel(text: string): ()
	local head = guardModel and guardModel:FindFirstChild("Head")
	local label = head and head:FindFirstChild("HpLabel", true)
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function spawnGuard(): ()
	local folder = ensureFolder()
	local existing = folder:FindFirstChild(DUMMY_NAME)
	if existing and existing:IsA("Model") then
		existing:SetAttribute("MageiaDummyId", DUMMY_ID)
		guardModel = existing
		setDummyLabel("GUARD GOLEM · 6s")
		return
	end
	local model = DummyRigBuilder.build(SPAWN_POS, DUMMY_NAME, DUMMY_ID, MAX_HEALTH)
	model:SetAttribute("GolemTitle", "GUARD GOLEM · 6s")
	model:SetAttribute("MageiaGuardActive", false)
	model.Parent, guardModel = folder, model
	setDummyLabel("GUARD GOLEM · 6s")
end

local function emitVfx(spellId: string, phase: string, origin: Vector3): ()
	if vfxChannel then
		vfxChannel:FireAllClients({
			castId = "guard_pulse",
			spellId = spellId,
			phase = phase,
			origin = origin,
			aimDirection = Vector3.new(0, 0, 1),
		})
	end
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
			emitVfx("Parry_Success", "Impact", root.Position)
			continue
		end
		StatusEffectService.applyStatus(player, "Stun", STUN_DURATION)
		CombatService.syncPlayerState(player)
	end
end

local function runGuardCycle(): ()
	if guardModel then
		guardModel:SetAttribute("MageiaGuardActive", true)
		setDummyLabel("GUARD GOLEM · BLOCKING")
		emitVfx("Block_Lightning", "Release", SPAWN_POS)
	end
	task.wait(GUARD_WINDOW)
	if guardModel and guardModel:GetAttribute("MageiaGuardActive") == true then
		guardModel:SetAttribute("MageiaGuardActive", false)
	end
	setDummyLabel("GUARD GOLEM · 6s")
end

local function pulseLoop(): ()
	while active do
		runGuardCycle()
		task.wait(math.max(0.5, PULSE_INTERVAL - GUARD_WINDOW))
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
	active, initialized = false, false
	if guardModel and guardModel.Parent then
		guardModel:Destroy()
	end
	guardModel, vfxChannel = nil, nil
end

function DojoGuardDummy.init(): ()
	if initialized then
		return
	end
	initialized, active = true, true
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local vfxObj = remotes:WaitForChild("ReplicateSpellVFX")
	vfxChannel = vfxObj:IsA("UnreliableRemoteEvent") and vfxObj or nil
	spawnGuard()
	task.spawn(pulseLoop)
	script.Destroying:Once(cleanup)
end

return table.freeze(DojoGuardDummy)
