--!strict
-- Física cliente 8-dir con LinearVelocity (PerAxis XZ respetando gravedad Y y colisiones) + curva Exponential/Out.
local ReplicatedStorage, RunService = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local MobilityRules = require(ReplicatedStorage.Shared.Logic.MobilityRules)

local MobilityPhysics = {}

type ActiveMotion = {
	root: BasePart,
	humanoid: Humanoid?,
	dir: Vector3,
	kind: string,
	duration: number,
	elapsed: number,
	bonusSpeed: number,
	sliding: boolean,
	attachment: Attachment,
	velocity: LinearVelocity,
}

local MAX_AXIS_FORCE = 1.2e5
local SLIDE_CAM_OFFSET = Vector3.new(0, -1.6, 0)
local active: ActiveMotion? = nil
local lastFrontKind, lastFrontEndAt, lastFrontDuration = "", 0, 0
local heartbeatConn: RBXScriptConnection? = nil

local function destroyHandles(motion: ActiveMotion): ()
	if motion.velocity.Parent then
		motion.velocity:Destroy()
	end
	if motion.attachment.Parent then
		motion.attachment:Destroy()
	end
	if motion.sliding and motion.humanoid and motion.humanoid.Parent then
		motion.humanoid.CameraOffset = Vector3.zero
	end
end

function MobilityPhysics.stop(humanoid: Humanoid?): ()
	if active then
		local prev = active
		active = nil
		destroyHandles(prev)
	end
	if humanoid and humanoid.Parent then
		humanoid.CameraOffset = Vector3.zero
	end
end

local function stepMotion(dt: number): ()
	local motion = active
	if not motion or dt <= 0 or dt ~= dt then
		return
	end
	if not motion.root.Parent or not motion.velocity.Parent then
		MobilityPhysics.stop(motion.humanoid)
		return
	end
	motion.elapsed += dt
	local alpha = math.clamp(motion.elapsed / math.max(0.05, motion.duration), 0, 1)
	local speed = MobilityRules.computeDashSpeed(motion.kind, alpha) + motion.bonusSpeed * (1 - alpha)
	motion.velocity.VectorVelocity = Vector3.new(motion.dir.X * speed, 0, motion.dir.Z * speed)
	if alpha >= 1 then
		MobilityPhysics.stop(motion.humanoid)
	end
end

local function ensureLoop(): ()
	if heartbeatConn then
		return
	end
	heartbeatConn = RunService.Heartbeat:Connect(stepMotion)
	script.Destroying:Once(MobilityPhysics.destroy)
end

local function createMover(root: BasePart, initVel: Vector3): (Attachment, LinearVelocity)
	local att = Instance.new("Attachment")
	att.Name, att.Parent = "MageiaMobilityAttachment", root
	local mover = Instance.new("LinearVelocity")
	mover.Name, mover.Attachment0, mover.RelativeTo = "MageiaMobilityVelocity", att, Enum.ActuatorRelativeTo.World
	mover.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	mover.MaxAxesForce = Vector3.new(MAX_AXIS_FORCE, 0, MAX_AXIS_FORCE)
	mover.VectorVelocity = initVel
	mover.Parent = root
	return att, mover
end

function MobilityPhysics.startDash(root: BasePart, hum: Humanoid, dir: Vector3, kind: string): ()
	ensureLoop()
	MobilityPhysics.stop(hum)
	local profile = MobilityRules.getProfile(kind)
	local initSpeed = MobilityRules.computeDashSpeed(kind, 0)
	local att, mover = createMover(root, Vector3.new(dir.X * initSpeed, 0, dir.Z * initSpeed))
	if kind == "Air" then
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 18, root.AssemblyLinearVelocity.Z)
	end
	local now = os.clock()
	if kind == "Front" then
		lastFrontKind, lastFrontEndAt, lastFrontDuration = "Front", now + profile.duration, profile.duration
	end
	active = {
		root = root,
		humanoid = hum,
		dir = dir,
		kind = kind,
		duration = profile.duration,
		elapsed = 0,
		bonusSpeed = 0,
		sliding = false,
		attachment = att,
		velocity = mover,
	}
end

function MobilityPhysics.startSlide(root: BasePart, hum: Humanoid, dir: Vector3, bonus: number): ()
	ensureLoop()
	MobilityPhysics.stop(hum)
	local profile = MobilityRules.getProfile("Slide")
	local initSpeed = MobilityRules.computeDashSpeed("Slide", 0) + bonus
	local att, mover = createMover(root, Vector3.new(dir.X * initSpeed, 0, dir.Z * initSpeed))
	hum.CameraOffset = SLIDE_CAM_OFFSET
	active = {
		root = root,
		humanoid = hum,
		dir = dir,
		kind = "Slide",
		duration = profile.duration,
		elapsed = 0,
		bonusSpeed = bonus,
		sliding = true,
		attachment = att,
		velocity = mover,
	}
end

function MobilityPhysics.triggerSlideJump(root: BasePart, hum: Humanoid): ()
	local motion = active
	if not motion or not motion.sliding then
		return
	end
	local dir = motion.dir
	MobilityPhysics.stop(hum)
	root.AssemblyLinearVelocity = Vector3.new(
		dir.X * MobilityRules.SLIDE_JUMP_SPEED,
		MobilityRules.SLIDE_JUMP_LIFT,
		dir.Z * MobilityRules.SLIDE_JUMP_SPEED
	)
end

function MobilityPhysics.isActive(): boolean
	return active ~= nil
end

function MobilityPhysics.isSliding(): boolean
	return active ~= nil and active.sliding
end

function MobilityPhysics.consumeDashAttackWindow(now: number): boolean
	if lastFrontKind ~= "Front" then
		return false
	end
	local elapsed = (now - (lastFrontEndAt - lastFrontDuration))
	if MobilityRules.canDashAttack("Front", elapsed, lastFrontDuration) then
		lastFrontKind = ""
		return true
	end
	return false
end

function MobilityPhysics.destroy(): ()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	MobilityPhysics.stop(nil)
	lastFrontKind = ""
end

return table.freeze(MobilityPhysics)
