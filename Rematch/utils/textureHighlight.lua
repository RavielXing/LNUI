local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.textureHighlight = {}
local highlightFrame = CreateFrame("Frame",nil,UIParent,"RematchUseParentLevelTemplate")
highlightFrame:Hide()
local highlightPool = {}

function rematch.textureHighlight:Show(...)
    local numHighlights = select("#",...)
    local texture = select(1,...)
    local parentFrame = texture and texture:GetParent()

    if not parentFrame then
        return
    end

    highlightFrame:SetParent(parentFrame)
    highlightFrame:SetFrameStrata(parentFrame:GetFrameStrata())
    highlightFrame:SetFrameLevel(parentFrame:GetFrameLevel())
    highlightFrame:ClearAllPoints()
    highlightFrame:SetPoint("TOPLEFT",parentFrame,"TOPLEFT")
    highlightFrame:SetPoint("BOTTOMRIGHT",parentFrame,"BOTTOMRIGHT")
    local index = 1

    for i=1,numHighlights do
        local texture = select(i,...)

        if texture then
            if not highlightPool[index] then
                highlightPool[index] = highlightFrame:CreateTexture(nil,"ARTWORK")
            end

            local highlight = highlightPool[index]
            local drawLayer,textureSubLevel = texture:GetDrawLayer()
            highlight:ClearAllPoints()
            highlight:SetPoint("TOPLEFT",texture,"TOPLEFT")
            highlight:SetPoint("BOTTOMRIGHT",texture,"BOTTOMRIGHT")
            highlight:SetDrawLayer(drawLayer,textureSubLevel+1)
            highlight:SetTexture(texture:GetTexture())
            highlight:SetTexCoord(texture:GetTexCoord())
            highlight:SetDesaturated(C.HIGHLIGHT_DESATURATE and texture:IsDesaturated())
            highlight:SetVertexColor(C.HIGHLIGHT_VERTEX,C.HIGHLIGHT_VERTEX,C.HIGHLIGHT_VERTEX,C.HIGHLIGHT_ALPHA)
            highlight:SetBlendMode("ADD")
            highlight:SetShown(texture:IsShown())
            index = index + 1
        end
    end

    for i=index+1,#highlightPool do
        highlightPool[i]:Hide()
    end

    highlightFrame:Show()
end

function rematch.textureHighlight:Hide()
    highlightFrame:Hide()

    for _,highlight in ipairs(highlightPool) do
        highlight:Hide()
    end
end
