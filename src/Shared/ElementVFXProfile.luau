--!strict
-- Perfiles visuales y sonoros desacoplados del motor: cambiar arte NO toca el combate.

local ElementVFX = {}

ElementVFX.Fire = {
	Windup = { Color3.fromRGB(255, 150, 60), Color3.fromRGB(120, 30, 10) },
	Release = Color3.fromRGB(255, 210, 120),
	Travel = Color3.fromRGB(240, 90, 40),
	Impact = Color3.fromRGB(255, 170, 70),
	SoundId = "rbxassetid://0",
	PitchMin = 0.92,
	PitchMax = 1.08,
	CameraShake = 1.0,
}

ElementVFX.Lightning = {
	Windup = { Color3.fromRGB(180, 215, 255), Color3.fromRGB(40, 70, 150) },
	Release = Color3.fromRGB(235, 245, 255),
	Travel = Color3.fromRGB(130, 180, 255),
	Impact = Color3.fromRGB(220, 235, 255),
	SoundId = "rbxassetid://0",
	PitchMin = 0.94,
	PitchMax = 1.06,
	CameraShake = 0.7,
}

ElementVFX.Water = {
	Windup = { Color3.fromRGB(120, 210, 245), Color3.fromRGB(15, 60, 100) },
	Release = Color3.fromRGB(210, 245, 255),
	Travel = Color3.fromRGB(60, 170, 225),
	Impact = Color3.fromRGB(160, 230, 255),
	SoundId = "rbxassetid://0",
	PitchMin = 0.90,
	PitchMax = 1.10,
	CameraShake = 0.6,
}

function ElementVFX.getProfile(element: string)
	return ElementVFX[element] or ElementVFX.Fire
end

return ElementVFX
