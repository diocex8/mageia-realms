--!strict
-- Suite ejecutable en Lune (`lune run tests/luau/m1_scale.spec.luau`).
-- Escrita por el Arquitecto (ADR-004) para verificar REQ-M1-01 con matemática Luau real.

local ScreenScaleMath = require("../../src/Shared/Logic/ScreenScaleMath")

local function assertApprox(actual: number, expected: number, tolerance: number, label: string): ()
	local diff = math.abs(actual - expected)
	assert(
		actual == actual and diff <= tolerance,
		string.format("%s: esperado %.4f (+/- %.4f), obtenido %s", label, expected, tolerance, tostring(actual))
	)
end

-- 1. Base 1920x1080 en PC -> escala exactamente 1.0
assertApprox(ScreenScaleMath.computeScale(1920, 1080, false), 1.0, 1e-4, "PC 1080p base")

-- 2. 4K (3840x2160) -> acotado al máximo 1.35
assertApprox(ScreenScaleMath.computeScale(3840, 2160, false), 1.35, 1e-4, "4K clamp max")

-- 3. Ultrawide 21:9 (2560x1080) -> usa min(2560/1920, 1080/1080) = 1.0 sin estirar
assertApprox(ScreenScaleMath.computeScale(2560, 1080, false), 1.0, 1e-4, "Ultrawide 21:9")

-- 4. Móvil compacto (360x800, táctil) -> acotado >= 0.55 y target táctil >= 48px
local mobileScale = ScreenScaleMath.computeScale(360, 800, true)
assert(mobileScale >= 0.55 and mobileScale <= 1.35, "Móvil escala fuera de [0.55, 1.35]")
local touchSlotPx = ScreenScaleMath.computeTouchSlotPixels(360, 800, 64, true)
assert(touchSlotPx >= 48, string.format("Móvil target táctil debe ser >= 48px, obtenido %.2f", touchSlotPx))

-- 5. Entradas inválidas (0, negativos, NaN, math.huge) -> fallback seguro 1.0 finito
assertApprox(ScreenScaleMath.computeScale(0, 0, false), 1.0, 1e-4, "Viewport cero")
assertApprox(ScreenScaleMath.computeScale(-100, 1080, false), 1.0, 1e-4, "Viewport negativo")
assertApprox(ScreenScaleMath.computeScale(0 / 0, 1080, false), 1.0, 1e-4, "Viewport NaN")
assertApprox(ScreenScaleMath.computeScale(math.huge, 1080, false), 1.0, 1e-4, "Viewport huge")

print("[PASS] m1_scale.spec.luau: 8/8 aserciones REQ-M1-01 OK")
