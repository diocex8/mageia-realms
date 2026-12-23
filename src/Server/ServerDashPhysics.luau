--!strict
-- Física servidor de Dash con LinearVelocity + curva Exponential/Out (0 teletransporte CFrame).
local RunService = game:GetService("RunService")

local ServerDashPhysics = {}

type ActiveDash = {
	root: BasePart,
	dir: Vector3,
	peakSpeed: number,
	minSpeed: number,
	duration: number,
	elapsed: number,
	attachment: Attachment,
	velocity: LinearVelocity,
}

local MAX_AXIS_FORCE = 1e5
local DECAY_K = 3.8
local active: { [BasePart]: ActiveDash } = {}
local heartbeatConn: RBXScriptConnection? = nil

local function stopDash(root: BasePart): ()
	local entry = active[root]
	if not entry then
		return
	end
	active[root] = nil
	if entry.velocity.Parent then
		entry.velocity:Destroy()
	end
	if entry.attachment.Parent then
		entry.attachment:Destroy()
	end
end

local function stepAll(dt: number): ()
	if dt <= 0 or dt ~= dt then
		return
	end
	for root, entry in active do
		if not root.Parent or not entry.velocity.Parent then
			stopDash(root)
			continue
		end
		entry.elapsed += dt
		local alpha = math.clamp(entry.elapsed / entry.duration, 0, 1)
		local speed = entry.minSpeed + (entry.peakSpeed - entry.minSpeed) * math.exp(-DECAY_K * alpha)
		entry.velocity.VectorVelocity = Vector3.new(entry.dir.X * speed, 0, entry.dir.Z * speed)
		if alpha >= 1 then
			stopDash(root)
		end
	end
end

local function ensureLoop(): ()
	if heartbeatConn then
		return
	end
	heartbeatConn = RunService.Heartbeat:Connect(stepAll)
	script.Destroying:Once(ServerDashPhysics.destroy)
end

function ServerDashPhysics.apply(root: BasePart, dir: Vector3, distance: number, duration: number): ()
	if not root or not root.Parent or dir.Magnitude <= 1e-4 or distance <= 0 then
		return
	end
	ensureLoop()
	stopDash(root)
	local safeDur = math.clamp(duration, 0.14, 0.60)
	local flat = Vector3.new(dir.X, 0, dir.Z)
	local unitDir = flat.Magnitude > 1e-4 and flat.Unit or root.CFrame.LookVector
	local avgSpeed = math.clamp(distance / safeDur, 28, 115)
	local attachment = Instance.new("Attachment")
	attachment.Name, attachment.Parent = "MageiaServerDashAtt", root
	local mover = Instance.new("LinearVelocity")
	mover.Name, mover.Attachment0, mover.RelativeTo = "MageiaServerDashVel", attachment, Enum.ActuatorRelativeTo.World
	mover.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	mover.MaxAxesForce = Vector3.new(MAX_AXIS_FORCE, 0, MAX_AXIS_FORCE)
	mover.VectorVelocity = Vector3.new(unitDir.X * avgSpeed * 1.35, 0, unitDir.Z * avgSpeed * 1.35)
	mover.Parent = root
	active[root] = {
		root = root,
		dir = unitDir,
		peakSpeed = math.min(130, avgSpeed * 1.45),
		minSpeed = math.max(16, avgSpeed * 0.35),
		duration = safeDur,
		elapsed = 0,
		attachment = attachment,
		velocity = mover,
	}
end

function ServerDashPhysics.destroy(): ()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	for root in active do
		stopDash(root)
	end
end

return table.freeze(ServerDashPhysics)
