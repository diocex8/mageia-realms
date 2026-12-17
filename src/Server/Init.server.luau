--!strict
-- Punto de entrada del servidor. Orden determinista, sin lógica de combate aquí.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpellRequestService = require(script.Parent.SpellRequestService)

local function inicializarRemotes(): ()
	local contenedor = ReplicatedStorage:WaitForChild("Remotes")
	local nombres = { "CastSpellRequest", "SelectElementRequest", "CombatStateSync" }
	for _, nombre in nombres do
		if not contenedor:FindFirstChild(nombre) then
			Instance.new("RemoteEvent", contenedor).Name = nombre
		end
	end
	if not contenedor:FindFirstChild("ReplicateSpellVFX") then
		Instance.new("UnreliableRemoteEvent", contenedor).Name = "ReplicateSpellVFX"
	end
end

inicializarRemotes()
SpellRequestService.conectar(function(_jugador, _solicitud)
	return
end)
