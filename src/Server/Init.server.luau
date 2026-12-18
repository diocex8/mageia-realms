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

local function ensureRemote(container: Instance, className: string, name: string): ()
	if not container:FindFirstChild(name) then
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = container
	end
end

local function initializeRemotes(): ()
	local container = ReplicatedStorage:WaitForChild("Remotes")
	for _, name in { "CastSpellRequest", "SelectElementRequest", "CombatStateSync" } do
		ensureRemote(container, "RemoteEvent", name)
	end
	ensureRemote(container, "UnreliableRemoteEvent", "ReplicateSpellVFX")
end

initializeRemotes()
CombatService.init()
SpellRequestService.connect(CombatService.handleCastRequest)
