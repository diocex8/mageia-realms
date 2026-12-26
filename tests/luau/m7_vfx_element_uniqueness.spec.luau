--!strict
-- Pure Lune spec: verifies 7/7 elements share ZERO VFX textures, meshes, slashes or physics profiles.
local ElementVFXTextures = require("../../src/Shared/ElementVFXTextures")

local all = ElementVFXTextures.all()
local ELEMENTS = { "Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm" }

local function assertTrue(cond: boolean, msg: string)
	if not cond then
		error("FAIL: " .. msg, 2)
	end
end

local function isRealUri(uri: string): boolean
	return type(uri) == "string" and string.sub(uri, 1, 13) == "rbxassetid://" and uri ~= "rbxassetid://0"
end

local seenBurst, seenSparks, seenVapor, seenFlow, seenSlash, seenMesh, seenPhys = {}, {}, {}, {}, {}, {}, {}
local meshCount = 0

for _, elem in ELEMENTS do
	local spec = all[elem]
	assertTrue(spec ~= nil, "Missing profile for " .. elem)
	assertTrue(isRealUri(spec.Burst4x4), elem .. " Burst4x4 invalid")
	assertTrue(isRealUri(spec.Sparks4x4), elem .. " Sparks4x4 invalid")
	assertTrue(isRealUri(spec.Vapor4x4), elem .. " Vapor4x4 invalid")
	assertTrue(isRealUri(spec.FlowUV), elem .. " FlowUV invalid")
	assertTrue(isRealUri(spec.SlashUV), elem .. " SlashUV invalid")

	assertTrue(not seenBurst[spec.Burst4x4], "Shared Burst4x4 on " .. elem)
	assertTrue(not seenSparks[spec.Sparks4x4], "Shared Sparks4x4 on " .. elem)
	assertTrue(not seenVapor[spec.Vapor4x4], "Shared Vapor4x4 on " .. elem)
	assertTrue(not seenFlow[spec.FlowUV], "Shared FlowUV on " .. elem)
	assertTrue(not seenSlash[spec.SlashUV], "Shared SlashUV on " .. elem)

	seenBurst[spec.Burst4x4] = true
	seenSparks[spec.Sparks4x4] = true
	seenVapor[spec.Vapor4x4] = true
	seenFlow[spec.FlowUV] = true
	seenSlash[spec.SlashUV] = true

	assertTrue(#spec.Meshes == 3, elem .. " must define exactly 3 meshes")
	for _, meshName in spec.Meshes do
		assertTrue(not seenMesh[meshName], "Shared mesh " .. meshName .. " on " .. elem)
		seenMesh[meshName] = true
		meshCount += 1
	end

	local p = spec.Physics
	local sig = string.format(
		"%.2f|%.2f|%.1f|%.1f|%.1f|%.1f",
		p.mainLife[1],
		p.mainDrag,
		p.mainAccel[2],
		p.sparkAccel[2],
		p.vaporAccel[2],
		p.beamSpeed
	)
	assertTrue(not seenPhys[sig], "Identical Physics signature on " .. elem .. ": " .. sig)
	seenPhys[sig] = true
end

assertTrue(meshCount == 21, "Expected 21 unique meshes, got " .. tostring(meshCount))
print("[PASS] m7_vfx_element_uniqueness.spec.luau: 7/7 elements unique (21/21 meshes, 35/35 textures, 7/7 physics OK)")
