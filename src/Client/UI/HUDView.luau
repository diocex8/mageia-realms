--!strict
-- Vista raíz del HUD: 2 barras líquidas + 5 ranuras apiladas sin doble escalado ni superposición.
local ResourceBar = require(script.Parent.ResourceBar)
local HotbarSlot = require(script.Parent.HotbarSlot)
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local SpellDefinitions = require(game.ReplicatedStorage.Shared.SpellDefinitions)

local HUDView = {}

export type HUDViewHandle = {
	Root: CanvasGroup,
	Element: string,
	Health: CanvasGroup,
	Mana: CanvasGroup,
	Slots: { [number]: CanvasGroup },
}

local function spellIdFor(element: string, slot: number): string
	for spellId, def in SpellDefinitions do
		if def.Element == element and def.Slot == slot then
			return spellId
		end
	end
	return "Fire_1"
end

local function createBars(parent: GuiObject): { Health: CanvasGroup, Mana: CanvasGroup }
	local container = Instance.new("CanvasGroup")
	container.Name = "BarsContainer"
	container.BackgroundTransparency = 1
	container.LayoutOrder = 1
	container.Size = UDim2.fromScale(1, 0.24)
	container.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.03, 0)
	layout.Parent = container
	local health = ResourceBar.new(container, "Health", UITheme.HealthFill)
	local mana = ResourceBar.new(container, "Mana", UITheme.ManaFill)
	return { Health = health, Mana = mana }
end

local function createHotbar(parent: GuiObject, element: string, slots: { [number]: CanvasGroup }): ()
	local holder = Instance.new("CanvasGroup")
	holder.Name = "Hotbar"
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = 2
	holder.Size = UDim2.fromScale(1, 0.68)
	holder.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0.02, 0)
	layout.Parent = holder
	for index = 1, 5 do
		local slot = HotbarSlot.new(holder, index, spellIdFor(element, index))
		slot.LayoutOrder = index
		slots[index] = slot
	end
end

local function createRoot(screenGui: ScreenGui): CanvasGroup
	local root = Instance.new("CanvasGroup")
	root.Name = "HudRoot"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(0.36, 0.15)
	root.Position = UDim2.fromScale(0.5, 0.97)
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Parent = screenGui
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize = Vector2.new(520, 148)
	bounds.MaxSize = Vector2.new(600, 162)
	bounds.Parent = root
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0.08, 0)
	layout.Parent = root
	return root
end

function HUDView.mount(screenGui: ScreenGui, elementId: string): HUDViewHandle
	local root = createRoot(screenGui)
	local bars = createBars(root)
	local view: HUDViewHandle = {
		Root = root,
		Element = elementId,
		Health = bars.Health,
		Mana = bars.Mana,
		Slots = {},
	}
	createHotbar(root, elementId, view.Slots)
	root.Destroying:Once(function()
		table.clear(view.Slots)
	end)
	return view
end

function HUDView.setElement(view: HUDViewHandle, elementId: string): ()
	view.Element = elementId
	for index, slot in view.Slots do
		HotbarSlot.setCooldown(slot, 0)
		HotbarSlot.setSpell(slot, spellIdFor(elementId, index))
		HotbarSlot.ready(slot)
	end
end

function HUDView.updateHealth(view: HUDViewHandle, ratio: number): ()
	ResourceBar.update(view.Health, ratio, UITheme.HealthFill)
end

function HUDView.updateMana(view: HUDViewHandle, ratio: number): ()
	ResourceBar.update(view.Mana, ratio, UITheme.ManaFill)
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
