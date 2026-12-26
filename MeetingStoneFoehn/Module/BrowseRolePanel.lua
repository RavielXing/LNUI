BuildEnv(...)

-- 浏览页“自动进组”右边的“职责”小按钮：点开一个小拓展窗，三个职责图标（坦克、治疗、输出）可以勾。
-- 改的是暴雪申请框里那三个职责勾（GetLFGRoles/SetLFGRoles），跟申请框里是同一份；队长标记原样带回去。

-- 顺序同暴雪申请框：坦克、治疗、输出。id是ROLE_DESCRIPTION<编号>用的。
local ROLE_ITEMS = {
    { key = 'TANK', id = 2, dialogButton = 'TankButton' },
    { key = 'HEALER', id = 3, dialogButton = 'HealerButton' },
    { key = 'DAMAGER', id = 1, dialogButton = 'DamagerButton' },
}
local ICON_SIZE = 48
local ICON_GAP = 20
local PANEL_PAD = 14
local PANEL_HEIGHT = ICON_SIZE + PANEL_PAD * 2
local ROLE_BACKGROUND_PAD = 16
-- 置顶冻结条那套层级最深：条、行、格子、成员模板逐层+1，最高到列表本体+11。
local LIST_LEVEL_MARGIN = 20

-- 职责图标后面垫的背景圈，比图标大一圈。
local function AddRoleBackground(button, role)
    local background = button:CreateTexture(nil, 'BACKGROUND')
    background:SetPoint('CENTER')
    background:SetAtlas(GetBackgroundForRole(role), true)
    background:SetSize(button:GetWidth() + ROLE_BACKGROUND_PAD, button:GetHeight() + ROLE_BACKGROUND_PAD)
end

-- 本职业当不了的职责置灰、不勾，跟暴雪申请框只列能选的是同一个判据。
local function SyncRoleChecks(checks)
    local canTank, canHeal, canDamage = C_LFGList.GetAvailableRoles()
    local _, tank, healer, dps = GetLFGRoles()
    local function Sync(check, available, on)
        available = available == true
        check:SetEnabled(available)
        check:SetChecked(available and on == true)
        check:GetParent():GetNormalTexture():SetDesaturated(not available)
    end
    Sync(checks.TANK, canTank, tank)
    Sync(checks.HEALER, canHeal, healer)
    Sync(checks.DAMAGER, canDamage, dps)
end

-- 把三个勾写回LFG职责。队长标记只读回来原样传回去，不改它。
local function CommitRoleChecks(checks)
    local leader = GetLFGRoles()
    SetLFGRoles(leader == true, checks.TANK:GetChecked() == true,
        checks.HEALER:GetChecked() == true, checks.DAMAGER:GetChecked() == true)
end

function BrowsePanel:InitRolePanel()
    local button = UI:CreatePressButton(self)
    button:SetHeight(20)
    button:SetNormalFontObject('GameFontNormal')
    button:SetHighlightFontObject('GameFontHighlight')
    button:SetDisabledFontObject('GameFontDisable')
    button:SetText(L['职责'])
    button:SetWidth(math.max(40, math.ceil(button:GetFontString():GetStringWidth()) + 16))
    button:SetPoint('LEFT', self.AutoJoinCheckBox.Text, 'RIGHT', 8, 0)
    button:SetScript('OnClick', function()
        UI:SetSlideShown(self.RolePanel, not UI:IsSlideShown(self.RolePanel))
    end)

    -- 普通对话框边框：SimplePanelTemplate的金属角一张64×64，这么矮的窗上下两角会叠在一起。
    local panel = CreateFrame('Frame', nil, self, 'BackdropTemplate')
    local width = ICON_SIZE * #ROLE_ITEMS + ICON_GAP * (#ROLE_ITEMS - 1) + PANEL_PAD * 2
    panel:SetSize(width, PANEL_HEIGHT)
    -- 水平居中在职责按钮的中线上（TOP对着按钮BOTTOM，中点对齐）；往下开，别往上挡队伍列表。
    panel:SetPoint('TOP', button, 'BOTTOM', 0, -4)
    panel:SetFrameLevel(self.ActivityList:GetFrameLevel() + LIST_LEVEL_MARGIN)
    panel:EnableMouse(true)
    panel:SetBackdrop({
        bgFile = 'Interface\\Buttons\\WHITE8X8',
        edgeFile = 'Interface\\DialogFrame\\UI-DialogBox-Border',
        tile = false, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    panel:SetBackdropColor(0, 0, 0, 1)
    panel:Hide()

    local checks = {}
    for i, role in ipairs(ROLE_ITEMS) do
        local roleButton = CreateFrame('Button', nil, panel)
        roleButton:SetSize(ICON_SIZE, ICON_SIZE)
        roleButton:SetPoint('TOPLEFT', panel, 'TOPLEFT', PANEL_PAD + (i - 1) * (ICON_SIZE + ICON_GAP), -PANEL_PAD)
        roleButton:SetNormalAtlas(GetIconForRole(role.key, false), TextureKitConstants.IgnoreAtlasSize)
        AddRoleBackground(roleButton, role.key)
        roleButton:SetScript('OnEnter', function(frame)
            GameTooltip:SetOwner(frame, 'ANCHOR_RIGHT')
            GameTooltip:SetText(_G['ROLE_DESCRIPTION' .. role.id] or role.key, nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        roleButton:SetScript('OnLeave', GameTooltip_Hide)

        local check = UI:GetClass('CheckBox'):New(roleButton)
        check:SetPoint('BOTTOMLEFT', -5, -5)
        check:SetScript('OnClick', function()
            if check:GetChecked() then
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            else
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
            end
            CommitRoleChecks(checks)
        end)
        roleButton:SetScript('OnClick', function()
            check:Click()
        end)
        checks[role.key] = check
    end

    -- 暴雪手动申请框里那三颗职责图标也垫上同样的背景。
    for _, role in ipairs(ROLE_ITEMS) do
        AddRoleBackground(LFGListApplicationDialog[role.dialogButton], role.key)
    end

    panel:HookScript('OnShow', function()
        SyncRoleChecks(checks)
    end)
    -- 开着时别处（暴雪申请框）改了职责也要跟上，不然下一次点会把三个旧勾一起写回去。
    panel:RegisterEvent('LFG_ROLE_UPDATE')
    panel:SetScript('OnEvent', function()
        if panel:IsShown() then
            SyncRoleChecks(checks)
        end
    end)
    UI:EnableSlide(panel, true)

    self.RoleButton = button
    self.RolePanel = panel
end
