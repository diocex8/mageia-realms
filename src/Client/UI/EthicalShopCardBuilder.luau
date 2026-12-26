--!strict
-- Constructor de tarjetas Magitec para la Tienda Ética (ARCANE SHOP, 0% P2W, iconos de atlas).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EthicalShopCatalog = require(ReplicatedStorage.Shared.EthicalShopCatalog)
local UITheme, UIAnimator = require(ReplicatedStorage.Shared.UITheme), require(ReplicatedStorage.Shared.UIAnimator)
local MagitecKit, ModalKit =
	require(ReplicatedStorage.Shared.UI.MagitecKit), require(ReplicatedStorage.Shared.UI.ModalKit)
local SpriteAtlasCatalog = require(ReplicatedStorage.Shared.UI.SpriteAtlasCatalog)

local EthicalShopCardBuilder = {}
export type CardActions = {
	Owned: { [string]: boolean },
	EquippedAura: string,
	OnAction: (EthicalShopCatalog.ShopItem) -> (),
	Cleanups: { () -> () },
}

local function resolveRarityColor(rarity: string): Color3
	if rarity == "Mythic" then
		return UITheme.DivineGold
	elseif rarity == "Epic" then
		return UITheme.Elements.Lightning.Primary
	elseif rarity == "Rare" then
		return UITheme.RunicCrystal
	end
	return UITheme.StrokeNeutral
end
local function resolveIconSpec(item: EthicalShopCatalog.ShopItem): SpriteAtlasCatalog.SpriteSpec?
	if item.IconKind == "Emblem" then
		return SpriteAtlasCatalog.emblem(item.IconKey)
	elseif item.IconKind == "Branch" then
		return SpriteAtlasCatalog.branch(item.IconKey)
	elseif item.IconKind == "Currency" then
		return SpriteAtlasCatalog.economy(item.IconKey)
	end
	return SpriteAtlasCatalog.rarity(item.IconKey)
end
local function resolveActionState(
	item: EthicalShopCatalog.ShopItem,
	owned: { [string]: boolean },
	equipped: string
): (string, Color3)
	if owned[item.Id] == true then
		return equipped == item.Id and "EQUIPPED" or "EQUIP",
			equipped == item.Id and UITheme.ShopEmerald or UITheme.RunicCrystal
	end
	if item.Currency == "Essences" then
		return string.format("BUY · %d ESS", item.Price), UITheme.DivineGold
	end
	local prefix = item.GamePassId <= 0 and "PREVIEW" or "BUY"
	return string.format("%s · %d R$", prefix, item.Price), UITheme.ShopEmerald
end
local function makeCardText(card: Frame, item: EthicalShopCatalog.ShopItem, rarityColor: Color3): ()
	local nameLbl = ModalKit.makeLabel(card, "ItemName", 13)
	nameLbl.Position, nameLbl.Size, nameLbl.FontFace, nameLbl.Text, nameLbl.TextColor3 =
		UDim2.fromScale(0.28, 0.09), UDim2.fromScale(0.44, 0.18), UITheme.FontDisplay, item.Name, UITheme.TextPrimary
	local rarLbl = ModalKit.makeLabel(card, "RarityTag", 9)
	rarLbl.Position, rarLbl.Size, rarLbl.FontFace, rarLbl.TextColor3 =
		UDim2.fromScale(0.28, 0.27), UDim2.fromScale(0.44, 0.12), UITheme.FontLabel, rarityColor
	rarLbl.Text = string.upper(item.Rarity) .. " · " .. string.upper(item.Slot)
	local desc = ModalKit.makeLabel(card, "Desc", 10)
	desc.Position, desc.Size, desc.FontFace, desc.Text =
		UDim2.fromScale(0.05, 0.48), UDim2.fromScale(0.90, 0.22), UITheme.FontBody, item.Description
	desc.TextColor3, desc.TextWrapped = UITheme.TextMuted, true
end
local function makeBadgeAndText(card: Frame, item: EthicalShopCatalog.ShopItem, rarityColor: Color3): ()
	local badge = MagitecKit.createAtlasBadge(card, resolveIconSpec(item), UDim2.fromScale(0.14, 0.34), 0.34)
	local stroke = badge:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = rarityColor
	end
	local tag = ModalKit.makeLabel(card, "EthicalTag", 8)
	tag.Position, tag.Size = UDim2.fromScale(0.73, 0.08), UDim2.fromScale(0.23, 0.14)
	tag.FontFace, tag.Text, tag.TextColor3, tag.TextXAlignment =
		UITheme.FontDisplay, "0% P2W", UITheme.ShopEmerald, Enum.TextXAlignment.Center
	tag.BackgroundColor3, tag.BackgroundTransparency = UITheme.BackgroundDeep, 0.15
	MagitecKit.applyBevelStroke(tag, UITheme.ShopEmerald, 1.1, nil)
	makeCardText(card, item, rarityColor)
end
function EthicalShopCardBuilder.buildCard(
	grid: Frame,
	index: number,
	item: EthicalShopCatalog.ShopItem,
	actions: CardActions
): Frame
	local col, row, rarityColor = (index - 1) % 2, math.floor((index - 1) / 2), resolveRarityColor(item.Rarity)
	local card = Instance.new("Frame")
	card.Name, card.BorderSizePixel, card.BackgroundColor3 = item.Id .. "Card", 0, UITheme.SheenLight
	card.Position, card.Size, card.Parent = UDim2.fromScale(col * 0.51, row * 0.52), UDim2.fromScale(0.49, 0.48), grid
	ModalKit.styleSurface(card, rarityColor)
	makeBadgeAndText(card, item, rarityColor)
	local btnText, btnAccent = resolveActionState(item, actions.Owned, actions.EquippedAura)
	ModalKit.addButton(card, {
		text = btnText,
		x = 0.05,
		y = 0.72,
		width = 0.90,
		height = 0.21,
		accent = btnAccent,
		onClick = function()
			actions.OnAction(item)
		end,
	}, actions.Cleanups)
	return card
end
function EthicalShopCardBuilder.bindTab(btn: TextButton, accent: Color3, onClick: () -> ()): () -> ()
	return UIAnimator.bindInteractiveButton(btn, accent, onClick)
end

return table.freeze(EthicalShopCardBuilder)
