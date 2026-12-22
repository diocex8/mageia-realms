--!strict
-- Utilidades cliente de estado vivo, expiración local de estados, resolución de slot y cooldowns en HUD.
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

function CombatHudSync.resolveStatusExpiries(rawStatuses: any): { [string]: number }
	local expiries: { [string]: number } = {}
	if typeof(rawStatuses) ~= "table" then
		return expiries
	end
	local now = os.clock()
	for kind, value in rawStatuses do
		if typeof(kind) == "string" then
			if typeof(value) == "number" and value == value and value > 0 then
				expiries[kind] = now + math.clamp(value, 0.05, 30)
			elseif value == true then
				expiries[kind] = now + 2.0
			end
		end
	end
	return expiries
end

function CombatHudSync.hasActiveStatus(expiries: { [string]: number }, kind: string): boolean
	local untilAt = expiries[kind]
	return untilAt ~= nil and os.clock() < untilAt
end

function CombatHudSync.getMaxStatusRemaining(expiries: { [string]: number }): number
	local now, maxRem = os.clock(), 0
	for _, untilAt in expiries do
		local rem = untilAt - now
		if rem > maxRem then
			maxRem = rem
		end
	end
	return maxRem
end

function CombatHudSync.getSpellIdForSlot(hudHandle: any, slotIndex: number): string?
	if
		hudHandle
		and typeof(hudHandle.SlotSpells) == "table"
		and typeof(hudHandle.SlotSpells[slotIndex]) == "string"
	then
		return hudHandle.SlotSpells[slotIndex]
	end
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

function CombatHudSync.updateMana(hudHandle: any, ratio: number, maxMana: number?): ()
	if hudHandle then
		HUDView.updateMana(hudHandle, ratio, maxMana)
		local pool = (typeof(maxMana) == "number" and maxMana > 0) and maxMana or 100
		HUDView.updateManaAffordability(hudHandle, math.clamp(ratio, 0, 1) * pool)
	end
end

type TrackedCooldown = { spellId: string, endAt: number }
local trackedByHud = setmetatable({}, { __mode = "k" })

function CombatHudSync.resolveCooldowns(rawEnds: { [string]: number }, serverNow: any): { [string]: number }
	local localNow = os.clock()
	local hasClock = typeof(serverNow) == "number" and serverNow == serverNow
	local resolved: { [string]: number } = {}
	for spellId, rawEnd in rawEnds do
		if typeof(spellId) == "string" and typeof(rawEnd) == "number" and rawEnd == rawEnd then
			local remaining = hasClock and (rawEnd - serverNow) or (rawEnd - localNow)
			if remaining > 0 then
				resolved[spellId] = localNow + remaining
			end
		end
	end
	return resolved
end

local function getTrackedSlots(hudHandle: any): { [number]: TrackedCooldown }
	local slots = trackedByHud[hudHandle]
	if not slots then
		slots = {}
		trackedByHud[hudHandle] = slots
	end
	return slots
end

function CombatHudSync.syncCooldowns(hudHandle: any, cooldownEnds: { [string]: number }, resetAll: boolean): ()
	if not hudHandle then
		return
	end
	local now, tracked = os.clock(), getTrackedSlots(hudHandle)
	for slotIndex = 1, 5 do
		local spellId = CombatHudSync.getSpellIdForSlot(hudHandle, slotIndex)
		local endAt = (spellId and cooldownEnds[spellId]) or 0
		local remaining = endAt - now
		local prev = tracked[slotIndex]
		if remaining > 0.05 and spellId then
			local changed = not prev or prev.spellId ~= spellId or math.abs(prev.endAt - endAt) > 0.15
			if changed then
				local def = SpellDefinitions[spellId]
				local total = def and def.Cooldown or remaining
				tracked[slotIndex] = { spellId = spellId, endAt = endAt }
				HUDView.triggerCooldown(hudHandle, slotIndex, remaining, total)
			end
		elseif resetAll or prev ~= nil then
			tracked[slotIndex] = nil
			HUDView.triggerCooldown(hudHandle, slotIndex, 0, 0)
		end
	end
end

return table.freeze(CombatHudSync)
