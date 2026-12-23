--!strict
-- Resolución de metadata VFX para M1 elemental, Block, Parry, GuardBreak y hechizos (35/35).
local RS = game:GetService("ReplicatedStorage")
local AssetManifest = require(RS.Shared.AssetManifest)
local SpellDefinitions = require(RS.Shared.SpellDefinitions)
local ContentProvider = game:GetService("ContentProvider")

local VFXMetaResolver = {}

function VFXMetaResolver.resolve(spellId: string): (string, string, number)
	if spellId == "Evasive_Break" then
		return "Lightning", "Shield", 0
	elseif spellId == "ManaStep" then
		return "Wind", "Dash", 0
	elseif spellId == "Parry_Success" then
		return "Lightning", "GuardBreak", 0
	end
	local m1Elem, m1Step = string.match(spellId, "^M1_(%w+)_(%d+)$")
	if m1Elem and m1Step then
		local isFin = tonumber(m1Step) == 4
		return m1Elem, isFin and "AoE" or "Projectile", isFin and 18 or 9
	end
	local blockElem = string.match(spellId, "^Block_(%w+)$")
	if blockElem then
		return blockElem, "Shield", 0
	end
	local gbElem = string.match(spellId, "^GuardBreak_(%w+)$")
	if gbElem then
		return gbElem, "GuardBreak", 0
	end
	local def = SpellDefinitions[spellId]
	if def then
		return def.Element, def.Delivery, def.Damage
	end
	return "Fire", "Projectile", 0
end

function VFXMetaResolver.preloadFlipbooks(): ()
	local emitters: { Instance } = {}
	for _, uri in AssetManifest.VFX do
		if typeof(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0" then
			local pe = Instance.new("ParticleEmitter")
			pe.Texture, pe.FlipbookLayout = uri, Enum.ParticleFlipbookLayout.Grid4x4
			pe.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			emitters[#emitters + 1] = pe
		end
	end
	if #emitters > 0 then
		pcall(ContentProvider.PreloadAsync, ContentProvider, emitters)
		for _, inst in emitters do
			inst:Destroy()
		end
	end
end

return table.freeze(VFXMetaResolver)
