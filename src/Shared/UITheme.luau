--!strict
-- Design System central: único lugar permitido para colores y tipografías.
-- Paleta limpia Obsidiana + Oro Celestial (docs/ART_DIRECTION.md §5).
local UITheme = {}

UITheme.BackgroundDeep = Color3.fromRGB(13, 16, 23)
UITheme.SurfacePanel = Color3.fromRGB(22, 27, 38)
UITheme.SurfaceElevated = Color3.fromRGB(34, 40, 54)
UITheme.DivineGold = Color3.fromRGB(216, 178, 92)
UITheme.RunicCrystal = Color3.fromRGB(126, 232, 250)
UITheme.TextPrimary = Color3.fromRGB(244, 241, 232)
UITheme.TextMuted = Color3.fromRGB(155, 165, 184)

local FONT_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
UITheme.FontDisplay = Font.new(FONT_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
UITheme.FontBody = Font.new(FONT_FAMILY, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
UITheme.FontLabel = Font.new(FONT_FAMILY, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
UITheme.FontSizeDisplay = 28
UITheme.FontSizeBody = 18
UITheme.FontSizeLabel = 14

UITheme.CornerRadius = 0.012
UITheme.StrokeThickness = 1.5

UITheme.HealthFill = Color3.fromRGB(214, 72, 84)
UITheme.ManaFill = Color3.fromRGB(92, 152, 240)
UITheme.GhostFill = Color3.fromRGB(244, 241, 232)

UITheme.Elements = {
	Fire = {
		Primary = Color3.fromRGB(255, 87, 34),
		SecondaryGlow = Color3.fromRGB(255, 183, 77),
		DarkShade = Color3.fromRGB(96, 28, 16),
	},
	Lightning = {
		Primary = Color3.fromRGB(124, 77, 255),
		SecondaryGlow = Color3.fromRGB(92, 225, 230),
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
