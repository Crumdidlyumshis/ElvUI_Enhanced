local E, L, V, P, G = unpack(ElvUI)
local FC = E:NewModule('Enhanced_FogClear', 'AceHook-3.0')

local _G = _G
local pairs = pairs
local ceil, fmod, floor = math.ceil, math.fmod, math.floor
local format, len, lower, sub = string.format, string.len, string.lower, string.sub
local tinsert, twipe = table.insert, table.wipe

local GetMapInfo = GetMapInfo
local GetMapOverlayInfo = GetMapOverlayInfo
local GetNumMapOverlays = GetNumMapOverlays

local worldMapCache = {}
local discoveredOverlays = {}

local function UpdateOverlayTextures(frame, frameName, textureCache, scale, r, g, b, alpha)
	local mapFileName = GetMapInfo()

	if not mapFileName then
		for i = 1, #textureCache do
			textureCache[i]:Hide()
		end

		return
	end

	local pathPrefix = [[Interface\WorldMap\]]..mapFileName..[[\]]
	local overlayMap = FC.Overlays and FC.Overlays[mapFileName]
	local numOverlays = GetNumMapOverlays()
	local pathLen = len(pathPrefix) + 1

	if not overlayMap then
		overlayMap = {}
	end

	for i = 1, numOverlays do
		local texName, texWidth, texHeight, offsetX, offsetY = GetMapOverlayInfo(i)

		if texName then
			texName = sub(texName, pathLen)

			if lower(texName) ~= 'pixelfix' then
				discoveredOverlays[texName] = true

				if not overlayMap[texName] then
					local texID = texWidth + texHeight * 2^10 + offsetX * 2^20 + offsetY * 2^30

					if texID ~= 0 and texID ~= 131200 then
						overlayMap[texName] = texID
					end
				end
			end
		end
	end

	local textureCount = 0
	local numTextures = #textureCache

	for texName, texID in pairs(overlayMap) do
		local textureName = pathPrefix .. texName
		local textureWidth, textureHeight, offsetX, offsetY = fmod(texID, 2^10), fmod(floor(texID / 2^10), 2^10), fmod(floor(texID / 2^20), 2^10), floor(texID / 2^30)

		local numTexturesWide = ceil(textureWidth / 256)
		local numTexturesTall = ceil(textureHeight / 256)

		local neededTextures = textureCount + (numTexturesWide * numTexturesTall)

		if neededTextures > numTextures then
			for j = numTextures + 1, neededTextures do
				tinsert(textureCache, (frame:CreateTexture(format(frameName, j), 'ARTWORK')))
			end

			numTextures = neededTextures
			FC.NUM_WORLDMAP_OVERLAYS = numTextures
			NUM_WORLDMAP_OVERLAYS = numTextures
		end

		local texture, texturePixelWidth, textureFileWidth, texturePixelHeight, textureFileHeight

		for j = 1, numTexturesTall do
			if j < numTexturesTall then
				texturePixelHeight = 256
				textureFileHeight = 256
			else
				texturePixelHeight = fmod(textureHeight, 256)
				textureFileHeight = 16

				if texturePixelHeight == 0 then
					texturePixelHeight = 256
				end

				while textureFileHeight < texturePixelHeight do
					textureFileHeight = textureFileHeight * 2
				end
			end

			for k = 1, numTexturesWide do
				textureCount = textureCount + 1
				texture = textureCache[textureCount]

				if k < numTexturesWide then
					texturePixelWidth = 256
					textureFileWidth = 256
				else
					texturePixelWidth = fmod(textureWidth, 256)
					textureFileWidth = 16

					if texturePixelWidth == 0 then
						texturePixelWidth = 256
					end

					while textureFileWidth < texturePixelWidth do
						textureFileWidth = textureFileWidth * 2
					end
				end

				texture:Size(texturePixelWidth * scale, texturePixelHeight * scale)
				texture:Point('TOPLEFT', (offsetX + (256 * (k - 1))) * scale, -(offsetY + (256 * (j - 1))) * scale)
				texture:SetTexCoord(0, texturePixelWidth / textureFileWidth, 0, texturePixelHeight / textureFileHeight)
				texture:SetTexture(format('%s%d', textureName, ((j - 1) * numTexturesWide) + k))

				if discoveredOverlays[texName] then
					texture:SetDrawLayer('ARTWORK')
					texture:SetVertexColor(1, 1, 1)
					texture:SetAlpha(1)
				else
					texture:SetDrawLayer('BORDER')
					texture:SetVertexColor(r, g, b)
					texture:SetAlpha(alpha * 1)
				end

				texture:Show()
			end
		end
	end

	for i = textureCount + 1, numTextures do
		textureCache[i]:Hide()
	end

	twipe(discoveredOverlays)
end

function FC:UpdateWorldMapOverlays()
	if not WorldMapFrame:IsShown() then return end

	if NUM_WORLDMAP_OVERLAYS > self.NUM_WORLDMAP_OVERLAYS then
		for i = self.NUM_WORLDMAP_OVERLAYS + 1, NUM_WORLDMAP_OVERLAYS do
			tinsert(worldMapCache, i, _G[format('WorldMapOverlay%d', i)])
		end

		self.NUM_WORLDMAP_OVERLAYS = NUM_WORLDMAP_OVERLAYS
	end

	local color = E.db.enhanced.map.fogClear.color
	UpdateOverlayTextures(WorldMapDetailFrame, 'WorldMapOverlay%d', worldMapCache, 1, color.r, color.g, color.b, color.a)
end

function FC:UpdateFog()
	if E.db.enhanced.map.fogClear.enable then
		self:SecureHook('WorldMapFrame_Update', 'UpdateWorldMapOverlays')

		twipe(worldMapCache)
		self.NUM_WORLDMAP_OVERLAYS = 0

		if WorldMapFrame:IsShown() then
			self:UpdateWorldMapOverlays()
		end
	else
		self:UnhookAll()

		for i = 1, NUM_WORLDMAP_OVERLAYS do
			local tex = _G[format('WorldMapOverlay%d', i)]
			tex:SetDrawLayer('ARTWORK')
			tex:SetVertexColor(1, 1, 1)
			tex:SetAlpha(1)
		end

		for i = 1, #worldMapCache do
			worldMapCache[i]:Hide()
		end

		if WorldMapFrame:IsShown() then
			WorldMapFrame_Update()
		end
	end
end

function FC:Initialize()
	local _, _, _, enabled, _, reason = GetAddOnInfo('Mapster')
	if reason ~= 'MISSED' and enabled then return end

	if not E.db.enhanced.map.fogClear.enable then return end

	self:UpdateFog()
end

local function InitializeCallback()
	FC:Initialize()
end

E:RegisterModule(FC:GetName(), InitializeCallback)