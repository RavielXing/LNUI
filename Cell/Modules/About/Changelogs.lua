local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local P = Cell.pixelPerfectFuncs

local changelogsFrame
local init

local function CreateChangelogsFrame()
    changelogsFrame = Cell.CreateMovableFrame("Cell "..L["Changelogs"], "CellChangelogsFrame", 400, 450, "DIALOG", 1, true)
    Cell.frames.changelogsFrame = changelogsFrame
    changelogsFrame:SetToplevel(true)

    Cell.CreateScrollFrame(changelogsFrame)
    changelogsFrame.scrollFrame:SetScrollStep(37)

    local content = CreateFrame("SimpleHTML", "CellChangelogsContent", changelogsFrame.scrollFrame.content)
    content:SetSpacing("h1", 9)
    content:SetSpacing("h2", 7)
    content:SetSpacing("p", 5)

    content:SetFontObject("h1", "GameFontNormalLarge")
    content:SetFontObject("h2", "GameFontNormal")
    content:SetFontObject("p", "ChatFontNormal")

    content:SetPoint("TOP", 0, -10)
    content:SetWidth(changelogsFrame:GetWidth() - 30)
    content:SetHyperlinkFormat("|H%s|h|cFFFFD100%s|r|h")

    local function Render(html)
        content:SetText("<html><body>" .. html .. "</body></html>")
        C_Timer.After(0, function()
            local height = content:GetContentHeight()
            content:SetHeight(height)
            changelogsFrame.scrollFrame.content:SetHeight(height + 30)
            P.PixelPerfectPoint(changelogsFrame)
        end)
    end

    changelogsFrame:SetScript("OnShow", function()
        Render(Cell.GetLatestNotice())
    end)

    content:SetScript("OnHyperlinkClick", function(self, linkData, link, button)
        if linkData == "notices" then
            Render(Cell.GetAllNotices())
        elseif linkData == "notice" then
            Render(Cell.GetLatestNotice())
        end
        changelogsFrame.scrollFrame:ResetScroll()
    end)
end

--lnui
function F:CheckWhatsNew(show)

    if show or CellDB["changelogsViewed"] ~= Cell.version then
        if not init then
            init = true
            CreateChangelogsFrame()
        end

        if changelogsFrame:IsShown() then
            changelogsFrame:Hide()
        else
            changelogsFrame:ClearAllPoints()
            changelogsFrame:SetPoint("CENTER")
            changelogsFrame:Hide()
        end
    end
end
