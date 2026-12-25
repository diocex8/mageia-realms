--!strict
-- Bloqueo de movimiento y controles del avatar mientras el Main Menu (Lobby) está activo.
local Players = game:GetService("Players")

local LobbyAvatarLock = {}
local charConn: RBXScriptConnection? = nil
local isLocked = false

local function setControlsEnabled(enabled: boolean): ()
	pcall(function()
		local ps = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerScripts")
		local pm = ps and ps:FindFirstChild("PlayerModule")
		local controls = pm and (require(pm) :: any):GetControls()
		if not controls then
			return
		end
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end)
end

function LobbyAvatarLock.apply(locked: boolean): ()
	setControlsEnabled(not locked)
	local ch = Players.LocalPlayer and Players.LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.Anchored = locked
		if locked then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
	if hum then
		hum.AutoRotate = not locked
		hum.WalkSpeed = locked and 0 or 16
		hum.JumpPower = locked and 0 or 50
	end
end

function LobbyAvatarLock.setLocked(locked: boolean, onRespawn: (() -> ())?): ()
	isLocked = locked
	if charConn then
		charConn:Disconnect()
		charConn = nil
	end
	LobbyAvatarLock.apply(locked)
	if locked and Players.LocalPlayer then
		charConn = Players.LocalPlayer.CharacterAdded:Connect(function()
			if not isLocked then
				return
			end
			if onRespawn then
				onRespawn()
			end
			task.defer(function()
				if isLocked then
					LobbyAvatarLock.apply(true)
				end
			end)
		end)
	end
end

function LobbyAvatarLock.destroy(): ()
	LobbyAvatarLock.setLocked(false, nil)
end

script.Destroying:Once(LobbyAvatarLock.destroy)
return table.freeze(LobbyAvatarLock)
