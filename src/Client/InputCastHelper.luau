--!strict
-- Helper de casteo de slots y envío de CastSpellRequest para InputController.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local ElementRegistry = require(ReplicatedStorage.Shared.ElementRegistry)
local MovesetConfig = require(ReplicatedStorage.Shared.MovesetConfig)
local ArenaContextBar = require(script.Parent.UI.ArenaContextBar)
local VFXController = require(script.Parent.VFXController)
local AudioController = require(script.Parent.AudioController)
local CombatDepthController = require(script.Parent.CombatDepthController)
local AnimController = require(script.Parent.CharacterAnimationController)
local MouseAimResolver = require(script.Parent.MouseAimResolver)
local ClientCombatState = require(script.Parent.ClientCombatState)
local DefenseCtrl = require(script.Parent.InputDefenseController)

local InputCastHelper = {}
local castRemote: RemoteEvent? = nil
local castCounter = 0

function InputCastHelper.setRemote(remote: RemoteEvent?): ()
	castRemote = remote
end

local function getOriginAndAim(): (Vector3, Vector3)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local orig = (root and root:IsA("BasePart")) and root.Position or Vector3.zero
	return orig, CombatDepthController.getSoftLockAim(MouseAimResolver.resolve(orig))
end

function InputCastHelper.execute(spellId: string, def: any, now: number): ()
	if ClientCombatState.isBlocking() then
		DefenseCtrl.setBlocking(false, false)
	end
	local origin, aim = getOriginAndAim()
	local meta, tempo = MovesetConfig.get(spellId), ElementRegistry.getTempo(def.Element)
	local nextState = def.Delivery == "Dash" and "Dashing" or "Casting"
	ClientCombatState.enterAction(nextState, def.Windup, { endlag = meta.Endlag, tag = spellId })
	if def.Delivery ~= "Dash" then
		MouseAimResolver.faceDirection(aim)
	end
	AnimController.playSpell(spellId, {
		speed = meta.AnimSpeed,
		fade = tempo.blendFade,
		onImpact = function()
			AudioController.playSpellPhase(def.Element, "Release", origin)
		end,
	})
	castCounter += 1
	VFXController.playPhase({ spellId = spellId, phase = "Windup", origin = origin, aimDirection = aim })
	AudioController.playUiSfx("Click")
	ArenaContextBar.notifyCombatActivity()
	if castRemote then
		local castId = string.format("c_%d_%d", math.floor(now * 1000), castCounter)
		castRemote:FireServer({ spellId = spellId, aimDirection = aim, castId = castId, clientTimestamp = now })
	end
end

return table.freeze(InputCastHelper)
