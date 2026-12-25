--!strict
-- Controlador ligero de guardia F (Block / Perfect Parry) desacoplado de Slot 4.
local ClientCombatState = require(script.Parent.ClientCombatState)
local AnimController = require(script.Parent.CharacterAnimationController)
local BlockShieldVFX = require(script.Parent.BlockShieldVFX)
local CombatHudSync = require(script.Parent.CombatHudSync)

local InputDefenseController = {}
local blockRemote: RemoteEvent? = nil

function InputDefenseController.setRemote(remote: RemoteEvent?): ()
	blockRemote = remote
end

function InputDefenseController.setBlocking(enabled: boolean, blocked: boolean): ()
	if enabled then
		if ClientCombatState.isBlocking() or not CombatHudSync.isLocalAlive() or blocked then
			return
		end
		if not ClientCombatState.canAct("Block") then
			ClientCombatState.bufferAction("Block", nil)
			return
		end
		ClientCombatState.setBlocking(true)
		AnimController.playBlock(true)
		BlockShieldVFX.setLocalShield(true, ClientCombatState.getElement())
		if blockRemote then
			blockRemote:FireServer({ blocking = true, clientTimestamp = os.clock() })
		end
	elseif ClientCombatState.isBlocking() then
		ClientCombatState.setBlocking(false)
		AnimController.playBlock(false)
		BlockShieldVFX.setLocalShield(false, ClientCombatState.getElement())
		if blockRemote then
			blockRemote:FireServer({ blocking = false, clientTimestamp = os.clock() })
		end
	end
end

return table.freeze(InputDefenseController)
