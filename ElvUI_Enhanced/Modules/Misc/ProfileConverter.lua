local E, L, V, P, G = unpack(ElvUI)
local PC = E:NewModule("Enhanced_ProfileConverter")
local D = E:GetModule("Distributor")
local DT = E:GetModule("DataTexts")

local LibBase64 = LibStub("LibBase64-1.0-ElvUI")
local LibCompress = LibStub("LibCompress")
local LibDeflate = E.Libs.Deflate

local pairs, ipairs, pcall, type, tonumber = pairs, ipairs, pcall, type, tonumber
local find, format, gmatch, gsub, match, trim = string.find, string.format, string.gmatch, string.gsub, string.match, string.trim
local tinsert = table.insert

-- Everything is converted to the settings of this version first and from there to the wanted one.
-- ELVUI: this version, RETAIL: retail, CLASSIC: retail on the classic clients, OLD: 6.09 and older
PC.source, PC.target = "AUTO", "ELVUI"

local isRetail = {RETAIL = true, CLASSIC = true}

local function GetPath(db, path)
	for key in gmatch(path, "[^%.]+") do
		if type(db) ~= "table" then return end

		local value = db[key]
		if value == nil then value = db[tonumber(key)] end

		db = value
	end

	return db
end

local function SetPath(db, path, value)
	local key
	for part in gmatch(path, "[^%.]+") do
		if key then
			if db[key] == nil then db[key] = {} end

			db = db[key]
			if type(db) ~= "table" then return end
		end

		key = tonumber(part) or part
	end

	db[key] = value
end

-- a.{b,c}.d -> a.b.d, a.c.d
local function Expand(path)
	local first, list, last = match(path, "^(.-){(.-)}(.*)$")
	if not first then return {path} end

	local paths = {}
	for name in gmatch(list, "[^,]+") do
		for _, expanded in ipairs(Expand(first..name..last)) do
			tinsert(paths, expanded)
		end
	end

	return paths
end

local function Copy(value)
	return type(value) == "table" and E:CopyTable({}, value) or value
end

-- names which changed after 6.09, "up" goes to the names of today
local function Rename(db, dataType, up)
	for old, new in gmatch(PC.Renames[dataType] or "", "(%S+) > (%S+)") do
		local olds, news = Expand(old), Expand(new)
		if up then
			for i, path in ipairs(olds) do
				local value = GetPath(db, path)
				if value ~= nil then
					SetPath(db, path, nil)

					for n = (#olds > 1 and i or 1), (#olds > 1 and i or #news) do
						if GetPath(db, news[n]) == nil then
							SetPath(db, news[n], Copy(value))
						end
					end
				end
			end
		else
			for i, path in ipairs(olds) do
				local value
				for n = (#olds > 1 and i or 1), (#olds > 1 and i or #news) do
					if value == nil then value = GetPath(db, news[n]) end
					SetPath(db, news[n], nil)
				end

				if value ~= nil then
					SetPath(db, path, value)
				end
			end
		end
	end
end

-- A profile only holds what differs from the defaults of its version. Where these defaults are different
-- the value has to be written into the profile, or it would look different in the other version.
local function AddDefaults(db, dataType, version, defaults)
	for path, value in gmatch(PC.Defaults[version] and PC.Defaults[version][dataType] or "", "(%S+) = ([^\n]+)") do
		if value == "true" then
			value = true
		elseif value == "false" then
			value = false
		else
			value = tonumber(value) or match(value, '^"(.*)"$')
		end

		for _, name in ipairs(Expand(path)) do
			if GetPath(db, name) == nil then
				if defaults then
					SetPath(db, name, Copy(GetPath(defaults, name)))
				else
					SetPath(db, name, value)
				end
			end
		end
	end
end

local function ForEachText(db, func)
	for key, value in pairs(db) do
		if type(value) == "table" then
			ForEachText(value, func)
		elseif type(value) == "string" and (key == "text_format" or key == "format" or key == "altPowerTextFormat") and find(value, "[", 1, true) then
			db[key] = func(value)
		end
	end
end

-- tags the other version does not have would be shown as text or cause errors
local function RemoveTags(text, hasTag)
	return trim((gsub(text, "%b[]", function(bracket)
		if not hasTag(gsub(match(bracket, "^%[(.-)%]$"), "^.*>", ""):gsub("<.*$", ""):gsub("%(.*$", "")) then
			return ""
		end
	end)))
end

local function HasTag(tag)
	return tag == "mouseover" or E.oUF.Tags.Methods[tag] ~= nil -- mouseover is not a real tag
end

local oldTags = {classcolor = "namecolor", perhp = "health:percent", perpp = "power:percent"}
local function OldText(text)
	text = gsub(text, "%b[]", function(bracket)
		local prefix, tag, suffix = "", match(bracket, "^%[(.-)%]$"), ""
		if find(tag, ">", 1, true) then prefix, tag = match(tag, "^(.*)>(.*)$") end
		if find(tag, "<", 1, true) then tag, suffix = match(tag, "^(.-)<(.*)$") end

		tag = gsub(tag, ":shortvalue", "")

		return prefix.."["..(oldTags[tag] or tag).."]"..suffix
	end)

	return RemoveTags(text, function(tag) return find(PC.OldTags, " "..tag.." ", 1, true) end)
end

-- [petbattle] and the others are not known here
local unknownStates = {petbattle = true, overridebar = true, possessbar = true}
local function FixState(state)
	local result = ""
	for part in gmatch(state, "[^;]+") do
		local conditions, action, hadConditions = "", trim(gsub(part, "%b[]", "")), false
		for list in gmatch(part, "%[([^%]]*)%]") do
			local kept, never = "", false
			for condition in gmatch(list, "[^,]+") do
				condition = trim(condition)

				if unknownStates[condition] then
					never = true
				elseif not unknownStates[match(condition, "^no(.+)$") or ""] then
					kept = kept..(kept ~= "" and "," or "")..condition
				end
			end

			hadConditions = true
			if not never then conditions = conditions.."["..kept.."]" end
		end

		if conditions ~= "" or not hadConditions then
			result = result..(result ~= "" and "; " or "")..conditions..(conditions ~= "" and " " or "")..action
		end
	end

	return result
end

local function FixVisibility(db)
	for key, value in pairs(db) do
		if type(value) == "table" then
			FixVisibility(value)
		elseif key == "visibility" and type(value) == "string" then
			db[key] = FixState(value)
		end
	end
end

local function SwapRunes(db) -- frost and unholy are the other way around on retail
	for _, module in ipairs({"unitframe", "nameplates"}) do
		local runes = GetPath(db, module..".colors.classResources.DEATHKNIGHT")
		if type(runes) == "table" then
			runes[2], runes[3] = runes[3], runes[2]
		end
	end
end

local function FromRetail(db)
	local units, movers = db.unitframe and db.unitframe.units, db.movers
	if units and (units.raid1 or units.raid2 or units.raid3) then
		units.raid, units.raid40 = units.raid1 or units.raid2, units.raid3
		units.raid1, units.raid2, units.raid3 = nil, nil, nil
	end

	for unit, info in pairs(units or {}) do
		if unit == "raid" or unit == "raid40" then info.visibility = nil end -- the sizes of the groups are different
		if info.castbar then info.castbar.insideInfoPanel = nil end -- not used anymore
	end

	if movers then
		movers.ElvUF_RaidMover = movers.ElvUF_Raid1Mover or movers.ElvUF_Raid2Mover or movers.ElvUF_RaidMover
		movers.ElvUF_Raid40Mover = movers.ElvUF_Raid3Mover or movers.ElvUF_Raid40Mover
		movers.ElvUF_Raid1Mover, movers.ElvUF_Raid2Mover, movers.ElvUF_Raid3Mover = nil, nil, nil
	end

	for _, name in ipairs({"panels", "battlePanel"}) do -- datatexts which are not in the game, the ones of other addons are not known yet
		for _, panel in pairs(db.datatexts and db.datatexts[name] or {}) do
			if type(panel) == "table" then
				for i, datatext in pairs(panel) do
					if type(i) == "number" and type(datatext) == "string" and datatext ~= "" and not match(datatext, "^LDB_") and not DT.RegisteredDataTexts[datatext] then
						panel[i] = nil
					end
				end
			end
		end
	end

	if db.general then db.general.cameraDistanceMax = nil end

	SwapRunes(db)
	FixVisibility(db)
end

local function ToRetail(db)
	local units, movers = db.unitframe and db.unitframe.units, db.movers
	if units then
		for _, unit in ipairs({"raid", "raid40"}) do
			if units[unit] then units[unit].visibility = nil end
		end

		units.raid1, units.raid2, units.raid3 = units.raid, Copy(units.raid), units.raid40
		units.raid, units.raid40 = nil, nil

		if units.raid2 then units.raid2.numGroups = nil end
	end

	if movers then
		movers.ElvUF_Raid1Mover, movers.ElvUF_Raid2Mover, movers.ElvUF_Raid3Mover = movers.ElvUF_RaidMover, movers.ElvUF_RaidMover, movers.ElvUF_Raid40Mover
		movers.ElvUF_RaidMover, movers.ElvUF_Raid40Mover = nil, nil
	end

	if db.general then db.general.cameraDistanceMax = nil end

	SwapRunes(db)
end

local reactions = {BAD = 1, NEUTRAL = 4, GOOD = 5}
local plateUnits = {"FRIENDLY_PLAYER", "ENEMY_PLAYER", "FRIENDLY_NPC", "ENEMY_NPC"}
local plateFormats = {["deficit"] = "DEFICIT", ["current%-max%-percent"] = "CURRENT_MAX_PERCENT", ["current%-max"] = "CURRENT_MAX", ["current%-percent"] = "CURRENT_PERCENT", ["current"] = "CURRENT", ["percent"] = "PERCENT"}
local plateOrder = {"deficit", "current%-max%-percent", "current%-max", "current%-percent", "current", "percent"}
local ttModifiers = {HIDE = "ALL", SHOW = "NONE"}
local auraBarSort = {TIME_REMAINING = "TIME_REMAINING", DURATION = "TIME_DURATION"}

-- the way back of the conversions ElvUI does
local function ToOld(db)
	local full = E:CopyTable(E:CopyTable({}, P), db)

	-- the bars 2, 3, 5 and 6 switched places
	db.convertPages = nil
	if not db.actionbar then db.actionbar = {} end
	for new, old in pairs({bar2 = "bar6", bar3 = "bar5", bar5 = "bar2", bar6 = "bar3"}) do
		db.actionbar[old] = full.actionbar[new]
	end

	local movers = db.movers
	if movers then
		movers.ElvAB_2, movers.ElvAB_3, movers.ElvAB_5, movers.ElvAB_6 = movers.ElvAB_5, movers.ElvAB_6, movers.ElvAB_3, movers.ElvAB_2
	end

	local colors = GetPath(db, "unitframe.colors.reaction")
	if colors then
		for name, id in pairs(reactions) do
			colors[name] = colors[id] and full.unitframe.colors.reaction[id]
		end

		for id = 1, 8 do colors[id] = nil end
	end

	if GetPath(db, "unitframe.modifiers") then
		local modifier = "NONE"
		for key, value in pairs(full.unitframe.modifiers) do
			if value == "Blacklist" then modifier = key end
		end

		db.unitframe.auraBlacklistModifier, db.unitframe.modifiers = modifier, nil
	end

	for unit, info in pairs(db.unitframe and db.unitframe.units or {}) do
		local bar = full.unitframe.units[unit]
		if info.castbar and info.castbar.overlayOnFrame ~= nil then
			info.castbar.insideInfoPanel, info.castbar.overlayOnFrame = info.castbar.overlayOnFrame == "InfoPanel", nil
		end

		if info.aurabar and (info.aurabar.sortMethod or info.aurabar.sortDirection) and bar then
			local sort = auraBarSort[bar.aurabar.sortMethod] or bar.aurabar.sortMethod
			if sort == "INDEX" or sort == "PLAYER" then
				sort = "NONE"
			elseif sort ~= "NAME" and bar.aurabar.sortDirection == "DESCENDING" then
				sort = sort.."_REVERSE"
			end

			info.aurabar.sort, info.aurabar.sortMethod, info.aurabar.sortDirection = sort, nil, nil
		end

		if GetPath(info, "health.smoothbars") then db.unitframe.smoothbars = true end
	end

	for _, unit in ipairs(plateUnits) do
		local info = GetPath(db, "nameplates.units."..unit)
		if info then
			local text = GetPath(info, "health.text.format")
			if text then
				info.health.text.format = nil

				for _, name in ipairs(plateOrder) do
					if find(text, "health:"..name) or (name == "percent" and find(text, "perhp", 1, true)) then
						info.health.text.format = plateFormats[name]
						break
					end
				end
			end

			if GetPath(info, "name.format") then
				info.name.abbrev, info.name.format = find(info.name.format, "abbrev", 1, true) and true or false, nil
			end

			if GetPath(info, "health.smoothbars") then db.nameplates.smoothbars = true end
		end
	end

	local target = GetPath(db, "nameplates.units.TARGET")
	if target and target.arrowScale then
		target.arrowSize, target.arrowScale = E:Round(target.arrowScale * 64), nil
	end

	local tooltip = db.tooltip
	if tooltip then
		if tooltip.itemCount then
			local count = full.tooltip.itemCount
			tooltip.itemCount = (count.bags and count.bank and "BOTH") or (count.bags and "BAGS_ONLY") or (count.bank and "BANK_ONLY") or "NONE"
		end

		for key, value in pairs(tooltip.visibility or {}) do
			tooltip.visibility[key] = ttModifiers[value] or value
		end
	end

	Rename(db, "profile")
	ForEachText(db, OldText)
end

-- lets ElvUI convert the settings of older versions, on copies of its tables
local function Upgrade(dataType, data)
	local db, global, private, character = E.db, E.global, E.private, ElvCharacterDB

	E.db, E.global, E.private = E:CopyTable({}, P), E:CopyTable({}, G), E:CopyTable({}, V)
	ElvCharacterDB = {ConvertKeybindings = true} -- the key bindings are not part of a profile

	local target = (dataType == "private" and "private") or (dataType == "global" and "global") or "db"
	E:CopyTable(E[target], data)

	local success, result = pcall(function()
		E:DBConvert()
		E:DBConvertDev()

		return E[target]
	end)

	E.db, E.global, E.private, ElvCharacterDB = db, global, private, character

	return success and result
end

local defaultsOf = {profile = P, private = V, global = G}

-- settings which do not exist in this version
local function CountUnknown(data, defaults, generated)
	local count = 0
	for key, value in pairs(data) do
		local keep = type(generated) == "table" and generated[key]
		if keep ~= true then
			if defaults[key] == nil then
				count = count + 1
			elseif type(value) == "table" and type(defaults[key]) == "table" then
				count = count + CountUnknown(value, defaults[key], keep)
			end
		end
	end

	return count
end

local retailMarks = {"unitframe.units.raid1", "unitframe.units.raid2", "unitframe.units.raid3", "movers.ElvUF_Raid1Mover", "movers.ElvUF_Raid2Mover", "movers.ElvUF_Raid3Mover", "nameplates.units.PLAYER", "databars.honor", "databars.azerite", "actionbar.extraActionButton", "actionbar.zoneActionButton"}
local function FindSource(dataType, data, noPrefix)
	for _, path in ipairs(retailMarks) do
		if GetPath(data, path) ~= nil then return "RETAIL" end
	end

	if noPrefix then return "OLD" end

	for old in gmatch(PC.Renames[dataType] or "", "(%S+) > ") do
		for _, path in ipairs(Expand(old)) do
			if GetPath(data, path) ~= nil then return "OLD" end
		end
	end

	-- exports only have settings which their version knows, plugins have their own table
	local defaults = defaultsOf[dataType]
	for key, value in pairs(defaults and data or {}) do
		if type(value) == "table" and type(defaults[key]) == "table" and D.GeneratedKeys[dataType][key] ~= true and CountUnknown(value, defaults[key], D.GeneratedKeys[dataType][key]) > 0 then
			return "RETAIL"
		end
	end

	return "ELVUI"
end

function PC:ToCurrent(dataType, data, source)
	local defaults = defaultsOf[dataType]
	if not defaults then return data, 0 end -- filters are the same

	Rename(data, dataType, true)

	if dataType == "profile" and isRetail[source] then
		FromRetail(data)
	end

	AddDefaults(data, dataType, source)

	data = Upgrade(dataType, data)
	if not data then return end

	if dataType == "profile" then
		ForEachText(data, function(text) return RemoveTags(text, HasTag) end)
	end

	local removed = CountUnknown(data, defaults, D.GeneratedKeys[dataType])

	return E:RemoveTableDuplicates(data, defaults, D.GeneratedKeys[dataType]), removed
end

function PC:FromCurrent(dataType, data, target)
	local defaults = defaultsOf[dataType]
	if not defaults then return data end

	AddDefaults(data, dataType, target, defaults)

	if dataType == "profile" then
		if isRetail[target] then
			ToRetail(data)
		else
			ToOld(data)
		end
	elseif target == "OLD" then
		Rename(data, dataType)
	end

	return data
end

local function Deflate(text)
	return LibDeflate:CompressDeflate(text, {level = 5})
end

-- profiles exported before there was a prefix
local function DecodeOld(text)
	local decoded = LibBase64:IsBase64(text) and LibBase64:Decode(text)
	local serialized = decoded and LibCompress:Decompress(decoded)

	-- same content as !E1!, so ElvUI can read it from there
	return serialized and "!E1!"..LibDeflate:EncodeForPrint(Deflate(serialized))
end

-- string.format would cut short binary data at the first zero
local function Join(dataType, dataKey, text)
	return text.."::"..dataType..(dataType == "profile" and "::"..dataKey or "")
end

local function EncodeE2(dataType, dataKey, data)
	return "!E2!"..E:EncodeBase64(Deflate(Join(dataType, dataKey, E:SerializeCBOR(data))))
end

local encode = {
	ELVUI = EncodeE2,
	RETAIL = EncodeE2,
	CLASSIC = EncodeE2,
	E1 = function(dataType, dataKey, data) return "!E1!"..LibDeflate:EncodeForPrint(Deflate(Join(dataType, dataKey, D:Serialize(data)))) end,
	OLD = function(dataType, dataKey, data) return LibBase64:Encode(LibCompress:Compress(Join(dataType, dataKey, D:Serialize(data)))) end
}

local function Convert(text, source, target)
	local noPrefix = not match(text, "^[!{]")
	if noPrefix then
		text = DecodeOld(text)
	end

	if not text then return end

	local dataType, dataKey, data = D:Decode(text)
	if not dataType or type(data) ~= "table" then return end

	if source == "AUTO" then
		source = FindSource(dataType, data, noPrefix)
	end

	local removed = 0
	local wanted = target == "E1" and "ELVUI" or target
	if source ~= wanted then
		if source ~= "ELVUI" then
			data, removed = PC:ToCurrent(dataType, data, source)
		end

		if data and wanted ~= "ELVUI" then
			data = PC:FromCurrent(dataType, data, wanted)
		end
	end

	return data and encode[target](dataType, dataKey, data), source, removed
end

function PC:Convert(text)
	self.text = trim(text or "")
	self.result, self.failed, self.found, self.removed = nil, nil, nil, nil

	if self.text == "" then return end

	local success, result, found, removed = pcall(Convert, self.text, self.source, self.target)
	if success and result then
		self.result, self.found, self.removed = result, found, removed
	else
		self.failed = true
	end
end

function PC:SetSource(value)
	self.source = value
	self:Convert(self.text)
end

function PC:SetTarget(value)
	self.target = value
	self:Convert(self.text)
end

function PC:GetText()
	return self.result or self.text or ""
end

PC.Versions = {
	ELVUI = L["This version (7)"],
	E1 = L["This version, older text format (!E1!)"],
	RETAIL = L["Retail"],
	CLASSIC = L["Retail, classic clients"],
	OLD = L["6.09 and older"]
}

function PC:GetStatus()
	if self.failed then
		return "|cffff0000"..L["This is not a valid profile string."].."|r"
	elseif self.result then
		local text = "|cff00ff00"..L["Converted. Copy the text below."].."|r\n"..format(L["The profile is from: %s"], self.Versions[self.found])

		if self.removed and self.removed > 0 then
			text = text.."\n"..format(L["%d settings were left out because this version does not have them."], self.removed)
		end

		return text
	end

	return L["Paste an exported profile below and accept it."]
end
