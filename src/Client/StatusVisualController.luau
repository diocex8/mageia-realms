--!strict
-- ColorCorrectionEffect reactivo (MageiaStatusTint) + banner STUNNED con auto-expiración local (Errores #30/#31).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(ReplicatedStorage.Shared.UITheme)
local CombatHudSync = require(script.Parent.CombatHudSync)

local StatusVisualController = {}

local EFFECT_NAME = "MageiaStatusTint"
local effect: ColorCorrectionEffect? = nil
local stunBanner: Frame? = nil
local statusExpiries: { [string]: number } = {}
local expiryToken = 0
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
	created.Name, created.Enabled = EFFECT_NAME, false
	created.TintColor = UITheme.SheenLight
	created.Saturation, created.Contrast, created.Brightness = 0, 0, 0
	created.Parent = Lighting
	effect = created
	return created
end

local function ensureBanner(screenGui: ScreenGui?): ()
	if not screenGui or (stunBanner and stunBanner.Parent) then
		return
	end
	local banner = Instance.new("Frame")
	banner.Name, banner.AnchorPoint = "StunAlertBanner", Vector2.new(0.5, 0)
	banner.Position, banner.Size = UDim2.fromScale(0.5, 0.165), UDim2.fromScale(0.28, 0.042)
	banner.BackgroundColor3, banner.BackgroundTransparency, banner.BorderSizePixel = UITheme.BackgroundDeep, 0.18, 0
	banner.ZIndex, banner.Visible, banner.Parent = 22, false, screenGui
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, 6), banner
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode, stroke.Parent =
		UITheme.DivineGold, 1.4, Enum.ApplyStrokeMode.Border, banner
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency = "Label", 1
	label.Size, label.FontFace, label.TextScaled = UDim2.fromScale(0.92, 0.8), UITheme.FontDisplay, true
	label.Position, label.TextColor3 = UDim2.fromScale(0.04, 0.1), UITheme.DivineGold
	label.Text, label.Parent = "STUNNED · PRESS [R] TO BREAK", banner
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = 13, 9, label
	stunBanner = banner
end

local function resetTint(): ()
	expiryToken += 1
	table.clear(statusExpiries)
	local tint = effect
	if tint then
		tint.TintColor = UITheme.SheenLight
		tint.Saturation, tint.Contrast, tint.Brightness = 0, 0, 0
		tint.Enabled = false
	end
	if stunBanner then
		stunBanner.Visible = false
	end
end

local function refreshVisuals(): ()
	local tint = ensureEffect()
	local isStunned = CombatHudSync.hasActiveStatus(statusExpiries, "Stun")
	local isFrozen = CombatHudSync.hasActiveStatus(statusExpiries, "Freeze")
	local isBurning = CombatHudSync.hasActiveStatus(statusExpiries, "Burn")
	if stunBanner then
		stunBanner.Visible = isStunned
	end
	if isStunned then
		tint.TintColor = UITheme.SheenLight
		tint.Saturation, tint.Contrast, tint.Brightness, tint.Enabled = -0.35, 0.08, -0.02, true
	elseif isFrozen then
		tint.TintColor = UITheme.Elements.Ice.SecondaryGlow
		tint.Saturation, tint.Contrast, tint.Brightness, tint.Enabled = -0.2, 0.05, 0.04, true
	elseif isBurning then
		tint.TintColor = UITheme.Elements.Fire.SecondaryGlow
		tint.Saturation, tint.Contrast, tint.Brightness, tint.Enabled = 0.15, 0.06, 0.02, true
	else
		tint.TintColor = UITheme.SheenLight
		tint.Saturation, tint.Contrast, tint.Brightness, tint.Enabled = 0, 0, 0, false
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
	if typeof(payload.statuses) ~= "table" then
		return
	end
	statusExpiries = CombatHudSync.resolveStatusExpiries(payload.statuses)
	refreshVisuals()
	local maxRem = CombatHudSync.getMaxStatusRemaining(statusExpiries)
	if maxRem > 0 then
		expiryToken += 1
		local myToken = expiryToken
		task.delay(maxRem + 0.06, function()
			if expiryToken == myToken then
				refreshVisuals()
			end
		end)
	end
end

function StatusVisualController.destroy(): ()
	expiryToken += 1
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, conn in charConnections do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(charConnections)
	table.clear(statusExpiries)
	if effect and effect.Parent then
		effect:Destroy()
	end
	if stunBanner and stunBanner.Parent then
		stunBanner:Destroy()
	end
	effect, stunBanner, initialized = nil, nil, false
end

function StatusVisualController.init(screenGui: ScreenGui?): ()
	if initialized then
		ensureBanner(screenGui)
		return
	end
	initialized = true
	ensureEffect()
	ensureBanner(screenGui)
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
