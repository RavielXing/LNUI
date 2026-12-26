local U1Name, U1 = ...
local DataBroker = LibStub'LibDataBroker-1.1'
local LibDD = LibStub("LibUIDropDownMenu-4.0")
local DropDownList1 = L_DropDownList1
local L = U1.L
U1_FRAME_NAME = "U1Frame";
_G["BINDING_NAME_CLICK GameMenuButtonEditMode:LeftButton"] = LOCALE_zhCN and "编辑模式" or "Enter Edit Mode"
UUI = UUI or {}
UUI.Main, UUI.Right, UUI.Center, UUI.Left, UUI.Top = {}, {}, {}, {}, {}
setmetatable(UUI, {__call = function() return _G[U1_FRAME_NAME] end})
UUI.DropDownItems = U1_QuickMenus or {}
UUI.URL = "https://github.com/aby-ui/repo-base";
UUI.DEFAULT_ICON = "Interface\\HelpFrame\\HelpIcon-CharacterStuck"
UUI.PICS_ADDON = "!!!163UI!!!\\Textures\\Images"
UUI.MAX_COL = 5
UUI.BUTTON_W = 192
UUI.BUTTON_H = 48
UUI.ICON_W = 38
UUI.CHECK_W = 26;
UUI.BUTTON_OFFSET = 10
UUI.BUTTON_P = 10;
UUI.CENTER_COLS = 2;
UUI.CENTER_TEXT_LEFT = UUI.ICON_W + 8
UUI.PANEL_BUTTON_HEIGHT = 22
UUI.BORDER_WIDTH = 12
UUI.LEFT_WIDTH = 120-UUI.BORDER_WIDTH
UUI.TOP_HEIGHT = 55-UUI.BORDER_WIDTH
UUI.RIGHT_WIDTH = 275-UUI.BORDER_WIDTH
UUI.DEFAULT_TAG = UI163_USER_MODE and "ALL" or "ABYUI"
UUI.FONT_PANEL_BUTTON = "U1FPanelButtonHei"
WW:Font3(UUI.FONT_PANEL_BUTTON, U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 14.1 or 12.1, {{1,.82,0},{1,1,1},{.5,.5,.5}}, nil, 1, -1)
WW:Font3("U1FBannerHei", U1.CN and ChatFontNormal or GameFontNormal, 16, {{.91,.72,0},{1,1,1},{.5,.5,.5}}, nil, 1, -1)
WW:Font3("U1F_LeftTags", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 14.1 or 12.1, {{0.81, 0.65, 0.48},{1,1,1},{.5,.5,.5}}, nil, 1, -1)
WW:Font("U1FCenterTextMid", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 14.1 or 12.1):SetFontFlags():SetShadowOffset(2,-2):un();
WW:Font("U1FCenterTextTiny", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 11 or 9):SetShadowOffset(1,-2):un();
WW:Font("U1FTextTinyOUTLINE", ChatFontNormal, 11):SetFontFlags("OUTLINE"):un();

-- 通用悬停闪电：复用“活动”按钮场景 1695 / 模型 166337，移入显示、移开隐藏
local function CreateHoverLightning(sceneParent, centerRef, logoTexture, oldFlash, canvasSize, modelScale, fallbackAlpha)
    -- WW 包装器需先解包成原生 Frame/Texture 再传给原生 API
    if type(sceneParent) == "table" and sceneParent._F then sceneParent = sceneParent._F end
    if type(centerRef) == "table" and centerRef._F then centerRef = centerRef._F end
    if type(logoTexture) == "table" and logoTexture._F then logoTexture = logoTexture._F end
    if type(oldFlash) == "table" and oldFlash._F then oldFlash = oldFlash._F end

    local ALPHA_MIN = 0.3
    local ALPHA_MAX = 0.85
    local BREATH_PERIOD = 3.6

    local function hideOldFlash()
        if oldFlash then oldFlash:SetAlpha(0) oldFlash:Hide() end
    end

    hideOldFlash()
    if logoTexture then logoTexture:SetDrawLayer("ARTWORK") end

    local scene, actor
    local ok = pcall(function()
        scene = CreateFrame("ModelScene", nil, sceneParent, "NonInteractableModelSceneMixinTemplate")
        scene:Hide()
        scene:EnableMouse(false)
        scene:SetDrawLayer("BACKGROUND", 5)
        scene:SetFrameLevel(sceneParent:GetFrameLevel())
        scene:SetSize(canvasSize, canvasSize)
        scene:SetPoint("CENTER", centerRef or sceneParent, "CENTER")
        scene:TransitionToModelSceneID(1695, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_MAINTAIN)
        actor = scene:GetActorByTag("target")
    end)

    local driver = CreateFrame("Frame", nil, sceneParent)
    driver:Hide()

    local setShown
    if ok and actor then
        actor:SetModelByFileID(166337)
        local scaleBefore = actor:GetScale() or 1
        local reqBefore = actor.GetRequestedScale and actor:GetRequestedScale() or scaleBefore
        local px, py, pz = actor:GetPosition()
        actor:SetRequestedScale(reqBefore * modelScale)
        actor:SetScale(scaleBefore * modelScale)
        if px and py and pz then
            actor:SetPosition(px / modelScale, py / modelScale, pz / modelScale)
        end
        actor:SetAlpha(0.7)

        local elapsed = 0
        setShown = function(shown)
            if shown then
                hideOldFlash()
                elapsed = 0
                scene:Show()
                driver:SetScript("OnUpdate", function(_, dt)
                    elapsed = elapsed + dt
                    local phase = (elapsed % BREATH_PERIOD) / BREATH_PERIOD
                    local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
                    actor:SetAlpha(ALPHA_MIN + (ALPHA_MAX - ALPHA_MIN) * wave)
                end)
                driver:Show()
            else
                driver:SetScript("OnUpdate", nil)
                driver:Hide()
                scene:Hide()
                hideOldFlash()
            end
        end
    else
        -- 3D 不可用时退回原光圈闪烁
        if scene then scene:Hide() end
        setShown = function(shown)
            if not oldFlash then return end
            if shown then
                oldFlash:SetAlpha(fallbackAlpha or 0.5)
                UICoreFrameFlash(oldFlash, 0.5, 0.5, -1, nil, 0, 0)
            else
                UICoreFrameFlashStop(oldFlash)
                oldFlash:SetAlpha(0)
                oldFlash:Hide()
            end
        end
    end

    sceneParent:HookScript("OnHide", function() setShown(false) end)
    return setShown
end

function UUI.Tex(name)
    return "Interface\\AddOns\\"..U1Name.."\\Textures\\"..name
end

local dropDownFuncCheck = function(self, arg1, arg2, on) CtlRegularSaveValue(self, on and 1 or nil, arg1) end
local dropDownFuncAddon = function(self, arg1, arg2, on) U1ToggleAddon(arg1, on) end

function UUI.TransCfgToDropDown(path, info)
    local path, flagAlways = strsplit(",", path)
    local pos = path:find("/");
    assert(pos, "parameter #1 should be addon/path!")
    local addon, path = path:sub(1,pos-1), path:sub(pos+1)
    if select(5, C_AddOns.GetAddOnInfo(addon))=="MISSING" and not flagAlways then return end

    if path=="" then
        info = info or LibDD:UIDropDownMenu_CreateInfo()
        table.wipe(info);
        info.isNotRadio = true;
        info.keepShownOnClick = true;
        info.notCheckable = nil;
        info.checked = U1IsAddonEnabled(addon)
        info.func = dropDownFuncAddon;
        info.text = L["插件："]..U1GetAddonTitle(addon)
        info.fontObject = "CtlFontNormalSmall";
        info.arg1 = addon;
        info.tooltipTitle=L["快速启用/停用插件"];
        info.tooltipText=nil;
    else
        if (not U1IsAddonInstalled(addon) and not flagAlways) or (not UI163_USER_MODE and not U1IsAddonRegistered(addon)) then return end
        if not C_AddOns.IsAddOnLoaded(addon) and not flagAlways then return end
        if addon == U1Name:lower() and (path=="sortmem" or path=="english") and not UUI():IsVisible() then return end
        info = info or LibDD:UIDropDownMenu_CreateInfo()
        info.isNotRadio = nil;
        info.keepShownOnClick = true;
        info.notCheckable = nil;
        local value, cfg = U1GetCfgValue(addon, path, 1)
        if not cfg then return end

        if cfg.getvalue then
            local success, getvalue = pcall(cfg.getvalue)
            if success then value = getvalue end
        end

        if cfg.type == "checkbox" then
            info.isNotRadio = true;
            info.checked = value;
        elseif cfg.type == "button" then
            info.keepShownOnClick = nil;
        end

        info.func = dropDownFuncCheck;
        info.text = cfg.text;
        info.fontObject = "CtlFontNormalSmall";
        info.arg1 = cfg;
        CtlRegularTip(info, cfg);
        info.tooltipTitle=cfg.tipLines and cfg.tipLines[1].."|cff00d200 ("..U1GetAddonTitle(addon)..")|r"
        info.tooltipText=cfg.tipLines and table.concat(cfg.tipLines, "\n", 2)
    end

    LibDD:UIDropDownMenu_AddButton(info);
end

UUI.changeWithCols = {}

function UUI.AddChangeWithCols(obj, func)
    UUI.changeWithCols[obj] = func;
end

function UUI.ToggleLongShortText(cols, obj)
    local long, short = obj.textLong, obj.textShort;
    WW(obj):SetText(format(cols<=1 and short or long)):AutoWidth():un();
    obj:SetWidth(obj:GetWidth() + 4)
end

function UUI.AddChangeWithColsButton(obj, ...)
    obj:SetText(...)
    obj:SetWidth(obj:GetFontString():GetStringWidth()+(obj.mid and 12 or 0));
    obj.textLong, obj.textShort = ...
    UUI.AddChangeWithCols(obj, UUI.ToggleLongShortText)
end

function UUI.ChangeWithCols()
    for k, v in pairs(UUI.changeWithCols) do v(UUI().center.cols, k) end
end

function UUI.ReloadFlash(from, enable)
    local f = UUI();

    if(next(U1GetReloadList()))then
        f.animCheck:SetChecked(enable)
        f.animCheck.anim:Stop();
        local left1, top1 = f.reload:GetCenter();
        local left2, top2 = from:GetCenter();
        f.animCheck.anim.move:SetOffset(left1-left2, top1-top2)
        f.animCheck.anim.size:SetScale(f.reload:GetWidth()/ from:GetWidth(), f.reload:GetHeight()/ from:GetHeight())
        f.animCheck:ClearAllPoints();
        f.animCheck:SetAllPoints(from);
        f.animCheck:Show();
        f.animCheck:SetFrameLevel(1000);
        f.animCheck.anim:Play();
    end

    UUI.ReloadFlashRefresh();
end

function UUI.ReloadFlashRefresh()
    local flash = UUI().reload.flash
    CoreUIHideOverlayGlow(flash);

    if(next(U1GetReloadList()))then
        CoreUIShowOverlayGlow(flash);
    end
end

function UUI.Raise(raise)
    if(U1ProfileFrame and U1ProfileFrame:IsVisible()) then U1ProfileFrame:Hide() end
    if(U1ChangeLogFrame and U1ChangeLogFrame:IsVisible()) then U1ChangeLogFrame:Hide() end
    local main = UUI();

    if(raise~=false)then
        main:SetFrameStrata("DIALOG");
        main:SetFrameLevel(0);
        main:Raise();

        if(main:GetFrameLevel()>100) then
            main:SetFrameLevel(30);
        end
    else
        if GameMenuFrame:IsVisible() then
            if not InCombatLockdown() then HideUIPanel(GameMenuFrame) end
        else
            main:SetFrameStrata("MEDIUM");
            main:Lower();
        end
    end
end

function UUI.MainStartMoving() UUI():StartMoving() end

function UUI.MainStopMoving() UUI():StopMovingOrSizing() end

function UUI.MakeMove(frame)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton");
    frame:SetScript("OnDragStart", UUI.MainStartMoving)
    frame:SetScript("OnDragStop", UUI.MainStopMoving)
    frame:HookScript("OnMouseDown", UUI.Raise)
end

function UUI.ClickAddonCheckBox(self, name, enable, subgroup)
    if(not subgroup and U1GetSelectedAddon()~=name) then U1SelectAddon(name, true) end
    local deepToggleChildren = IsControlKeyDown()

    if enable and not C_AddOns.IsAddOnLoaded(name) then
        deepToggleChildren = not (IsControlKeyDown() or IsAltKeyDown())

        if deepToggleChildren then
            local info = U1GetAddonInfo(name)

            if info and info.dummy then
                local hasOne

                for k, sub in U1IterateAllAddons() do
                    if sub.parent==name and U1IsAddonEnabled(k) then hasOne = true end
                end

                if hasOne then deepToggleChildren = IsControlKeyDown() end
            end
        end
    end

    local info = U1GetAddonInfo(name)

    if info and self:GetChecked() then
        if info.loadConfirm then
            StaticPopup_Show("163UIUI_LOAD_CONFIRM", info.loadConfirm, nil, {self, name})

            return
        end

        local other_loaded = {}

        for _, other in ipairs(info.conflicts or info.weakConflicts or _empty_table) do
            if C_AddOns.IsAddOnLoaded(other) then
                tinsert(other_loaded, other)
            end
        end

        if #other_loaded > 0 then
            local msg = ""

            for i, n in ipairs(other_loaded) do
                local ii = U1GetAddonInfo(n)
                local icon = ii.icon and "|T"..ii.icon..":20:20|t" or ""
                other_loaded[i] = icon .. " |cff33ff33" .. (ii.title or ii.name) .. "|r"
            end

            StaticPopup_Show(info.weakConflicts and "163UIUI_WEAK_CONFLICT_CONFIRM" or "163UIUI_CONFLICT_CONFIRM", table.concat(other_loaded, "\n"), nil, {self, name})

            return
        end
    end

    local needReload = U1ToggleAddon(name, enable, nil, deepToggleChildren);
    UUI.ReloadFlash(self, enable);

    if(not subgroup) then
        UUI.Right.ADDON_SELECTED()
    end

    UUI.Center.Refresh();
end

function UUI.SizeFitCols()
    local main = UUI();
    main:SetWidth(UUI.CalcWidth(main.center.cols));
    local minW = UUI.CalcWidth(1)
    local minH = UUI.TOP_HEIGHT + (UUI.BUTTON_H + UUI.BUTTON_OFFSET) * 3 + 110
    local maxW = UUI.CalcWidth(UUI.MAX_COL)
    local maxH = UUI.TOP_HEIGHT + (UUI.BUTTON_H + UUI.BUTTON_OFFSET) * 15 + 105

    if UIParent.SetResizeBounds then
        main:SetResizeBounds(minW, minH, maxW, maxH)
    else
        main:SetMinResize(minW, minH)
        main:SetMaxResize(maxW, maxH)
    end
end

function UUI.CalcWidth(cols)
    return UUI.LEFT_WIDTH + (UUI.BUTTON_W + UUI.BUTTON_P) * cols + UUI.RIGHT_WIDTH + 48;
end

function UUI.formatTip(label, text)
    return format("|cffffff7f%s:|r %s", label, text);
end

function UUI.getAddonStatus(parent, loaded, enabled, reason, lod, protected)
    local status, reasonInfo

    if loaded then
        lod = lod and protected or nil

        if(not enabled) then
            status = L["已加载,重启后停用"]
        else
            status = L["|cff00D100已加载|r"]
        end
    elseif reason == "MISSING" then
        status = L["|cffff0000未安装|r"]
    elseif not enabled then
        status = L["|cffA0A0A0未启用|r"]
    elseif(not reason or lod) then
        status = lod and L["已启用"] or L["已启用,需重新加载"]
    else
        if parent and reason=="DEP_DISABLED" then
            status = L["|cffA0A0A0依赖插件未启用|r"]
        else
            status = L["|cffff7f7f启用失败|r"];
            reasonInfo = _G["U1REASON_"..reason] or reason;
        end
    end

    return status, reasonInfo, lod
end

function UUI.SetAddonTooltipChild(addonName, tip)
    local info = U1GetAddonInfo(addonName);

    if (info.dummy and U1IsAddonEnabled(addonName)) or C_AddOns.IsAddOnLoaded(addonName) then
        for subName, subInfo in U1IterateAllAddons() do
            if subInfo.parent == addonName then
                if (C_AddOns.IsAddOnLoaded(subName))then
                    local mem = GetAddOnMemoryUsage(subName);
                    mem = mem > 1000 and format("%.2f MB", mem/1000) or format("%.0f KB", mem)
                    tip:AddDoubleLine(UUI.formatTip(L["子插件"],U1GetAddonTitle(subName)), mem, 1,1,1)
                end
            end
        end
    end
end

function UUI.SetAddonTooltip(addonName, tip)
    tip = tip or GameTooltip;
    local info = U1GetAddonInfo(addonName);
    local title = U1GetAddonTitle(addonName, false)
    local name, title, notes, _, reason = C_AddOns.GetAddOnInfo(addonName)
    local enabled = C_AddOns.GetAddOnEnableState(addonName, U1PlayerGuid)>=2
    local loaded = C_AddOns.IsAddOnLoaded(name);

    if(InCombatLockdown()) then
        tip:AddLine(L["战斗中启用/停用插件可能会导致错误，重载界面后会正常。\n"], 1, .1, .1, 1);
    end

    if info.parent then
        tip:AddLine(L["子插件"]..": " .. (info.title or info.name))
    else
        tip:AddLine(info.title or info.name)
    end

    if info.parent then
        if(info.author)then
            if info.modifier then
                tip:AddDoubleLine(UUI.formatTip(L["作者"], info.author), UUI.formatTip(L["修改"], info.modifier), 1, 1, 1, true);
            else
                tip:AddLine(UUI.formatTip(L["作者"], info.author), 1, 1, 1, true);
            end
        end

        if(info.desc) then
            tip:AddLine(" ")

            if(type(info.desc)=="string") then
                info.desc = {strsplit("`", info.desc)};
            end

            if(type(info.desc)=="table") then
                for _, txt in ipairs(info.desc) do
                    tip:AddLine(txt, nil, nil, nil, true);
                end
            end

            tip:AddLine(" ")
        end
    else
        tip:AddLine(" ")
    end

    if(info.name ~= info.title)then tip:AddLine(UUI.formatTip(L["目录"], info.name), 1, 1, 1); end
    if(info.version)then tip:AddLine(UUI.formatTip(L["版本"], info.version), 1, 1, 1, true); end

    if(info.dummy) then
        tip:AddLine(L["爱不易插件集"], 0, 0.82, 0);

        return
    end

    local memTip, allmemTip

    if(loaded)then
        local _, subs, allmem = U1GetAddonModsAndMemory(name)
        local mem = GetAddOnMemoryUsage(name);
        mem = mem > 1000 and format("%.2f MB", mem/1000) or format("%.0f KB", mem)

        if subs > 0 then
            allmem = allmem > 1000 and format("%.2f MB", allmem/1000) or format("%.0f KB", allmem)
            allmemTip = UUI.formatTip(L["全部"], allmem)
        end

        memTip = UUI.formatTip(L["内存"], mem)
    end

    local status, reasonInfo, lod = UUI.getAddonStatus(info.parent, loaded, enabled, reason, info.lod, info.protected);
    tip:AddDoubleLine(UUI.formatTip(L["状态"], status), lod and L["|cff00D100按需载入|r"], 1, 1, 1)
    tip:AddDoubleLine(memTip, allmemTip, 1, 1, 1)
    UUI.SetAddonTooltipChild(addonName, tip)

    if(reasonInfo) then
        tip:AddLine(UUI.formatTip(L["原因"], reasonInfo), 1, .5, .5)
        local depNum = select("#", C_AddOns.GetAddOnDependencies(name));

        if(depNum > 0) then
            for i=1, depNum do
                local depName = select(i, C_AddOns.GetAddOnDependencies(name));
                local _, _, _, _, depReason = C_AddOns.GetAddOnInfo(depName)
                local depEnabled = C_AddOns.GetAddOnEnableState(depName, U1PlayerGuid)>=2
                local status, reasonInfo = UUI.getAddonStatus(nil, C_AddOns.IsAddOnLoaded(depName), depEnabled, depReason, C_AddOns.IsAddOnLoadOnDemand(depName));
                tip:AddLine(UUI.formatTip(L["依赖"], depName.." "..(reasonInfo or status)), 1, 1, 1)
            end
        end
    end

    if UI163_USER_MODE then return end
    tip:AddLine(" ")

    if(not info.vendor)then
        tip:AddLine(L["单体插件"])
    else
        tip:AddLine(L["爱不易整合版"], 0, 0.82, 0)
    end
end
do
    local addons = {}
    local order = {}
    local last_tag = nil

    local function mem_sort(a, b)
        return addons[a] > addons[b]
    end

    local function fmt_mem(b)

        if(b > 1e3) then
            return string.format('%.1f m', b/1024)
        else
            return string.format('%d k', b)
        end
    end

    UUI.Left.TagButton_OnEnter = function(self)
        local tag = self.tag
        wipe(addons)

        if(tag ~= last_tag) then
            last_tag = tag
            wipe(order)

            for addon, info in U1IterateAllAddons() do
                if(C_AddOns.IsAddOnLoaded(addon) and U1AddonHasTag(addon, tag)) then
                    tinsert(order, addon)
                end
            end
        end

        for _, name in ipairs(order) do
            local mem = GetAddOnMemoryUsage(name)
            addons[name] = mem
        end

        table.sort(order, mem_sort)
        GameTooltip:SetOwner(self, 'ANCHOR_LEFT', 5, 0)
        local tag_name = select(3, U1GetTagInfoByName(tag))
        GameTooltip:AddLine(tag_name)
        GameTooltip:AddLine('    ')

        if(#order == 0) then
            GameTooltip:AddLine(L['|cffFFA3A3没有启用插件|r'])
        else
            for i = 1, math.min(#order , 10) do
                local addon = order[i]
                GameTooltip:AddDoubleLine('|cffB2E2FF'..U1GetAddonTitle(addon), '|cffB2FFC2'..fmt_mem(addons[addon]))
            end
        end

        GameTooltip:Show()
    end
end

UUI.Left.TagButton_OnLeave = function(self)
    GameTooltip:Hide()
end

function UUI.Left.Create(main)
    local left = main:Frame(nil, nil, "left"):TL(0, -UUI.TOP_HEIGHT-1):BR(main, "BL", UUI.LEFT_WIDTH, 0);
    left:Button():Key("btn163"):Size(115,29):TL(-5,-5):Set3Fonts("U1FBannerHei"):SetText(L[" 爱不易整合 "])
    :Texture(nil, nil, UUI.Tex'UI2-banner', 0,1,0,0.5):ToTexture("Normal"):ALL():up():un()
    left:Button():Key("btnSingle"):Size(115,29):BL(-5,14):Set3Fonts("U1FBannerHei"):SetText(UI163_USER_MODE and L["　其他插件　"] or L["　单体插件　"])
    :Texture(nil, nil, UUI.Tex'UI2-banner', 0,1,0.5,1):ToTexture("Normal"):TL(0,-1):BR(0,-1):up()
    :Texture(nil, nil, UUI.Tex'UI2-banner', 0,1,0.5,1):ToTexture("Disabled"):TL(0,-1):BR(0,-1):up()
    :un()
    left.btn163.tag = UUI.DEFAULT_TAG
    left.btn163:SetScript('OnClick', UUI.Left.ButtonOnClick)
    left.btn163:SetScript('OnEnter', UUI.Left.TagButton_OnEnter)
    left.btn163:SetScript('OnLeave', UUI.Left.TagButton_OnLeave)
    left.btnSingle.tag = 'SINGLE'
    left.btnSingle:SetScript('OnClick', UUI.Left.ButtonOnClick)
    left.btnSingle:SetScript('OnEnter', UUI.Left.TagButton_OnEnter)
    left.btnSingle:SetScript('OnLeave', UUI.Left.TagButton_OnLeave)
    local scroll = CoreUICreateHybridStep1(nil, left(), nil, nil, nil, "LINE")
    UUI.MakeMove(scroll);
    left.scroll = scroll;
    WW(scroll):TL(3, -65):BR(0, 75):SetSize(110, 100):un()
    scroll.creator = UUI.Left.ScrollHybridCreator
    scroll.updateFunc = UUI.Left.ScrollHybridUpdater
    scroll.getNumFunc = function() return U1GetNumTags() end
    scroll.noScrollBar = true;
    scroll.scrollBar.IsVisible = function() return 1 end
    scroll.scrollUp = UUI.Left.CreateScrollButton(scroll, 1):BOTTOM(scroll, 'TOP', 0, 1)
    scroll.scrollDown = UUI.Left.CreateScrollButton(scroll, -1):TOP(scroll, 'BOTTOM', 0, -0)
    CoreUICreateHybridStep2(scroll, 0, 0, "TOPLEFT", "TOPLEFT", 2)
    WW:Frame(nil, scroll):ALL()
    :Texture(nil, "OVERLAY", UUI.Tex'UI2-shade-dark-deeper'):SetTexRotate(180):TL(0,1):BR(scroll, "TR", 0, -4):up()
    :Texture(nil, "OVERLAY", UUI.Tex'UI2-shade-dark-deeper'):BL(0,-2):TR(scroll, "BR", 0, 8):up()
    :un();
    left:SetScript("OnSizeChanged", CoreUICreateHybridButtonsOnSizeChanged)

    return left
end

function UUI.Left.CreateScrollButton(scroll, direction)
    local l, r, t, b = 2/128, 106/128+2/128, 0, 20/64
    if direction < 0 then t=0.5 b=b+0.5 end
    local btn = WW(scroll):Button():Size(106, 20)
    :Texture(nil, nil, UUI.Tex'UI2-left-scroll', l, r, t, b):ToTexture("Normal"):ALL():up()
    :Texture(nil, nil, UUI.Tex'UI2-left-scroll', l, r, t, b):ToTexture("Disabled"):ALL():up()
    :Texture(nil, nil, "Interface\\Buttons\\UI-Silver-Button-Highlight", 0, 1, 0.03, 0.7175):ToTexture("Highlight"):SetAlpha(0.7):TL(-4, 6):BR(1, -6):up()
    :Texture(nil, nil, UUI.Tex'UI2-left-scroll', l-1/128, r-1/128, t-1/64, b-1/64):ToTexture("Pushed"):ALL():up()
    btn:GetDisabledTexture():SetDesaturated(1)
    btn:GetDisabledTexture():SetVertexColor(.75, .75, .75);
    btn.direction = direction
    btn.parent = scroll;
    btn:RegisterForClicks("LeftButtonUp", "LeftButtonDown");
    btn:SetScript('OnClick', HybridScrollFrameScrollButton_OnClick)

    return btn
end

function UUI.Left.ScrollHybridCreator(self, index, name)
    local btn = WW:Button(nil, self.scrollChild):Size(104, 32):Set3Fonts("U1F_LeftTags"):SetText("ABC")
    :Texture(nil, nil, UUI.Tex'UI2-left-btn', 0,104/128,0,0.25):ToTexture("Normal"):ALL():up()
    :Texture(nil, nil, UUI.Tex'UI2-left-btn', 0,104/128,0.25,0.5):ToTexture("Highlight"):SetAlpha(0.3):ALL():up()
    :Texture(nil, nil, UUI.Tex'UI2-left-btn', 0,104/128,0.5,0.75):ToTexture("Pushed"):ALL():up()
    btn:GetFontString():SetSize(btn:GetSize())
    btn:GetFontString():SetMaxLines(U1.CN and 1 or 2)
    btn:SetScript('OnClick', UUI.Left.ButtonOnClick);
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", UUI.Left.ScrollOnDragStart);
    btn:SetScript("OnDragStop", UUI.Left.ScrollOnDragStop);
    btn:SetScript('OnEnter', UUI.Left.TagButton_OnEnter)
    btn:SetScript('OnLeave', UUI.Left.TagButton_OnLeave)

    return btn()
end

function UUI.Left.ScrollHybridUpdater(self, button, index)
    local name, num, caption, special = U1GetTagInfo(index);
    button:SetText(caption)
    button.tag = name;

    if (button.tag == U1GetSelectedTag()) then
        button:GetNormalTexture():SetTexCoord(0,0.8125,0.5,0.75);
        button:GetFontString():SetTextColor(1, .96, .63)
    else
        button:GetFontString():SetTextColor(0.81, 0.65, 0.48)
        button:GetNormalTexture():SetTexCoord(0,0.8125,0,0.25);
    end
end

function UUI.Left.ScrollOnUpdateDrag(self)
    local y = select(2, GetCursorPosition());
    self.scrollBar:SetValue(self.scrollBar:GetValue() + y - self.dragging);
    self.dragging = y;
end

function UUI.Left.ScrollOnDragStart(self)
    local scroll = self:GetParent():GetParent();
    scroll.dragging = select(2, GetCursorPosition());
    scroll:SetScript("OnUpdate", UUI.Left.ScrollOnUpdateDrag);
end

function UUI.Left.ScrollOnDragStop(self)
    local scroll = self:GetParent():GetParent();
    scroll.dragging = nil;
    scroll:SetScript("OnUpdate", nil);
end

function UUI.Left.ButtonOnClick(self)
    local search = UUI().search;
    search:SetText("");
    search:SetFocus();
    search:ClearFocus();
    U1SelectTag(self.tag);
end

function UUI.Top.Create(main)
    main:CreateTexture():Key("logo"):SetTexture(UUI.Tex"UI2-logo"):TL(-50, 75):Size(128):un()
    main:Frame("Frame"):Key("logofc"):TL(-54-18, 88+15):Size(170):SetAlpha(0.5):CreateTexture():ALL():Key("logof"):SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash"):SetBlendMode("ADD"):SetAlpha(0):up():un()
    do
        local logoBtn = main:Button():TL(-50, 75):Size(128)
        :RegisterForDrag("LeftButton")
        :SetScript("OnDragStart", UUI.MainStartMoving)
        :SetScript("OnDragStop", UUI.MainStopMoving)
        :HookScript("OnMouseDown", UUI.Raise)
        :SetScript("OnClick", function() local f = U1DonatorsFrame or U1Donators:CreateFrame() CoreUIShowOrHide(f, not f:IsShown()) end)
        :un() --LNui，粉丝榜按钮（覆盖整个LOGO，点击打开粉丝榜，鼠标悬停LOGO显示闪电）

        -- 原光圈贴图为 170x170；340 画布配 2.1 模型缩放，视觉外径贴近原光圈
        local setLogoLightning = function() end
        local okL, fnL = pcall(CreateHoverLightning, main, main.logo, main.logo, main.logofc and main.logofc.logof, 340, 2.1, 1)
        if okL and fnL then setLogoLightning = fnL end
        logoBtn:SetScript("OnEnter", function() setLogoLightning(true) end)
        logoBtn:SetScript("OnLeave", function() setLogoLightning(false) end)
    end
    main:Texture(nil, nil, UUI.Tex'UI2-text', 0,1,0,0.5):TL(74, -7):Size(256,32):un()
    local url = main:Button():Size(1, 1):TL(180, -11):Texture(nil, nil, UUI.Tex'UI2-text', 0,180/256,0.5,1):ALL():ToTexture("Normal"):up():un()
    url:SetScript("OnClick", function() CoreUIChatEdit_Insert(UUI.URL, true) end)
    UUI.MakeMove(url)
    main.btnClose = main:Button(nil, "UIPanelCloseButton"):Size(30):TR(5, 5)
    :SetScript("OnClick", function(self) self:GetParent():Hide() end)
    :un()
    main:Texture(nil, nil, "Interface\\Buttons\\UI-CheckBox-Up"):TL(main.btnClose,1,0):BR(main.btnClose,-1,-1):un()
    main.setting = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :SetScript("OnClick", function()
        LibDD:CloseDropDownMenus(1);

        if(UUI().right.addonName==U1Name) then
            UUI.Right.ADDON_SELECTED()
        else
            UUI.Right.ADDON_SELECTED(U1Name) UUI.Right.TabChange(1)
        end
    end)
    :Button():Key("dropbutton"):Size(20,UUI.PANEL_BUTTON_HEIGHT+6):LEFT("$parent", "RIGHT", 1, -1)
	:SetNormalTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
	:SetPushedTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Down")
	:SetHighlightTexture("Interface/Buttons/UI-Common-MouseHilight")
    :SetScript("OnClick", UUI.Top.ToggleQuickSettingDropDown):up()
    :un()
    main.setting.drop = LibDD:Create_UIDropDownMenu("$parentSettingDropdown", main.setting)
    CoreUIEnableTooltip(main.setting, L["爱不易设置"], L["直接显示爱不易的介绍和配置项，再次点击则恢复当前的选择插件"])
    CoreUIEnableTooltip(main.setting.dropbutton, L["快捷设置"], L["一些常用的选项，以下拉菜单方式列出，可迅速进行设置。"])
    UUI.AddChangeWithColsButton(main.setting, L["爱不易设置"], L["设置"])
    do
        main.setting.soundPanel = WW:Frame(nil, UIParent, "BackdropTemplate"):Size(60,175):TL(DropDownList1, "TR", -3, 0):SetFrameStrata("FULLSCREEN_DIALOG"):Hide()
        :Backdrop("Interface\\Tooltips\\UI-Tooltip-Background", "Interface\\Tooltips\\UI-Tooltip-Border", 16, {5,5,5,4}, 16)
        :SetBackdropBorderColor(TOOLTIP_DEFAULT_COLOR.r, TOOLTIP_DEFAULT_COLOR.g, TOOLTIP_DEFAULT_COLOR.b)
        :SetBackdropColor(TOOLTIP_DEFAULT_BACKGROUND_COLOR.r, TOOLTIP_DEFAULT_BACKGROUND_COLOR.g, TOOLTIP_DEFAULT_BACKGROUND_COLOR.b)
        :EnableMouse(true)
        :un()
        main.setting.soundPanel.HandlesGlobalMouseEvent = function(self, button, event)
            return self:IsShown() and (self:IsMouseOver() or self:GetParent():IsMouseOver() or DropDownList1:IsMouseOver())
        end

        local soundSlider = TplSlider(main.setting.soundPanel, nil, VOLUME, 1, "%d%%", 0, 100, 5):Size(12,128):TOP(-10, -35)
        :SetScript("OnShow", function(self) self:SetValue(100-GetCVar("Sound_MasterVolume")*100) end)
        :un()
        soundSlider.func = function(self, v) SetCVar("Sound_MasterVolume",v/100) PlaySound(SOUNDKIT.IG_MAINMENU_OPEN, "MASTER", true) end
        soundSlider.parent = DropDownList1;
        DropDownList1:HookScript("OnHide", function() main.setting.soundPanel:Hide() end)
        soundSlider.HandlesGlobalMouseEvent = function(self, button, event)
            return self:IsShown() and (self:IsMouseOver() or self:GetParent():IsMouseOver())
        end
    end

    main.reload = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :SetScript("OnClick", function(self) self.hint:SetFrameLevel(self:GetFrameLevel()+1) CoreScheduleTimer(false, 0.4, self.hint.Show, self.hint) end)
    :SetScript("OnEnter", UUI.Top.ReloadOnEnter)
    :SetScript("OnDoubleClick", function(self) U1ReloadUI();end)
    :Frame():Key("flash"):SetAlpha(0.5):TL(-11,2):BR(8,-3):up()
    :un()
    UUI.AddChangeWithColsButton(main.reload, L["重载界面"], L["重载"])
    UUI.AddChangeWithCols("RELOADFLASH", function(cols)

        if cols <= 1 then
            WW(main.reload.flash):TL(-3,2):BR(1,-3):up():un();
        else
            WW(main.reload.flash):TL(-11,2):BR(8,-3):up():un();
        end

        UUI.ReloadFlashRefresh();
    end)

    local hint = TplGlowHint(main.reload, "$parentReloadHint", 240):Key("hint"):BOTTOM("$parent", "TOP", 0, 20):Hide():un()
    hint.text:SetText(L["请双击按钮（防止误操作）"]);
    -- lnui: 额外设置面板已并入老农设置,顶栏的"额外设置"按钮移除
    main.profile = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :HookScript("OnMouseUp", function(self)
        if not U1ProfileFrame then U1Profiles:CreateFrame() return end

        if U1ProfileFrame then
            CoreUIShowOrHide(U1ProfileFrame, not U1ProfileFrame:IsVisible())
            U1ProfileFrame:SetFrameLevel(UUI():GetFrameLevel()+10)
        end
    end)

    CoreUIEnableTooltip(main.profile, L["方案管理"], L["将已启用的插件列表等保存为方案，例如任务模式、副本模式等，亦可以在多个角色之间共用。"])
    UUI.AddChangeWithColsButton(main.profile, L["方案管理"], L["方案"])
    main.profilesio = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :HookScript("OnMouseUp", function(self)
        if U1ProfilesIO then U1ProfilesIO:ToggleGUI() end
    end)

    CoreUIEnableTooltip(main.profilesio, L["配置分享"], L["用一段字符串导出或导入插件状态、控制台设置、暴雪界面设置与布局。"])
    UUI.AddChangeWithColsButton(main.profilesio, L["配置分享"], L["导入"])
    main.changelog = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :HookScript("OnMouseUp", function(self)

        if U1ChangeLogFrame then
            CoreUIShowOrHide(U1ChangeLogFrame, not U1ChangeLogFrame:IsVisible())
            U1ChangeLogFrame:SetFrameLevel(UUI():GetFrameLevel()+10)
        end
    end)

    CoreUIEnableTooltip(main.changelog, L["更新记录"], L["点击查看老农整合包更新内容。"])
    UUI.AddChangeWithColsButton(main.changelog, L["更新记录"], L["更新"])
    local lnuiReleaseLinkDialog = "163UIUI_Release_Link_Dialog"
    StaticPopupDialogs[lnuiReleaseLinkDialog] = {
        text = "|cffff0000老农|r|cff00ccff整合包|r-发布地址\n按 |cff00ff00Ctrl+C|r 复制",
        button1 = DONE,
        hasEditBox = 1,
        OnShow = function(self)
            local editBox = self:GetEditBox()
            editBox:SetText("https://nga.178.com/read.php?tid=3632086")
            editBox:HighlightText()
            editBox:SetScript("OnKeyDown", function(_, key)

            if key == "C" and IsControlKeyDown() then
                C_Timer.After(.1, function()
                    editBox:GetParent():Hide()
                    UIErrorsFrame:AddMessage("|cff00ff00已复制，请在浏览器里打开|r")
                end)
            end
        end)
    end,
        EditBoxOnEnterPressed = function(self)
            self:GetParent():Hide()
        end,

        EditBoxOnEscapePressed = StaticPopup_StandardEditBoxOnEscapePressed,
        editBoxWidth = 230,
        timeout = 0,
        hideOnEscape = 1,
    }
    main.lnui = TplPanelButton(main,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :HookScript("OnMouseUp", function(self)
        StaticPopup_Show(lnuiReleaseLinkDialog)
    end)

    CoreUIEnableTooltip(main.lnui, "发布地址", "点击查看老农整合包发布地址。")
    UUI.AddChangeWithColsButton(main.lnui, "发布地址", "发布")
    -- local lnuiReleaseLinkDialog = "163UIUI_Release_Link_zhinan" --可以随便定义，发布地址功能
    CoreUIAnchor(main,"TOPRIGHT","TOPRIGHT",-28-20,-12,"RIGHT", "LEFT",-8,0, main.setting, main.profile, main.profilesio, main.reload, main.changelog, main.lnui);--lnui，, 指南参数main.zhinan
end

function UUI.Top.ToggleQuickSettingDropDown(self)
    GameTooltip:Hide()

    if not self._inited then
        self._inited = true
        LibDD:UIDropDownMenu_Initialize(UUI().setting.drop, UUI.Top.QuickSettingDropDownMenuInitialize, "MENU");
        self.HandlesGlobalMouseEvent = function(_, buttonID, event) return event == "GLOBAL_MOUSE_DOWN" and buttonID == "LeftButton" end
    end

    LibDD:ToggleDropDownMenu(1, nil, UUI().setting.drop, self, 0, 0)
    if DropDownList1:IsVisible() then UUI().setting.soundPanel:Show() end
end

function UUI.Top.QuickSettingDropDownMenuInitialize(frame, level, menuList)
    frame.point = "TOPRIGHT"; frame.relativePoint = "BOTTOMRIGHT";
    local info = LibDD:UIDropDownMenu_CreateInfo();
    info.isNotRadio = 1; info.notCheckable = 1; info.isTitle = 1; info.justifyH = "CENTER"; info.text = L["爱不易快捷设置"];
    LibDD:UIDropDownMenu_AddButton(info);
    info.text = "";
    LibDD:UIDropDownMenu_AddButton(info);
    table.wipe(info);
    local items = U1DBG.qSet or UUI.DropDownItems

    for _, v in ipairs(items) do
        UUI.TransCfgToDropDown(v, info)
    end
end

function UUI.Top.ReloadOnEnter(self)
    local tmp = _temp_table
    local reloadList = U1GetReloadList();

    if(next(reloadList))then
        GameTooltip:SetOwner(self);
        GameTooltip:AddLine(L["以下操作需要重载界面："],1,1,1);
        local i=0
        table.wipe(tmp)

        for k,v in pairs(reloadList) do
            local name, type = strsplit("/", k)
            tmp[name] = type
        end

        for k,v in pairs(reloadList) do
            local name, type = strsplit("/", k);
            local info = U1GetAddonInfo(name);

            while info.parent do
                info = U1GetAddonInfo(info.parent)
                type = "config"
            end

            name = info.name:lower()

            if tmp[name] ~= 1 then
                local title = U1GetAddonTitle(name);

                if tmp[name] == "__disable" or type == "__disable" then
                    GameTooltip:AddLine( L["|cffff0000停用|r - "] .. title)
                else
                    GameTooltip:AddLine( L["配置 - "] .. title)
                end

                tmp[name] = 1
                i=i+1
                if(i>10)then GameTooltip:AddLine("..."); break end
            end
        end

        GameTooltip:Show();
    end
end

function UUI.Center.Create(main)
    local center = main:Frame(nil,"BackdropTemplate","center"):TL(UUI.LEFT_WIDTH+11, -(UUI.TOP_HEIGHT+10+24+10)):BR(-UUI.RIGHT_WIDTH-9, 12):Backdrop("Interface\\GLUES\\COMMON\\Glue-Tooltip-Background")
    local tl = CoreUIDrawBorder(center, 1, "U1T_InnerBorder", 16, UUI.Tex'UI2-border-inner-corner', 16, true)
    local scroll = CoreUICreateHybridStep1(nil, center(), 9, nil, true, "LINE")
    UUI.MakeMove(scroll);
    center.scroll = scroll;
    WW(scroll):TL(UUI.BUTTON_P+2,-UUI.BUTTON_P-2):BR(-23, 41):un();
    scroll:SetSize(409,325)
    scroll.scrollBar.doNotHide = 1
    center:Texture(nil, "BORDER", UUI.Tex'UI2-scroll-end'):Size(32):TR():up()
    :Texture(nil, "BORDER", UUI.Tex'UI2-scroll-end'):Size(32):BR():SetTexRotate("V"):up()
    :CreateTexture(nil, "BORDER", 'U1T_ScrollMid'):Size(32):TL("$parent", "TR", -32, -32):BR(0, 32):up()
    WW(scroll.scrollBar):TL(scroll, "TR", 1, -9):BL(scroll, "BR", 1, -21)
    :AddFrameLevel(1)
    :un()
    WW(scroll.scrollUp):TOP(0,17):Size(18,17):un();
    WW(scroll.scrollDown):BOTTOM(0,-17):Size(18,17):un();
    scroll.creator = UUI.Center.ScrollHybridCreator;
    scroll.updateFunc = UUI.Center.ScrollHybridUpdater;

    function scroll:getNumFunc()
        return math.ceil(U1GetNumCurrentAddOns()/self:GetParent().cols);
    end

    center.cols = UUI.CENTER_COLS
    CoreUICreateHybridStep2(scroll, 0, 0, "TOPLEFT", "TOPLEFT", UUI.BUTTON_OFFSET)
    local l = center:Texture(nil, "BORDER", UUI.Tex'UI2-bg-bottom-end'):BL(2,-24):SetSize(16, 64)
    local r = center:Texture(nil, "BORDER", UUI.Tex'UI2-bg-bottom-end'):BR(-21,-24):SetSize(16, 64):SetTexRotate("H")
    center:CreateTexture(nil, "BORDER", 'U1T_BottomMid'):Size(16,64):TL(l, "TR"):BR(r, "BL"):up()
    center:Frame():CreateTexture(nil, "OVERLAY"):SetTexture(UUI.Tex'UI2-shade-dark-deeper'):ALL():up():SetHeight(32):BL(l,"TL"):BR(r,"TR"):AddFrameLevel(2, center)
    StaticPopupDialogs["163UIUI_LOAD_ALL_CONFIRM"] = {preferredIndex = 3,
        text = LOCALE_zhCN and "您确认吗？不建议您加载全部插件\n\n老农整合了非常多的优秀插件，但玩家一般用不到全部功能。建议您在默认方案的基础上选择几个自己需要的，不然会显得有点杂乱。" or "您確認嗎？不建議您加載全部插件\n\n老農整合了非常多的優秀插件，但玩家一般用不到全部功能。建議您在默認方案的基礎上選擇幾個自己需要的，不然會顯得有點雜亂。",
        button1 = YES,
        button2 = CANCEL,
        OnAccept = function(self, data)
            UUI.Center.BtnLoadAllOnClick()
        end,

        hideOnEscape = 1,
        timeout = 0,
        exclusive = 1,
        whileDead = 1,
    }
    StaticPopupDialogs["163UIUI_CONFLICT_CONFIRM"] = {preferredIndex = 3,
        text = LOCALE_zhCN and "此插件与以下插件冲突：\n\n%1$s\n\n确认关闭这些插件并重载界面？" or "此插件與以下插件沖突：\n\n%1$s\n\n確認關閉這些插件並重載界面？",
        button1 = YES,
        button2 = CANCEL,
        OnAccept = function(self, data)
            local info = U1GetAddonInfo(data[2])

            if info then
                local other_loaded = false

                for _, other in ipairs(info.conflicts or _empty_table) do
                    if C_AddOns.IsAddOnLoaded(other) then
                        U1DisableAddOn(other)
                        other_loaded = true
                    end
                end

                U1EnableAddOn(data[2])
                if other_loaded then return U1ReloadUI() end
            end
        end,

        OnCancel = function(self, data)
            data[1]:SetChecked(false)
        end,

        hideOnEscape = 1, timeout = 0, exclusive = 1, whileDead = 1,
    }
    StaticPopupDialogs["163UIUI_WEAK_CONFLICT_CONFIRM"] = {preferredIndex = 3,
        text = LOCALE_zhCN and "此插件与以下在功能上有重叠：\n\n%1$s\n\n同时开启它们可能导致问题，建议只开一个。你确定要同时加载本插件吗？" or "此插件與以下在功能上有重疊：\n\n%1$s\n\n同時開啟它們可能導致問題，建議只開一個。你確定要同時加載本插件嗎？",
        button1 = YES,
        button2 = CANCEL,
        OnAccept = function(self, data)
          local info = U1GetAddonInfo(data[2])
          if info then U1LoadAddOn(data[2]) end
        end,

        OnCancel = function(self, data)
          data[1]:SetChecked(false)
        end,

        hideOnEscape = 1, timeout = 0, exclusive = 1, whileDead = 1,
    }
    StaticPopupDialogs["163UIUI_LOAD_CONFIRM"] = {preferredIndex = 3,
        text = LOCALE_zhCN and "此插件%1$s\n你确定仍要加载吗？" or "此插件%1$s\n你確定仍要加載嗎？",
        button1 = YES,
        button2 = CANCEL,
        OnAccept = function(self, data)
          local info = U1GetAddonInfo(data[2])

          if info then
              U1LoadAddOn(data[2])
          end
        end,

        OnCancel = function(self, data)
          data[1]:SetChecked(false)
        end,

        hideOnEscape = 1, timeout = 0, exclusive = 1, whileDead = 1,
    }
    local btn = TplPanelButton(center,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :SetScript("OnClick", function()
        local tag = U1GetSelectedTag()

        if not tag or tag == "ABYUI" or tag == "BIG" then
            StaticPopup_Show("163UIUI_LOAD_ALL_CONFIRM")
        else
            UUI.Center.BtnLoadAllOnClick()
        end
    end):un();

    UUI.AddChangeWithColsButton(btn, L["全部加载"], L["全开"])
    CoreUIEnableTooltip(btn, L["加载当前显示的所有插件"], function(self, tip)

        if InCombatLockdown() then
            tip:AddLine(L["注意：战斗中执行此操作可能会导致大量错误，建议执行完毕后重载界面。"], 1, .1, .1, 1)
        end

        tip:AddLine(L["注意：可能会加载近一分钟之久，期间游戏会停止响应，请安心等待。"], nil, nil, nil, 1)
    end)

    main.btnLoadAll = btn;
    local btn = TplPanelButton(center,nil, UUI.PANEL_BUTTON_HEIGHT):Set3Fonts(UUI.FONT_PANEL_BUTTON)
    :SetScript("OnClick", UUI.Center.BtnDisAllOnClick):un();
    UUI.AddChangeWithColsButton(btn, L["全部停用"], L["全关"])
    CoreUIEnableTooltip(btn, L["停用当前显示的所有插件"], function(self, tip)

        if InCombatLockdown() then
            tip:AddLine(L["注意：战斗中执行此操作可能会导致大量错误。"], 1, .1, .1, 1)
        end

        tip:AddLine(L["停用后请手动重载界面"], nil, nil, nil, 1)
    end);

    main.btnDisAll = btn;
    CoreUIAnchor(center(), "BOTTOMRIGHT", "BOTTOMRIGHT", -30, 10, "RIGHT", "LEFT", -5, 0, main.btnDisAll, main.btnLoadAll)
    local chkLoaded = TplCheckButton(center):Key("chkLoaded"):Size(24):Set3Fonts(UUI.FONT_PANEL_BUTTON):SetText(L["已启用"]):SetScript('OnClick', UUI.Center.FilterButtonOnClick):un()
    chkLoaded.tag = 'LOADED'
    CoreUIEnableTooltip(chkLoaded, L["说明"], L["显示当前分类下已启用的插件"])
    local chkDisabled = TplCheckButton(center):Key("chkDisabled"):Size(24):Set3Fonts(UUI.FONT_PANEL_BUTTON):SetText(L["未启用"]):SetScript('OnClick', UUI.Center.FilterButtonOnClick):un()
    chkDisabled.tag = 'NLOADED'
    CoreUIEnableTooltip(chkDisabled, L["说明"], L["显示当前分类下未启用的插件"])
    chkLoaded.other = chkDisabled
    chkDisabled.other = chkLoaded
    chkLoaded:SetPoint("BOTTOMLEFT", 10, 8);
    chkDisabled:SetPoint("LEFT", chkLoaded.text, "RIGHT", 5, -1);
    UUI.AddChangeWithCols("Center.FilterButtonAdjust", UUI.Center.FilterButtonAdjust)
end

function UUI.Center.ScrollToAddon(name)
    local center = UUI().center
    name = name or U1GetSelectedAddon()

    if(name) then
        for i=1, U1GetNumCurrentAddOns() do
            if U1GetCurrentAddOnInfo(i) == name then
                CoreUIScrollTo(center.scroll, math.ceil(i / center.cols) - 1);

                return;
            end
        end
    end
end

function UUI.Center.Resize(self)
    CoreUICreateHybridButtonsOnSizeChanged(self);
    UUI.SizeFitCols();
end

function UUI.Center.Refresh()
    UUI().center.scroll.update();
end

function UUI.Center.ButtonOnClick(self)
    local f = UUI()

    if(self.addonName == U1GetSelectedAddon() and (f.right:IsVisible() and f.right.addonName==self.addonName))then
        U1SelectAddon(nil, true);
        UUI.Center.Refresh();
    else
        U1SelectAddon(self.addonName);
    end
end

function UUI.Center.ButtonUpdateTooltip(self)
    if not self.addonName then return end
    GameTooltip:ClearAllPoints()
    GameTooltip_SetDefaultAnchor(GameTooltip, self)
    UUI.SetAddonTooltip(self.addonName, GameTooltip);
    GameTooltip:Show();
end

function UUI.Center.ButtonOnEnter(self)
    UUI.Center.ButtonUpdateTooltip(self)
    local info = U1GetAddonInfo(self.addonName)

    if info and (info.installed or info.dummy) and not info.temporarilyForceDisable then
        self.text1:SetTextColor(1, .96, .63)
    end
end

function UUI.Center.ButtonOnLeave(self)
    local f = UUI();
    local txt = self.text1
    local info = U1GetAddonInfo(self.addonName)

    if not info.temporarilyForceDisable then
        txt:SetTextColor(txt.r, txt.g, txt.b, txt.a)
    end

    GameTooltip:Hide();
end

function UUI.Center.CheckOnClick(self)
    UUI.ClickAddonCheckBox(self, self:GetParent().addonName, self:GetChecked());
end

function UUI.Center.CheckOnEnter(self)
    local btn = self:GetParent();
    WW(btn):On("Enter"):LockHighlight():un()
end

function UUI.Center.CheckOnLeave(self)
    local btn = self:GetParent();
    WW(btn):On("Leave"):UnlockHighlight():un()
end

UUI.CENTER_BTN_TEX_RIGHT = 182 / 256

function UUI.Center.ScrollCreateOnButton(lineButton)
    local b = lineButton:Button():Size(UUI.BUTTON_W, UUI.BUTTON_H);
    b:SetMotionScriptsWhileDisabled(true);
    CoreUIEnableTooltip(b);
    b:SetScript("OnEnter", UUI.Center.ButtonOnEnter);
    b:SetScript("OnClick", UUI.Center.ButtonOnClick);
    b:SetScript("OnLeave", UUI.Center.ButtonOnLeave);
    b.UpdateTooltip = UUI.Center.ButtonUpdateTooltip;
    local icon = b:Frame():Key("icon"):Size(UUI.ICON_W):TL(4, -6)--lnui，图标位置
    :Texture():Key("tex"):ALL():SetTexture("Interface\\Buttons\\Button-Backpack-Up"):up()
    :un();
    local check = b:CheckButton(nil, "UICheckButtonTemplate"):Key("check"):RIGHT(-UUI.CHECK_W/4, 0):Size(UUI.CHECK_W):AddFrameLevel(1)
    :SetMotionScriptsWhileDisabled(true)
    :SetScript("OnClick", UUI.Center.CheckOnClick)
    :SetScript("OnEnter", UUI.Center.CheckOnEnter)
    :SetScript("OnLeave", UUI.Center.CheckOnLeave)
    :un()
    b:CreateFontString():Key("text1"):LEFT(UUI.CENTER_TEXT_LEFT, 1):RIGHT(check, "LEFT", 2, 0):SetJustifyH("LEFT"):SetNonSpaceWrap(false):un()
    b:CreateFontString():Key("text2"):LEFT(UUI.CENTER_TEXT_LEFT, -9):RIGHT(check, "LEFT", 2, 0):SetJustifyH("LEFT"):SetFontObject(U1FCenterTextTiny):SetMaxLines(1):un()
    b:Texture(nil, "BACKGROUND", UUI.Tex"UI2-center-btn", 0,UUI.CENTER_BTN_TEX_RIGHT,0,.1875):ToTexture("Normal"):ALL():un()
    b:Texture(nil, "HIGHLIGHT", UUI.Tex"UI2-center-btn", 0,UUI.CENTER_BTN_TEX_RIGHT,.2175,.275):ToTexture("Highlight", "ADD"):ALL():SetAlpha(.4):un()

    return b:un();
end

function UUI.Center.ScrollHybridCreator(self, index, name)
    local btn = WW(self.scrollChild):Frame(name):Size(1, UUI.BUTTON_H);
    local height = btn:GetHeight();
    btn.btns = {};

    for i = 1, UUI.MAX_COL do
        btn.btns[i] = UUI.Center.ScrollCreateOnButton(btn);

        if (i == 1) then
            btn.btns[i]:SetPoint("LEFT", 0, 0);
        else
            btn.btns[i]:SetPoint("LEFT", btn.btns[i - 1], "RIGHT", UUI.BUTTON_P, 0);
        end
    end

    return btn:un();
end

function UUI.Center.ScrollUpdateOneButton(b, idx)
    local addonName, info = U1GetCurrentAddOnInfo(idx);
    b.addonName = addonName;
    b.text1:SetFontObject( U1.CN and (not UI163_USER_MODE and not info.registered or U1GetShowOrigin()) and U1FCenterTextTiny or U1FCenterTextMid)

    if(not info.icon and not info.atlas) then
        if(not info.noAddonLoaderLDBIcon) then
            info.noAddonLoaderLDBIcon = true
            local meta = C_AddOns.GetAddOnMetadata(addonName, 'X-LoadOn-LDB-Launcher')

            if(meta) then
                local texture, brokername = string.split(' ', meta)

                if(texture) then
                    info.icon = texture
                end
            end
        end

        if(not info.icon) then
            local dataobj = DataBroker:GetDataObjectByName(addonName)
            or DataBroker:GetDataObjectByName(addonName..'Launcher')
            or DataBroker:GetDataObjectByName('Broker_'..addonName)

            if(dataobj and dataobj.icon) then
                info.icon = dataobj.icon
            end
        end
    end

    if info.atlas then
        b.icon.tex:SetAtlas(info.atlas)
    else
        b.icon.tex:SetTexture(info.icon or UUI.DEFAULT_ICON)
    end

    local addonId = info.installed;

    if addonId or info.dummy then
        b:Enable();
        b:GetHighlightTexture():Show()
        b.icon.tex:SetVertexColor(1,1,1)
        b.check:Show()
        CoreUIEnableOrDisable(b.check, not info.protected and not U1IsAddonCombatLockdown(addonName));
        b.check:SetChecked(U1IsAddonEnabled(addonName));
        b.text1:SetShadowOffset(2, -2)
        local enabled = U1IsAddonEnabled(addonName)
        local loaded = C_AddOns.IsAddOnLoaded(addonName)

        if loaded or (info.dummy and enabled) or (false and info.lod and enabled) then
            b.text1:SetShadowOffset(2,-2)
            b:GetNormalTexture():SetVertexColor(1,1,1)
            CoreUIUndesaturateTexture(b.icon.tex);
            CoreUIUndesaturateTexture(b:GetNormalTexture());

            if(enabled) then
                b.text1:SetTextColor(0.81, 0.65, 0.48);
            else
                b.text1:SetTextColor(0.71, 0.5, 0.30);
            end
        else
            b.text1:SetShadowOffset(1,-1)
            b:GetNormalTexture():SetVertexColor(.75,.75,.75)
            if not (info.lod and enabled) then CoreUIDesaturateTexture(b.icon.tex); end
            CoreUIDesaturateTexture(b:GetNormalTexture());

            if(enabled) then
                if info.lod then
                    b.text1:SetTextColor(0.81, 0.65, 0.48);
                else
                    b.text1:SetTextColor(1, .2, .2);
                end
            else
                b.text1:SetTextColor(.5, .5, .5);
            end
        end

        if(addonName==U1GetSelectedAddon())then
            b.text1:SetTextColor(1, .96, .63)
            b:GetNormalTexture():SetTexCoord(0,UUI.CENTER_BTN_TEX_RIGHT,.375,.5625)
            CoreUIUndesaturateTexture(b:GetNormalTexture());
        else
            b:GetNormalTexture():SetTexCoord(0,UUI.CENTER_BTN_TEX_RIGHT,0,.185)
        end
    else
        b:Disable();
        b:GetHighlightTexture():Hide()
        b.icon.tex:SetVertexColor(.3,.3,.3)
        b.check:Hide()
        b.text1:SetTextColor(.5, .5, .5, .5);
        b:GetNormalTexture():SetTexCoord(0,UUI.CENTER_BTN_TEX_RIGHT,0,.185)
        b:GetNormalTexture():SetVertexColor(.3,.3,.3)
        CoreUIDesaturateTexture(b:GetNormalTexture())
        CoreUIDesaturateTexture(b.icon.tex);
    end

    local text = UUI().search:GetSearchText()
    local title = U1GetAddonTitle(addonName)
    local showText2 = false

    if(text=="")then
        b.text1:SetText(title);
    else
        local pattern = nocase(text);

        if(title:find(pattern)) then
            b.text1:SetText(title:gsub(pattern, "|cff00ff00%0|r"));
        elseif(addonName:find(pattern)) then
            b.text1:SetText(title);
            b.text2:SetText(info.name:gsub(pattern, "|cff00ff00%0|r"))
            showText2 = true
        else
            b.text1:SetText(title);
        end
    end

    CoreUIShowOrHide(b.text2, showText2)
    b.text1:SetMaxLines(showText2 and 1 or (U1.CN and 1 or 2))
    b.text1:SetPoint("LEFT", UUI.CENTER_TEXT_LEFT, showText2 and 6 or 1)
    local txt = b.text1
    txt.r, txt.g, txt.b, txt.a = txt:GetTextColor()
    if (addonId or info.dummy) and b:IsMouseOver() then b.text1:SetTextColor(1, .96, .63) end

    if info.temporarilyForceDisable then
        b.text1:SetTextColor(.7, .1, .1);
    end
end

function UUI.Center.ScrollHybridUpdater(self, button, index)
    local cols = self:GetParent().cols;

    for i = 1, #button.btns do
        local b = button.btns[i]

        if i>cols then
            b:Hide()
        else
            local idx=(index-1)*cols+i;

            if idx >U1GetNumCurrentAddOns()then
                b:Hide()
            else
                UUI.Center.ScrollUpdateOneButton(b, idx)
                b:Show();
            end
        end
    end
end

function UUI.Center.FilterButtonOnClick(self)
    local other = self.other

    if(self:GetChecked() == other:GetChecked()) then
        U1SetAdditionalFilter(nil)
    else
        local tag = self:GetChecked() and self.tag

        if(other:GetChecked()) then
            tag = other.tag
        end

        U1SetAdditionalFilter(tag)
    end
end

function UUI.Center.FilterButtonAdjust(cols)
    local main = UUI()
    main.center.chkLoaded:SetText(cols<2 and format("|cff00ff00 %d|r", select(2, U1GetTagInfoByName("LOADED"))) or format(L["已启用|cff00ff00 %d|r"], select(2, U1GetTagInfoByName("LOADED"))));
    main.center.chkDisabled:SetText(cols<2 and format("|cffAAAAAA %d|r", select(2, U1GetTagInfoByName("NLOADED"))) or format(L["未启用|cffAAAAAA %d|r"], select(2, U1GetTagInfoByName("NLOADED"))));
end

UUI.addonToLoad, UUI.loadTimer = {}, nil

function UUI.LoadAddons(deepToggleChildren)
    local used = 0;

    while (used < 0.2) do
        local name = table.remove(UUI.addonToLoad, 1);

        if(not name) then
            U1Message(L["全部插件加载完毕."])
            CoreCancelTimer(UUI.loadTimer);
            UUI.loadTimer = nil
            UUI.Center.Refresh();
            UUI.Right.ADDON_SELECTED();

            return
        end

        if(not C_AddOns.IsAddOnLoaded(name)) then
            U1ToggleAddon(name, true, nil, deepToggleChildren)
            used = used + 0.1;
        end
    end
end

function UUI.Center.BtnLoadAllOnClick(self)
    if UUI.loadTimer then return end
    local deepToggleChildren = true
    table.wipe(UUI.addonToLoad)
    local names = {}
    for i=1, U1GetNumCurrentAddOns() do names[i] = U1GetCurrentAddOnInfo(i) end

    for _, name in ipairs(names) do
        local info = U1GetAddonInfo(name);

        if (not U1IsAddonEnabled(name) and (info.installed or info.dummy)) then
            if not info.ignoreLoadAll then
                if not C_AddOns.IsAddOnLoaded(name) then
                    table.insert(UUI.addonToLoad, name)
                else
                    U1ToggleAddon(name, true, nil, deepToggleChildren)
                end
            end
        else
            if deepToggleChildren then
                U1ToggleChildren(name, true, nil, true)
            end
        end
    end

    UUI.loadTimer = CoreScheduleTimer(true, 0.05, UUI.LoadAddons, deepToggleChildren);
end

function UUI.Center.BtnDisAllOnClick(self)
    local names = {}
    local deepToggleChildren = IsControlKeyDown()
    for i=1, U1GetNumCurrentAddOns() do names[i] = U1GetCurrentAddOnInfo(i) end

    for _, name in ipairs(names) do
        local info = U1GetAddonInfo(name);

        if U1IsAddonEnabled(name) and not info.protected and name~=strlower(U1Name) then
            U1ToggleAddon(name, false, nil, deepToggleChildren)
        else
            if deepToggleChildren then
                U1ToggleChildren(name, false, nil, true)
            end
        end
    end

    UUI.ReloadFlash(self, false);
    UUI.Center.Refresh();
    UUI.Right.ADDON_SELECTED();
end

function UUI.Right.Create(main)
    local right = main:Frame(nil,"BackdropTemplate","right"):TL(main,"TR", -UUI.RIGHT_WIDTH, -(UUI.TOP_HEIGHT+10+24+10)):BR(-12, 12):Backdrop("Interface\\GLUES\\COMMON\\Glue-Tooltip-Background")
    local l = right:Texture(nil, "BORDER", UUI.Tex'UI2-chain-end'):Size(16,16):TL(-10,0)
    local r = right:Texture(nil, "BORDER", UUI.Tex'UI2-chain-end'):Size(16,16):BL(-10,0):SetTexRotate("V")
    right:CreateTexture(nil, "BORDER", 'U1T_ChainMid'):Size(16,1):TL(l, "BL"):BR(r, "TR"):up()
    local check = CoreUICreateCheckButtonWithIcon(right, nil, 22, 16):Key("check"):Set3Fonts(UUI.FONT_PANEL_BUTTON):BL(right, "TL", -5,7):un();
    check.text:SetMaxLines(1)
    check:SetScript("OnClick", UUI.Center.CheckOnClick);
    CoreUIEnableTooltip(check, nil, function(self, tip)
        local name = self:GetParent().addonName
        if name then UUI.SetAddonTooltip(name, tip) end
    end, true)
    local _,_,_,_,_,_,t = CoreUIDrawBorder(right, 1, "U1T_InnerBorder", 16, UUI.Tex'UI2-border-inner-corner', 16, true)  t:Hide()
    local topw = UUI.RIGHT_WIDTH-44
    right.tabBottom = right:Texture(nil, "BORDER", UUI.Tex'UI2-border-right-top'):Size(topw,16):TR(-18,1)
    right.tabBg = right:Texture(nil, "OVERLAY", UUI.Tex'UI2-tab-1'):Size(128,64):BR(right.tabBottom, "TR", 10, -3):un()

    local function clickTabButton(self)
        UUI.Right.TabChange(self:GetID(), nil, true)
    end

    local function createTabButton(title, info)
        local btn = right:Button():Size(48, 32):SetMotionScriptsWhileDisabled(true)
        :Texture(nil, nil, "Interface\\PaperDollInfoFrame\\UI-Character-Tab-RealHighlight"):TL(-9,11):BR(7,-14):ToTexture("Highlight"):up()
        :SetScript("OnClick", clickTabButton);
        CoreUIEnableTooltip(btn(), title, info)

        return btn;
    end

    right.tabs = {}
    right.tabs[1] = createTabButton(L["插件选项"]):SetID(1):BR(right.tabBg, -73, 2):un()
    right.tabs[2] = createTabButton(L["插件介绍"]):SetID(2):BR(right.tabBg, -17, 2):un()
    right:Texture(nil, "BORDER", UUI.Tex'UI2-scroll-end'):Size(32):TR():up()
    :Texture(nil, "BORDER", UUI.Tex'UI2-scroll-end'):Size(32):BR():SetTexRotate("V"):up()
    :CreateTexture(nil, "BORDER", 'U1T_ScrollMid'):Size(32):TL("$parent", "TR", -32, -32):BR(0, 32):up()
    local scroll = WW:ScrollFrame(tostring(right).."Scroll", right, "MinimalScrollFrameTemplate"):Key("scroll"):Size(UUI.RIGHT_WIDTH-33,100):TL(2,-5):BR(-22,5)
    :CreateTexture(nil,"BACKGROUND"):Key("wm"):SetTexture(U1.CN and UUI.Tex'UI2-watermark' or nil):SetAlpha(0.125):Size(1, 1):BL(5, 0):up()
    :un();
    scroll.scrollBarHideable = nil
    _G[scroll.ScrollBar:GetName().."Track"]:SetAlpha(0.3)
    scroll.scrollBar = scroll.ScrollBar
    WW(scroll.scrollBar):TL(scroll, "TR", 0, -16):BL(scroll, "BR", 0, 15)
    local scrollUp = _G[scroll.ScrollBar:GetName().."ScrollUpButton"]
    local scrollDown = _G[scroll.ScrollBar:GetName().."ScrollDownButton"]
    WW(scrollUp):TOP(0,17):Size(18,17):un()
    WW(scrollDown):BOTTOM(0,-17):Size(18,17):un()
    WW(scroll):On("Load"):un();
    UUI.Right.CreatePageDesc(right)
    right = right:un();
end

function UUI.Right.CreatePageDesc(right)
    local scroll = right.scroll
    right.pageCfg = WW:Frame(nil, scroll):AddToScroll(scroll):Size(scroll:GetWidth(), 10):un();
    local pageDesc = WW:Frame(nil, scroll):Size(scroll:GetWidth(), 10):un(); right.pageDesc = pageDesc
    local font = (U1.CN and ChatFontNormal or GameFontNormal):GetFont()
    WW:SimpleHTML(nil, right):Key("html"):TL(5, -5):Size(scroll:GetWidth()-10, 10)
    :SetFont("P" ,font,U1.CN and 13 or 12,""):SetTextColor("P",0.81, 0.65, 0.48):SetSpacing("P",5)
    :SetFont("H1",font,U1.CN and 14 or 13,""):SetTextColor("H1",.9,.9,.7):SetSpacing("H1",5)
    :SetFont("H2",font,U1.CN and 13 or 12,""):SetTextColor("H2",.9,.9,.7):SetSpacing("H2",4)
    :SetFont("H3",font,U1.CN and 12 or 11,""):SetTextColor("H3",.9,.9,.7):SetSpacing("H3",3):SetIndentedWordWrap("H3",true)
    :un();
    local factor = 1
    WW:Frame(nil, pageDesc):Key("pics"):Size(200*factor, 128*factor):TL("$parent", "TL", 8+(scroll:GetWidth()-12-200)/2, -4-6)
    :CreateTexture():Key("tex"):ALL():up()
    :CreateFontString():Key("caption"):SetFontObject(U1FTextTinyOUTLINE):SetTextColor(1,.96,.63,0.5):TL(0,-3):up()
    local border = WW:Frame(nil, pageDesc.pics, "BackdropTemplate"):Key("border"):TL(-2, 2):BR(2,-2):Backdrop(nil,UUI.Tex'TuiBlank',1):SetBackdropBorderColor(.3,.3,.3):un()
    local outset = -2 WW:Frame(nil, border, "BackdropTemplate"):TL(-3 - outset, 3 + outset):BR(3 + outset, -3 - outset):Backdrop(nil,UUI.Tex'TuiBlank',1):SetBackdropBorderColor(.3,.3,.3,.5):un()

    local function pageButtonOnClick(self)
        local pics = self:GetParent();
        local isprev = self== pics.prev
        local other = isprev and pics.next or pics.prev;
        local dots = pics.dots;
        local selected = (dots.selected or 1) + (isprev and -1 or 1);
        if selected == (isprev and 1 or dots.numDots) then self:Hide() end
        other:Show();
        dots:UpdateDots(selected)
    end

    local function pageButtonCreate(btn)
        btn:SetScript("OnClick", pageButtonOnClick)
        UUI.MakeMove(btn)
    end

    WW:Button(nil, pageDesc.pics):Key("prev"):TL():BR(-pageDesc.pics:GetWidth()/2,0):CreateTexture():SetTexture("Interface\\BUTTONS\\UI-SpellbookIcon-PrevPage-Up"):SetTexCoord(0.3,0.65,0.28,0.75):Size(20,20):LEFT(5,0):ToTexture("Highlight"):up():un()
    WW:Button(nil, pageDesc.pics):Key("next"):TL(pageDesc.pics:GetWidth()/2,0):BR():CreateTexture():SetTexture("Interface\\BUTTONS\\UI-SpellbookIcon-NextPage-Up"):SetTexCoord(0.3,0.65,0.28,0.75):Size(20,20):RIGHT(-5,0):ToTexture("Highlight"):up():un()
    pageButtonCreate(pageDesc.pics.prev)
    pageButtonCreate(pageDesc.pics.next)
    local dots = WW:Frame(nil, pageDesc.pics):Key("dots"):TOP(border, "BOTTOM", 0, -3):Size(120, 10):un();
    dots.texs = {}

    function dots:UpdateDots(selected)
        self.selected = selected

        for i = 1, self.numDots do
            if i==selected then
                self.texs[i]:SetTexture("Interface\\COMMON\\Indicator-Yellow"):SetAlpha(1)
            else
                self.texs[i]:SetTexture("Interface\\COMMON\\Indicator-Gray"):SetAlpha(0.8)
            end
        end

        local pics = self:GetParent()
        local picsInfos = pics.picsInfos
        local showCaption = true

        if type(picsInfos)=="string" then
            table.wipe(_temp_table)
            _temp_table[1]=picsInfos
            picsInfos=_temp_table
            showCaption = nil
        end

        for _, pic in ipairs(picsInfos) do
            local path, num, width = strsplit(",", pic) num = tonumber(num) width = tonumber(width)

            if selected <= num then
                pics.tex:SetTexture("Interface\\AddOns\\"..UUI.PICS_ADDON.."\\"..path)

                if num and num > 1 then
                    pics.tex:SetTexCoord(200*(selected-1)/width,200*(selected)/width,0,1)
                else
                    pics.tex:SetTexCoord(0,1,0,1)
                end

                pics.caption:SetText(showCaption and U1GetAddonTitle(path) or "")
                break
            end

            selected = selected - num
        end
    end

    function dots:CreateDots(num)
        self.numDots = num;

        for i=#self.texs+1, num do
            self.texs[i]=WW(self:CreateTexture()):Size(10,10):TL((i-1)*20+10, 0)
        end

        for i=1,#self.texs do CoreUIShowOrHide(self.texs[i], i<=num) end
        self:SetSize(20*num, 10);
        dots:UpdateDots(1);
    end
end

function UUI.Right.SetHtmlUpdateLog(tmp, log)

    for _, s in ipairs(log) do
        table.insert(tmp, format("<H3>-%s</H3>", CoreEncodeHTML(s:gsub("<a .->.-</a>", ""))))
    end

    table.insert(tmp, "<IMG height='5'/>");
end

function UUI.Right.GetTitleFormat()
    return "<img height='10'/><H1>|cffffb233%s|r</H1><H3>|TInterface\\DialogFrame\\UI-DialogBox-Gold-Background:2:185:0:1|t</H3>";
end

function UUI.Right.SetHTML(right, name)
    if not name and right.tagName==UUI.DEFAULT_TAG then name=U1Name end

    if not name then
        local _,num,caption,order,desc = U1GetTagInfoByName(right.tagName)
        if right.tagName=="CLASS" then caption = L["TAG_CLASS"] end
        desc = (desc and desc ~= "") and format(L["<P>　%s<br/><br/></P>"], CoreEncodeHTML(desc)) or ""
        local text = "<HTML><BODY>"..format(UUI.Right.GetTitleFormat(), L["插件分类："]..CoreEncodeHTML(caption)) .. desc .. L["<P>　%s</P></BODY></HTML>"];
        right.html:SetText(format(text, L["插件数："]..num));
    else
        local info = U1GetAddonInfo(name);
        local title = U1GetAddonTitle(name, false)
        local name, _, notes, _, reason = C_AddOns.GetAddOnInfo(name)
        local loaded = C_AddOns.IsAddOnLoaded(name);
        local desc = info.desc or ""

        if(type(desc)=="table") then
            desc = table.concat(desc, "`");
        end

        local text = UUI().search:GetSearchText()

        if(text~="")then
            local pattern = nocase(text);

            if(desc:find(pattern)) then
                desc = desc:gsub(pattern, "|cff00ff00%0|r");
            end
        end

        desc = CoreEncodeHTML(desc, true):gsub("`", L["<BR/>　"]);

        if(info.dummy)then
            desc = desc..L["<BR/><BR/>　插件集包含以下插件："];

            for _, v in ipairs(info.children) do
                if U1IsAddonInstalled(v) then
                    desc = desc..format(L["<BR/>　|cffe6e6b3 - %s|r"],U1GetAddonTitle(v));
                end
            end
        end

        local page = right.pageDesc;
        local text = "<HTML><BODY>%s%s%s"..format(UUI.Right.GetTitleFormat(), L["插件介绍"])..L["<P>　%s<br/></P>%s</BODY></HTML>"];
        local author, modifier, changes, tags = "", "", "", ""

        if info.tags and #info.tags > 0 then
            for _, tag in ipairs(info.tags) do
                if tag ~= TAG_GOOD then
                    tag = select(3, U1GetTagInfoByName(tag))
                    if tag then tags = tags .. ", " .. tag end
                end
            end

            tags = format("<P>|cffe6e6b3"..L["分类："].."%s|r</P>", CoreEncodeHTML(tags:sub(3)));
        end

        if info.author then
            author = format(L["<P>|cffe6e6b3作者：%s|r</P>"], CoreEncodeHTML(info.author))
        end

        if info.modifier then
            modifier = format(L["<P>|cffe6e6b3修改：%s|r</P>"], CoreEncodeHTML(info.modifier))
        end

        if U1_CHANGES then
            local MAX_CHANGES_ALL, MAX_CHANGES_SINGLE = 3, 5
            local tmp = _temp_table or {} table.wipe(tmp);

            if strlower(name)==U1Name:lower() then
                author = ""

                for i=1, MAX_CHANGES_ALL do
                    local change = U1_CHANGES[i]
                    if not change then break end
                    table.insert(tmp, format(L["<H2 align='center'>|cff7f7fff◆ %s ◆|r</H2>"], change.time))

                    for k, v in pairs(change) do
                        if k~="time" then
                            v.title = U1GetAddonInfo(k) and U1GetAddonInfo(k).title or k
                            table.insert(tmp, format(L["<H2>◇|cffffd200%s|r</H2>"], v.title))
                            UUI.Right.SetHtmlUpdateLog(tmp, v)
                        end
                    end
                end
            else
                local i = 1

                for _, change in ipairs(U1_CHANGES) do
                    for k, v in pairs(change) do
                        if k~="time" then
                            v.parent = v.parent or strlower((U1GetAddonInfo(k) or _empty_table).parent or "_NIL")
                            local justthis = strlower(k)==strlower(name)

                            if justthis or v.parent==strlower(name) then
                                v.title = U1GetAddonInfo(k) and U1GetAddonInfo(k).title or k
                                table.insert(tmp, format(L["<H2>|cff7f7fff◇ %s%s ◇|r</H2>"], change.time:gsub(L[".*年(.*) %d+:%d+"], "%1"), justthis and "" or " - "..v.title))
                                UUI.Right.SetHtmlUpdateLog(tmp, v)
                                i=i+1; if i> MAX_CHANGES_SINGLE then break end
                            end
                        end
                    end

                    if i> MAX_CHANGES_ALL then break end
                end
            end

            if(#tmp>0) then
                table.insert(tmp, 1, format(UUI.Right.GetTitleFormat(), L["最近更新"]))
                changes = table.concat(tmp);
            end
        end

        right.html:SetText(format(text, author, modifier, tags, desc, changes:gsub("<H3>%- </H3>","")));
    end
end

function UUI.Right.IsAddonHasCfg(name, info)
    if #info > 0 or info._hasCfg then return true end

    for k, v in U1IterateAllAddons() do
        if(v.parent == name and not v.hide) then
            info._hasCfg = true

            return true
        end
    end

    info._hasCfg = false

    return false
end

function UUI.Right.ADDON_SELECTED(name)
    if not UUI():IsVisible() then return end
    local right = UUI().right
    name = name or U1GetSelectedAddon()

    if(not name)then
        right.hasCfg = nil;
        right.addonName = nil;
        right.tagName = U1GetSelectedTag();
        UUI.Right.TabChange(2)
        right.check:Hide();

        return
    else
        right.addonName = name;
        right.check:Show();
        local info = U1GetAddonInfo(name);

        if(info.ldbIcon)then
            right.check.icon:Show();
            right.check:SetIcon(info.ldbIcon==1 and info.icon or info.ldbIcon);
        else
            right.check.icon:Hide();
        end

        right.check:SetText(U1GetAddonTitle(name));
        right.check:EnableOrDisable(info.installed or info.dummy);

        if(info.protected or U1IsAddonCombatLockdown(name)) then
            right.check:Disable();
        end

        right.check:SetChecked(U1IsAddonEnabled(name));
        right.hasCfg = UUI.Right.IsAddonHasCfg(name, info)
        right.check.text:SetWidth(UUI.RIGHT_WIDTH - (right.hasCfg and 163 or 113));
        UUI.Right.TabChange(right.selectedTab or 1)
    end
end

function UUI.Right.ShowPageBucket(name)
    local self = UUI().right
    CoreCall("CtlShowPage", name, self.pageCfg);
    CoreCall("CtlSearchPage", self.pageCfg, self:GetParent().search:GetSearchText());
    self.pageCfg:Show();
    self.scroll:SetScrollChild(self.pageCfg);
end

function UUI.Right.SetPics(numPics, picsInfos)
    local pics = UUI().right.pageDesc.pics;
    pics.picsInfos = picsInfos
    pics.dots:CreateDots(numPics);
    pics.prev:Hide()
    CoreUIShowOrHide(pics.next, numPics>1);
end

function UUI.Right.TabChange(state, name, saveLast)
    local right = UUI().right
    name = name or right.addonName

    if not right.hasCfg then
        right.tabs[1]:Hide()
        right.tabBg:SetTexture(UUI.Tex'UI2-tab-3')
        state = 2
    else
        right.tabs[1]:Show()
        right.tabBg:SetTexture(state==1 and UUI.Tex'UI2-tab-1' or UUI.Tex'UI2-tab-2')
    end

    local texL = state==1 and .23 or .12
    right.tabBottom:SetTexCoord(texL,texL+(UUI.RIGHT_WIDTH-44)/512,0,1)
    if saveLast then right.selectedTab = state end
    for _, v in ipairs(right.tabs) do CoreUIEnableOrDisable(v, v:GetID()~=state) end
    right.html:SetParent(right.pageDesc)
    right.html:ClearAllPoints()
    right.html:SetPoint("TOPLEFT", 5, -5)

    if(state==1) then
        right.pageDesc:Hide();
        right.pageCfg:Hide()
        CoreScheduleBucket("ShowPage", 0.1, UUI.Right.ShowPageBucket, name)
    else
        right.pageCfg:Hide();
        right.pageDesc:Show();
        UUI.Right.SetHTML(right, name)
        right.scroll:SetScrollChild(right.pageDesc);
        right.scroll.scrollBar:SetValue(0);
        local info = name and U1GetAddonInfo(name)

        if(info and not info._hasPics) then
            if(info.dummy) then
                local group_pics, num_pics

                for k, sub in U1IterateAllAddons() do
                    if(sub.parent==name) then
                        if CoreIsTextureExists(UUI.PICS_ADDON, sub.name) then
                            group_pics = group_pics or {}
                            table.insert(group_pics, format("%s,%d,%d", k, sub.pics or 1, sub.picsWidth or 1024))
                            num_pics = (num_pics or 0) + (sub.pics or 1)
                        end
                    end
                end

                if(group_pics) then
                    info._hasPics = 2
                    info._picsInfos = group_pics
                    info.pics = num_pics
                end
            else
                if(CoreIsTextureExists(UUI.PICS_ADDON, name)) then
                    info._hasPics = 1
                    info.pics = info.pics or 1
                    info._picsInfos = format("%s,%d,%d", name, info.pics or 1, info.picsWidth or 1024)
                end
            end

            info._hasPics = info._hasPics or 0
        end

        if not info or info._hasPics == 0 then
            right.pageDesc.pics:Hide();
            right.html:SetPoint("TOPLEFT", 6, -5);
        else
            UUI.Right.SetPics(info.pics, info._picsInfos);
            right.html:SetPoint("TOPLEFT", right.pageDesc.pics, "BOTTOMLEFT", -1-(right.scroll:GetWidth()-12-200)/2, -20);
            right.pageDesc.pics:Show();
        end
    end
end

function UUI.CreateChangeLog()
    local U1ChangeLogFrame = U1ChangeLogFrame;

    if U1ChangeLogFrame == nil then
        U1ChangeLogFrame = WW:Frame('U1ChangeLogFrame', U1Frame, "BasicFrameTemplateWithInset"):Size(702, 460):TOP(60, -40):SetToplevel(1):SetFrameStrata("DIALOG"):Hide()
        U1ChangeLogFrame:SetScript("OnShow", function(U1ChangeLogFrame) RunOnNextFrame(U1ChangeLogFrame.Raise, U1ChangeLogFrame) end)
        local scroll = WW:ScrollFrame(tostring(U1ChangeLogFrame).."Scroll", U1ChangeLogFrame, "MinimalScrollFrameTemplate"):Key("scroll"):TL(12,-30):BR(-30,8)
        :un();
        scroll.scrollBarHideable = nil
        _G[scroll.ScrollBar:GetName().."Track"]:SetAlpha(0.3)
        scroll.scrollBar = scroll.ScrollBar
        WW(scroll.scrollBar):TL(scroll, "TR", 0, -16):BL(scroll, "BR", 0, 15)
        local scrollUp = _G[scroll.ScrollBar:GetName().."ScrollUpButton"]
        local scrollDown = _G[scroll.ScrollBar:GetName().."ScrollDownButton"]
        WW(scrollUp):TOP(0,17):Size(18,17):un()
        WW(scrollDown):BOTTOM(0,-17):Size(18,17):un()
        WW(scroll):On("Load"):un();
        WW:Frame("U1ChangeLogFrameDisplay", U1ChangeLogFrame):Key("ScrollTarget"):AddToScroll(scroll):Size(scroll:GetWidth(), 10)
        :CreateFontString(nil, "ARTWORK"):Key("Text"):TOPLEFT(0, 0):SetWidth(scroll:GetWidth()-30):SetJustifyH("LEFT"):SetWordWrap(true):SetNonSpaceWrap(false):SetFont(GameFontNormal:GetFont(), 14, ""):un()
        local Text = U1ChangeLogFrameDisplay.Text
        local _SetText = Text.SetText

        function Text:SetText(text)
            _SetText(Text, text);
            U1ChangeLogFrameDisplay:SetHeight(Text:GetHeight())
        end

        U1ChangeLogFrame.ContentText = U1ChangeLogFrameDisplay.Text;
    end
end

function UUI.OnUpdate(self, elapsed)

    if(self.sizing) then
        local delta = GetCursorPosition()-self.initx
        local factor = 2.5

        if(math.abs(delta)> UUI.BUTTON_W/factor ) then
            local center = self.center;
            local coldelta = math.floor(delta/ UUI.BUTTON_W*factor)
            if(coldelta<0)then coldelta=coldelta+1 end
            local colsOld = center.cols;
            center.cols = center.cols+coldelta;
            if(center.cols<1) then center.cols = 1 end
            if(center.cols> UUI.MAX_COL) then center.cols = UUI.MAX_COL end
            U1DB.cols = center.cols
            self.initx = GetCursorPosition();
            UUI.Center.Refresh();
            UUI.SizeFitCols();
            if(center.cols~=colsOld) then UUI.ChangeWithCols(); end
            UUI.ReloadFlashRefresh();
            self.timer = 0;

            return;
        end
    end
end

function UUI.OnSizeChanged(self)
    if(self.sizing) then UUI.Center.Resize(self.center) end;
end

function UUI.OnShow(self)
    if not U1DB.sortByName then UpdateAddOnMemoryUsage(); end
    CoreScheduleTimer(false, 1, UpdateAddOnMemoryUsage);
    self.left:SetWidth(UUI.LEFT_WIDTH);
    U1UpdateTags();
    UUI.Center.Resize(self.center);
    UUI.ChangeWithCols();
    self:SetFrameStrata("MEDIUM");
    self:Raise();
    self.search.onTextChanged(self.search)
    CoreUIShowOrHide(self.search.hint, U1DBG and U1DBG.hintSearch == nil)
    if self.mmbct then self.mmbct:Show(); end
    if self:GetLeft() > GetScreenWidth() - UUI.BORDER_WIDTH
            or self:GetBottom() > GetScreenHeight() - UUI.BORDER_WIDTH
            or self:GetRight() < UUI.BORDER_WIDTH
            or self:GetTop() < UUI.BORDER_WIDTH then
        self:ClearAllPoints()
        self:SetPoint("CENTER")
    end
end

function UUI:CURRENT_TAGS_UPDATED(...)
    local main = UUI()
    main.left.scroll.update();
    UUI.Center.FilterButtonAdjust(UUI().center.cols);
    local _, num = U1GetTagInfoByName("SINGLE");
    CoreUIEnableOrDisable(main.left.btnSingle, num>0)
end

function UUI:CURRENT_ADDONS_UPDATED(...)
    UUI.Center.Refresh();
    UUI.Center.ScrollToAddon();
end

function UUI:ADDON_SELECTED(name)
    local main = UUI();
    UUI.Center.Refresh();

    if(name) then
        UUI.Center.ScrollToAddon(name);
    else
        main.center.scroll.scrollBar:SetValue(0);
    end

    UUI.Right.ADDON_SELECTED(name);
end

function UUI:DB_LOADED()
    local main = UUI();

    if U1DB.lastSearch then
        main.search:SetSearchText(U1DB.lastSearch)
    end

    main.center.cols = U1DB.cols or UUI.CENTER_COLS;
    UUI.Center.Resize(main.center)
    main.setting.drop:Hide()
    UUI.DB_LOADED = nil
end

function UUI.CreateUI()
    table.insert(UISpecialFrames, U1_FRAME_NAME)
    local main = WW:Frame(U1_FRAME_NAME, UIParent, "BackdropTemplate"):TR(-650, -250):Size(800,500)  --全局位置和大小，LNui
    :Hide():SetToplevel(1)
    CoreUIMakeMovable(main)
    CoreHookScript(main, "OnMouseDown", UUI.Raise)
    CoreCall("U1MMB_CreateContainer")
    local tl = CoreUIDrawBorder(main, UUI.BORDER_WIDTH, "U1T_OuterBorder", 32, UUI.Tex'UI2-border-outter-corner', 32, nil)
    tl:SetAlpha(0)
    main:Backdrop("Interface\\DialogFrame\\UI-DialogBox-Background")
    local left = UUI.Left.Create(main)
    main:Texture(nil, "BORDER", UUI.Tex'UI2-corner'):SetTexRotate(90):TR(11,11):Size(64):SetVertexColor(.4,.4,.4)
    main:Texture(nil, "BORDER", UUI.Tex'UI2-corner'):SetTexRotate(180):BR(11,-11):Size(64):SetVertexColor(.4,.4,.4)
    main:Texture(nil, "BORDER", UUI.Tex'UI2-corner'):SetTexRotate(-90):BL(-11,-11):Size(64):SetVertexColor(.4,.4,.4)
    main:Texture(nil, "BACKGROUND", UUI.Tex'UI2-curve'):SetTexRotate(0):TL(-3,9):Size(256,64):SetAlpha(1):SetVertexColor(.7,.7,.7)
    main:Texture(nil, "BORDER", UUI.Tex'UI2-curve'):SetTexRotate("H"):TR(0,-8):Size(256,64):SetAlpha(1):SetVertexColor(.7,.7,.7)
    left:CreateTexture(nil, "BACKGROUND"):SetTexture(UUI.Tex'UI2-shade-dark-deep'):SetWidth(32):SetTexRotate(90):TR(0,0):BR()
    left:CreateTexture(nil, "BACKGROUND"):SetTexture(UUI.Tex'UI2-shade-light'):SetWidth(32):SetTexRotate(-90):TL("$parent","TR",1,0):BR(32,0)
    left:CreateTexture(nil, "BACKGROUND"):SetTexture(UUI.Tex'UI2-line-carve'):SetWidth(8):SetTexRotate(-90):TL("$parent","TR",0,0):BR(8,0)
    main:CreateTexture(nil, "BORDER"):SetTexture(UUI.Tex'UI2-shade-dark'):SetHeight(32):SetTexRotate(180):BL():BR()
    main:CreateTexture(nil, "BORDER"):SetTexture(UUI.Tex'UI2-shade-dark'):SetHeight(32):SetTexRotate(180):BL("$parent","TL",0,-UUI.TOP_HEIGHT):BR("$parent","TR",0,-UUI.TOP_HEIGHT)
    main:CreateTexture(nil, "BORDER"):SetTexture(UUI.Tex'UI2-shade-light'):SetHeight(32):TL(0, -UUI.TOP_HEIGHT-1):TR(0, -UUI.TOP_HEIGHT)
    main:CreateTexture(nil, "BORDER"):SetTexture(UUI.Tex'UI2-line-carve'):SetHeight(8):TL(0, -UUI.TOP_HEIGHT):TR(0, -UUI.TOP_HEIGHT)
    main:SetResizable(true);
    main:Texture(nil, nil, "Interface\\BUTTONS\\UI-AutoCastableOverlay", 0.619, 0.760, 0.612, 0.762):Size(14):BR(UUI.BORDER_WIDTH-2, -UUI.BORDER_WIDTH+2)
    local resizeButton = CoreUICreateResizeButton(main(),"BOTTOMRIGHT","BOTTOM", UUI.BORDER_WIDTH-1, -UUI.BORDER_WIDTH+1, 14)
    resizeButton:GetNormalTexture():SetAlpha(0)
    resizeButton:GetPushedTexture():SetAlpha(0)
    resizeButton:HookScript("OnMouseDown", function(self)
        local f = self:GetParent();
        f.sizing = true;
        f.initx = GetCursorPosition();
    end)

    resizeButton:HookScript("OnMouseUp", function(self)
        local f = self:GetParent();
        f.sizing = false;
        UUI.SizeFitCols();
        UUI.Center.ScrollToAddon();
    end)

    main.BG = CoreUIDrawBG(main, "U1T_OuterBG", 0, true)
    local search = CoreUICreateSearchBox(U1_FRAME_NAME.."AddonSearchBox", main, 300, 24)
    :Key("search"):TL(UUI.LEFT_WIDTH+15, -(UUI.TOP_HEIGHT+10)):TR(-UUI.RIGHT_WIDTH-10,10):SetAlpha(1):un()
    search.tooltipAnchorPoint = "ANCHOR_TOP"
    CoreUIEnableTooltip(search, L["搜索插件及选项"], function(self, tip)
        tip:AddLine(L["输入汉字、全拼或简拼进行检索，只有一个结果时可按回车选定。"], nil,nil,nil,true);
        tip:AddLine(" ");
        tip:AddLine(L["可以搜索插件名称或原名、以及选项中的任意文本，在当前标签下符合条件的插件会被显示出来，被搜索到的选项会被高亮显示。"], nil,nil,nil,true);
        tip:AddLine(" ");
        tip:AddLine(L["仅老农整合包的插件才能用拼音搜索名称。"], 0,0.82,0,true);
    end)

    search.onTextChanged = function(self)
        local text = self:GetSearchText();
        CoreUIShowOrHide(self:GetParent().center.chkLoaded, text=="")
        CoreUIShowOrHide(self:GetParent().center.chkDisabled, text=="")
        U1SearchAddon(text);

        if(U1GetSelectedAddon()) then
            CoreCall("CtlSearchPage", self:GetParent().right.scroll:GetScrollChild(), self:GetSearchText())

            if self:GetParent().right.pageDesc:IsVisible() then
                UUI.Right.SetHTML(self:GetParent().right, U1GetSelectedAddon())
            end
        end
    end

    search.onEnterPressed = function(self)

        if U1GetNumCurrentAddOns()==1 then
            U1SelectAddon(U1GetCurrentAddOnInfo(1), nil)
        end
    end

    UUI.Right.Create(main)
    UUI.Center.Create(main)
    UUI.Top.Create(main)
    main:SetClampedToScreen(false)
    main.animCheck = main:CheckButton(nil, "UICheckButtonTemplate"):SetFrameStrata("TOOLTIP"):Size(24):BR():Hide():EnableMouse(false):un()
    main.animCheck.anim = WW(main.animCheck):CreateAnimationGroup()
    :CreateAnimation("Translation"):Key("move"):SetOffset(50,30):SetDuration(0.4):up()
    :CreateAnimation("Scale"):Key("size"):SetScale(2,2):SetDuration(0.4):up()
    :CreateAnimation("Alpha"):SetFromAlpha(1):SetToAlpha(0)
    :SetDuration(0.4):up()
    :SetScript("OnFinished", function(self) self:GetParent():Hide() end)
    main.timer = 0;
    main:SetScript("OnUpdate", UUI.OnUpdate)
    main:SetScript("OnSizeChanged", UUI.OnSizeChanged)
    main:SetScript("OnShow", UUI.OnShow)
    CoreRegisterEvent("CURRENT_TAGS_UPDATED", UUI);
    CoreRegisterEvent("CURRENT_ADDONS_UPDATED", UUI);
    CoreRegisterEvent("ADDON_SELECTED", UUI);
    CoreRegisterEvent("DB_LOADED", UUI);
    CoreDispatchEvent(main());
    main:RegisterEvent("DISPLAY_SIZE_CHANGED")
    main:RegisterEvent("PLAYER_REGEN_ENABLED")
    main:RegisterEvent("PLAYER_REGEN_DISABLED")

    function main:DISPLAY_SIZE_CHANGED(...)

        if UUI():IsVisible() then
            UUI.Center.Resize(self.center);
            self.left:GetScript("OnSizeChanged")(self.left);
        end
    end

    function main:PLAYER_REGEN_ENABLED(event)

        if UUI():IsVisible() then
            UUI.Center.Refresh()
            UUI.Right.ADDON_SELECTED()
        end
    end

    function main:PLAYER_REGEN_DISABLED(event)
        CoreScheduleTimer(false, 0.1, self.PLAYER_REGEN_ENABLED, self)
    end

    local setMenuLightningShown

    WW:Button(nil, GameMenuFrame):Key("btn163"):TL("$parent", "TR", -35, 45):Size(90, 90)  --lnui，，logo位置和光圈大小
    :AddFrameLevel(2, GameMenuFrame)
    :SetScript("OnClick", UUI.ToggleUI)
    :RegisterForDrag("LeftButton")
    :SetScript("OnDragStart", function() GameMenuFrame:StartMoving() end)
    :SetScript("OnDragStop", function() GameMenuFrame:StopMovingOrSizing() end)
    :SetScript("OnEnter", function() if setMenuLightningShown then setMenuLightningShown(true) end end)
    :SetScript("OnLeave", function() if setMenuLightningShown then setMenuLightningShown(false) end end)
    :CreateTexture():Key("logo"):SetTexture(UUI.Tex"UI2-logo"):Size(110):TL(-10, 33):up()  --lnui，，esc的logo大小
    :CreateTexture():TL(-15-4,55+7):BR(25-4, -25+7):SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash"):SetAlpha(0.5):ToTexture("Highlight"):up() --lnui，，esc的logo光晕位置（仅作中心与尺寸参照）
    :un()

    do
        local btn = GameMenuFrame.btn163
        local hl = btn:GetHighlightTexture()
        -- 原光圈尺寸为 130x170；320 画布配 2.0 模型缩放，视觉外径对齐原光圈
        local okL, fnL = pcall(CreateHoverLightning, btn, hl or btn.logo or btn, btn.logo, hl, 320, 2.0, 0.5)
        setMenuLightningShown = (okL and fnL) or function() end
    end

    CoreUIEnableTooltip(GameMenuFrame.btn163, L["爱不易"], L["点击爱不易标志开启插件控制中心\n \nCtrl点击小地图图标可以收集/还原"])
    CoreUIEnableTooltip(AddonListDisableAllButton, LOCALE_zhCN and "提示" or "提示", LOCALE_zhCN and "点全部禁用插件后，重新加载UI可彻底禁用所有插件，可用于确认是插件问题还是暴雪界面问题。\n\n然后|cffff0000只|r选中'!!!控制台和基本库'|cffff0000这一个|r插件(一般排第一个)，再重新加载UI，可恢复全部禁用之前的状态。" or "點全部禁用插件後，重新加載UI可徹底禁用所有插件，可用於確認是插件問題還是暴雪界面問題。\n\n然後|cffff0000只|r選中'!!!控製臺和基本庫'|cffff0000這一個|r插件(一般排第一個)，再重新加載UI，可恢復全部禁用之前的狀態。")
    UUI.CreateChangeLog();
end

-- 小地图图标新手提示：复用“活动”按钮同款闪电场景，首次点击后永久关闭（账号级存档）
local INTRO_LIGHTNING_SCENE_ID = 1695
local INTRO_LIGHTNING_MODEL_FILE_ID = 166337
local INTRO_LIGHTNING_SCENE_SIZE = 300      -- 放大闪电投影，使内环和外圈都越过图标外框外沿
local INTRO_LIGHTNING_OFFSET_Y = -4         -- 中心下移 4 像素，补强底部闪电露出
local INTRO_LIGHTNING_ALPHA_MIN = 0.3
local INTRO_LIGHTNING_ALPHA_MAX = 0.9
local INTRO_LIGHTNING_BREATH_PERIOD = 3.6   -- 呼吸周期（秒）

local function CreateMinimapIntroLightning(button)
    if not button or (U1DBG and U1DBG.MMBIntroBlinkDone) then return end

    local stopped = false
    local scene, actor
    local fallbackTextures = {}
    local driver = CreateFrame("Frame", nil, button)

    local function stopEffect()
        if stopped then return end
        stopped = true
        U1DBG = U1DBG or {}
        U1DBG.MMBIntroBlinkDone = true
        driver:SetScript("OnUpdate", nil)
        driver:Hide()
        if actor then actor:ClearModel() end
        if scene then scene:Hide() end
        for _, tex in ipairs(fallbackTextures) do tex:Hide() end
    end

    -- 图标抬到 ARTWORK、闪电留在按钮内的 BACKGROUND，避免盖在 logo 上或移出按钮后不渲染
    if button.icon then button.icon:SetDrawLayer("ARTWORK") end

    local ok = pcall(function()
        scene = CreateFrame("ModelScene", nil, button, "NonInteractableModelSceneMixinTemplate")
        scene:Hide()
        scene:EnableMouse(false)
        scene:SetDrawLayer("BACKGROUND", 5)
        scene:SetFrameLevel(button:GetFrameLevel())
        scene:SetSize(INTRO_LIGHTNING_SCENE_SIZE, INTRO_LIGHTNING_SCENE_SIZE)
        scene:SetPoint("CENTER", button.icon or button, "CENTER", 0, INTRO_LIGHTNING_OFFSET_Y)
        scene:TransitionToModelSceneID(INTRO_LIGHTNING_SCENE_ID, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_MAINTAIN)
        actor = scene:GetActorByTag("target")
    end)

    if ok and actor then
        actor:SetModelByFileID(INTRO_LIGHTNING_MODEL_FILE_ID)
        actor:SetAlpha(0.6)
        scene:Show()

        local elapsed = 0
        driver:SetScript("OnUpdate", function(_, dt)
            elapsed = elapsed + dt
            local phase = (elapsed % INTRO_LIGHTNING_BREATH_PERIOD) / INTRO_LIGHTNING_BREATH_PERIOD
            local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
            actor:SetAlpha(INTRO_LIGHTNING_ALPHA_MIN + (INTRO_LIGHTNING_ALPHA_MAX - INTRO_LIGHTNING_ALPHA_MIN) * wave)
        end)
        driver:Show()
    else
        -- 个别环境 3D 模型不可用时的外圈光晕兜底
        if scene then scene:Hide() end
        local layers = {
            { scale = 1.7, sublevel = 7, baseAlpha = 0.04 },
            { scale = 1.3, sublevel = 6, baseAlpha = 0.10 },
        }
        for _, info in ipairs(layers) do
            local tex = button:CreateTexture(nil)
            tex:SetDrawLayer("BACKGROUND", info.sublevel)
            tex:SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash")
            tex:SetBlendMode("ADD")
            tex:SetSize(31 * info.scale, 31 * info.scale)
            tex:SetPoint("CENTER", button, "CENTER")
            tex.baseAlpha = info.baseAlpha
            tex:Show()
            tinsert(fallbackTextures, tex)
        end

        local elapsed = 0
        driver:SetScript("OnUpdate", function(_, dt)
            elapsed = elapsed + dt
            local phase = (elapsed % INTRO_LIGHTNING_BREATH_PERIOD) / INTRO_LIGHTNING_BREATH_PERIOD
            local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
            for _, tex in ipairs(fallbackTextures) do
                tex:SetAlpha(tex.baseAlpha + 0.35 * wave)
                tex:SetVertexColor(0.65 + 0.35 * wave, 0.8 + 0.2 * wave, 1)
            end
        end)
        driver:Show()
    end

    return stopEffect
end

function U1_CreateMinimapButton()
    local stopIntroLightning
    local ldb = LibStub("LibDataBroker-1.1"):NewDataObject(U1Name, {
        type = "launcher",
        label = L["爱不易"],
        icon = UUI.Tex'UI2-icon',
        OnEnter = CoreUIShowTooltip,
        OnClick = function(self, button)
            if stopIntroLightning then stopIntroLightning() end
            GameTooltip:Hide();

            if button=="RightButton" then
                UUI.Top.ToggleQuickSettingDropDown(self)
                self.HandlesGlobalMouseEvent = function(_, buttonID, event) return event == "GLOBAL_MOUSE_DOWN" and buttonID == "RightButton" end
            else
                LibDD:CloseDropDownMenus(1);
                UUI.ToggleUI(self, button)
            end

            if LibDBIconTooltip then LibDBIconTooltip:Hide() end
        end,

        OnTooltipShow = function(tip)
            tip:AddLine(L["爱不易插件中心"])
            tip:AddLine(L["    爱不易（AbyUI）是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"], nil, nil, nil, 1)
            tip:AddLine(" ")
            tip:AddLine(L["鼠标右键点击可打开快捷设置"], 0, 0.82, 0)

            if U1MMB_HasConflictAddons and U1MMB_HasConflictAddons() then
                tip:AddLine(L["检测到其他小地图按钮收集插件"], 1, 0, 0)
            else
                tip:AddLine(L["Ctrl点击任意小地图按钮可收集"], 0, 0.82, 0)
            end

            if LibDBIcon10_U1MMB.__flash:IsVisible() then
                tip:AddLine(" ");
                tip:AddLine(L["图标闪光表示有新的小地图按钮被收集到控制台中， 请点击查看，下次就不再闪烁了"], 0, 0.82, 0, 1);
            end
        end,
    })

    if U1DB.minimapPos == nil then
        U1DB.minimapPos = 200  --lnui，小地图圆钮在环上的角度，数值越大越往下（0=右 90=上 180=左 270=下），每+10约下移26像素；仅在无存档值时作为默认值
    end

    LibStub("LibDBIcon-1.0"):Register("U1MMB", ldb, U1DB);
    CoreUICreateFlash(LibDBIcon10_U1MMB, "Interface\\UnitPowerBarAlt\\Generic1Party_Circular_Flash");
    LibDBIcon10_U1MMB.icon:SetSize(28, 28)  --LNui，小地图图标大小
    LibDBIcon10_U1MMB.icon:SetPoint("TOPLEFT", 2, 2)  --LNui，小地图图标位置
    WW(LibDBIcon10_U1MMB):SetFixedFrameLevel(false):AddFrameLevel(1):SetFixedFrameLevel(true):un()

    if LibDBIcon10_U1MMB.overlay then
        LibDBIcon10_U1MMB.overlay:SetPoint("TOPLEFT", 1, -1)
        LibDBIcon10_U1MMB.overlay:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-minimap-btn")
    end

    stopIntroLightning = CreateMinimapIntroLightning(LibDBIcon10_U1MMB)
    U1_CreateMinimapButton = nil
end

function UUI.ToggleUI(self, button)
    if GameMenuFrame:IsVisible() then if not InCombatLockdown() then HideUIPanel(GameMenuFrame) end end
    if UUI():IsVisible() then UUI():Hide() else UUI():Show() end
end

function UUI.OpenToAddon(addon, forceSelect)

    if not UUI():IsShown() then
        UUI():Show();
    end

    if forceSelect then
        local tags = U1GetAddonInfo(addon).tags
        UUI().search:SetText("")
        UUI().search:ClearFocus();
        U1SelectTag(tags and tags[1] or UUI.DEFAULT_TAG)
        U1SelectAddon(addon)
    else
        UUI.Right.ADDON_SELECTED(addon)
    end
end

CoreUIRegisterSlash('163CFGTOGGLE', '/163', '/163ui', UUI.ToggleUI)

function UUI.Clean()
    UUI.Right.Create = nil
    UUI.Left.Create = nil
    UUI.Center.Create = nil
    UUI.Left.CreateScrollButton = nil
    UUI.Top.Create = nil
    UUI.Right.CreatePageDesc = nil
    UUI.CreateChangeLog = nil;
    UUI.CreateUI = nil
    UUI.Clean = nil
end

if DEBUG_MODE then
    _G.U1Name = _G.U1Name or U1Name
    _G.get=function()return UUI() end

    if not UUI.FIRST then
        WWRun(UUI.CreateUI, U1_FRAME_NAME); UUI.FIRST = true;
    else
        WW:Run(function(name)
            U1_FRAME_NAME = name;
            UUI.CreateUI()
        end)
    end

    if IsLoggedIn() then get():Show() else CoreOnEvent("PLAYER_ENTERING_WORLD", function() get():Show() return 1 end) end
else
    UUI.CreateUI();
    UUI.Clean();
end

-- 聊天内联粉丝图标（U1IsDonatorDY / U1IsDonatorBZ / U1IsDonatorDYZ / U1IsDonator 对应图标）常驻闪电
do
    local FAN_MARKUPS = {
        CreateSimpleTextureMarkup("Interface\\AddOns\\!!!163UI!!!\\Textures\\dy", 20),
        CreateSimpleTextureMarkup("Interface\\AddOns\\!!!163UI!!!\\Textures\\bz", 20),
        CreateSimpleTextureMarkup("Interface\\AddOns\\!!!163UI!!!\\Textures\\dyz", 20),
        CreateSimpleTextureMarkup("Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo-small", 20),
    }
    local FAN_PATH_MARKER = "!!!163UI!!!\\Textures\\"
    local FAN_LIGHTNING_SCENE_SIZE = 220      -- 20px 内联图标外圈闪电尺寸
    local FAN_ICON_SIZE = 20                 -- 内联粉丝图标边长（与 Donators 标记一致）
    local FAN_CX_OFFSET = 0                  -- 闪电中心相对图标中心的横向微调（像素）
    local FAN_CY_OFFSET = 2                  -- 闪电中心相对图标中心的纵向微调（像素）
    local FAN_LIGHTNING_ALPHA_MIN = 0.3
    local FAN_LIGHTNING_ALPHA_MAX = 0.85
    local FAN_LIGHTNING_BREATH_PERIOD = 3.6
    local SYNC_INTERVAL = 0.12               -- 跟随同步间隔（秒）
    local MAX_FAN_LIGHTNING = 32             -- 同屏最多 3D 闪电池上限，防止挤占客户端模型场景额度
    local CREATE_RETRY_DELAY = 5             -- 新建场景帧失败重试冷却（秒），不做永久禁用

    local initialized = false
    local forceSyncFunc

    -- 12.x 秘密值：只有可访问（非秘密）的值才做比较、运算或传给定位接口
    local function IsAccessible(v)
        if issecretvalue and issecretvalue(v) then return false end
        if canaccessvalue and not canaccessvalue(v) then return false end
        return true
    end

    local function InitChatFanLightning()
        if initialized then return end
        initialized = true

        local pool = {}
        local nextCreateRetryTime = 0

        -- 非秘密辅助 FontString（挂在 UIParent 下、透明不可见、不随聊天行继承秘密锚点）：仅用于测量图标前缀文本宽度
        local measureFS
        pcall(function()
            measureFS = UIParent:CreateFontString(nil, "BACKGROUND", "ChatFontNormal")
            measureFS:SetWidth(0)
            measureFS:SetAlpha(0)
            measureFS:Show()
        end)

        local function ReleaseItem(item)
            item.active = false
            item.bound = false
            item.line, item.cx, item.cy = nil, nil, nil
            local scene = item.scene
            pcall(scene.Hide, scene)
            if item.actor then pcall(item.actor.ClearModel, item.actor) end
        end

        -- 完整点亮：每次从隐藏/闲置状态重新点亮都重建 1695 场景上下文、取最新 actor 并重挂模型，避免 Boss 战秘密期后场景失效不复原
        local function FullActivateItem(item, container, line, cx, cy, lineAlpha)
            local scene = item.scene
            -- 场景锚定到带秘密锚点的聊天行时，原生 GetWidth/GetHeight 会返回秘密数值，
            -- 使带插件污染的 OrbitCamera 相机脚本比较 width 报错并中断更新；固定返回非秘密尺寸供相机缩放计算（平移偏移恒为0），不影响原生尺寸与位置
            pcall(function()
                scene.GetWidth = function() return FAN_LIGHTNING_SCENE_SIZE end
                scene.GetHeight = function() return FAN_LIGHTNING_SCENE_SIZE end
            end)
            scene:Hide()
            scene:SetParent(container)
            item.container = container
            scene:SetDrawLayer("BACKGROUND", -3)
            scene:SetFrameLevel(container:GetFrameLevel())
            scene:SetSize(FAN_LIGHTNING_SCENE_SIZE, FAN_LIGHTNING_SCENE_SIZE)
            scene:TransitionToModelSceneID(1695, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_MAINTAIN)
            local actor = scene:GetActorByTag("target")
            if not actor then error("actor unavailable") end
            actor:SetModelByFileID(166337)
            item.actor = actor
            scene:ClearAllPoints()
            scene:SetPoint("CENTER", line, "BOTTOMLEFT", cx, cy)
            scene:SetAlpha(lineAlpha or 1)
            scene:Show()
        end

        -- 已在屏连续显示的项只做轻量位置/透明度同步，不重进场景以免闪烁
        local function LightSyncItem(item, line, cx, cy, lineAlpha)
            if item.line ~= line or math.abs((item.cx or 0) - cx) >= 1 or math.abs((item.cy or 0) - cy) >= 1 then
                local okPt = pcall(function()
                    item.scene:ClearAllPoints()
                    item.scene:SetPoint("CENTER", line, "BOTTOMLEFT", cx, cy)
                end)
                if not okPt then return false end
                item.line, item.cx, item.cy = line, cx, cy
            end
            pcall(item.scene.SetAlpha, item.scene, lineAlpha or 1)
            local okSh, shown = pcall(item.scene.IsShown, item.scene)
            if okSh and not shown then pcall(item.scene.Show, item.scene) end
            item.active = true
            return true
        end

        local function ActivateItem(item, itemIndex, container, line, cx, cy, lineAlpha)
            if item.bound then
                if LightSyncItem(item, line, cx, cy, lineAlpha) then return end
            end

            local now = GetTime()
            if item.nextTry and now < item.nextTry then
                ReleaseItem(item)
                return
            end

            local okFull = pcall(FullActivateItem, item, container, line, cx, cy, lineAlpha)
            if okFull then
                item.bound = true
                item.nextTry = nil
                item.line, item.cx, item.cy = line, cx, cy
                item.active = true
            else
                ReleaseItem(item)
                item.nextTry = now + 0.5
            end
        end

        local function AssignLightningToIcon(container, line, cx, cy, lineAlpha)
            -- 1) 原图标优先认领自己的原池位
            for i = 1, #pool do
                local item = pool[i]
                if not item.active and item.bound and item.line == line
                    and math.abs(item.cx - cx) < 2 and math.abs(item.cy - cy) < 2 then
                    ActivateItem(item, i, container, line, cx, cy, lineAlpha)
                    return
                end
            end

            -- 2) 新图标只取已释放的空闲池位
            local item, itemIndex
            for i = 1, #pool do
                if not pool[i].active and not pool[i].bound and pool[i].line == nil and pool[i].container == container then
                    item, itemIndex = pool[i], i
                    break
                end
            end
            if not item then
                for i = 1, #pool do
                    if not pool[i].active and not pool[i].bound and pool[i].line == nil then item, itemIndex = pool[i], i break end
                end
            end
            if item then
                ActivateItem(item, itemIndex, container, line, cx, cy, lineAlpha)
                return
            end

            -- 3) 扩容创建新场景帧（创建只建空壳，模型与场景统一由 FullActivateItem 初始化）
            local now = GetTime()
            if #pool < MAX_FAN_LIGHTNING and now >= nextCreateRetryTime then
                local okC, sc = pcall(CreateFrame, "ModelScene", nil, container, "NonInteractableModelSceneMixinTemplate")
                if okC and sc then
                    local newItem = { scene = sc, actor = nil, active = false, bound = false, container = container }
                    table.insert(pool, newItem)
                    ActivateItem(newItem, #pool, container, line, cx, cy, lineAlpha)
                else
                    nextCreateRetryTime = now + CREATE_RETRY_DELAY
                end
            end
        end

        -- 单行图标收集：仅当行可见且文本非秘密、且文本里确实存在粉丝标记时才产出位置
        -- 用非秘密前缀文本宽度计算图标相对 line BOTTOMLEFT 的普通数字偏移，完全绕开秘密坐标与秘密返回表
        local function MeasureIconOffset(line, text, sPos)
            if not measureFS then return nil, nil end
            local ok, cx, cy = pcall(function()
                local fontFile, fontH, flags = line:GetFont()
                if not (IsAccessible(fontFile) and type(fontFile) == "string") then return nil, nil end
                if fontH and IsAccessible(fontH) and type(fontH) == "number" then
                    measureFS:SetFont(fontFile, fontH, flags or "")
                end
                local uiScale = UIParent:GetEffectiveScale()
                local lineScale = line:GetEffectiveScale()
                if IsAccessible(uiScale) and IsAccessible(lineScale) and type(uiScale) == "number" and type(lineScale) == "number" and uiScale > 0 and lineScale > 0 then
                    measureFS:SetScale(lineScale / uiScale)
                end
                local prefix = sPos > 1 and string.sub(text, 1, sPos - 1) or ""
                measureFS:SetText(prefix ~= "" and prefix or "国")
                local pw = measureFS:GetStringWidth()
                local sh = measureFS:GetStringHeight()
                if not (IsAccessible(pw) and IsAccessible(sh) and type(pw) == "number" and type(sh) == "number" and pw >= 0 and sh > 0) then return nil, nil end
                local cx = (sPos > 1 and pw or 0) + FAN_ICON_SIZE * 0.5 + FAN_CX_OFFSET
                local cy = sh * 0.5 + FAN_CY_OFFSET
                return cx, cy
            end)
            if ok then return cx, cy end
            return nil, nil
        end

        -- 单行图标收集：仅当行可见、文本非秘密且含粉丝标记时产出目标（不调用返回秘密表的 CalculateScreenAreaFromCharacterSpan）
        local function CollectLineIcons(container, line, out)
            local okVis, vis = pcall(line.IsShown, line)
            if not (okVis and vis == true) then return end

            local lineAlpha
            local okA, a = pcall(line.GetAlpha, line)
            if okA and IsAccessible(a) and type(a) == "number" then
                lineAlpha = a
                if lineAlpha <= 0.05 then return end
            end

            local okText, text = pcall(line.GetText, line)
            if not (okText and type(text) == "string" and IsAccessible(text)) then return end
            if not string.find(text, FAN_PATH_MARKER, 1, true) then return end

            for mi = 1, #FAN_MARKUPS do
                local markup = FAN_MARKUPS[mi]
                local searchFrom = 1
                while true do
                    local sPos, ePos = string.find(text, markup, searchFrom, true)
                    if not sPos then break end
                    local cx, cy = MeasureIconOffset(line, text, sPos)
                    if cx and cy then
                        out[#out + 1] = { container = container, line = line, cx = cx, cy = cy, alpha = lineAlpha }
                    end
                    searchFrom = ePos + 1
                end
            end
        end

        local function SyncFanLightnings()
            for i = 1, #pool do pool[i].active = false end

            local targets = {}
            for ci = 1, 25 do
                local cf = _G["ChatFrame" .. ci]
                local okCF, cfShown = false, nil
                if cf then okCF, cfShown = pcall(cf.IsShown, cf) end
                if okCF and cfShown == true then
                    local okCont, container = pcall(function() return cf.FontStringContainer or cf end)
                    local okLines, lines = pcall(function() return cf.visibleLines end)
                    if okCont and container and okLines and type(lines) == "table" and IsAccessible(lines) then
                        for li = 1, #lines do
                            if lines[li] then pcall(CollectLineIcons, container, lines[li], targets) end
                        end
                    end
                end
            end

            for i = 1, #targets do
                local t = targets[i]
                AssignLightningToIcon(t.container, t.line, t.cx, t.cy, t.alpha)
            end

            for i = #pool, 1, -1 do
                local item = pool[i]
                if not item.active and item.bound then ReleaseItem(item) end
            end
        end

        forceSyncFunc = function()
            nextCreateRetryTime = 0
            SyncFanLightnings()
        end

        local driver = CreateFrame("Frame", nil, UIParent)
        local elapsed = 0
        local syncTimer = SYNC_INTERVAL

        local function OnDriverUpdate(dt)
            elapsed = elapsed + dt
            local phase = (elapsed % FAN_LIGHTNING_BREATH_PERIOD) / FAN_LIGHTNING_BREATH_PERIOD
            local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
            local pulseAlpha = FAN_LIGHTNING_ALPHA_MIN + (FAN_LIGHTNING_ALPHA_MAX - FAN_LIGHTNING_ALPHA_MIN) * wave

            for i = 1, #pool do
                local item = pool[i]
                if item.active and item.actor then
                    pcall(item.actor.SetAlpha, item.actor, pulseAlpha)
                end
            end

            syncTimer = syncTimer + dt
            if syncTimer >= SYNC_INTERVAL then
                syncTimer = 0
                SyncFanLightnings()
            end
        end

        driver:SetScript("OnUpdate", function(_, dt)
            pcall(OnDriverUpdate, dt)
        end)
    end

    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("PLAYER_LOGIN")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:SetScript("OnEvent", function(_, event)
        InitChatFanLightning()
        if event ~= "PLAYER_LOGIN" and forceSyncFunc then
            pcall(forceSyncFunc)
        end
    end)
    if IsLoggedIn() then
        InitChatFanLightning()
    end
end
