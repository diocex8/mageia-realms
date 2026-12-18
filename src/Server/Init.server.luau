--!strict
-- Punto de entrada del servidor. Orden determinista, sin lógica de combate aquí.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Rojo genera dos copias del bootstrap (Init y contenedor); solo ejecuta una.
if ServerScriptService:GetAttribute("MageiaServerReady") then
	return
end
ServerScriptService:SetAttribute("MageiaServerReady", true)

local SpellRequestService = require(ServerScriptService.Server.SpellRequestService)

local function initializeRemotes(): ()
	local container = ReplicatedStorage:WaitForChild("Remotes")
	local names = { "CastSpellRequest", "SelectElementRequest", "CombatStateSync" }
	for _, name in names do
		if not container:FindFirstChild(name) then
			Instance.new("RemoteEvent", container).Name = name
		end
	end
	if not container:FindFirstChild("ReplicateSpellVFX") then
		Instance.new("UnreliableRemoteEvent", container).Name = "ReplicateSpellVFX"
	end
end

initializeRemotes()
SpellRequestService.connect(function(_player, _payload)
	return
end)
