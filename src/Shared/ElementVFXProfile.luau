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
	Windup = { Color3.fromRGB(80, 170, 240), Color3.fromRGB(20, 50, 100) },
	Release = Color3.fromRGB(150, 225, 255),
	Travel = Color3.fromRGB(60, 140, 230),
	Impact = Color3.fromRGB(190, 240, 255),
	SoundId = "rbxassetid://0",
	PitchMin = 0.90,
	PitchMax = 1.10,
	CameraShake = 0.6,
}

ElementVFX.Wind = {
	Windup = { Color3.fromRGB(180, 235, 205), Color3.fromRGB(30, 75, 60) },
	Release = Color3.fromRGB(225, 250, 235),
	Travel = Color3.fromRGB(140, 215, 180),
	Impact = Color3.fromRGB(205, 245, 220),
	SoundId = "rbxassetid://0",
	PitchMin = 0.94,
	PitchMax = 1.08,
	CameraShake = 0.5,
}

ElementVFX.Ice = {
	Windup = { Color3.fromRGB(175, 225, 255), Color3.fromRGB(30, 65, 105) },
	Release = Color3.fromRGB(230, 248, 255),
	Travel = Color3.fromRGB(135, 200, 250),
	Impact = Color3.fromRGB(210, 240, 255),
	SoundId = "rbxassetid://0",
	PitchMin = 0.92,
	PitchMax = 1.08,
	CameraShake = 0.8,
}

ElementVFX.Mist = {
	Windup = { Color3.fromRGB(205, 215, 230), Color3.fromRGB(50, 60, 80) },
	Release = Color3.fromRGB(240, 245, 255),
	Travel = Color3.fromRGB(170, 190, 215),
	Impact = Color3.fromRGB(225, 235, 250),
	SoundId = "rbxassetid://0",
	PitchMin = 0.95,
	PitchMax = 1.05,
	CameraShake = 0.4,
}

ElementVFX.Storm = {
	Windup = { Color3.fromRGB(210, 180, 255), Color3.fromRGB(60, 40, 105) },
	Release = Color3.fromRGB(240, 230, 255),
	Travel = Color3.fromRGB(170, 140, 250),
	Impact = Color3.fromRGB(225, 210, 255),
	SoundId = "rbxassetid://0",
	PitchMin = 0.90,
	PitchMax = 1.10,
	CameraShake = 1.1,
}

function ElementVFX.getProfile(element: string)
	return ElementVFX[element] or ElementVFX.Fire
end

return table.freeze(ElementVFX)
