--!strict
-- Guardia de RemoteEvents: el servidor valida TODO antes de aceptar una solicitud.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellDefinitions = require(ReplicatedStorage.Shared.SpellDefinitions)

local SpellRequestService = {}

function SpellRequestService.conectar(onRequest: (player: Player, payload: any) -> ()): ()
	local contenedor = ReplicatedStorage:WaitForChild("Remotes")
	local canal = contenedor:WaitForChild("CastSpellRequest")
	canal.OnServerEvent:Connect(function(player, payload)
		if typeof(payload) ~= "table" then return end
		if typeof(payload.spellId) ~= "string" then return end
		if typeof(payload.aimDirection) ~= "Vector3" then return end
		if payload.aimDirection ~= payload.aimDirection then return end
		local def = SpellDefinitions[payload.spellId]
		if not def then return end
		onRequest(player, payload)
	end)
end

return SpellRequestService
