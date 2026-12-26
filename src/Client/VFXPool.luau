--!strict
-- Object Pool cliente en Workspace/MageiaVFXPool: Meshes, 4-Phase BurstNodes, Trails y GroundSlabs.
local ReplicatedStorage, Workspace = game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)
local VFXPool = {}
local PARK_CFRAME, SLAB_KEYS = CFrame.new(0, -500, 0), { "GroundSlab_A", "GroundSlab_B", "GroundSlab_C" }
local MAX_MESH_PER_KEY, MAX_BURST_NODES, MAX_GROUND_SLABS = 6, 18, 24
local poolFolder: Folder?, meshPools: { [string]: { BasePart } } = nil, {}
local burstPool: { BasePart }, slabPool: { BasePart } = {}, {}

function VFXPool.ensureFolder(): Folder
	if poolFolder and poolFolder.Parent then
		return poolFolder
	end
	local found = Workspace:FindFirstChild("MageiaVFXPool")
	if not (found and found:IsA("Folder")) then
		found = Instance.new("Folder")
		found.Name, found.Parent = "MageiaVFXPool", Workspace
	end
	poolFolder = found :: Folder
	return poolFolder :: Folder
end
local function findPrefab(meshKey: string): MeshPart?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local prefab = assets and assets:FindFirstChild("VFX") and assets.VFX:FindFirstChild(meshKey)
	return (prefab and prefab:IsA("MeshPart")) and prefab or nil
end
local function makeBasePart(name: string, castShadow: boolean): Part
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CastShadow = name, true, castShadow
	part.CanCollide, part.CanTouch, part.CanQuery, part.Transparency, part.CFrame = false, false, false, 1, PARK_CFRAME
	return part
end
function VFXPool.applyScrollTexture(part: BasePart, textureUri: string): ()
	if part:IsA("MeshPart") then
		part.TextureID = textureUri
	end
	part.Material = Enum.Material.ForceField
end
local function attachTravelEmitter(part: BasePart): ()
	local em = Instance.new("ParticleEmitter")
	em.Name, em.Rate, em.LightEmission, em.LightInfluence = "TravelEmitter", 0, 1, 0
	em.Texture = AssetManifest.VFX.ArcaneImpact_4x4
	em.Lifetime, em.Speed = NumberRange.new(0.22, 0.42), NumberRange.new(2, 8)
	em.SpreadAngle = Vector2.new(45, 45)
	em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0) })
	em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	pcall(function()
		em.FlipbookLayout, em.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	end)
	em.Parent = part
end
local function createPooledMesh(meshKey: string): BasePart
	local prefab = findPrefab(meshKey)
	local part: BasePart = prefab and prefab:Clone() or makeBasePart("Pooled_" .. meshKey, false)
	if not prefab and part:IsA("Part") then
		local ring = string.find(meshKey, "Ring") or string.find(meshKey, "Crown") or string.find(meshKey, "Vortex")
		part.Shape = ring and Enum.PartType.Cylinder or Enum.PartType.Ball
	end
	part.Name, part.Anchored, part.CastShadow = "Pooled_" .. meshKey, true, false
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	VFXPool.applyScrollTexture(part, AssetManifest.VFX.EnergyFlow_UV)
	part.Transparency, part.CFrame, part.Parent = 1, PARK_CFRAME, VFXPool.ensureFolder()
	attachTravelEmitter(part)
	return part
end
function VFXPool.acquireMesh(meshKey: string): BasePart
	local bucket = meshPools[meshKey]
	return (bucket and #bucket > 0) and (table.remove(bucket) :: BasePart) or createPooledMesh(meshKey)
end
function VFXPool.releaseMesh(meshKey: string, part: BasePart): ()
	if not part.Parent then
		return
	end
	local em = part:FindFirstChild("TravelEmitter")
	if em and em:IsA("ParticleEmitter") then
		em.Rate = 0
	end
	VFXPool.resetTrail(part)
	part.Transparency, part.CFrame = 1, PARK_CFRAME
	local bucket = meshPools[meshKey] or {}
	meshPools[meshKey] = bucket
	if #bucket < MAX_MESH_PER_KEY then
		bucket[#bucket + 1] = part
	else
		part:Destroy()
	end
end
function VFXPool.ensureTrail(part: BasePart, offset: number): Trail
	local existing = part:FindFirstChildOfClass("Trail")
	if existing then
		existing:Clear()
		existing.Enabled = true
		return existing
	end
	local attA, attB = Instance.new("Attachment"), Instance.new("Attachment")
	attA.Position, attB.Position, attA.Parent, attB.Parent =
		Vector3.new(0, offset, 0), Vector3.new(0, -offset, 0), part, part
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.LightEmission, trail.FaceCamera =
		attA, attB, 0.26, 0.92, true
	trail.Texture, trail.TextureLength, trail.Parent = AssetManifest.VFX.BeamCore_UV, 3.5, part
	return trail
end
function VFXPool.resetTrail(part: BasePart): ()
	local trail = part:FindFirstChildOfClass("Trail")
	if trail then
		trail.Enabled = false
		trail:Clear()
	end
end
local function makeEmitter(node: BasePart, name: string, lightEmit: number, drag: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name, emitter.Rate, emitter.LightEmission, emitter.Drag = name, 0, lightEmit, drag
	emitter.LightInfluence, emitter.Parent = 0, node
	return emitter
end
local function createBurstNode(): BasePart
	local node = makeBasePart("PooledBurstNode", false)
	node.Size = Vector3.one * 0.4
	local charge = makeEmitter(node, "ChargeEmitter", 0.85, 5.0)
	charge.SpreadAngle, charge.Lifetime, charge.Speed =
		Vector2.new(180, 180), NumberRange.new(0.18, 0.34), NumberRange.new(-10, -4)
	local core = makeEmitter(node, "CoreEmitter", 1.0, 8.0)
	core.ZOffset, core.Lifetime, core.Speed = 2, NumberRange.new(0.08, 0.16), NumberRange.new(0, 2)
	local main = makeEmitter(node, "MainEmitter", 0.92, 3.5)
	main.ZOffset = 1
	local sparks = makeEmitter(node, "SparksEmitter", 1.0, 2.6)
	sparks.ZOffset, sparks.Orientation, sparks.Acceleration =
		0.5, Enum.ParticleOrientation.VelocityParallel, Vector3.new(0, -34, 0)
	sparks.SpreadAngle, sparks.Lifetime, sparks.Speed =
		Vector2.new(180, 180), NumberRange.new(0.32, 0.65), NumberRange.new(16, 38)
	local smoke = makeEmitter(node, "SmokeEmitter", 0.12, 4.2)
	smoke.ZOffset, smoke.Acceleration, smoke.LightInfluence = -1.5, Vector3.new(0, 3.5, 0), 0.35
	smoke.Lifetime, smoke.Speed, smoke.SpreadAngle =
		NumberRange.new(0.55, 1.05), NumberRange.new(3, 9), Vector2.new(180, 180)
	local light = Instance.new("PointLight")
	light.Name, light.Enabled, light.Range, light.Parent = "FlashLight", false, 20, node
	node.Parent = VFXPool.ensureFolder()
	return node
end
function VFXPool.setActiveTimeScale(scale: number): ()
	local folder = poolFolder
	if not folder then
		return
	end
	local safeScale = math.clamp(scale, 0, 1)
	for _, desc in folder:GetDescendants() do
		if desc:IsA("ParticleEmitter") then
			desc.TimeScale = safeScale
		end
	end
end
function VFXPool.acquireBurstNode(): BasePart
	return (#burstPool > 0) and (table.remove(burstPool) :: BasePart) or createBurstNode()
end
function VFXPool.releaseBurstNode(node: BasePart): ()
	if not node.Parent then
		return
	end
	local light = node:FindFirstChild("FlashLight")
	if light and light:IsA("PointLight") then
		light.Enabled, light.Brightness = false, 0
	end
	node.CFrame = PARK_CFRAME
	if #burstPool < MAX_BURST_NODES then
		burstPool[#burstPool + 1] = node
	else
		node:Destroy()
	end
end
function VFXPool.acquireGroundSlab(variantIndex: number?): BasePart
	if #slabPool > 0 then
		return table.remove(slabPool) :: BasePart
	end
	local key = SLAB_KEYS[((variantIndex or 1) - 1) % #SLAB_KEYS + 1]
	local prefab = findPrefab(key)
	local slab: BasePart = prefab and prefab:Clone() or makeBasePart("PooledGroundSlab", true)
	if slab:IsA("MeshPart") then
		slab.TextureID = ""
	end
	slab.Name, slab.Anchored, slab.CastShadow, slab.Parent = "Pooled_" .. key, true, true, VFXPool.ensureFolder()
	slab.CanCollide, slab.CanTouch, slab.CanQuery, slab.Transparency, slab.CFrame = false, false, false, 1, PARK_CFRAME
	return slab
end
function VFXPool.releaseGroundSlab(slab: BasePart): ()
	if slab.Parent then
		slab.Transparency, slab.CFrame = 1, PARK_CFRAME
		if #slabPool < MAX_GROUND_SLABS then
			slabPool[#slabPool + 1] = slab
		else
			slab:Destroy()
		end
	end
end
function VFXPool.destroy(): ()
	table.clear(meshPools)
	table.clear(burstPool)
	table.clear(slabPool)
	if poolFolder and poolFolder.Parent then
		poolFolder:Destroy()
	end
	poolFolder = nil
end
script.Destroying:Once(VFXPool.destroy)
return table.freeze(VFXPool)
