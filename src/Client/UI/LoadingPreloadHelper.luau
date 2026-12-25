--!strict
-- Precarga asíncrona no bloqueante de assets críticos para LoadingScreen (cero Grid4x4 sobre UV).
local ContentProvider, ReplicatedStorage = game:GetService("ContentProvider"), game:GetService("ReplicatedStorage")
local AssetManifest = require(ReplicatedStorage.Shared.AssetManifest)

local LoadingPreloadHelper = {}

local function hasAsset(assetId: any): boolean
	return typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0"
end

local function buildBatch(): { Instance }
	local batch: { Instance } = {}
	local ui, audio = AssetManifest.UI, AssetManifest.Audio
	local images = {
		AssetManifest.Wordmarks.Title,
		ui.AstrolabeRingOuter,
		ui.AstrolabeRingInner,
		ui.LobbyLogoHalo,
		ui.ElementCoreSigil,
		AssetManifest.Icons.Fire_1,
		AssetManifest.EconomyIcons.Essences,
	}
	for _, uri in images do
		if hasAsset(uri) then
			local img = Instance.new("ImageLabel")
			img.Image = uri
			batch[#batch + 1] = img
		end
	end
	for _, uri in { audio.InterfaceClick, audio.Hit1 } do
		if hasAsset(uri) then
			local snd = Instance.new("Sound")
			snd.SoundId = uri
			batch[#batch + 1] = snd
		end
	end
	return batch
end

function LoadingPreloadHelper.run(onProgress: (number) -> (), onComplete: (() -> ())?): ()
	task.spawn(function()
		local batch = buildBatch()
		local total, loaded = math.max(1, #batch), 0
		if #batch > 0 then
			pcall(ContentProvider.PreloadAsync, ContentProvider, batch, function()
				loaded += 1
				onProgress(0.55 + 0.45 * (loaded / total))
			end)
			for _, inst in batch do
				inst:Destroy()
			end
		end
		onProgress(1.0)
		if onComplete then
			onComplete()
		end
	end)
end

return table.freeze(LoadingPreloadHelper)
