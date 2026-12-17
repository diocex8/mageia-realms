--!strict
-- Motor central de microinteracciones. Toda vista lo usa; ninguna vista anima por su cuenta.

local TweenService = game:GetService("TweenService")

local UIAnimator = {}

local HOVER_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local RELEASE_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function crearEscala(instancia: GuiObject): UIScale
	local existente = instancia:FindFirstChildOfClass("UIScale")
	if existente then
		return existente
	end
	local escala = Instance.new("UIScale")
	escala.Name = "AnimScale"
	escala.Parent = instancia
	return escala
end

function UIAnimator.bindInteractiveButton(boton: GuiButton, colorAcento: Color3): ()
	local escala = crearEscala(boton)
	local borde = boton:FindFirstChildOfClass("UIStroke")
	if not borde then
		borde = Instance.new("UIStroke")
		borde.Name = "AnimStroke"
		borde.Thickness = 2
		borde.Parent = boton
	end

	boton.MouseEnter:Connect(function()
		TweenService:Create(escala, HOVER_INFO, { Scale = 1.06 }):Play()
		borde.Color = colorAcento
	end)
	boton.MouseLeave:Connect(function()
		TweenService:Create(escala, RELEASE_INFO, { Scale = 1 }):Play()
	end)
	boton.MouseButton1Down:Connect(function()
		TweenService:Create(escala, PRESS_INFO, { Scale = 0.94 }):Play()
	end)
	boton.MouseButton1Up:Connect(function()
		TweenService:Create(escala, RELEASE_INFO, { Scale = 1.06 }):Play()
	end)
end

function UIAnimator.animarBarrido(mascara: GuiObject, segundos: number): ()
	local destino = mascara.Size
	mascara.Size = UDim2.fromScale(1, 1)
	TweenService:Create(mascara, TweenInfo.new(segundos, Enum.EasingStyle.Linear), { Size = destino }):Play()
end

return UIAnimator
