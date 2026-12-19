--!strict
-- ColorCorrectionEffect reactivo dedicado (MageiaStatusTint) para Freeze, Burn y Stun (IDEA-143).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(ReplicatedStorage.Shared.UITheme)

local StatusVisualController = {}

local EFFECT_NAME = "MageiaStatusTint"
local effect: ColorCorrectionEffect? = nil
local connections: { RBXScriptConnection } = {}
local charConnections: { RBXScriptConnection } = {}
local initialized = false

local function ensureEffect(): ColorCorrectionEffect
	if effect and effect.Parent then
		return effect
	end
	local existing = Lighting:FindFirstChild(EFFECT_NAME)
	if existing and existing:IsA("ColorCorrectionEffect") then
		effect = existing
		return existing
	end
	local created = Instance.new("ColorCorrectionEffect")
	created.Name = EFFECT_NAME
	created.Enabled = false
	created.TintColor = UITheme.SheenLight
	created.Saturation = 0
	created.Contrast = 0
	created.Brightness = 0
	created.Parent = Lighting
	effect = created
	return created
end

local function resetTint(): ()
	local tint = effect
	if not tint then
		return
	end
	tint.TintColor = UITheme.SheenLight
	tint.Saturation = 0
	tint.Contrast = 0
	tint.Brightness = 0
	tint.Enabled = false
end

local function hasStatus(statuses: any, name: string): boolean
	if typeof(statuses) ~= "table" then
		return false
	end
	if statuses[name] == true or (typeof(statuses[name]) == "number" and statuses[name] > 0) then
		return true
	end
	for _, value in statuses do
		if value == name then
			return true
		end
	end
	return false
end

local function applyStatuses(statuses: any): ()
	local tint = ensureEffect()
	if hasStatus(statuses, "Stun") then
		tint.TintColor = UITheme.StrokeNeutral
		tint.Saturation = -0.65
		tint.Contrast = 0.12
		tint.Brightness = -0.02
		tint.Enabled = true
	elseif hasStatus(statuses, "Freeze") then
		tint.TintColor = UITheme.Elements.Ice.Primary
		tint.Saturation = -0.25
		tint.Contrast = 0.05
		tint.Brightness = 0.04
		tint.Enabled = true
	elseif hasStatus(statuses, "Burn") then
		tint.TintColor = UITheme.Elements.Fire.SecondaryGlow
		tint.Saturation = 0.15
		tint.Contrast = 0.08
		tint.Brightness = 0.02
		tint.Enabled = true
	else
		resetTint()
	end
end

local function bindCharacter(character: Model): ()
	for _, conn in charConnections do
		conn:Disconnect()
	end
	table.clear(charConnections)
	resetTint()
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if humanoid and humanoid:IsA("Humanoid") then
		charConnections[#charConnections + 1] = humanoid.Died:Connect(resetTint)
	end
end

local function onStateSync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	if typeof(payload.hp) == "number" and payload.hp <= 0 then
		resetTint()
		return
	end
	applyStatuses(payload.statuses)
end

function StatusVisualController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, conn in charConnections do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(charConnections)
	if effect and effect.Parent then
		effect:Destroy()
	end
	effect = nil
	initialized = false
end

function StatusVisualController.init(): ()
	if initialized then
		return
	end
	initialized = true
	ensureEffect()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local syncObj = remotes:WaitForChild("CombatStateSync")
	if syncObj:IsA("RemoteEvent") then
		connections[#connections + 1] = syncObj.OnClientEvent:Connect(onStateSync)
	end
	local player = Players.LocalPlayer
	if player then
		if player.Character then
			bindCharacter(player.Character)
		end
		connections[#connections + 1] = player.CharacterAdded:Connect(bindCharacter)
	end
	script.Destroying:Once(StatusVisualController.destroy)
end

return table.freeze(StatusVisualController)
