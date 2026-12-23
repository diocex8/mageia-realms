--!strict
-- Helper de enlace de salud del personaje para Init.client.luau.
local ClientHealthBinder = {}
local healthConns: { RBXScriptConnection } = {}

function ClientHealthBinder.clear(): ()
	for _, conn in healthConns do
		conn:Disconnect()
	end
	table.clear(healthConns)
end

function ClientHealthBinder.attach(character: Model, humanoid: Humanoid, onUpdate: (number, number?) -> ()): ()
	local isDead = false
	local function markDead()
		if not isDead then
			isDead = true
			onUpdate(0, math.max(1, humanoid.MaxHealth))
		end
	end
	local function syncHealth()
		local maxHp = math.max(1, humanoid.MaxHealth)
		if isDead or humanoid.Health <= 0 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
			markDead()
		else
			onUpdate(humanoid.Health / maxHp, maxHp)
		end
	end
	syncHealth()
	healthConns[#healthConns + 1] = humanoid.HealthChanged:Connect(syncHealth)
	healthConns[#healthConns + 1] = humanoid.Died:Connect(markDead)
	healthConns[#healthConns + 1] = character.Destroying:Connect(markDead)
	healthConns[#healthConns + 1] = humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Dead then
			markDead()
		end
	end)
end

function ClientHealthBinder.bind(player: Player, screenGui: ScreenGui, onUpdate: (number, number?) -> ()): ()
	local function bindChar(character: Model): ()
		ClientHealthBinder.clear()
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid and humanoid:IsA("Humanoid") then
			ClientHealthBinder.attach(character, humanoid, onUpdate)
		end
	end
	if player.Character then
		task.spawn(bindChar, player.Character)
	end
	local respawnConn = player.CharacterAdded:Connect(bindChar)
	local removeConn = player.CharacterRemoving:Connect(function()
		ClientHealthBinder.clear()
		onUpdate(0, nil)
	end)
	screenGui.Destroying:Once(function()
		respawnConn:Disconnect()
		removeConn:Disconnect()
		ClientHealthBinder.clear()
	end)
end

return table.freeze(ClientHealthBinder)
