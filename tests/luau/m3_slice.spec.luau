--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m3_slice.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M3-01..02 con matemática Luau real.

local ArcaneFlowMath = require("../../src/Shared/Logic/ArcaneFlowMath")

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. computePitch: interpola en [0.92, 1.08] y tolera NaN/rangos fuera de [0, 1]
assertApprox(ArcaneFlowMath.computePitch(0.92, 1.08, 0.0), 0.92, 1e-4, "Pitch mínimo")
assertApprox(ArcaneFlowMath.computePitch(0.92, 1.08, 0.5), 1.00, 1e-4, "Pitch centro")
assertApprox(ArcaneFlowMath.computePitch(0.92, 1.08, 1.0), 1.08, 1e-4, "Pitch máximo")
assertApprox(ArcaneFlowMath.computePitch(0.92, 1.08, 0 / 0), 1.00, 1e-4, "Pitch NaN fallback")

-- 2. computeShakeIntensity: atenuación 1 / max(1, dist/25) acotada en [0, 2]
assertApprox(ArcaneFlowMath.computeShakeIntensity(1.0, 0), 1.0, 1e-4, "Shake a distancia 0")
assertApprox(ArcaneFlowMath.computeShakeIntensity(1.0, 50), 0.5, 1e-4, "Shake a 50 studs = 50%")
assertApprox(ArcaneFlowMath.computeShakeIntensity(5.0, 0), 2.0, 1e-4, "Shake clamp máximo 2.0")
assertApprox(ArcaneFlowMath.computeShakeIntensity(1.0, 0 / 0), 0.0, 1e-4, "Shake NaN = 0")

-- 3. canTriggerManaStep: permite fuera de cooldown y sin Stun, rechaza Stun/cooldown/NaN
assert(ArcaneFlowMath.canTriggerManaStep(10, 8, false) == true, "ManaStep listo debe permitirse")
assert(ArcaneFlowMath.canTriggerManaStep(10, 12, false) == false, "ManaStep en cooldown debe rechazarse")
assert(ArcaneFlowMath.canTriggerManaStep(10, 8, true) == false, "ManaStep bajo Stun debe rechazarse")
assert(ArcaneFlowMath.canTriggerManaStep(0 / 0, 8, false) == false, "ManaStep con NaN debe rechazarse")

-- 4. pickSurgeBoons: 3 índices únicos en [1, poolSize], deterministas por seed
local picksA = ArcaneFlowMath.pickSurgeBoons(42, 6, 3)
local picksB = ArcaneFlowMath.pickSurgeBoons(42, 6, 3)
assert(#picksA == 3, "pickSurgeBoons debe devolver exactamente 3 boons")
local seen: { [number]: boolean } = {}
for i = 1, #picksA do
	local id = picksA[i]
	assert(id >= 1 and id <= 6 and math.floor(id) == id, "Boon ID fuera de [1, 6]")
	assert(not seen[id], "pickSurgeBoons no puede devolver IDs duplicados")
	assert(picksB[i] == id, "pickSurgeBoons debe ser determinista con la misma semilla")
	seen[id] = true
end
assert(#ArcaneFlowMath.pickSurgeBoons(42, 0, 3) == 0, "Pool vacío devuelve tabla vacía")

print("[PASS] m3_slice.spec.luau: 10/10 aserciones REQ-M3-01..02 OK")
