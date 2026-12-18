--!strict
-- Pure scaling math for Lune and Studio. Comentarios: español; identificadores: inglés.
local ScreenScaleMath = {}

local BASE_WIDTH = 1920
local BASE_HEIGHT = 1080
local MIN_SCALE = 0.55
local MAX_SCALE = 1.35
local MIN_TOUCH_PX = 48

local function isFinite(value: number): boolean
	return value == value and math.abs(value) < math.huge
end

function ScreenScaleMath.computeScale(viewportWidth: number, viewportHeight: number, isTouch: boolean): number
	if not isFinite(viewportWidth) or not isFinite(viewportHeight) then
		return 1
	end
	if viewportWidth <= 0 or viewportHeight <= 0 then
		return 1
	end
	local scale = math.min(viewportWidth / BASE_WIDTH, viewportHeight / BASE_HEIGHT)
	scale = math.clamp(scale, MIN_SCALE, MAX_SCALE)
	if isTouch and scale < MIN_SCALE then
		scale = MIN_SCALE
	end
	return scale
end

function ScreenScaleMath.computeTouchSlotPixels(
	viewportWidth: number,
	viewportHeight: number,
	basePixels: number,
	isTouch: boolean
): number
	if not isFinite(basePixels) or basePixels <= 0 then
		return MIN_TOUCH_PX
	end
	local scale = ScreenScaleMath.computeScale(viewportWidth, viewportHeight, isTouch)
	local pixels = basePixels * scale
	if isTouch and pixels < MIN_TOUCH_PX then
		return MIN_TOUCH_PX
	end
	return pixels
end

return table.freeze(ScreenScaleMath)
