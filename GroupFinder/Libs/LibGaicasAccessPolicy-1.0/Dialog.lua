local provider = ...
local Lib = LibStub and LibStub:GetLibrary("LibGaicasAccessPolicy-1.0", true)
if not Lib then return end
if (Lib.dialogVersion or 0) >= 6 then return end
Lib.dialogVersion = 6
local S = Lib.state
local BUTTON_TEXTURE = "Interface\\AddOns\\" .. provider .. "\\Libs\\LibGaicasAccessPolicy-1.0\\Buttons.png"
-- GroupFinder's current no-icon confirmation profile and red/gold button art.
local STYLE = {width = 420, padding = 24, minHeight = 132,
    logoSize = 64, logoCenterInset = 9, logoBodyGap = 11, bottomInset = 32, messageSize = 18,
    actionGap = 20, buttonWidth = 72, buttonHeight = 22, buttonFontSize = 14}

local function playSound(key)
    local sound = SOUNDKIT and SOUNDKIT[key]
    if sound and type(PlaySound) == "function" then pcall(PlaySound, sound) end
end
local function chinese()
    local locale = GetLocale and GetLocale()
    return locale == "zhCN" or locale == "zhTW"
end

local function text(frame, template, size)
    local label = frame:CreateFontString(nil, "OVERLAY", template)
    local font = _G[template]
    if font and font.GetFont then
        local path = font:GetFont()
        if path then label:SetFont(path, size, "") end
    end
    label:SetWordWrap(true)
    label:SetNonSpaceWrap(true)
    label:SetJustifyV("MIDDLE")
    return label
end

local function createCloseButton(frame)
    -- No UIPanelButtonTemplate: its built-in click sound would double the close sound.
    local button = CreateFrame("Button", nil, frame)
    button:SetSize(STYLE.buttonWidth, STYLE.buttonHeight)
    button:SetPoint("BOTTOM", frame, "BOTTOM", 0, STYLE.bottomInset)
    button:RegisterForClicks("LeftButtonUp")
    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture(BUTTON_TEXTURE)
    background:SetScale(.7)
    background:SetSize(STYLE.buttonWidth / .7, STYLE.buttonHeight / .7)
    background:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.background = background
    local label = text(button, "GameFontNormal", STYLE.buttonFontSize)
    label:SetPoint("CENTER", button, "CENTER", 0, 0)
    label:SetWidth(STYLE.buttonWidth - 16)
    label:SetJustifyH("CENTER")
    button:SetFontString(label)
    local function refresh()
        local pressed, hovered = button.pressed, button.hovered
        if pressed then background:SetTexCoord(0, .5, .5, 1)
        elseif hovered then background:SetTexCoord(.5, 1, 0, .5)
        else background:SetTexCoord(0, .5, 0, .5) end
        background:SetTextureSliceMargins(15, 15, 15, 15)
        background:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
        label:SetTextColor(1, hovered and 1 or .82, hovered and 1 or 0)
        label:ClearAllPoints()
        label:SetPoint("CENTER", button, "CENTER", pressed and 1 or 0, pressed and -1 or 0)
    end
    button:SetScript("OnEnter", function() button.hovered = true; refresh() end)
    button:SetScript("OnLeave", function() button.hovered = nil; refresh() end)
    button:SetScript("OnMouseDown", function(_, key)
        if key == "LeftButton" then button.pressed = true; refresh() end
    end)
    button:SetScript("OnMouseUp", function() button.pressed = nil; refresh() end)
    button:SetScript("OnHide", function() button.hovered = nil; button.pressed = nil; refresh() end)
    button:SetScript("OnClick", function() frame:Hide() end)
    refresh()
    return button
end

local function applyControlLayers(frame)
    frame.close:SetFrameStrata("DIALOG")
    frame.close:SetFrameLevel(frame:GetFrameLevel() + 20)
end

local function ensureDialog()
    if S.dialog then return S.dialog end
    local frame = CreateFrame("Frame", "GaicasAccessPolicyDialog", UIParent)
    frame:SetSize(STYLE.width, STYLE.minHeight)
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(1000)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()
    frame.background = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    frame.background:SetAtlas("UI-DialogBox-Background-Dark", true)
    frame.background:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -7)
    frame.background:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -7, 7)
    frame.border = frame:CreateTexture(nil, "BACKGROUND", nil, -4)
    frame.border:SetAtlas("UI-DiamondDialogBox-Border", true)
    frame.border:SetAllPoints(frame)
    -- Keep the complete authored logo, including all four corners, over the top rim.
    frame.logo = frame:CreateTexture(nil, "OVERLAY", nil, 7)
    frame.logo:SetSize(STYLE.logoSize, STYLE.logoSize)
    -- The diamond atlas's visible upper rim sits below the frame's layout edge.
    frame.logo:SetPoint("CENTER", frame, "TOP", 0, -STYLE.logoCenterInset)
    frame.message = text(frame, "GameFontHighlight", STYLE.messageSize)
    local bodyTop = STYLE.logoCenterInset + STYLE.logoSize / 2 + STYLE.logoBodyGap
    frame.message:SetPoint("TOPLEFT", frame, "TOPLEFT", STYLE.padding, -bodyTop)
    frame.message:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -STYLE.padding, -bodyTop)
    frame.message:SetJustifyH("CENTER")
    frame.message:SetTextColor(1, 1, 1)
    frame.message:SetSpacing(4)
    frame.detail = text(frame, "GameFontDisableSmall", 11)
    frame.detail:SetPoint("TOPLEFT", frame.message, "BOTTOMLEFT", 0, -10)
    frame.detail:SetPoint("TOPRIGHT", frame.message, "BOTTOMRIGHT", 0, -10)
    frame.detail:SetJustifyH("CENTER")
    frame.close = createCloseButton(frame)
    applyControlLayers(frame)
    -- Real visibility transitions cover button, Escape and external hides once.
    frame:SetScript("OnShow", function() playSound("IG_CHARACTER_INFO_OPEN") end)
    frame:SetScript("OnHide", function() playSound("IG_CHARACTER_INFO_CLOSE") end)
    if UISpecialFrames then table.insert(UISpecialFrames, "GaicasAccessPolicyDialog") end
    S.dialog = frame
    return frame
end

function Lib:ShowNotice(addon, automatic)
    local status, reason = self:GetStatus(addon)
    if status == "allowed" then return false end
    if automatic then
        if status ~= "invalid" or S.diagnosticShown then return false end
        S.diagnosticShown = true
    end
    local frame = ensureDialog()
    local cn = chinese()
    local client = S.clients[addon]
    frame.logo:SetTexture(client and client.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    frame.logo:SetTexCoord(0, 1, 0, 1)
    local message
    if status == "denied" and client and client.collectionOnly then
        message = cn and "当前角色仅可使用小地图图标收纳，其他功能已被限制。\n如有异议，请通过作者公布的渠道联系处理。"
            or "This character can use minimap button collection only. Other features are restricted.\nContact the author through an official channel to appeal."
    elseif status == "denied" then
        message = cn and "当前角色被限制使用本插件。\n如有异议，请通过作者公布的渠道联系处理。"
            or "This character is restricted from using this add-on.\nContact the author through an official channel to appeal."
    elseif reason == "combat-initialization-deferred" then
        message = cn and "插件将在脱离战斗后完成初始化。" or "The add-on will finish starting after combat."
    elseif status == "pending" then
        message = cn and "正在等待角色身份，请稍后重试。" or "Waiting for character identity. Please try again shortly."
    elseif reason == "player-identity-unavailable" then
        message = cn and "暂时无法确认当前角色，插件尚未启动。\n请重新加载界面后重试。"
            or "Character identity is unavailable. The add-on has not started.\nReload the interface and try again."
    elseif reason == "reload-required" then
        message = cn and "检测到登录后加载的新名单。\n请启用插件的启动入口并重新加载界面。"
            or "A new policy loaded after login.\nEnable the startup package and reload the interface."
    else
        message = cn and "公共名单库异常，插件尚未启动。\n请从作者发布渠道更新或重新安装插件。"
            or "The shared access policy is invalid. The add-on has not started.\nUpdate or reinstall the add-on from its official source."
    end
    frame.message:SetText(message)
    local diagnostic = status == "invalid"
    frame.detail:SetText(diagnostic and ("AP-001 / " .. (reason or "unknown")) or "")
    local bodyHeight = math.max(24, math.ceil(frame.message.GetStringHeight and frame.message:GetStringHeight() or 48) + 2)
    frame.message:SetHeight(bodyHeight)
    local detailHeight = diagnostic and math.max(14,
        math.ceil(frame.detail.GetStringHeight and frame.detail:GetStringHeight() or 28) + 2) or 0
    frame.detail:SetHeight(math.max(1, detailHeight))
    if diagnostic then frame.detail:Show() else frame.detail:Hide() end
    frame:SetHeight(math.max(STYLE.minHeight, STYLE.logoCenterInset + STYLE.logoSize / 2 + STYLE.logoBodyGap
        + bodyHeight + (diagnostic and (10 + detailHeight) or 0)
        + STYLE.actionGap + STYLE.buttonHeight + STYLE.bottomInset))
    frame.close:SetText(cn and "关闭" or "Close")
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    if frame.Raise then frame:Raise() end
    applyControlLayers(frame)
    return true
end

-- An inert entry for add-ons whose normal launcher belongs to their business UI.
-- Never constructs the main UI, changes SavedVariables, or installs secure bindings.
function Lib:CreateRestrictedLauncher(addon)
    local client = S.clients[addon]
    if not client or client.launcher then return client and client.launcher end
    local button = CreateFrame("Button", nil, UIParent)
    button:SetSize(31, 31)
    local index = 1
    for i, id in ipairs(S.order) do if id == addon then index = i; break end end
    button:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24 - (index - 1) * 38, -190)
    button:SetFrameStrata("MEDIUM")
    button:SetClampedToScreen(true)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    icon:SetTexture(client.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    button:SetScript("OnClick", function() Lib:ShowNotice(addon) end)
    client.launcher = button
    return button
end
