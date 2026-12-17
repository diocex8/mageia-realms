--!strict
-- Design System central: ÚNICO lugar permitido para colores y tipografías.

local UITheme = {}

UITheme.SurfaceDeep = Color3.fromRGB(12, 14, 20)
UITheme.SurfacePanel = Color3.fromRGB(22, 27, 38)
UITheme.SurfaceElevated = Color3.fromRGB(34, 40, 54)
UITheme.TextPrimary = Color3.fromRGB(238, 242, 250)
UITheme.TextMuted = Color3.fromRGB(150, 160, 180)
UITheme.FontDisplay = Enum.Font.GothamBold
UITheme.FontBody = Enum.Font.Gotham
UITheme.CornerRadius = 0.012
UITheme.StrokeThickness = 2

UITheme.Elements = {
	Fire = {
		Primary = Color3.fromRGB(240, 96, 48),
		Glow = Color3.fromRGB(255, 184, 92),
		DarkShade = Color3.fromRGB(96, 28, 16),
	},
	Lightning = {
		Primary = Color3.fromRGB(126, 168, 255),
		Glow = Color3.fromRGB(226, 238, 255),
		DarkShade = Color3.fromRGB(30, 48, 110),
	},
	Water = {
		Primary = Color3.fromRGB(64, 176, 224),
		Glow = Color3.fromRGB(176, 236, 255),
		DarkShade = Color3.fromRGB(14, 60, 92),
	},
}

function UITheme.getElementPalette(element: string)
	return UITheme.Elements[element] or UITheme.Elements.Fire
end

function UITheme.getStatusColor(status: string): Color3
	if status == "Burn" then
		return UITheme.Elements.Fire.Primary
	elseif status == "Stun" then
		return UITheme.Elements.Lightning.Glow
	end
	return UITheme.TextMuted
end

return UITheme
