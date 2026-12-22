--!strict
-- Precarga silenciosa de prefabs MeshPart de Blender (VFX + Gólem + Cristal + Lajas de cráter).
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)

local VFXPrefabLoader = {}

local BLENDER_TO_STUD = 1 / 0.28
local RUNTIME_PROPS = { "ArcaneGolemBody", "ManaCrystalFaceted", "GroundSlab_A", "GroundSlab_B", "GroundSlab_C" }
local active = false
local initialized = false

local function ensureVfxFolder(): Folder
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets or not assets:IsA("Folder") then
		local created = Instance.new("Folder")
		created.Name, created.Parent = "Assets", ReplicatedStorage
		assets = created
	end
	local vfx = assets:FindFirstChild("VFX")
	if vfx and vfx:IsA("Folder") then
		return vfx
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "VFX", assets
	return folder
end

local function extractAssetId(assetUri: string): number?
	if typeof(assetUri) ~= "string" then
		return nil
	end
	local digits = string.match(assetUri, "%d+")
	local parsed = digits and tonumber(digits) or nil
	if not parsed or parsed <= 0 then
		return nil
	end
	return parsed
end

local function configurePropMesh(cloned: MeshPart, meshName: string): ()
	cloned.Material = Enum.Material.SmoothPlastic
	cloned.Size = cloned.Size * BLENDER_TO_STUD
	if string.sub(meshName, 1, 10) == "GroundSlab" then
		cloned.TextureID = ""
		cloned.CastShadow = true
	else
		cloned.TextureID = AssetManifest.ArenaProps.TrimSheet
	end
end

local function normalizeMesh(mesh: MeshPart, meshName: string, folder: Folder, isProp: boolean): ()
	local cloned = mesh:Clone()
	cloned.Name, cloned.Anchored = meshName, true
	cloned.CanCollide, cloned.CanTouch, cloned.CanQuery, cloned.CastShadow = false, false, false, false
	if isProp then
		configurePropMesh(cloned, meshName)
	else
		cloned.Material = Enum.Material.ForceField
	end
	cloned.Parent = folder
end

local function loadSinglePrefab(meshName: string, assetUri: string, folder: Folder, isProp: boolean): ()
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
			normalizeMesh(meshPart, meshName, folder, isProp)
		end
	end
	loaded:Destroy()
end

local function cleanup(): ()
	active, initialized = false, false
end

function VFXPrefabLoader.init(): ()
	if initialized then
		return
	end
	initialized, active = true, true
	local vfxFolder = ensureVfxFolder()
	for meshName, assetUri in AssetManifest.VFXMeshes do
		if not vfxFolder:FindFirstChild(meshName) then
			task.spawn(loadSinglePrefab, meshName, assetUri, vfxFolder, false)
		end
	end
	for _, propName in RUNTIME_PROPS do
		local uri = (AssetManifest.ArenaProps :: any)[propName]
		if typeof(uri) == "string" and not vfxFolder:FindFirstChild(propName) then
			task.spawn(loadSinglePrefab, propName, uri, vfxFolder, true)
		end
	end
	script.Destroying:Once(cleanup)
end

return table.freeze(VFXPrefabLoader)
