--!nocheck
-- Harness QA automatizado para Play Solo en Roblox Studio MCP (Capas 3 y 4 + Regresión Error #37).
-- Uso: ejecutar vía `execute_luau` en Studio MCP durante Play Solo para auditar
-- Bootstrap, Geometría/Solapamientos, TopBar, Medallion, TextFits, Visibilidad Dock #37 y Rig animado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player and player:WaitForChild("PlayerGui", 5)

local results = {
	passed = 0,
	failed = 0,
	checks = {},
}

local function assertCheck(name, condition, detail)
	if condition then
		results.passed += 1
		table.insert(results.checks, "[PASS] " .. name .. (detail and (" :: " .. detail) or ""))
	else
		results.failed += 1
		table.insert(results.checks, "[FAIL] " .. name .. (detail and (" :: " .. detail) or ""))
	end
end

local function intersects(a, b)
	local aPos, aSize = a.AbsolutePosition, a.AbsoluteSize
	local bPos, bSize = b.AbsolutePosition, b.AbsoluteSize
	if aSize.X <= 1 or aSize.Y <= 1 or bSize.X <= 1 or bSize.Y <= 1 then
		return false
	end
	return aPos.X < (bPos.X + bSize.X)
		and (aPos.X + aSize.X) > bPos.X
		and aPos.Y < (bPos.Y + bSize.Y)
		and (aPos.Y + aSize.Y) > bPos.Y
end

local function isEffectivelyVisible(guiObj)
	local cur = guiObj
	while cur and cur:IsA("GuiObject") do
		if not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return true
end

-- 1. Bootstrap & Remotes
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local remoteEvents, remoteFunctions = 0, 0
if remotes then
	for _, child in remotes:GetChildren() do
		if child:IsA("RemoteEvent") or child:IsA("UnreliableRemoteEvent") then
			remoteEvents += 1
		elseif child:IsA("RemoteFunction") then
			remoteFunctions += 1
		end
	end
end
assertCheck("RemotesCount", remoteEvents == 19, "RemoteEvents=" .. tostring(remoteEvents))
assertCheck("ZeroRemoteFunctions", remoteFunctions == 0, "RemoteFunctions=" .. tostring(remoteFunctions))

local loadingGui = playerGui and playerGui:FindFirstChild("MageiaLoadingScreen")
assertCheck("LoadingDismissed", loadingGui == nil, "LoadingGui=" .. tostring(loadingGui))

-- 2. Geometría HUD & Cero Solapamientos (sobre widgets visibles)
local hudGui = playerGui
	and (playerGui:FindFirstChild("MageiaRealmsHUD") or playerGui:FindFirstChild("MageiaHUD"))
assertCheck("HUDMounted", hudGui ~= nil, "ScreenGui=" .. tostring(hudGui and hudGui.Name))

if hudGui then
	local trackedNames = { "HudRoot", "EconomyDockView", "ArenaContextBar", "SurgeBoonBar", "LoadoutPresetBar" }
	local visibleBoxes = {}
	for _, name in trackedNames do
		local obj = hudGui:FindFirstChild(name, true)
		if obj and obj:IsA("GuiObject") and isEffectivelyVisible(obj) then
			table.insert(visibleBoxes, obj)
		end
	end

	local overlaps = {}
	for i = 1, #visibleBoxes do
		for j = i + 1, #visibleBoxes do
			if intersects(visibleBoxes[i], visibleBoxes[j]) then
				table.insert(overlaps, visibleBoxes[i].Name .. "<->" .. visibleBoxes[j].Name)
			end
		end
	end
	assertCheck("ZeroWidgetOverlaps", #overlaps == 0, #overlaps == 0 and "0 overlaps" or table.concat(overlaps, ", "))

	local GuiService = game:GetService("GuiService")
	local topInset = GuiService:GetGuiInset().Y
	for _, topName in { "ArenaContextBar", "SurgeBoonBar", "EconomyDockView" } do
		local obj = hudGui:FindFirstChild(topName, true)
		if obj and obj:IsA("GuiObject") and isEffectivelyVisible(obj) then
			local screenY = obj.AbsolutePosition.Y + topInset
			assertCheck(
				"TopBarClearance_" .. topName,
				screenY >= 56,
				string.format("screenY=%.1fpx (absY=%.1f, inset=%.0f)", screenY, obj.AbsolutePosition.Y, topInset)
			)
		end
	end

	-- 3. Medallion sin recorte, lectura "current / max" y etiquetas legibles
	local medallion = hudGui:FindFirstChild("ElementMedallion", true)
	assertCheck(
		"MedallionUnclipped",
		medallion ~= nil and medallion:IsA("GuiObject") and medallion.ClipsDescendants == false,
		"ElementMedallion ClipsDescendants=false"
	)

	local hpBar = hudGui:FindFirstChild("HealthBar", true)
	local mpBar = hudGui:FindFirstChild("ManaBar", true)
	local hpVal = hpBar and hpBar:FindFirstChild("ValueText", true)
	local mpVal = mpBar and mpBar:FindFirstChild("ValueText", true)
	assertCheck(
		"HealthReadoutFormat",
		hpVal ~= nil and hpVal:IsA("TextLabel") and string.match(hpVal.Text, "^%d+ / %d+$") ~= nil,
		"Health=" .. tostring(hpVal and hpVal.Text)
	)
	assertCheck(
		"ManaReadoutFormat",
		mpVal ~= nil and mpVal:IsA("TextLabel") and string.match(mpVal.Text, "^%d+ / %d+$") ~= nil,
		"Mana=" .. tostring(mpVal and mpVal.Text)
	)

	-- 4. Regresión Error #37: en Arena (incl. tras pulsar F / combate), 4/4 Dock Top-Right + Quests Top-Left y 5/5 slots visibles
	local hudRoot = hudGui:FindFirstChild("HudRoot", true)
	local dockView = hudGui:FindFirstChild("EconomyDockView", true)
	local contextBar = hudGui:FindFirstChild("ArenaContextBar", true)
	if hudRoot and hudRoot:IsA("GuiObject") and hudRoot.Visible and dockView and dockView:IsA("GuiObject") then
		local missingBtns = {}
		for _, btnName in { "GRIMOIREButton", "ALTARButton", "SHOPButton", "KEYSButton" } do
			local btn = dockView:FindFirstChild(btnName, true)
			if not (btn and btn:IsA("GuiObject") and btn.Visible) then
				table.insert(missingBtns, btnName)
			end
		end
		local questsCard = contextBar and contextBar:FindFirstChild("QuestProg", true)
		if not (questsCard and questsCard:IsA("GuiObject") and questsCard.Visible) then
			table.insert(missingBtns, "TopLeft_QuestProg")
		end
		assertCheck(
			"Error37_AllDockButtonsVisible",
			#missingBtns == 0,
			#missingBtns == 0 and "4/4 Dock + TopLeft Quests Visible=true" or ("Hidden: " .. table.concat(missingBtns, ", "))
		)

		local visibleSlots = 0
		for idx = 1, 5 do
			local slot = hudRoot:FindFirstChild("Slot" .. tostring(idx), true)
			if slot and slot:IsA("GuiObject") and slot.Visible then
				visibleSlots += 1
			end
		end
		assertCheck("Error37_AllHotbarSlotsVisible", visibleSlots == 5, tostring(visibleSlots) .. "/5 slots visible")
	end

	local brokenText = {}
	for _, desc in hudGui:GetDescendants() do
		if desc:IsA("TextLabel") and isEffectivelyVisible(desc) and desc.Text ~= "" and not desc.TextFits then
			table.insert(brokenText, desc.Name .. "(" .. desc.Text .. ")")
		end
	end
	assertCheck(
		"VisibleLabelsFit",
		#brokenText == 0,
		#brokenText == 0 and "all visible TextLabels fit" or table.concat(brokenText, ", ")
	)
end

-- 5. Verificación de rig animado del jugador
local character = player and player.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
assertCheck("CharacterAnimatorReady", animator ~= nil, "Animator=" .. tostring(animator))

local summary = string.format("=== MAGEIA QA MATRIX: %d PASS / %d FAIL ===", results.passed, results.failed)
print(summary)
for _, line in results.checks do
	print(line)
end
return summary .. "\n" .. table.concat(results.checks, "\n")
