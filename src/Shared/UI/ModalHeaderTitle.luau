--!strict
-- Encabezado reutilizable para modales: muestra Wordmark PNG real o fallback tipografico UITheme.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local ModalHeaderTitle = {}

local function isRealUri(uri: any): boolean
	return typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0"
end

local function addBackGlow(surface: GuiObject, bounds: { UDim2 }, alpha: number): ()
	local haloUri = AssetManifest.UI.LobbyLogoHalo
	if not isRealUri(haloUri) then
		return
	end
	local glow = Instance.new("ImageLabel")
	glow.Name, glow.BackgroundTransparency, glow.ScaleType = "HeaderBackGlow", 1, Enum.ScaleType.Stretch
	glow.Image, glow.ImageColor3, glow.ImageTransparency = haloUri, UITheme.DivineGold, alpha
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position =
		UDim2.fromScale(bounds[1].X.Scale + bounds[2].X.Scale * 0.5, bounds[1].Y.Scale + bounds[2].Y.Scale * 0.5)
	glow.Size, glow.ZIndex, glow.Parent =
		UDim2.fromScale(bounds[2].X.Scale * 1.18, bounds[2].Y.Scale * 1.45), 1, surface
end

function ModalHeaderTitle.mount(
	surface: GuiObject,
	wordmarkKey: string,
	fallbackText: string,
	bounds: { UDim2 }
): GuiObject
	local uri = (AssetManifest.Wordmarks :: any)[wordmarkKey]
	if isRealUri(uri) then
		addBackGlow(surface, bounds, wordmarkKey == "Grimoire" and 0.80 or 0.56)
		local img = Instance.new("ImageLabel")
		img.Name, img.BackgroundTransparency, img.ScaleType = "WordmarkTitle", 1, Enum.ScaleType.Fit
		img.Image, img.Position, img.Size, img.ZIndex, img.Parent = uri, bounds[1], bounds[2], 2, surface
		return img
	end
	local title = ModalKit.makeLabel(surface, "Title", 20)
	title.Position = bounds[1]
	title.Size = bounds[2]
	title.FontFace = UITheme.FontDisplay
	title.TextColor3 = UITheme.DivineGold
	title.Text = fallbackText
	return title
end

return table.freeze(ModalHeaderTitle)
