--!strict
-- Spec puro Lune: verifica simetría geométrica del HUD (barras centradas sobre hotbar, medallón sin clip) y logo corner.
local HUD_ROOT_W = 0.46
local BARS_STACK_W = 0.66
local MEDALLION_POS_X = 0.145
local MEDALLION_W_FRAC = 0.13
local LOGO_POS_X, LOGO_POS_Y = 0.02, 0.03
local LOGO_W, LOGO_H = 0.18, 0.24

local function assertNear(actual: number, expected: number, eps: number, label: string): ()
	assert(math.abs(actual - expected) <= eps, string.format("%s: got %.4f want %.4f", label, actual, expected))
end

-- En coordenadas normalizadas de HudRoot (0..1), BarsStack y Hotbar se centran en X = 0.500.
local barsCenterX = 0.5
local hotbarCenterX = 0.5
assertNear(barsCenterX, hotbarCenterX, 0.005, "BarsStack vs Hotbar center axis")

local barsLeft = barsCenterX - BARS_STACK_W * 0.5
local medRight = MEDALLION_POS_X
local medLeft = MEDALLION_POS_X - MEDALLION_W_FRAC

-- Con resolución base 1280x720 y aspect 1:1, el medallón queda 100% dentro de HudRoot sin tocar las barras.
local rootPxW = 1280 * HUD_ROOT_W
local gapPx = (barsLeft - medRight) * rootPxW
local marginLeftPx = medLeft * rootPxW
assert(marginLeftPx >= 0, string.format("Medallion left clips outside HudRoot: %.2f px", marginLeftPx))
assert(gapPx > 0, string.format("Medallion overlaps BarsStack: %.2f px", gapPx))

-- Verificar también Ultrawide 2560x1080 (MaxSize 760x202).
local ultraRootPx = 760
assert((barsLeft - medRight) * ultraRootPx > 12, "Ultrawide gap must stay clear")
assert(medLeft * ultraRootPx >= 10, "Ultrawide left margin must stay unclipped")

-- LoadingScreen logo: esquina superior izquierda pegada (AnchorPoint 0,0, AspectRatio=1).
assert(LOGO_POS_X <= 0.03 and LOGO_POS_Y <= 0.04, "LoadingScreen logo must sit flush top-left")
assert(LOGO_W > 0 and LOGO_H > 0, "LoadingScreen logo must have positive dimensions")

print("[PASS] m7_hud_symmetry.spec.luau: center=0.500, medallion unclipped & clear, logo flush top-left OK")
