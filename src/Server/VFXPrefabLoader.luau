--!strict
-- Precarga silenciosa de prefabs MeshPart de Blender desde AssetManifest.VFXMeshes.
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)

local VFXPrefabLoader = {}

local active = false
local initialized = false

local function ensureVfxFolder(): Folder
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets or not assets:IsA("Folder") then
		local created = Instance.new("Folder")
		created.Name = "Assets"
		created.Parent = ReplicatedStorage
		assets = created
	end
	local vfx = assets:FindFirstChild("VFX")
	if vfx and vfx:IsA("Folder") then
		return vfx
	end
	local folder = Instance.new("Folder")
	folder.Name = "VFX"
	folder.Parent = assets
	return folder
end

local function extractAssetId(assetUri: string): number?
	if typeof(assetUri) ~= "string" then
		return nil
	end
	local digits = string.match(assetUri, "%d+")
	if not digits then
		return nil
	end
	local parsed = tonumber(digits)
	if not parsed or parsed <= 0 then
		return nil
	end
	return parsed
end

local function normalizeMesh(mesh: MeshPart, meshName: string, folder: Folder): ()
	local cloned = mesh:Clone()
	cloned.Name = meshName
	cloned.Anchored = true
	cloned.CanCollide = false
	cloned.CanTouch = false
	cloned.CanQuery = false
	cloned.CastShadow = false
	cloned.Material = Enum.Material.Neon
	cloned.Parent = folder
end

local function loadSinglePrefab(meshName: string, assetUri: string, folder: Folder): ()
	if not active or folder:FindFirstChild(meshName) then
		return
	end
	local assetId = extractAssetId(assetUri)
	if not assetId then
		return
	end
	local ok, loaded = pcall(InsertService.LoadAsset, InsertService, assetId)
	if not ok or typeof(loaded) ~= "Instance" then
		return
	end
	if active and not folder:FindFirstChild(meshName) then
		local meshPart = loaded:FindFirstChildWhichIsA("MeshPart", true)
		if meshPart then
			normalizeMesh(meshPart, meshName, folder)
		end
	end
	loaded:Destroy()
end

local function cleanup(): ()
	active = false
	initialized = false
end

function VFXPrefabLoader.init(): ()
	if initialized then
		return
	end
	initialized = true
	active = true
	local vfxFolder = ensureVfxFolder()
	for meshName, assetUri in AssetManifest.VFXMeshes do
		if not vfxFolder:FindFirstChild(meshName) then
			task.spawn(loadSinglePrefab, meshName, assetUri, vfxFolder)
		end
	end
	script.Destroying:Once(cleanup)
end

return table.freeze(VFXPrefabLoader)
