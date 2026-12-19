--!strict
-- Utilidades cliente de estado vivo, resolución de slot y sincronización de barra/cooldowns en el HUD.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)
local UIAnimator = require(ReplicatedStorage.Shared.UIAnimator)
local HUDView = require(script.Parent.UI.HUDView)

local CombatHudSync = {}

function CombatHudSync.isLocalAlive(): boolean
	local player = Players.LocalPlayer
	local hum = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0 and hum:GetState() ~= Enum.HumanoidStateType.Dead
end

function CombatHudSync.getSpellIdForSlot(hudHandle: any, slotIndex: number): string?
	local element: string = (hudHandle and typeof(hudHandle.Element) == "string") and hudHandle.Element or "Fire"
	for spellId, def in SpellDefinitions do
		if def.Element == element and def.Slot == slotIndex then
			return spellId
		end
	end
	return nil
end

function CombatHudSync.rejectSlot(hudHandle: any, slotIndex: number): ()
	if not hudHandle then
		return
	end
	HUDView.showInsufficientMana(hudHandle, slotIndex)
	local slot = hudHandle.Slots and hudHandle.Slots[slotIndex]
	if slot then
		UIAnimator.shakeRejected(slot)
	end
end

function CombatHudSync.updateMana(hudHandle: any, ratio: number): ()
	if hudHandle then
		HUDView.updateMana(hudHandle, ratio)
	end
end

function CombatHudSync.syncCooldowns(hudHandle: any, cooldownEnds: { [string]: number }, resetAll: boolean): ()
	if not hudHandle then
		return
	end
	local now = os.clock()
	for slotIndex = 1, 5 do
		local spellId = CombatHudSync.getSpellIdForSlot(hudHandle, slotIndex)
		local remaining = (spellId and cooldownEnds[spellId] or 0) - now
		if remaining > 0 then
			HUDView.triggerCooldown(hudHandle, slotIndex, remaining)
		elseif resetAll then
			HUDView.triggerCooldown(hudHandle, slotIndex, 0)
		end
	end
end

return table.freeze(CombatHudSync)
