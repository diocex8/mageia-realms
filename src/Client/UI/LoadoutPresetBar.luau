--!strict
-- Barra compacta Mix-and-Match (slots S1..S5) y 3 Build Presets (P1/P2/P3 + SAVE) dentro de GrimoireModal.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local ModalKit = require(ReplicatedStorage.Shared.UI.ModalKit)

local LoadoutPresetBar = {}

export type Callbacks = {
	OnEquipSlot: (number) -> (),
	OnLoadPreset: (number) -> (),
	OnSavePreset: (number) -> (),
	Cleanups: { () -> () },
}

local presetStrokes: { [number]: UIStroke } = {}
local slotCaptions: { [number]: TextLabel } = {}
local activePreset = 1
local currentLoadout: { string } = { "Fire_1", "Fire_2", "Fire_3", "Fire_4", "Fire_5" }

local function shortSpellTag(spellId: string): string
	local elem = string.match(spellId, "^([A-Za-z]+)_")
	if not elem then
		return "??"
	end
	return string.upper(string.sub(elem, 1, 2))
end

local function refreshPresets(): ()
	for index, stroke in presetStrokes do
		if index == activePreset then
			stroke.Color, stroke.Thickness = UITheme.RunicCrystal, 2.0
		else
			stroke.Color, stroke.Thickness = UITheme.DivineGoldDark, 1.2
		end
	end
end

local function refreshSlots(): ()
	for index = 1, 5 do
		local cap = slotCaptions[index]
		if cap then
			local tag = shortSpellTag(currentLoadout[index] or "Fire_1")
			cap.Text = string.format("S%d:%s", index, tag)
		end
	end
end

local function addPresetButton(row: Frame, index: number, callbacks: Callbacks): ()
	local btn = ModalKit.addButton(row, {
		text = "P" .. tostring(index),
		x = (index - 1) * 0.24,
		y = 0,
		width = 0.22,
		height = 1,
		accent = UITheme.DivineGoldDark,
		onClick = function()
			activePreset = index
			refreshPresets()
			callbacks.OnLoadPreset(index)
		end,
	}, callbacks.Cleanups)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		presetStrokes[index] = stroke
	end
	local cap = btn:FindFirstChild("Caption")
	if cap and cap:IsA("TextLabel") then
		cap.TextColor3 = UITheme.SheenLight
	end
end

local function buildPresetRow(parent: Frame, callbacks: Callbacks): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "PresetRow", 1
	row.Position, row.Size, row.Parent = UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.45), parent
	for index = 1, 3 do
		addPresetButton(row, index, callbacks)
	end
	ModalKit.addButton(row, {
		text = "SAVE",
		x = 0.72,
		y = 0,
		width = 0.28,
		height = 1,
		accent = UITheme.RunicCrystal,
		onClick = function()
			callbacks.OnSavePreset(activePreset)
		end,
	}, callbacks.Cleanups)
end

local function buildSlotRow(parent: Frame, callbacks: Callbacks): ()
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = "MixSlotRow", 1
	row.Position, row.Size, row.Parent = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46), parent
	for index = 1, 5 do
		local btn = ModalKit.addButton(row, {
			text = "S" .. tostring(index),
			x = (index - 1) * 0.204,
			y = 0,
			width = 0.184,
			height = 1,
			accent = UITheme.StrokeNeutral,
			onClick = function()
				callbacks.OnEquipSlot(index)
			end,
		}, callbacks.Cleanups)
		local cap = btn:FindFirstChild("Caption")
		if cap and cap:IsA("TextLabel") then
			cap.TextColor3 = UITheme.SheenLight
			slotCaptions[index] = cap
		end
	end
end

function LoadoutPresetBar.makeDefaultCallbacks(getElement: () -> string, cleanups: { () -> () }): Callbacks
	return {
		OnEquipSlot = function(slot: number)
			local id = getElement() .. "_" .. tostring(slot)
			ModalKit.fireRemote("SelectElementRequest", { action = "EquipSlot", slotIndex = slot, spellId = id })
		end,
		OnLoadPreset = function(idx: number)
			ModalKit.fireRemote("SelectElementRequest", { action = "LoadPreset", presetIndex = idx })
		end,
		OnSavePreset = function(idx: number)
			ModalKit.fireRemote("SelectElementRequest", { action = "SavePreset", presetIndex = idx })
		end,
		Cleanups = cleanups,
	}
end

function LoadoutPresetBar.mount(parent: Frame, callbacks: Callbacks): Frame
	LoadoutPresetBar.destroy()
	local bar = Instance.new("Frame")
	bar.Name, bar.BackgroundTransparency = "LoadoutPresetBar", 1
	bar.Position, bar.Size, bar.Parent = UDim2.fromScale(0.01, 0.625), UDim2.fromScale(0.98, 0.195), parent
	buildPresetRow(bar, callbacks)
	buildSlotRow(bar, callbacks)
	refreshPresets()
	refreshSlots()
	bar.Destroying:Once(LoadoutPresetBar.destroy)
	return bar
end

function LoadoutPresetBar.setActivePreset(index: number): ()
	if typeof(index) == "number" and index >= 1 and index <= 3 then
		activePreset = math.floor(index)
		refreshPresets()
	end
end

function LoadoutPresetBar.setLoadout(spells: { string }): ()
	if typeof(spells) ~= "table" then
		return
	end
	for index = 1, 5 do
		if typeof(spells[index]) == "string" then
			currentLoadout[index] = spells[index]
		end
	end
	refreshSlots()
end

function LoadoutPresetBar.destroy(): ()
	table.clear(presetStrokes)
	table.clear(slotCaptions)
end

return table.freeze(LoadoutPresetBar)
