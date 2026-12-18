--!strict
-- Vista raíz del HUD: 2 barras + 5 ranuras, 100% por código y tokens.
local ResourceBar = require(script.Parent.ResourceBar)
local HotbarSlot = require(script.Parent.HotbarSlot)
local UITheme = require(game.ReplicatedStorage.Shared.UITheme)
local SpellDefinitions = require(game.ReplicatedStorage.Shared.SpellDefinitions)

local HUDView = {}

local function spellIdFor(element: string, slot: number): string
	for spellId, def in SpellDefinitions do
		if def.Element == element and def.Slot == slot then
			return spellId
		end
	end
	return "Fire_1"
end

local function createBars(parent: GuiObject): { Health: CanvasGroup, Mana: CanvasGroup }
	local health = ResourceBar.new(parent, "Health", UITheme.HealthFill)
	health.Position = UDim2.fromScale(0.5, 0.96)
	local mana = ResourceBar.new(parent, "Mana", UITheme.ManaFill)
	mana.Position = UDim2.fromScale(0.5, 0.84)
	return { Health = health, Mana = mana }
end

local function createHotbar(parent: GuiObject, element: string, slots: { CanvasGroup }): ()
	local holder = Instance.new("CanvasGroup")
	holder.Name = "Hotbar"
	holder.Size = UDim2.fromScale(0.98, 0.7)
	holder.Position = UDim2.fromScale(0.01, 0.06)
	holder.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0.01, 0)
	layout.Parent = holder
	for index = 1, 5 do
		local slot = HotbarSlot.new(holder, index, spellIdFor(element, index))
		slots[index] = slot
	end
end

function HUDView.mount(screenGui: ScreenGui, elementId: string): table
	local root = Instance.new("CanvasGroup")
	root.Name = "HudRoot"
	root.Size = UDim2.fromScale(0.7, 0.3)
	root.Position = UDim2.fromScale(0.5, 1)
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Parent = screenGui

	local view = {
		Root = root,
		Element = elementId,
		Slots = {},
	}
	local bars = createBars(root)
	view.Health = bars.Health
	view.Mana = bars.Mana
	createHotbar(root, elementId, view.Slots)
	root.Destroying:Once(function()
		view.Root = nil
	end)
	return view
end

function HUDView.setElement(view: table, elementId: string): ()
	view.Element = elementId
	for _, slot in view.Slots do
		HotbarSlot.ready(slot)
	end
end

function HUDView.updateHealth(view: table, ratio: number): ()
	ResourceBar.update(view.Health, ratio, UITheme.HealthFill)
end

function HUDView.updateMana(view: table, ratio: number): ()
	ResourceBar.update(view.Mana, ratio, UITheme.ManaFill)
end

function HUDView.triggerCooldown(view: table, slotIndex: number, remaining: number): ()
	local slot = view.Slots[slotIndex]
	if slot then
		HotbarSlot.setCooldown(slot, remaining)
	end
end

function HUDView.showInsufficientMana(view: table, slotIndex: number): ()
	local slot = view.Slots[slotIndex]
	if slot then
		HotbarSlot.reject(slot)
	end
end

function HUDView.destroy(view: table): ()
	if view.Root then
		view.Root:Destroy()
	end
end

return table.freeze(HUDView)
