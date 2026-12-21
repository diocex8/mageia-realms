--!nocheck
-- Harness QA automatizado para Play Solo en Roblox Studio MCP (Capas 3 y 4).
-- Uso: ejecutar vía `execute_luau` en Studio MCP durante Play Solo para auditar
-- Bootstrap, Geometría/Solapamientos, TopBar, Assets cargados e Interacciones Negativas.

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
local hudGui = playerGui and playerGui:FindFirstChild("MageiaHUD")
assertCheck("HUDMounted", hudGui ~= nil, "MageiaHUD present")

if hudGui then
	local trackedNames = { "HUDContainer", "EconomyDock", "ArenaContextBar", "SurgeBoonBar", "LoadoutPresetBar" }
	local visibleBoxes = {}
	for _, name in trackedNames do
		local obj = hudGui:FindFirstChild(name, true)
		if obj and obj:IsA("GuiObject") and obj.Visible then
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

	for _, topName in { "ArenaContextBar", "SurgeBoonBar" } do
		local obj = hudGui:FindFirstChild(topName, true)
		if obj and obj:IsA("GuiObject") and obj.Visible then
			assertCheck(
				"TopBarClearance_" .. topName,
				obj.AbsolutePosition.Y >= 54,
				string.format("Y=%.1fpx", obj.AbsolutePosition.Y)
			)
		end
	end

	-- 3. Validación de etiquetas numéricas y medallion sin recorte
	local medallion = hudGui:FindFirstChild("ElementMedallion", true)
	if medallion and medallion:IsA("GuiObject") then
		assertCheck("MedallionUnclipped", medallion.ClipsDescendants == false, "ClipsDescendants=false")
	end

	local brokenText = {}
	for _, desc in hudGui:GetDescendants() do
		if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" and not desc.TextFits then
			table.insert(brokenText, desc.Name .. "(" .. desc.Text .. ")")
		end
	end
	assertCheck(
		"VisibleLabelsFit",
		#brokenText == 0,
		#brokenText == 0 and "all visible TextLabels fit" or table.concat(brokenText, ", ")
	)

	-- 3b. Error #37: los 5 botones del rail del dock deben seguir visibles en Arena/Combate
	local dock = hudGui:FindFirstChild("EconomyDockView", true)
	if dock and dock:IsA("GuiObject") and dock.Visible then
		local hiddenRail = {}
		for _, btnName in { "GRIMOIREButton", "ALTARButton", "SHOPButton", "QUESTSButton", "KEYSButton" } do
			local btn = dock:FindFirstChild(btnName, true)
			if not btn or not btn:IsA("GuiObject") or not btn.Visible then
				table.insert(hiddenRail, btnName)
			end
		end
		assertCheck(
			"DockRailAllVisible_Err37",
			#hiddenRail == 0,
			#hiddenRail == 0 and "5/5 rail buttons visible" or ("hidden: " .. table.concat(hiddenRail, ", "))
		)
	end
end

-- 4. Verificación de rig animado del jugador
local character = player and player.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
assertCheck("CharacterAnimatorReady", animator ~= nil, "Animator=" .. tostring(animator))

print(string.format("=== MAGEIA QA MATRIX: %d PASS / %d FAIL ===", results.passed, results.failed))
for _, line in results.checks do
	print(line)
end
