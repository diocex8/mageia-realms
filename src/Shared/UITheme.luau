--!strict
-- Design System central: único lugar permitido para colores y tipografías.
local UITheme = {}

UITheme.BackgroundDeep = Color3.fromRGB(12, 14, 20)
UITheme.SurfacePanel = Color3.fromRGB(22, 27, 38)
UITheme.SurfaceElevated = Color3.fromRGB(34, 40, 54)
UITheme.TextPrimary = Color3.fromRGB(238, 242, 250)
UITheme.TextMuted = Color3.fromRGB(150, 160, 180)

-- Tres pesos reales con la misma familia BuilderSans (REQ-M1-09).
local FONT_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
UITheme.FontDisplay = Font.new(FONT_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
UITheme.FontBody = Font.new(FONT_FAMILY, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
UITheme.FontLabel = Font.new(FONT_FAMILY, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
UITheme.FontSizeDisplay = 28
UITheme.FontSizeBody = 18
UITheme.FontSizeLabel = 14

UITheme.CornerRadius = 0.012
UITheme.StrokeThickness = 2

-- Tokens semánticos de barras (REQ-M1-09).
UITheme.HealthFill = Color3.fromRGB(214, 72, 84)
UITheme.ManaFill = Color3.fromRGB(92, 152, 240)
UITheme.GhostFill = Color3.fromRGB(242, 238, 228)

UITheme.Elements = {
	Fire = {
		Primary = Color3.fromRGB(240, 96, 48),
		SecondaryGlow = Color3.fromRGB(255, 184, 92),
		DarkShade = Color3.fromRGB(96, 28, 16),
	},
	Lightning = {
		Primary = Color3.fromRGB(126, 168, 255),
		SecondaryGlow = Color3.fromRGB(226, 238, 255),
		DarkShade = Color3.fromRGB(30, 48, 110),
	},
}

function UITheme.getElementPalette(element: string)
	return UITheme.Elements[element] or UITheme.Elements.Fire
end

function UITheme.getStatusColor(status: string): Color3
	if status == "Burn" then
		return UITheme.Elements.Fire.Primary
	elseif status == "Stun" then
		return UITheme.Elements.Lightning.SecondaryGlow
	end
	return UITheme.TextMuted
end

table.freeze(UITheme.Elements)
return table.freeze(UITheme)
