--!strict
-- Suite Lune de Interacciones Cruzadas M6.5 (`lune run tests/luau/m65_interactions.spec.luau`).
-- Cubre las 7 interacciones positivas/negativas de `docs/QA_TESTING_MATRIX.md` + Regresión Error #37.

local InteractionMatrixRules = require("../../src/Shared/Logic/InteractionMatrixRules")
local CombatBalanceMath = require("../../src/Shared/Logic/CombatBalanceMath")
local CombatRules = require("../../src/Shared/Logic/CombatRules")
local SpellCombatProfile = require("../../src/Shared/SpellCombatProfile")

-- 1. Lobby × Combate (positivo en Arena, negativo bloqueado en Lobby)
assert(InteractionMatrixRules.canProcessCombatAction({
	isAlive = true,
	isLobbyOpen = false,
	isModalOpen = false,
	isStunned = false,
	actionKind = "Spell",
}) == true, "En Arena activa sin modales debe permitir castear")
for _, blockedInLobby in { "Spell", "M1", "ManaStep", "Evasive", "Slide", "Guard" } do
	assert(InteractionMatrixRules.canProcessCombatAction({
		isAlive = true,
		isLobbyOpen = true,
		isModalOpen = false,
		isStunned = false,
		actionKind = blockedInLobby,
	}) == false, "Lobby abierto debe bloquear " .. blockedInLobby)
end

-- 2. Modal × Hotkeys (exclusión mutua positiva + bloqueo negativo de combate)
local opened = InteractionMatrixRules.resolveExclusiveModal(nil, "GRIMOIRE")
assert(opened == "GRIMOIRE", "Abrir GRIMOIRE debe activarlo")
local switched = InteractionMatrixRules.resolveExclusiveModal(opened, "SHOP")
assert(switched == "SHOP", "Abrir SHOP con GRIMOIRE abierto debe sustituir el modal activo")
local toggledOff = InteractionMatrixRules.resolveExclusiveModal(switched, "SHOP")
assert(toggledOff == nil, "Re-pulsar el mismo modal debe cerrarlo")
assert(InteractionMatrixRules.canProcessCombatAction({
	isAlive = true,
	isLobbyOpen = false,
	isModalOpen = true,
	isStunned = false,
	actionKind = "M1",
}) == false, "Modal abierto debe bloquear M1 y hotkeys de combate (#27)")

-- 3. Muerto × Recursos (barra "0 / Max" fija + 0 recarga de maná ni acciones muerto, #28)
assert(InteractionMatrixRules.formatResourceReadout(562, 720, false) == "562 / 720", "Vivo debe formatear '562 / 720'")
assert(
	InteractionMatrixRules.formatResourceReadout(320, 500, false) == "320 / 500",
	"Maná vivo debe formatear '320 / 500'"
)
assert(
	InteractionMatrixRules.formatResourceReadout(180, 720, true) == "0 / 720",
	"Muerto debe fijar lectura en '0 / 720'"
)
assert(InteractionMatrixRules.stepManaWhileAlive(false, 40, 100, 12, 1.0) == 40, "Muerto NO debe regenerar maná (#28)")
assert(InteractionMatrixRules.stepManaWhileAlive(true, 40, 100, 12, 1.0) > 40, "Vivo sí debe regenerar maná")
assert(InteractionMatrixRules.canProcessCombatAction({
	isAlive = false,
	isLobbyOpen = false,
	isModalOpen = false,
	isStunned = true,
	actionKind = "Evasive",
}) == false, "Muerto NO puede disparar ni siquiera Evasive")

-- 4. CD Activo × MasterySync (#33: progreso XP no borra CD ni Mix-and-Match)
assert(
	InteractionMatrixRules.shouldResetSlotCooldown("Fire_5", "Fire_5", true) == false,
	"MasteryStateSync de progreso NO debe reiniciar CD activo"
)
assert(
	InteractionMatrixRules.shouldResetSlotCooldown("Fire_2", "Fire_2", false) == false,
	"Reaplicar el mismo hechizo Mix-and-Match NO debe reiniciar CD activo"
)
assert(
	InteractionMatrixRules.shouldResetSlotCooldown("Fire_1", "Water_1", false) == true,
	"Cambiar realmente de hechizo en el slot sí debe limpiar el CD anterior"
)

-- 5. Combate × ReturnMenu (permitido en SAFEZONE, bloqueado en IN COMBAT)
assert(
	InteractionMatrixRules.canReturnToLobby(false, 12.0, 32.0) == true,
	"En SAFEZONE fuera de combate debe permitir volver al Lobby"
)
assert(
	InteractionMatrixRules.canReturnToLobby(true, 4.0, 32.0) == false,
	"En IN COMBAT debe bloquear ReturnMenu aunque esté cerca del spawn"
)
assert(
	InteractionMatrixRules.canReturnToLobby(false, 55.0, 32.0) == false,
	"Fuera del radio de SAFEZONE debe bloquear ReturnMenu"
)

-- 6. Stun × Evasive / Expiración (#31: solo Evasive permitido en Stun; expiración limpia con 100% maná)
assert(CombatBalanceMath.canTriggerEvasive(10.0, 0.0, true) == true, "Evasive (R) debe permitirse bajo Stun")
assert(
	CombatRules.canCast({ mana = 100, manaCost = 15, now = 10.0, cooldownEnd = 0, isStunned = true }) == false,
	"Bajo Stun NO debe permitir castear 1..5"
)
assert(
	InteractionMatrixRules.isStatusActiveAt(11.5, 10.5) == true,
	"Antes de expirar el timestamp local el Stun sigue activo"
)
assert(
	InteractionMatrixRules.isStatusActiveAt(11.5, 11.55) == false,
	"Al superar el timestamp local el Stun expira aunque el maná esté al 100% (#31)"
)

-- 7. Fases × Animación / Counterplay (Anticipation -> Active -> Recovery sin congelarse)
local sampleWindow = { Anticipation = 0.16, Active = 0.22, Recovery = 0.18, Counterplay = "Interruptible" }
local p1, a1 = InteractionMatrixRules.evaluateAttackPhase(0.08, sampleWindow)
local p2, a2 = InteractionMatrixRules.evaluateAttackPhase(0.24, sampleWindow)
local p3, a3 = InteractionMatrixRules.evaluateAttackPhase(0.45, sampleWindow)
local p4, _ = InteractionMatrixRules.evaluateAttackPhase(0.70, sampleWindow)
assert(p1 == "Anticipation" and a1 > 0 and a1 < 1, "Tramo 1 debe interpolar Anticipation")
assert(p2 == "Active" and a2 > 0 and a2 < 1, "Tramo 2 debe interpolar Active")
assert(p3 == "Recovery" and a3 > 0 and a3 < 1, "Tramo 3 debe interpolar Recovery")
assert(p4 == "Idle", "Al completar Recovery debe volver a Idle sin pose congelada")
assert(
	InteractionMatrixRules.canInterruptCast("Anticipation", "Interruptible") == true,
	"Hechizo Interruptible puede cortarse en Anticipation"
)
assert(
	InteractionMatrixRules.canInterruptCast("Active", "Dodgeable") == false,
	"Hechizo Dodgeable NO se interrumpe arbitrariamente en Active"
)
for _, elem in { "Fire", "Lightning", "Water", "Wind", "Ice", "Mist", "Storm" } do
	for slot = 1, 5 do
		local id = elem .. "_" .. tostring(slot)
		local prof = SpellCombatProfile.get(id)
		assert(
			prof.Anticipation > 0 and prof.Active > 0 and prof.Recovery > 0 and #prof.AnimationKey > 0,
			"SpellCombatProfile inválido para " .. id
		)
	end
end

-- 8. Regresión Error #37: pulsar F (Guardia) o entrar en combate JAMÁS oculta botones del HUD ni slots
local railSafe = InteractionMatrixRules.computeHudRailVisibility(true, false, false)
local railGuard = InteractionMatrixRules.computeHudRailVisibility(true, false, true)
local railCombat = InteractionMatrixRules.computeHudRailVisibility(true, true, true)
for _, state in { railSafe, railGuard, railCombat } do
	assert(
		state.GRIMOIRE == true
			and state.ALTAR == true
			and state.SHOP == true
			and state.QUESTS == true
			and state.KEYS == true
			and state.HotbarSlotsVisible == 5,
		"Error #37: GRIMOIRE/ALTAR/SHOP/QUESTS/KEYS y 5/5 slots deben seguir Visible=true al pulsar F o en combate"
	)
end
local railInLobby = InteractionMatrixRules.computeHudRailVisibility(false, false, false)
assert(
	railInLobby.GRIMOIRE == false and railInLobby.HotbarSlotsVisible == 0,
	"En Lobby (fuera de Arena) el dock in-game y la hotbar permanecen ocultos"
)

print("[PASS] m65_interactions.spec.luau: 8/8 interacciones cruzadas + regresión #37 OK")
