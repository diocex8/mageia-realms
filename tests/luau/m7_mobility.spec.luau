--!strict
-- Suite Lune de movilidad PvP 8-dir (LinearVelocity Exponential/Out, Stamina, Endlag, Evasive y Dash-Attack).
local MobilityRules = require("../../src/Shared/Logic/MobilityRules")

-- 1. 8 direcciones unitarias + rotación de cámara + anti-NaN
local cases = {
	{ ix = 0, iy = 1, kind = "Front", anim = "Dash", ex = 0, ez = -1 },
	{ ix = 0, iy = 0, kind = "Front", anim = "Dash", ex = 0, ez = -1 },
	{ ix = -1, iy = 0, kind = "Side", anim = "Dash_Left", ex = -1, ez = 0 },
	{ ix = 1, iy = 0, kind = "Side", anim = "Dash_Right", ex = 1, ez = 0 },
	{ ix = 0, iy = -1, kind = "Back", anim = "Dash_Back", ex = 0, ez = 1 },
	{ ix = 1, iy = 1, kind = "Front", anim = "Dash", ex = 0.7071, ez = -0.7071 },
	{ ix = -1, iy = 1, kind = "Front", anim = "Dash", ex = -0.7071, ez = -0.7071 },
	{ ix = 1, iy = -1, kind = "Back", anim = "Dash_Back", ex = 0.7071, ez = 0.7071 },
	{ ix = -1, iy = -1, kind = "Back", anim = "Dash_Back", ex = -0.7071, ez = 0.7071 },
}
for _, c in cases do
	local ux, uz, kind, anim = MobilityRules.resolve8DirComponents({
		lookX = 0,
		lookZ = -1,
		rightX = 1,
		rightZ = 0,
		moveX = c.ix,
		moveY = c.iy,
	})
	local mag = math.sqrt(ux * ux + uz * uz)
	assert(math.abs(mag - 1) < 1e-3, "Dirección debe ser unitaria")
	assert(kind == c.kind, "Tipo esperado " .. c.kind .. " vs " .. kind)
	assert(anim == c.anim, "Anim esperada " .. c.anim .. " vs " .. anim)
	assert(math.abs(ux - c.ex) < 0.02 and math.abs(uz - c.ez) < 0.02, "Componente incorrecta")
end

-- Cámara girada 90 grados (mirando +X, right=+Z)
local _, rotZ, rotKind = MobilityRules.resolve8DirComponents({
	lookX = 1,
	lookZ = 0,
	rightX = 0,
	rightZ = 1,
	moveX = 1,
	moveY = 0,
})
assert(rotKind == "Side" and math.abs(rotZ - 1) < 0.02, "Cámara rotada derecha -> +Z")

-- Anti-NaN en resolve8DirComponents
local nanX, nanZ, nanKind = MobilityRules.resolve8DirComponents({
	lookX = 0 / 0,
	lookZ = 0,
	rightX = 1,
	rightZ = 0,
	moveX = 0 / 0,
	moveY = 0 / 0,
})
assert(nanX == nanX and nanZ == nanZ and nanKind == "Front", "Anti-NaN resolve8DirComponents")

-- 2. Curva Exponential/Out estrictamente decreciente
for _, kind in { "Front", "Side", "Back", "Air", "Evasive", "Slide" } do
	local p = MobilityRules.getProfile(kind)
	local s0 = MobilityRules.computeDashSpeed(kind, 0)
	local s5 = MobilityRules.computeDashSpeed(kind, 0.5)
	local s1 = MobilityRules.computeDashSpeed(kind, 1)
	assert(math.abs(s0 - p.peakSpeed) < 0.01, kind .. " t=0 debe iniciar en peakSpeed")
	assert(s0 > s5 and s5 > s1, kind .. " debe desacelerar monótonamente")
	assert(s1 >= p.minSpeed and s1 < p.peakSpeed * 0.5, kind .. " t=1 cerca de minSpeed")
end

-- 3. Stamina costs, regen con delay y cooldowns separados
assert(MobilityRules.getProfile("Front").staminaCost == 22, "Front cost 22")
assert(MobilityRules.getProfile("Side").staminaCost == 18, "Side cost 18")
assert(MobilityRules.getProfile("Evasive").staminaCost == 45, "Evasive cost 45")
assert(MobilityRules.getProfile("Slide").staminaCost == 12, "Slide cost 12")
assert(MobilityRules.computeStaminaRegen(50, 1.2, 1.0, 0.5) == 50, "Sin regen antes del delay")
assert(MobilityRules.computeStaminaRegen(50, 2.0, 1.0, 0.5) == 62, "Regen tras delay = +24*0.5")
assert(MobilityRules.computeStaminaRegen(95, 5.0, 1.0, 1.0) == 100, "Regen acotado a MAX_STAMINA")

-- 4. canTriggerDash: Stunned bloquea salvo Evasive, Air exige airCharges >= 1
assert(MobilityRules.canTriggerDash({
	kind = "Front",
	now = 5,
	cooldownEnd = 3,
	stamina = 100,
	airCharges = 1,
	isStunned = false,
	isAirborne = false,
}) == true, "Front dash permitido")
assert(MobilityRules.canTriggerDash({
	kind = "Front",
	now = 5,
	cooldownEnd = 3,
	stamina = 10,
	airCharges = 1,
	isStunned = false,
	isAirborne = false,
}) == false, "Front dash bloqueado por stamina baja")
assert(MobilityRules.canTriggerDash({
	kind = "Side",
	now = 5,
	cooldownEnd = 3,
	stamina = 100,
	airCharges = 1,
	isStunned = true,
	isAirborne = false,
}) == false, "Side dash bloqueado en Stunned")
assert(MobilityRules.canTriggerDash({
	kind = "Evasive",
	now = 15,
	cooldownEnd = 12,
	stamina = 60,
	airCharges = 0,
	isStunned = true,
	isAirborne = false,
}) == true, "Evasive rompe Stunned")
assert(MobilityRules.canTriggerDash({
	kind = "Air",
	now = 5,
	cooldownEnd = 3,
	stamina = 100,
	airCharges = 0,
	isStunned = false,
	isAirborne = true,
}) == false, "Air dash exige carga aerea")

-- 5. Ventana Dash-Attack solo en final de Front-Dash
assert(MobilityRules.canDashAttack("Front", 0.05, 0.28) == false, "DashAttack no abre al inicio")
assert(MobilityRules.canDashAttack("Front", 0.20, 0.28) == true, "DashAttack abre en ultimos 0.12s")
assert(MobilityRules.canDashAttack("Front", 0.34, 0.28) == true, "DashAttack grace breve post-dash")
assert(MobilityRules.canDashAttack("Front", 0.50, 0.28) == false, "DashAttack expira")
assert(MobilityRules.canDashAttack("Side", 0.20, 0.22) == false, "Side dash no abre DashAttack")

print("[PASS] m7_mobility.spec.luau: 8-dir + Exponential/Out + Stamina + Evasive + DashAttack OK")
