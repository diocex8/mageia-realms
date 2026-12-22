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

function ModalHeaderTitle.mount(
	surface: GuiObject,
	wordmarkKey: string,
	fallbackText: string,
	bounds: { UDim2 }
): GuiObject
	local uri = (AssetManifest.Wordmarks :: any)[wordmarkKey]
	if isRealUri(uri) then
		local img = Instance.new("ImageLabel")
		img.Name = "WordmarkTitle"
		img.BackgroundTransparency = 1
		img.ScaleType = Enum.ScaleType.Fit
		img.Image = uri
		img.Position = bounds[1]
		img.Size = bounds[2]
		img.Parent = surface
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
