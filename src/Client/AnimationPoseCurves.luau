--!strict
-- Curvas procedurales fallback 3 fases y prioridades estrictas R15 (Action2 M1 / Action3 Skills / Action4 Finisher).

local AnimationPoseCurves = {}

export type PoseTable = { [string]: CFrame }
export type ActionCurve = { windup: PoseTable, strike: PoseTable, recovery: PoseTable }

local function ang(px: number, py: number, pz: number): CFrame
	return CFrame.Angles(math.rad(px), math.rad(py), math.rad(pz))
end

AnimationPoseCurves.JOINT_ALIAS = table.freeze({
	RightShoulder = "Right Shoulder",
	LeftShoulder = "Left Shoulder",
	RightHip = "Right Hip",
	LeftHip = "Left Hip",
})

AnimationPoseCurves.TRAIL_ACTIONS = table.freeze({
	Dash = true,
	Dash_Left = true,
	Dash_Right = true,
	Dash_Back = true,
	DashAttack = true,
	AirStep = true,
	Slide = true,
	Evasive = true,
})

AnimationPoseCurves.LOWER_JOINTS = table.freeze({
	RightHip = true,
	LeftHip = true,
})

AnimationPoseCurves.PRIORITY_MAP = table.freeze({
	M1_1 = Enum.AnimationPriority.Action2,
	M1_2 = Enum.AnimationPriority.Action2,
	M1_3 = Enum.AnimationPriority.Action2,
	M1_4 = Enum.AnimationPriority.Action2,
	Cast_Light = Enum.AnimationPriority.Action3,
	Cast_Heavy = Enum.AnimationPriority.Action3,
	Dash = Enum.AnimationPriority.Action3,
	Dash_Left = Enum.AnimationPriority.Action3,
	Dash_Right = Enum.AnimationPriority.Action3,
	Dash_Back = Enum.AnimationPriority.Action3,
	DashAttack = Enum.AnimationPriority.Action2,
	AirStep = Enum.AnimationPriority.Action3,
	Slide = Enum.AnimationPriority.Action3,
	Guard = Enum.AnimationPriority.Action3,
	BlockHold = Enum.AnimationPriority.Action3,
	ParryDeflect = Enum.AnimationPriority.Action3,
	Evasive = Enum.AnimationPriority.Action3,
	GuardBreak = Enum.AnimationPriority.Action4,
	GuardBreakStun = Enum.AnimationPriority.Action4,
	Ultimate = Enum.AnimationPriority.Action4,
	Stun = Enum.AnimationPriority.Action4,
	Ragdoll = Enum.AnimationPriority.Action4,
	LobbyIdle = Enum.AnimationPriority.Idle,
	CombatIdle = Enum.AnimationPriority.Idle,
	CombatRun = Enum.AnimationPriority.Movement,
	EnterCombat = Enum.AnimationPriority.Action3,
	ExitCombat = Enum.AnimationPriority.Action,
})

local CURVES: { [string]: ActionCurve } = {
	M1_1 = {
		windup = { Waist = ang(0, -34, 0), RightShoulder = ang(-28, -22, 14), LeftShoulder = ang(18, 12, -8) },
		strike = { Waist = ang(-8, 36, 0), RightShoulder = ang(98, 28, -24), LeftShoulder = ang(-26, -12, -16) },
		recovery = { Waist = ang(0, 12, 0), RightShoulder = ang(24, 6, -6) },
	},
	M1_2 = {
		windup = { Waist = ang(0, 34, 0), LeftShoulder = ang(-28, 22, -14), RightShoulder = ang(18, -12, 8) },
		strike = { Waist = ang(-8, -36, 0), LeftShoulder = ang(102, -28, 24), RightShoulder = ang(-26, 12, 16) },
		recovery = { Waist = ang(0, -12, 0), LeftShoulder = ang(24, -6, 6) },
	},
	M1_3 = {
		windup = { Waist = ang(16, 0, 0), RightShoulder = ang(-35, 0, 24), LeftShoulder = ang(-35, 0, -24) },
		strike = { Waist = ang(-20, 0, 0), RightShoulder = ang(112, -14, -10), LeftShoulder = ang(112, 14, 10) },
		recovery = { Waist = ang(-6, 0, 0), RightShoulder = ang(28, 0, -4), LeftShoulder = ang(28, 0, 4) },
	},
	M1_4 = {
		windup = { Waist = ang(14, -26, 0), RightShoulder = ang(130, -22, 18), LeftShoulder = ang(110, 18, -14) },
		strike = { Waist = ang(-26, 16, 0), RightShoulder = ang(95, 22, -18), LeftShoulder = ang(95, -22, 18) },
		recovery = { Waist = ang(-4, 4, 0), RightShoulder = ang(22, 4, -4), LeftShoulder = ang(22, -4, 4) },
	},
	Cast_Light = {
		windup = { Waist = ang(8, -22, 0), RightShoulder = ang(-18, -16, 18), LeftShoulder = ang(26, 18, -10) },
		strike = { Waist = ang(-10, 18, 0), RightShoulder = ang(96, 8, -12), LeftShoulder = ang(-18, -8, -10) },
		recovery = { Waist = ang(4, 6, 0), RightShoulder = ang(34, 0, -6) },
	},
	Cast_Heavy = {
		windup = { Waist = ang(18, 0, 0), RightShoulder = ang(125, -24, 18), LeftShoulder = ang(125, 24, -18) },
		strike = { Waist = ang(-18, 0, 0), RightShoulder = ang(104, -12, -16), LeftShoulder = ang(104, 12, 16) },
		recovery = { Waist = ang(6, 0, 0), RightShoulder = ang(36, 0, -8), LeftShoulder = ang(36, 0, 8) },
	},
	GuardBreak = {
		windup = { Waist = ang(22, 0, 0), RightShoulder = ang(145, -18, 22), LeftShoulder = ang(145, 18, -22) },
		strike = { Waist = ang(-30, 0, 0), RightShoulder = ang(88, 10, -14), LeftShoulder = ang(88, -10, 14) },
		recovery = { Waist = ang(-8, 0, 0), RightShoulder = ang(30, 0, -6), LeftShoulder = ang(30, 0, 6) },
	},
	Ultimate = {
		windup = { Waist = ang(-16, 0, 0), RightShoulder = ang(48, -34, 34), LeftShoulder = ang(48, 34, -34) },
		strike = {
			Waist = ang(18, 0, 0),
			RightShoulder = ang(164, 0, -22),
			LeftShoulder = ang(164, 0, 22),
			RightHip = ang(-18, 0, 10),
			LeftHip = ang(-18, 0, -10),
		},
		recovery = { Waist = ang(6, 0, 0), RightShoulder = ang(45, 0, -12), LeftShoulder = ang(45, 0, 12) },
	},
	Dash = {
		windup = { Waist = ang(-12, 0, 0), RightShoulder = ang(-20, 0, 10), LeftShoulder = ang(-20, 0, -10) },
		strike = { Waist = ang(-34, 0, 0), RightShoulder = ang(-58, 0, 18), LeftShoulder = ang(-58, 0, -18) },
		recovery = { Waist = ang(-10, 0, 0), RightShoulder = ang(-16, 0, 6), LeftShoulder = ang(-16, 0, -6) },
	},
	Guard = {
		windup = { Waist = ang(-6, -12, 0), RightShoulder = ang(56, -24, -12), LeftShoulder = ang(56, 24, 12) },
		strike = { Waist = ang(-8, 0, 0), RightShoulder = ang(82, -34, -20), LeftShoulder = ang(82, 34, 20) },
		recovery = { Waist = ang(0, 0, 0), RightShoulder = ang(26, -10, -6), LeftShoulder = ang(26, 10, 6) },
	},
	Evasive = {
		windup = { Waist = ang(-10, -45, 0), RightShoulder = ang(-32, 0, 22), LeftShoulder = ang(-32, 0, -22) },
		strike = { Waist = ang(10, 160, 0), RightShoulder = ang(-44, 0, 32), LeftShoulder = ang(-44, 0, -32) },
		recovery = { Waist = ang(0, 40, 0), RightShoulder = ang(-14, 0, 12), LeftShoulder = ang(-14, 0, -12) },
	},
}
CURVES.BlockHold, CURVES.ParryDeflect, CURVES.GuardBreakStun = CURVES.Guard, CURVES.Evasive, CURVES.Evasive
CURVES.Dash_Left, CURVES.Dash_Right, CURVES.Dash_Back, CURVES.DashAttack =
	CURVES.Dash, CURVES.Dash, CURVES.Dash, CURVES.M1_4

local IDENTITY = CFrame.new()

local function smoothstep(t: number): number
	local clamped = math.clamp(t, 0, 1)
	return clamped * clamped * (3 - 2 * clamped)
end

function AnimationPoseCurves.sample(action: string, elapsed: number, windows: { number }): PoseTable
	local curve = CURVES[action] or CURVES.Cast_Light
	local out: PoseTable = {}
	local a, act, rec = windows[1], windows[2], windows[3]
	if elapsed < a then
		local t = smoothstep(elapsed / math.max(0.01, a))
		for k, target in curve.windup do
			out[k] = IDENTITY:Lerp(target, t)
		end
	elseif elapsed < a + act then
		local t = smoothstep((elapsed - a) / math.max(0.01, act))
		for k, target in curve.strike do
			out[k] = (curve.windup[k] or IDENTITY):Lerp(target, t)
		end
	else
		local t = smoothstep((elapsed - a - act) / math.max(0.01, rec))
		for k, src in curve.strike do
			local mid = curve.recovery[k] or IDENTITY
			out[k] = t < 0.5 and src:Lerp(mid, t * 2) or mid:Lerp(IDENTITY, (t - 0.5) * 2)
		end
	end
	return out
end

function AnimationPoseCurves.computeLocomotion(hum: Humanoid, root: BasePart): PoseTable
	local now = os.clock()
	local vel = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
	local breath = math.sin(now * 2.5) * 2.2
	local lean = math.clamp(vel / 18, 0, 1) * -10
	local airTilt = (hum.FloorMaterial == Enum.Material.Air) and -8 or 0
	return {
		Waist = ang(lean + airTilt + breath * 0.4, math.cos(now * 1.8) * 1.5, 0),
		RightShoulder = ang(breath, 0, -4 - math.clamp(vel / 20, 0, 1) * 6),
		LeftShoulder = ang(-breath, 0, 4 + math.clamp(vel / 20, 0, 1) * 6),
	}
end

return table.freeze(AnimationPoseCurves)
