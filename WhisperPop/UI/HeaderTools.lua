------------------------------------------------------------
-- HeaderTools.lua — main window gear + search strip
------------------------------------------------------------

local IsShiftKeyDown = IsShiftKeyDown
local strtrim = strtrim
local strlower = strlower
local gmatch = string.gmatch
local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local SETTINGS = SETTINGS

local addon = WhisperPop
local L = addon.L

BINDING_HEADER_WHISPERPOP_TITLE = "WhisperPop"
BINDING_NAME_WHISPERPOP_TOGGLE = L["toggle frame"]

local popFrame = addon.frame

local function WhisperPop_SetHeaderIconTooltipOwner(self)
	local left = self:GetLeft()
	if left and left > 500 then
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	else
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	end
end

local function CreateHeaderIconButton(parent, name, tex, size)
	local b = CreateFrame("Button", name, parent)
	b:SetSize(size, size)
	b:SetNormalTexture(tex)
	b:SetHighlightTexture(tex, "ADD")
	return b
end

local SEARCH_ICON_FALLBACK = "Interface\\Icons\\INV_Misc_SearchLens"

local function CreateHeaderAtlasButton(parent, name, atlasName, size)
	local b = CreateFrame("Button", name, parent)
	b:SetSize(size, size)
	local nt = b:CreateTexture(nil, "ARTWORK")
	nt:SetSize(size, size)
	nt:SetPoint("CENTER")
	local okAtlas = atlasName and nt.SetAtlas and pcall(nt.SetAtlas, nt, atlasName)
	if not okAtlas then
		nt:SetTexture(SEARCH_ICON_FALLBACK)
	end
	b:SetNormalTexture(nt)
	local ht = b:CreateTexture(nil, "HIGHLIGHT")
	ht:SetBlendMode("ADD")
	ht:SetSize(size, size)
	ht:SetPoint("CENTER")
	if not (atlasName and ht.SetAtlas and pcall(ht.SetAtlas, ht, atlasName)) then
		ht:SetTexture(SEARCH_ICON_FALLBACK)
	end
	b:SetHighlightTexture(ht)
	return b
end

local configButton = CreateHeaderIconButton(popFrame, popFrame:GetName().."Config", "Interface\\Buttons\\UI-OptionsButton", 16)
configButton:SetPoint("TOPLEFT", 7, -9)
configButton.icon = configButton:GetNormalTexture()

local searchToggleBtn = CreateHeaderAtlasButton(popFrame, popFrame:GetName().."SearchToggle", "common-search-magnifyingglass", 14)
searchToggleBtn:SetPoint("LEFT", configButton, "RIGHT", 4, 0)
searchToggleBtn.icon = searchToggleBtn:GetNormalTexture()

local searchStrip = CreateFrame("Frame", popFrame:GetName().."SearchStrip", popFrame, "BackdropTemplate")
addon.searchStrip = searchStrip
searchStrip:SetBackdrop({ bgFile = addon.BACKGROUND, tile = true, tileSize = 16, edgeFile = addon.BORDER, edgeSize = 16, insets = { left = 5, right = 5, top = 5, bottom = 5 } })
searchStrip:SetHeight(30)
searchStrip:SetPoint("BOTTOMLEFT", popFrame, "TOPLEFT", 0, 2)
searchStrip:SetPoint("BOTTOMRIGHT", popFrame, "TOPRIGHT", 0, 2)
searchStrip:Hide()

local clearSearchBtn = CreateFrame("Button", nil, searchStrip)
clearSearchBtn:SetSize(23, 23)
clearSearchBtn:SetPoint("RIGHT", -8, 0)
clearSearchBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
local clearLbl = clearSearchBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
clearLbl:SetPoint("CENTER", 0, 0)
local cfFont, cfSize = clearLbl:GetFont()
if cfFont and cfSize then
	clearLbl:SetFont(cfFont, cfSize + 5, "")
end
clearLbl:SetText("×")

local searchEdit = CreateFrame("EditBox", searchStrip:GetName().."Edit", searchStrip)
searchEdit:SetMultiLine(false)
searchEdit:SetMaxLetters(200)
searchEdit:SetAutoFocus(false)
searchEdit:SetFontObject("ChatFontNormal")
searchEdit:SetHeight(20)
searchEdit:SetPoint("LEFT", 10, 0)
searchEdit:SetPoint("RIGHT", clearSearchBtn, "LEFT", -6, 0)

searchEdit:SetScript("OnEnterPressed", function(self)
	local raw = strtrim(self:GetText() or "")
	if raw == "" then
		addon._searchNeedleLower = nil
	else
		addon._searchNeedleLower = strlower(raw)
	end
	addon:RefreshSearchListBinding()
	self:ClearFocus()
end)

searchEdit:SetScript("OnEscapePressed", function(self)
	self:ClearFocus()
end)

clearSearchBtn:SetScript("OnClick", function()
	searchEdit:SetText("")
	addon._searchNeedleLower = nil
	addon:RefreshSearchListBinding()
	local mf = addon.messageFrame
	if mf and mf:IsShown() and mf.GetCurrentConversationData and mf.CommitConversationMessages then
		local data = mf:GetCurrentConversationData()
		if data then
			mf:CommitConversationMessages(data)
		end
	end
end)

searchToggleBtn:SetScript("OnClick", function()
	if searchStrip:IsShown() then
		searchStrip:Hide()
	else
		searchStrip:Show()
		searchEdit:SetFocus()
	end
end)

searchToggleBtn:SetScript("OnEnter", function(self)
	WhisperPop_SetHeaderIconTooltipOwner(self)
	GameTooltip:ClearLines()
	GameTooltip:AddLine(L["search title"])
	for line in gmatch(L["search toggle tooltip"] or "", "[^\r\n]+") do
		GameTooltip:AddLine(line, 1, 1, 1, true)
	end
	GameTooltip:Show()
end)

searchToggleBtn:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)

popFrame:HookScript("OnHide", function()
	searchStrip:Hide()
end)

configButton:SetScript("OnEnter", function(self)
	WhisperPop_SetHeaderIconTooltipOwner(self)
	GameTooltip:ClearLines()
	GameTooltip:AddLine(SETTINGS)
	GameTooltip:AddLine(L["settings tooltip 1"], 1, 1, 1, 1)
	GameTooltip:AddLine(L["settings tooltip 2"], 1, 1, 1, 1)
	GameTooltip:Show()
end)

configButton:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)

configButton:SetScript("OnClick", function()
	if IsShiftKeyDown() then
		addon:PopupShowConfirm(L["clear all confirm"], addon.Clear, addon)
	else
		addon.optionFrame:Open()
	end
end)
