--!strict
-- Controlador de Keybinds remapeables (IAS) sin choques con W/A/S/D/Space/Shift/Esc (ADR-005).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)

local KeybindController = {}

local DEFAULTS: { [string]: Enum.KeyCode } = {
	Spell1 = Enum.KeyCode.One,
	Spell2 = Enum.KeyCode.Two,
	Spell3 = Enum.KeyCode.Three,
	Spell4 = Enum.KeyCode.Four,
	Spell5 = Enum.KeyCode.Five,
	ManaStep = Enum.KeyCode.Q,
	Guard = Enum.KeyCode.F,
	Evasive = Enum.KeyCode.R,
	Slide = Enum.KeyCode.C,
	SoftLock = Enum.KeyCode.G,
}

local BLOCKED_KEYS: { [Enum.KeyCode]: boolean } = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.LeftShift] = true,
	[Enum.KeyCode.RightShift] = true,
	[Enum.KeyCode.Escape] = true,
	[Enum.KeyCode.Return] = true,
	[Enum.KeyCode.Slash] = true,
	[Enum.KeyCode.None] = true,
}

local DISPLAY_LABELS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.Zero] = "0",
	[Enum.KeyCode.One] = "1",
	[Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3",
	[Enum.KeyCode.Four] = "4",
	[Enum.KeyCode.Five] = "5",
	[Enum.KeyCode.Six] = "6",
	[Enum.KeyCode.Seven] = "7",
	[Enum.KeyCode.Eight] = "8",
	[Enum.KeyCode.Nine] = "9",
	[Enum.KeyCode.LeftControl] = "CTRL",
	[Enum.KeyCode.LeftAlt] = "ALT",
}

local bindings: { [string]: Enum.KeyCode } = {}
local listeners: { () -> () } = {}

local function initDefaults(): ()
	for action, code in DEFAULTS do
		bindings[action] = code
	end
end

local function notifyAll(): ()
	for _, fn in listeners do
		fn()
	end
end

initDefaults()

function KeybindController.getKey(action: string): Enum.KeyCode
	return bindings[action] or DEFAULTS[action] or Enum.KeyCode.None
end

function KeybindController.getDisplayName(action: string): string
	local code = KeybindController.getKey(action)
	return DISPLAY_LABELS[code] or string.upper(code.Name)
end

function KeybindController.getAll(): { [string]: Enum.KeyCode }
	return table.clone(bindings)
end

function KeybindController.isBlockedKey(keyCode: Enum.KeyCode): boolean
	if typeof(keyCode) ~= "EnumItem" or BLOCKED_KEYS[keyCode] then
		return true
	end
	return not CombatBalanceMath.validateKeybind(keyCode.Name, {})
end

function KeybindController.setKey(action: string, newKey: Enum.KeyCode): (boolean, string?)
	if not DEFAULTS[action] then
		return false, "Unknown action"
	end
	if KeybindController.isBlockedKey(newKey) then
		return false, "Reserved key blocked"
	end
	local previous = bindings[action]
	for otherAction, boundKey in bindings do
		if otherAction ~= action and boundKey == newKey then
			bindings[otherAction] = previous
			break
		end
	end
	bindings[action] = newKey
	notifyAll()
	return true, nil
end

function KeybindController.resetDefaults(): ()
	initDefaults()
	notifyAll()
end

function KeybindController.onChanged(callback: () -> ()): () -> ()
	listeners[#listeners + 1] = callback
	return function()
		local idx = table.find(listeners, callback)
		if idx then
			table.remove(listeners, idx)
		end
	end
end

script.Destroying:Once(function()
	table.clear(listeners)
end)

return table.freeze(KeybindController)
