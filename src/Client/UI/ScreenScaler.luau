--!strict
-- Escalado multidispositivo: aplica la matemática pura al ScreenGui raíz.
local ScreenScaleMath = require(game.ReplicatedStorage.Shared.Logic.ScreenScaleMath)

local ScreenScaler = {}

local function createScale(screenGui: ScreenGui): UIScale
	local scale = Instance.new("UIScale")
	scale.Name = "HudScale"
	scale.Parent = screenGui
	return scale
end

local function applyScale(scale: UIScale, camera: Camera?, touch: boolean): ()
	if camera then
		local size = camera.ViewportSize
		scale.Scale = ScreenScaleMath.computeScale(size.X, size.Y, touch)
	end
end

local function cleanupConnections(connections: { RBXScriptConnection }): ()
	for _, connection in connections do
		connection:Disconnect()
	end
end

function ScreenScaler.attach(screenGui: ScreenGui): () -> ()
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local scale = createScale(screenGui)
	local camera = workspace.CurrentCamera
	local touch = game:GetService("UserInputService").TouchEnabled
	local connections = {}
	applyScale(scale, camera, touch)

	if camera then
		connections[#connections + 1] = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyScale(scale, camera, touch)
		end)
	end
	connections[#connections + 1] = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		camera = workspace.CurrentCamera
		applyScale(scale, camera, touch)
	end)

	local function cleanup()
		cleanupConnections(connections)
	end
	screenGui.Destroying:Once(cleanup)
	return cleanup
end

return table.freeze(ScreenScaler)
