local E, L, V, P, G = unpack(ElvUI)
local PC = E:NewModule("Enhanced_ProfileConverter")
local D = E:GetModule("Distributor")

local LibBase64 = LibStub("LibBase64-1.0-ElvUI")
local LibCompress = LibStub("LibCompress")
local LibDeflate = E.Libs.Deflate

local pcall, type = pcall, type
local match, trim = string.match, string.trim

PC.format = "E2"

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

local encode = {
	E2 = function(dataType, dataKey, data) return "!E2!"..E:EncodeBase64(Deflate(Join(dataType, dataKey, E:SerializeCBOR(data)))) end,
	E1 = function(dataType, dataKey, data) return "!E1!"..LibDeflate:EncodeForPrint(Deflate(Join(dataType, dataKey, D:Serialize(data)))) end,
	OLD = function(dataType, dataKey, data) return LibBase64:Encode(LibCompress:Compress(Join(dataType, dataKey, D:Serialize(data)))) end
}

local function Convert(text, target)
	if not match(text, "^[!{]") then
		text = DecodeOld(text)
	end

	if not text then return end

	local dataType, dataKey, data = D:Decode(text)
	if dataType and type(data) == "table" then
		return encode[target](dataType, dataKey, data)
	end
end

function PC:Convert(text)
	self.source = trim(text or "")
	self.result, self.failed = nil, nil

	if self.source == "" then return end

	local success, result = pcall(Convert, self.source, self.format)
	if success and result then
		self.result = result
	else
		self.failed = true
	end
end

function PC:SetFormat(value)
	self.format = value
	self:Convert(self.source)
end

function PC:GetText()
	return self.result or self.source or ""
end

function PC:GetStatus()
	if self.failed then
		return "|cffff0000"..L["This is not a valid profile string."].."|r"
	elseif self.result then
		return "|cff00ff00"..L["Converted. Copy the text below."].."|r"
	end

	return L["Paste an exported profile below and accept it."]
end
