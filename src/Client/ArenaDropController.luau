--!strict
-- Detector cliente de drops en Workspace/Drops (<= 5.5 studs, vivo) y toasts +Essences / +Runes (IDEA-144).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local MagitecKit = require(ReplicatedStorage.Shared.UI.MagitecKit)
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local CombatHudSync = require(script.Parent.CombatHudSync)
local LobbyMenuView = require(script.Parent.UI.LobbyMenuView)

local ArenaDropController = {}

local PICKUP_RADIUS, SCAN_INTERVAL, DROP_DEBOUNCE = 5.5, 0.2, 1.0
local pickupRemote: RemoteEvent? = nil
local toastHost: ScreenGui? = nil
local lastSent: { [string]: number } = {}
local lastEssences: number?, lastBasicRunes: number?, lastIntRunes: number? = nil, nil, nil
local connections: { RBXScriptConnection }, activeTweens: { Tween } = {}, {}
local scanAccum, initialized = 0, false

local function makeToastLabel(text: string, color: Color3, host: ScreenGui): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.AnchorPoint = "CurrencyToast", Vector2.new(1, 0)
	label.Position, label.Size = UDim2.fromScale(0.985, 0.115), UDim2.fromScale(0.18, 0.036)
	label.BackgroundColor3, label.BackgroundTransparency, label.BorderSizePixel = UITheme.BackgroundDeep, 0.25, 0
	label.FontFace, label.TextScaled, label.TextColor3 = UITheme.FontDisplay, true, color
	label.Text, label.ZIndex, label.Parent = text, 24, host
	MagitecKit.applyCorner(label, UDim.new(0, 6))
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize, cap.Parent = 14, 9, label
	return label
end

local function spawnToast(text: string, color: Color3): ()
	if not toastHost or not toastHost.Parent then
		return
	end
	local label = makeToastLabel(text, color, toastHost)
	local info = TweenInfo.new(1.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goal = { Position = UDim2.fromScale(0.985, 0.08), TextTransparency = 1, BackgroundTransparency = 1 }
	local tween = TweenService:Create(label, info, goal)
	activeTweens[#activeTweens + 1] = tween
	tween.Completed:Once(function()
		local idx = table.find(activeTweens, tween)
		if idx then
			table.remove(activeTweens, idx)
		end
		if label.Parent then
			label:Destroy()
		end
	end)
	tween:Play()
end

local function checkRuneDelta(prev: number?, nextVal: any, label: string, color: Color3): number?
	if typeof(nextVal) ~= "number" then
		return prev
	end
	if prev ~= nil and nextVal > prev then
		spawnToast(string.format("+%d %s", math.floor(nextVal - prev), label), color)
	end
	return nextVal
end

local function onEconomySync(payload: any): ()
	if typeof(payload) ~= "table" then
		return
	end
	lastEssences = checkRuneDelta(lastEssences, payload.Essences, "Essences", UITheme.DivineGold)
	if typeof(payload.Runes) == "table" then
		lastBasicRunes = checkRuneDelta(lastBasicRunes, payload.Runes.Basic, "Basic Runes", UITheme.RunicCrystal)
		lastIntRunes = checkRuneDelta(lastIntRunes, payload.Runes.Intermediate, "Int. Runes", UITheme.ManaGlow)
	end
end

local function syncDropLabelsVisibility(): ()
	local folder = Workspace:FindFirstChild("Drops")
	if not folder then
		return
	end
	local visible = not LobbyMenuView.isOpen()
	for _, desc in folder:GetDescendants() do
		if desc:IsA("BillboardGui") and desc.Enabled ~= visible then
			desc.Enabled = visible
		end
	end
end

local function onWorkspaceDescendantAdded(desc: Instance): ()
	if not desc:IsA("BillboardGui") then
		return
	end
	local folder = Workspace:FindFirstChild("Drops")
	if folder and desc:IsDescendantOf(folder) then
		desc.Enabled = not LobbyMenuView.isOpen()
	end
end

local function scanDrops(dt: number): ()
	scanAccum += dt
	if scanAccum < SCAN_INTERVAL then
		return
	end
	scanAccum = 0
	syncDropLabelsVisibility()
	if not pickupRemote or not CombatHudSync.isLocalAlive() then
		return
	end
	local player = Players.LocalPlayer
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local folder = Workspace:FindFirstChild("Drops")
	if not root or not root:IsA("BasePart") or not folder then
		return
	end
	local now = os.clock()
	for _, child in folder:GetChildren() do
		if not child:IsA("BasePart") or (child.Position - root.Position).Magnitude > PICKUP_RADIUS then
			continue
		end
		local dropId = child:GetAttribute("MageiaDropId") or child:GetAttribute("DropId")
		if typeof(dropId) == "string" and (lastSent[dropId] == nil or now - lastSent[dropId] >= DROP_DEBOUNCE) then
			lastSent[dropId] = now
			pickupRemote:FireServer(dropId)
		end
	end
end

function ArenaDropController.destroy(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	for _, tween in activeTweens do
		tween:Cancel()
	end
	table.clear(connections)
	table.clear(activeTweens)
	table.clear(lastSent)
	lastEssences, lastBasicRunes, lastIntRunes = nil, nil, nil
	pickupRemote, toastHost, initialized, scanAccum = nil, nil, false, 0
end

function ArenaDropController.init(screenGui: ScreenGui): ()
	if initialized then
		return
	end
	initialized = true
	toastHost = screenGui
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
	local pickupObj = remotes and remotes:WaitForChild("DropPickupRequest", 8)
	local ecoObj = remotes and remotes:WaitForChild("EconomyStateSync", 8)
	if not remotes then
		warn("[ArenaDropController] Remotes timeout")
	end
	if pickupObj and pickupObj:IsA("RemoteEvent") then
		pickupRemote = pickupObj
	end
	if ecoObj and ecoObj:IsA("RemoteEvent") then
		connections[#connections + 1] = ecoObj.OnClientEvent:Connect(onEconomySync)
	end
	connections[#connections + 1] = Workspace.DescendantAdded:Connect(onWorkspaceDescendantAdded)
	connections[#connections + 1] = RunService.Heartbeat:Connect(scanDrops)
	syncDropLabelsVisibility()
	screenGui.Destroying:Once(ArenaDropController.destroy)
	script.Destroying:Once(ArenaDropController.destroy)
end

return table.freeze(ArenaDropController)
