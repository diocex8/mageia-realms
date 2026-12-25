--!strict
-- Vista raíz del HUD Compuesto 3 Partes: ElementMedallion + 2 barras apiladas simétricas (Health 100% / Mana 100%) + 5 ranuras.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local ResourceBar = require(script.Parent.ResourceBar)
local HotbarSlot = require(script.Parent.HotbarSlot)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local HUDView = {}

export type HUDViewHandle = {
	Root: CanvasGroup,
	Element: string,
	Medallion: Frame,
	Health: CanvasGroup,
	Mana: CanvasGroup,
	Slots: { [number]: CanvasGroup },
	SlotSpells: { [number]: string },
}

local function spellIdFor(element: string, slot: number): string
	for spellId, def in SpellDefinitions do
		if def.Element == element and def.Slot == slot then
			return spellId
		end
	end
	return "Fire_1"
end

local function createVitalsRow(
	parent: GuiObject,
	elementId: string
): { Medallion: Frame, Health: CanvasGroup, Mana: CanvasGroup }
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.ClipsDescendants = "BarsContainer", 1, false
	row.LayoutOrder, row.Size, row.Parent = 1, UDim2.fromScale(1, 0.48), parent
	local medallion = MagitecKit.createMedallionFrame(row, elementId)
	local stack = Instance.new("Frame")
	stack.Name, stack.BackgroundTransparency, stack.ClipsDescendants = "BarsStack", 1, false
	stack.AnchorPoint, stack.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	stack.Size, stack.Parent = UDim2.fromScale(0.66, 1), row
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.04, 0)
	layout.Parent = stack
	local health = ResourceBar.new(stack, "Health", UITheme.HealthFill)
	health.LayoutOrder = 1
	local mana = ResourceBar.new(stack, "Mana", UITheme.ManaFill)
	mana.LayoutOrder = 2
	return { Medallion = medallion, Health = health, Mana = mana }
end

local function createHotbar(
	parent: GuiObject,
	element: string,
	slots: { [number]: CanvasGroup },
	slotSpells: { [number]: string }
): ()
	local holder = Instance.new("CanvasGroup")
	holder.Name = "Hotbar"
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = 2
	holder.Size = UDim2.fromScale(1, 0.46)
	holder.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0.02, 0)
	layout.Parent = holder
	for index = 1, 5 do
		local id = spellIdFor(element, index)
		local slot = HotbarSlot.new(holder, index, id)
		slot.LayoutOrder = index
		slots[index] = slot
		slotSpells[index] = id
	end
end

local function createRoot(screenGui: ScreenGui): CanvasGroup
	local root = Instance.new("CanvasGroup")
	root.Name = "HudRoot"
	root.BackgroundTransparency = 1
	root.ClipsDescendants = false
	root.Size = UDim2.fromScale(0.46, 0.19)
	root.Position = UDim2.fromScale(0.5, 0.965)
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Parent = screenGui
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize = Vector2.new(640, 178)
	bounds.MaxSize = Vector2.new(760, 202)
	bounds.Parent = root
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0.05, 0)
	layout.Parent = root
	return root
end

function HUDView.mount(screenGui: ScreenGui, elementId: string): HUDViewHandle
	local root = createRoot(screenGui)
	local vitals = createVitalsRow(root, elementId)
	local view: HUDViewHandle = {
		Root = root,
		Element = elementId,
		Medallion = vitals.Medallion,
		Health = vitals.Health,
		Mana = vitals.Mana,
		Slots = {},
		SlotSpells = {},
	}
	createHotbar(root, elementId, view.Slots, view.SlotSpells)
	root.Destroying:Once(function()
		table.clear(view.Slots)
		table.clear(view.SlotSpells)
	end)
	return view
end

function HUDView.setElement(view: HUDViewHandle, elementId: string): ()
	view.Element = elementId
	if view.Medallion then
		MagitecKit.updateMedallionElement(view.Medallion, elementId)
	end
	for index = 1, 5 do
		HUDView.setSlotSpell(view, index, spellIdFor(elementId, index))
	end
end

function HUDView.setVisible(view: HUDViewHandle, visible: boolean): ()
	if view.Root then
		view.Root.Visible = visible
		for index = 1, 5 do
			local slot = view.Slots[index]
			if slot then
				slot.Visible = true
			end
		end
	end
end

function HUDView.setKeyLabel(view: HUDViewHandle, slotIndex: number, text: string): ()
	local slot = view.Slots[slotIndex]
	if slot then
		HotbarSlot.setKeyLabel(slot, text)
	end
end

function HUDView.setSlotSpell(view: HUDViewHandle, slotIndex: number, spellId: string): ()
	local slot = view.Slots[slotIndex]
	if not slot or not SpellDefinitions[spellId] or view.SlotSpells[slotIndex] == spellId then
		return
	end
	view.SlotSpells[slotIndex] = spellId
	HotbarSlot.setCooldown(slot, 0)
	HotbarSlot.setSpell(slot, spellId)
	HotbarSlot.ready(slot)
end

function HUDView.setLoadout(view: HUDViewHandle, spells: { string }): ()
	if typeof(spells[1]) == "string" then
		local firstDef = SpellDefinitions[spells[1]]
		if firstDef and view.Medallion then
			MagitecKit.updateMedallionElement(view.Medallion, firstDef.Element)
		end
	end
	for index = 1, 5 do
		local spellId = spells[index]
		if typeof(spellId) == "string" then
			HUDView.setSlotSpell(view, index, spellId)
		end
	end
end

function HUDView.updateHealth(view: HUDViewHandle, ratio: number, maxAmount: number?): ()
	ResourceBar.update(view.Health, ratio, UITheme.HealthFill, maxAmount)
end

function HUDView.updateMana(view: HUDViewHandle, ratio: number, maxAmount: number?): ()
	ResourceBar.update(view.Mana, ratio, UITheme.ManaFill, maxAmount)
end

function HUDView.updateManaAffordability(view: HUDViewHandle, currentMana: number): ()
	for index = 1, 5 do
		local slot, spellId = view.Slots[index], view.SlotSpells[index]
		local def = spellId and SpellDefinitions[spellId]
		if slot and def then
			HotbarSlot.setAffordable(slot, currentMana >= def.ManaCost)
		end
	end
end

function HUDView.triggerCooldown(view: HUDViewHandle, slotIndex: number, remaining: number, totalDuration: number?): ()
	local slot = view.Slots[slotIndex]
	if slot then
		HotbarSlot.setCooldown(slot, remaining, totalDuration)
	end
end

function HUDView.showInsufficientMana(view: HUDViewHandle, slotIndex: number): ()
	local slot = view.Slots[slotIndex]
	if slot then
		HotbarSlot.reject(slot)
	end
end

function HUDView.destroy(view: HUDViewHandle): ()
	if view.Root then
		view.Root:Destroy()
	end
end

return table.freeze(HUDView)
