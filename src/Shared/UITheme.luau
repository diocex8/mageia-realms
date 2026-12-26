--!strict
-- Design System central: único lugar permitido para colores y tipografías.
-- Paleta limpia Obsidiana + Oro Celestial (docs/ART_DIRECTION.md §5).
local UITheme = {}

UITheme.BackgroundDeep = Color3.fromRGB(11, 14, 21)
UITheme.SurfacePanel = Color3.fromRGB(20, 25, 36)
UITheme.SurfaceElevated = Color3.fromRGB(32, 39, 56)
UITheme.ShadowTint = Color3.fromRGB(4, 6, 10)
UITheme.DivineGold = Color3.fromRGB(224, 186, 102)
UITheme.DivineGoldDark = Color3.fromRGB(132, 102, 48)
UITheme.RunicCrystal = Color3.fromRGB(126, 232, 250)
UITheme.StrokeNeutral = Color3.fromRGB(64, 74, 98)
UITheme.SheenLight = Color3.fromRGB(255, 252, 244)
UITheme.TextPrimary = Color3.fromRGB(244, 241, 232)
UITheme.TextMuted = Color3.fromRGB(155, 165, 184)

local DISPLAY_FONT_FAMILY = "rbxasset://fonts/families/Fondamento.json"
local BODY_FONT_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
UITheme.FontDisplay = Font.new(DISPLAY_FONT_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
UITheme.FontBody = Font.new(BODY_FONT_FAMILY, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
UITheme.FontLabel = Font.new(BODY_FONT_FAMILY, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
UITheme.FontSizeDisplay = 28
UITheme.FontSizeBody = 18
UITheme.FontSizeLabel = 14

UITheme.CornerRadius = 0.16
UITheme.SlotCornerRadius = 0.14
UITheme.BadgeCornerRadius = 0.24
UITheme.ModalCornerRadius = 4 -- Error #17: bisel sobrio en píxeles (cero píldoras ovaladas).
UITheme.StrokeThickness = 1.6

UITheme.HealthFill = Color3.fromRGB(214, 68, 82)
UITheme.HealthGlow = Color3.fromRGB(246, 128, 132)
UITheme.ManaFill = Color3.fromRGB(64, 148, 236)
UITheme.ManaGlow = Color3.fromRGB(126, 232, 250)
UITheme.GhostFill = Color3.fromRGB(244, 241, 232)
UITheme.ParchmentDark = Color3.fromRGB(28, 24, 20)
UITheme.ParchmentMid = Color3.fromRGB(42, 35, 28)
UITheme.LeatherCover = Color3.fromRGB(22, 16, 18)
UITheme.FiligreeGold = Color3.fromRGB(238, 198, 112)
UITheme.WaxSealCrimson = Color3.fromRGB(168, 42, 48)
UITheme.ShopEmerald = Color3.fromRGB(56, 204, 146)
UITheme.ShopEmeraldDark = Color3.fromRGB(20, 68, 52)
UITheme.InkDark = Color3.fromRGB(36, 22, 14)
UITheme.InkMuted = Color3.fromRGB(92, 66, 44)
UITheme.InkRule = Color3.fromRGB(142, 108, 68)
UITheme.InkGold = Color3.fromRGB(158, 104, 24)
UITheme.ParchmentWarm = Color3.fromRGB(238, 224, 194)
UITheme.ParchmentShade = Color3.fromRGB(214, 192, 152)

UITheme.Elements = {
	Fire = {
		Primary = Color3.fromRGB(255, 87, 34),
		SecondaryGlow = Color3.fromRGB(255, 183, 77),
		DarkShade = Color3.fromRGB(78, 26, 18),
	},
	Lightning = {
		Primary = Color3.fromRGB(124, 77, 255),
		SecondaryGlow = Color3.fromRGB(92, 225, 230),
		DarkShade = Color3.fromRGB(28, 36, 86),
	},
	Water = {
		Primary = Color3.fromRGB(64, 148, 236),
		SecondaryGlow = Color3.fromRGB(126, 232, 250),
		DarkShade = Color3.fromRGB(18, 44, 86),
	},
	Wind = {
		Primary = Color3.fromRGB(150, 220, 190),
		SecondaryGlow = Color3.fromRGB(220, 250, 235),
		DarkShade = Color3.fromRGB(28, 70, 58),
	},
	Ice = {
		Primary = Color3.fromRGB(150, 210, 255),
		SecondaryGlow = Color3.fromRGB(225, 245, 255),
		DarkShade = Color3.fromRGB(30, 60, 95),
	},
	Mist = {
		Primary = Color3.fromRGB(180, 195, 215),
		SecondaryGlow = Color3.fromRGB(235, 240, 250),
		DarkShade = Color3.fromRGB(50, 60, 78),
	},
	Storm = {
		Primary = Color3.fromRGB(190, 150, 255),
		SecondaryGlow = Color3.fromRGB(235, 220, 255),
		DarkShade = Color3.fromRGB(55, 35, 95),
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
