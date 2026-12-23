--!strict
-- Helper de Soft-Lock cliente para CombatDepthController (resolución de objetivo + Highlight).
local Players, ReplicatedStorage, Workspace =
	game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local UITheme = require(ReplicatedStorage.Shared.UITheme)
local CombatBalanceMath = require(ReplicatedStorage.Shared.Logic.CombatBalanceMath)

local SoftLockHelper = {}
local SOFT_LOCK_RANGE, SOFT_LOCK_MAX_DEG = 70.0, 28.0
local lockedModel: Model?, lockHighlight: Highlight? = nil, nil

local function getAliveRoot(model: Model): BasePart?
	local hum, root = model:FindFirstChildOfClass("Humanoid"), model:FindFirstChild("HumanoidRootPart")
	if not hum or not root or not root:IsA("BasePart") or hum.Health <= 0 then
		return nil
	end
	return hum:GetState() ~= Enum.HumanoidStateType.Dead and root or nil
end

function SoftLockHelper.clear(): ()
	lockedModel = nil
	if lockHighlight then
		lockHighlight:Destroy()
		lockHighlight = nil
	end
end

local function pickBestTarget(origin: Vector3, look: Vector3): Model?
	local bestModel: Model?, bestWeight = nil, 0
	local function check(model: Model): ()
		local root = getAliveRoot(model)
		local offset = root and (root.Position - origin)
		if not offset or offset.Magnitude > SOFT_LOCK_RANGE or offset.Magnitude <= 1e-3 then
			return
		end
		local deg = math.deg(math.acos(math.clamp(offset.Unit:Dot(look), -1, 1)))
		local weight = CombatBalanceMath.computeSoftLockWeight(deg, SOFT_LOCK_MAX_DEG)
		if weight > bestWeight then
			bestModel, bestWeight = model, weight
		end
	end
	for _, plr in Players:GetPlayers() do
		if plr ~= Players.LocalPlayer and plr.Character then
			check(plr.Character)
		end
	end
	local dummies = Workspace:FindFirstChild("DojoDummies")
	for _, child in dummies and dummies:GetChildren() or {} do
		if child:IsA("Model") then
			check(child)
		end
	end
	return bestModel
end

function SoftLockHelper.toggle(origin: Vector3, look: Vector3, blocked: boolean): Model?
	if blocked or lockedModel then
		SoftLockHelper.clear()
		return nil
	end
	lockedModel = pickBestTarget(origin, look)
	if lockedModel then
		local hl = Instance.new("Highlight")
		hl.Name, hl.Adornee, hl.FillColor = "SoftLockHighlight", lockedModel, UITheme.DivineGold
		hl.OutlineColor, hl.FillTransparency, hl.OutlineTransparency = UITheme.RunicCrystal, 0.85, 0.15
		hl.Parent = lockedModel
		lockHighlight = hl
	end
	return lockedModel
end

function SoftLockHelper.getTarget(): Model?
	return lockedModel
end

function SoftLockHelper.getAim(origin: Vector3, defaultAim: Vector3): Vector3
	local root = lockedModel and lockedModel.Parent and getAliveRoot(lockedModel)
	local offset = root and (root.Position - origin)
	if not offset or offset.Magnitude > SOFT_LOCK_RANGE or offset.Magnitude <= 1e-3 then
		SoftLockHelper.clear()
		return defaultAim
	end
	return defaultAim:Lerp(offset.Unit, 0.35).Unit
end

function SoftLockHelper.validateRange(origin: Vector3, alive: boolean): ()
	local root = lockedModel and lockedModel.Parent and getAliveRoot(lockedModel)
	if lockedModel and (not alive or not root or (root.Position - origin).Magnitude > SOFT_LOCK_RANGE) then
		SoftLockHelper.clear()
	end
end

return table.freeze(SoftLockHelper)
