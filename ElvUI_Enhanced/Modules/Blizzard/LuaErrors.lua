local E, L, V, P, G = unpack(ElvUI)
if E:GetModule("ElvUI_Enhanced"):IsOffInGlobal("luaErrors") then return end

local mod = E:GetModule("Enhanced_Blizzard")
local S = E:GetModule("Skins")

local _G = _G

local CreateFrame = CreateFrame
local IsAddOnLoaded, LoadAddOn = IsAddOnLoaded, LoadAddOn

local BUTTON_WIDTH, BUTTON_HEIGHT, BUTTON_SPACING = 75, 23, 2

local function CreateArrow(frame, id, direction)
	local button = CreateFrame("Button", nil, frame)
	button:Size(BUTTON_HEIGHT)
	button:SetID(id)
	button:SetNormalTexture([[Interface\Buttons\UI-SpellbookIcon-]]..direction..[[Page-Up]])
	button:SetPushedTexture([[Interface\Buttons\UI-SpellbookIcon-]]..direction..[[Page-Down]])
	button:SetDisabledTexture([[Interface\Buttons\UI-SpellbookIcon-]]..direction..[[Page-Disabled]])
	button:SetScript("OnClick", _G.ScriptErrorsFrameButton_OnClick)

	return button
end

-- the window of the lua errors like retail: reload, first, previous, index, next, last and close
function mod:LuaErrors()
	if not IsAddOnLoaded("Blizzard_DebugTools") then
		LoadAddOn("Blizzard_DebugTools")
	end

	local frame = _G.ScriptErrorsFrame
	local firstButton, lastButton = frame.firstButton, frame.lastButton
	if not firstButton or not lastButton then return end -- added by ElvUI

	local reload = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	reload:Size(BUTTON_WIDTH + 10, BUTTON_HEIGHT)
	reload:Point("BOTTOMLEFT", 8, 8)
	reload:SetText(L["Reload UI"])
	reload:SetScript("OnClick", _G.ReloadUI)
	frame.reload = reload

	firstButton:ClearAllPoints()
	firstButton:Point("BOTTOMLEFT", reload, "BOTTOMRIGHT", BUTTON_SPACING, 0)
	firstButton:Size(BUTTON_WIDTH, BUTTON_HEIGHT)

	frame.close:Size(BUTTON_WIDTH, BUTTON_HEIGHT)
	lastButton:ClearAllPoints()
	lastButton:Point("BOTTOMRIGHT", frame.close, "BOTTOMLEFT", -BUTTON_SPACING, 0)
	lastButton:Size(BUTTON_WIDTH, BUTTON_HEIGHT)

	-- arrows instead of the wide buttons, the game turns the ones stored here on and off
	frame.previous:Hide()
	frame.next:Hide()
	frame.previous = CreateArrow(frame, 2, "Prev")
	frame.next = CreateArrow(frame, 1, "Next")

	frame.indexLabel:ClearAllPoints()
	frame.indexLabel:Point("BOTTOM", 5, 12)
	frame.previous:Point("RIGHT", frame.indexLabel, "LEFT", -BUTTON_SPACING, 0)
	frame.next:Point("LEFT", frame.indexLabel, "RIGHT", BUTTON_SPACING, 0)

	_G.ScriptErrorsFrameScrollFrameText:SetMaxLetters(0) -- long errors were cut off at 4000 letters

	if E.private.skins.blizzard.enable and E.private.skins.blizzard.debug then
		S:HandleButton(reload)
		S:HandleButton(firstButton)
		S:HandleButton(lastButton)
		S:HandleNextPrevButton(frame.previous, "left")
		S:HandleNextPrevButton(frame.next, "right")
	end

	if frame.index then -- there was an error already, otherwise it updates when it opens
		_G.ScriptErrorsFrame_UpdateButtons()
	end
end
