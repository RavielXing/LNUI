-- 独立小窗的外壳：挂在UIParent下，能拖、不出屏幕、按Esc关，暴雪深色对话框边配深色底。
-- 只管外壳；大小、位置、标题、内容都由调用方放。建好时是藏着的。
--     name：全局名，必须给（Esc按名字找窗口）；
--     closable：右上角要不要叉，叉在window.CloseButton。
local UI = LibStub('FoehnUI-1.0')

local tinsert = table.insert

local BG_R, BG_G, BG_B, BG_A = 0.012, 0.012, 0.016, 1
local CLOSE_INSET = 4

local function CloseOnClick(button)
    button:GetParent():Hide()
end

function UI:NewWindow(name, closable)
    local window = CreateFrame('Frame', name, UIParent)
    window:SetFrameStrata('DIALOG')
    window:SetToplevel(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag('LeftButton')
    window:SetScript('OnDragStart', window.StartMoving)
    window:SetScript('OnDragStop', window.StopMovingOrSizing)
    window:SetClampedToScreen(true)
    window:Hide()

    local bg = window:CreateTexture(nil, 'BACKGROUND')
    bg:SetAllPoints()
    bg:SetColorTexture(BG_R, BG_G, BG_B, BG_A)
    -- 边框跟窗口同一层级，窗口自己的字和按钮才在边框上面。
    local border = CreateFrame('Frame', nil, window, 'SecureDialogBorderDarkTemplate')
    border:SetAllPoints()
    border:SetFrameLevel(window:GetFrameLevel())

    if closable then
        local close = CreateFrame('Button', nil, window, 'UIPanelCloseButtonNoScripts')
        close:SetPoint('TOPRIGHT', -CLOSE_INSET, -CLOSE_INSET)
        close:SetScript('OnClick', CloseOnClick)
        window.CloseButton = close
    end

    tinsert(UISpecialFrames, name)
    return window
end
