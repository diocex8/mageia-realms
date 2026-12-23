--!strict
-- Reglas puras de movilidad PvP 8-dir (LinearVelocity Exponential/Out, Stamina, Endlag y Dash-Attack).
local MobilityRules = {}

export type DashProfile = {
	cooldown: number,
	staminaCost: number,
	duration: number,
	endlag: number,
	peakSpeed: number,
	minSpeed: number,
	decayK: number,
	animKey: string,
}

export type DirQuery = {
	lookX: number,
	lookZ: number,
	rightX: number,
	rightZ: number,
	moveX: number,
	moveY: number,
}

export type DashContext = {
	kind: string,
	now: number,
	cooldownEnd: number,
	stamina: number,
	airCharges: number,
	isStunned: boolean,
	isAirborne: boolean,
}

MobilityRules.MAX_STAMINA = 100
MobilityRules.STAMINA_REGEN = 24
MobilityRules.STAMINA_REGEN_DELAY = 0.75
MobilityRules.DASH_ATTACK_WINDOW = 0.12
MobilityRules.SLIDE_DOWNHILL_BONUS = 14
MobilityRules.SLIDE_JUMP_SPEED = 54
MobilityRules.SLIDE_JUMP_LIFT = 44

local PROFILES: { [string]: DashProfile } = {
	Front = {
		cooldown = 2.10,
		staminaCost = 22,
		duration = 0.28,
		endlag = 0.14,
		peakSpeed = 84,
		minSpeed = 20,
		decayK = 3.8,
		animKey = "Dash",
	},
	Side = {
		cooldown = 1.15,
		staminaCost = 18,
		duration = 0.22,
		endlag = 0.10,
		peakSpeed = 72,
		minSpeed = 16,
		decayK = 4.6,
		animKey = "Dash_Left",
	},
	Back = {
		cooldown = 1.15,
		staminaCost = 18,
		duration = 0.22,
		endlag = 0.10,
		peakSpeed = 68,
		minSpeed = 16,
		decayK = 4.6,
		animKey = "Dash_Back",
	},
	Air = {
		cooldown = 0.50,
		staminaCost = 18,
		duration = 0.20,
		endlag = 0.08,
		peakSpeed = 68,
		minSpeed = 18,
		decayK = 4.2,
		animKey = "AirStep",
	},
	Evasive = {
		cooldown = 12.0,
		staminaCost = 45,
		duration = 0.26,
		endlag = 0.12,
		peakSpeed = 78,
		minSpeed = 18,
		decayK = 4.4,
		animKey = "Evasive",
	},
	Slide = {
		cooldown = 1.20,
		staminaCost = 12,
		duration = 0.50,
		endlag = 0.06,
		peakSpeed = 48,
		minSpeed = 16,
		decayK = 2.6,
		animKey = "Slide",
	},
}
for _, profile in PROFILES do
	table.freeze(profile)
end
MobilityRules.PROFILES = table.freeze(PROFILES)

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and math.abs(value) < 1e9
end

local function flatPair(x: number, z: number, fx: number, fz: number): (number, number)
	if not isFinite(x) or not isFinite(z) then
		return fx, fz
	end
	local mag = math.sqrt(x * x + z * z)
	if mag <= 1e-4 then
		return fx, fz
	end
	return x / mag, z / mag
end

function MobilityRules.getProfile(kind: string): DashProfile
	return PROFILES[kind] or PROFILES.Front
end

function MobilityRules.resolve8DirComponents(q: DirQuery): (number, number, string, string)
	local fx, fz = flatPair(q.lookX, q.lookZ, 0, -1)
	local rx, rz = flatPair(q.rightX, q.rightZ, 1, 0)
	local ix = isFinite(q.moveX) and math.clamp(q.moveX, -1, 1) or 0
	local iy = isFinite(q.moveY) and math.clamp(q.moveY, -1, 1) or 0
	local dx, dz = fx * iy + rx * ix, fz * iy + rz * ix
	local ux, uz = flatPair(dx, dz, fx, fz)
	if iy < -0.25 then
		return ux, uz, "Back", "Dash_Back"
	elseif math.abs(ix) > 0.25 and iy <= 0.25 then
		return ux, uz, "Side", ix < 0 and "Dash_Left" or "Dash_Right"
	end
	return ux, uz, "Front", "Dash"
end

function MobilityRules.resolve8Dir(camLook: Vector3, camRight: Vector3, moveInput: Vector2): (Vector3, string, string)
	local ux, uz, kind, animKey = MobilityRules.resolve8DirComponents({
		lookX = camLook.X,
		lookZ = camLook.Z,
		rightX = camRight.X,
		rightZ = camRight.Z,
		moveX = moveInput.X,
		moveY = moveInput.Y,
	})
	return Vector3.new(ux, 0, uz), kind, animKey
end

function MobilityRules.computeDashSpeed(kind: string, alpha01: number): number
	local p = MobilityRules.getProfile(kind)
	if not isFinite(alpha01) then
		return p.minSpeed
	end
	local t = math.clamp(alpha01, 0, 1)
	return p.minSpeed + (p.peakSpeed - p.minSpeed) * math.exp(-p.decayK * t)
end

function MobilityRules.canTriggerDash(ctx: DashContext): boolean
	if typeof(ctx) ~= "table" or typeof(ctx.isStunned) ~= "boolean" or typeof(ctx.isAirborne) ~= "boolean" then
		return false
	end
	if
		not isFinite(ctx.now)
		or not isFinite(ctx.cooldownEnd)
		or not isFinite(ctx.stamina)
		or not isFinite(ctx.airCharges)
	then
		return false
	end
	local profile = PROFILES[ctx.kind]
	if not profile then
		return false
	end
	if ctx.isStunned and ctx.kind ~= "Evasive" then
		return false
	end
	if ctx.kind == "Air" and ctx.airCharges < 1 then
		return false
	end
	return ctx.now >= ctx.cooldownEnd and ctx.stamina >= profile.staminaCost
end

function MobilityRules.computeStaminaRegen(stamina: number, now: number, lastSpendAt: number, dt: number): number
	if not isFinite(stamina) or not isFinite(now) or not isFinite(lastSpendAt) or not isFinite(dt) then
		return 0
	end
	local clamped = math.clamp(stamina, 0, MobilityRules.MAX_STAMINA)
	if dt <= 0 or (now - lastSpendAt) < MobilityRules.STAMINA_REGEN_DELAY then
		return clamped
	end
	return math.min(MobilityRules.MAX_STAMINA, clamped + MobilityRules.STAMINA_REGEN * dt)
end

function MobilityRules.canDashAttack(kind: string, elapsed: number, duration: number): boolean
	if kind ~= "Front" or not isFinite(elapsed) or not isFinite(duration) or duration <= 0 then
		return false
	end
	return elapsed >= math.max(0, duration - MobilityRules.DASH_ATTACK_WINDOW) and elapsed <= (duration + 0.10)
end

return table.freeze(MobilityRules)
