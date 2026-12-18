--!strict
-- Punto de entrada del servidor: inicializa remotos y el motor de combate real.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Rojo genera dos copias del bootstrap (Init y contenedor); solo ejecuta una.
if ServerScriptService:GetAttribute("MageiaServerReady") then
	return
end
ServerScriptService:SetAttribute("MageiaServerReady", true)

local SpellRequestService = require(ServerScriptService.Server.SpellRequestService)
local CombatService = require(ServerScriptService.Server.CombatService)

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
CombatService.init()
SpellRequestService.connect(CombatService.handleCastRequest)
