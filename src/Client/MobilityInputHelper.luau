--!strict
-- Lectura de input 8-dir (WASD relativo a cámara + fallback Touch/Gamepad) y detección de pendiente para Slide.
local UserInputService, Workspace = game:GetService("UserInputService"), game:GetService("Workspace")

local MobilityInputHelper = {}

function MobilityInputHelper.readMoveInput(hum: Humanoid): (Vector3, Vector3, Vector2)
	local cam = Workspace.CurrentCamera
	local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
	local right = cam and cam.CFrame.RightVector or Vector3.new(1, 0, 0)
	local ix = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
		- (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
	local iy = (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
		- (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
	if ix == 0 and iy == 0 and hum.MoveDirection.Magnitude > 0.1 then
		local flat = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
		return look, right, Vector2.new(flat:Dot(right), flat:Dot(look))
	end
	return look, right, Vector2.new(ix, iy)
end

function MobilityInputHelper.isDownhill(char: Model, root: BasePart, dir: Vector3): boolean
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { char }
	local here = Workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	local ahead = Workspace:Raycast(root.Position + dir * 4, Vector3.new(0, -8, 0), params)
	return (here ~= nil and ahead ~= nil) and (here.Position.Y - ahead.Position.Y) > 0.35
end

return table.freeze(MobilityInputHelper)
