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

local function bindCamera(scale: UIScale, touch: boolean, cameraRef: { Value: Camera? }): () -> ()
	local viewportConnections = {}

	local function connectViewport()
		local camera = cameraRef.Value
		if camera then
			viewportConnections[#viewportConnections + 1] = camera
				:GetPropertyChangedSignal("ViewportSize")
				:Connect(function()
					applyScale(scale, camera, touch)
				end)
		end
	end

	connectViewport()
	local cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		cleanupConnections(viewportConnections)
		table.clear(viewportConnections)
		cameraRef.Value = workspace.CurrentCamera
		applyScale(scale, cameraRef.Value, touch)
		connectViewport()
	end)

	return function()
		cleanupConnections(viewportConnections)
		cameraConnection:Disconnect()
	end
end

function ScreenScaler.attach(screenGui: ScreenGui): () -> ()
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local scale = createScale(screenGui)
	local cameraRef = { Value = workspace.CurrentCamera }
	local touch = game:GetService("UserInputService").TouchEnabled
	applyScale(scale, cameraRef.Value, touch)
	local cleanupCamera = bindCamera(scale, touch, cameraRef)

	screenGui.Destroying:Once(cleanupCamera)
	return cleanupCamera
end

return table.freeze(ScreenScaler)
