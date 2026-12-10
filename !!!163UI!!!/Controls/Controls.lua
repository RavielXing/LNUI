local _, U1 = ...
local L = U1.L
CTL_INDENT = 16;
CTL_LINESPACE = 10;
CTL_INIT_OFFSETX = 8;
CTL_INIT_OFFSETY = 5;
CTL_SUBGROUP_PADDING = 8
WW:Font("CtlFontNormalSmall", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 13 or 11):SetTextColor(0.81, 0.65, 0.48):SetShadowOffset(1,-1):un();
WW:Font("CtlOptionFontNormalSmall", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 12 or 10):SetTextColor(0.40, 0.33, 0.24):un();
WW:Font3("CtlFontSmall", U1.CN and ChatFontNormal or GameFontNormal, U1.CN and 13 or 11, {{0.81, 0.65, 0.48},{1, .96, .63},{.5,.5,.5}}, nil, 1, -1);
WW:Font3("CfgButtonFont", U1.CN and ChatFontNormal or GameFontNormal, 12, {{0.81, 0.65, 0.48},{1, .96, .63},{.5,.5,.5}}, nil, 1, -1);
local base = {}

function base:CtlSetEnabled(enabled)
    if(enabled) then self:CtlEnable(); else self:CtlDisable(); end
end

function base:CtlDisable()
    self:Disable();
end

function base:CtlEnable()
    self:Enable();
end

function base:CtlPlace(parent, cfg, last)
    assert("please implement");
end

function base:IsChildrenDisabled()
    return nil;
end

function CtlExtend(control, methods)

    for k,v in pairs(methods or base) do
        control[k] = v;
    end
end

local types = {}
local pool = {}

function CtlRegister(type, creator)
    types[type] = creator;
    pool[type] = pool[type] or {};
end

function CtlRelease(control)
    control:SetParent(nil);
    control:ClearAllPoints();
    control:Hide();

    if control._type ~= "custom" then
        table.insert(pool[control._type], control);
    end
end

function CtlObtain(type)
    assert(types[type], "error: control type "..tostring(type).." is not registered.");
    local control = table.remove(pool[type]) or types[type]();
    control._type = type;

    return control;
end

function CtlRegularAnchor(control, parent, cfg, last)
    control._cfg = cfg;
    if(type(cfg)=="table") then cfg._ctl = control; end
    control:Show();
    control:ClearAllPoints();

    if(last)then
        if(control._type=="subgroup")then
            control:SetPoint("TOP",WW:un(last),"BOTTOM", 0, -CTL_LINESPACE-5);
            control:SetPoint("LEFT", parent, CTL_SUBGROUP_PADDING, 0);
        else
            local offsetx = last._cfg and (control._cfg._depth - last._cfg._depth)*CTL_INDENT or 1*CTL_INDENT
            local offsety = last._cfg and (-CTL_LINESPACE) or -CTL_LINESPACE
            if not last._cfg and last:GetParent().border:IsShown() then offsetx = 2 end
            control:SetPoint("TOPLEFT",WW:un(last),"BOTTOMLEFT", offsetx, offsety);
        end
    else
        if(control._type=="subgroup")then
            control:SetPoint("TOPLEFT",parent,"TOPLEFT", CTL_SUBGROUP_PADDING, -CTL_INIT_OFFSETY);
        else
            control:SetPoint("TOPLEFT",parent,"TOPLEFT", CTL_INIT_OFFSETX, -CTL_INIT_OFFSETY);
        end
    end
end

function CtlRegularTip(self, cfg)

    if not cfg.tipLines and cfg.tip then
        cfg.tipLines = {strsplit("`", cfg.tip)};
        cfg.tip = nil
	end

    if cfg.reload and not cfg._reloadTipAdded then
        if not cfg.tipLines then cfg.tipLines = { L["注意"] } else tinsert(cfg.tipLines, " ") end
        tinsert(cfg.tipLines, L["|cffff0000需要重新加载界面|r"]);
        cfg._reloadTipAdded = true
    end

    self.tooltipLines = cfg.tipLines
end

function CtlGetLeftPadding(control)

    if(control:GetParent()._type == "subgroup") then
        return (control._cfg._depth) * CTL_INDENT + CTL_SUBGROUP_PADDING
    else
        return (control._cfg._depth) * CTL_INDENT + CTL_INIT_OFFSETX
    end
end

function CtlCustomPlace(control, parent, cfg, last)
    control:SetParent(parent)
    CtlRegularAnchor(control, parent, cfg, last);
    control:SetSize(parent:GetWidth()-CtlGetLeftPadding(control)*2, control:GetHeight());
end

local last;

local function deepShow(addon, cfg, parent, disabled)
    local ctl

    if cfg.type == "custom" then
        ctl = cfg.place(parent, cfg, last);
        if not ctl then return end
        ctl._type = "custom"
    else
        ctl = CtlObtain(cfg.type);
        ctl:SetParent(WW:un(parent));
        ctl:CtlPlace(parent, cfg, last);
    end

    if(cfg.getvalue and C_AddOns.IsAddOnLoaded(addon)) then
        local success, value = pcall(cfg.getvalue);

        if success then
            if cfg.var then
                U1SaveDBValue(cfg, value);
            else
                if ctl.CtlLoadValue then ctl:CtlLoadValue(value) end
            end
        end
    end

    if(cfg.var) then
        ctl:CtlLoadValue(U1LoadDBValue(cfg))
    end

    if(cfg.disabled or (cfg.secure and InCombatLockdown())) then
        ctl:CtlSetEnabled(nil)
    else
        ctl:CtlSetEnabled(cfg.always or not disabled)
    end

    last = ctl;

    if #cfg > 0 then
        for _, v in ipairs(cfg) do
            deepShow(addon, v, parent, ctl:IsChildrenDisabled());
        end
    end
end

function CtlShowPage(addon, parent, anchor)
    CtlWipeCurrentPage(parent);
    local page = U1GetPage(addon);
    last = anchor;
    local info = U1GetAddonInfo(addon);
    local p = info.parent;

    if page then
        for _, cfg in ipairs(page) do
            local disabled = not U1IsAddonEnabled(addon) or (C_AddOns.IsAddOnLoaded(addon) and cfg.disableOnLoad) or (not C_AddOns.IsAddOnLoaded(addon) and not cfg.enableOnNotLoad) or (p and not U1IsAddonEnabled(p)) or (anchor and not anchor:GetChecked())
            if cfg.alwaysEnable then disabled = false end

			if (cfg.visible == nil or cfg.visible) then
				deepShow(addon, cfg, parent, disabled);
			end
        end
    end

    if not info.subAddons then
        info.subAddons = {};

        for k, v in U1IterateAllAddons() do
            if(v.parent == addon and not v.hide) then
                table.insert(info.subAddons, k);
            end
        end

        table.sort(info.subAddons, function(v1, v2) v1=U1GetAddonInfo(v1).order or 0 v2=U1GetAddonInfo(v2).order or 0 return v1<v2 end)
    end

    for _, k in ipairs(info.subAddons) do
        local group = CtlObtain("subgroup");
        group:SetParent(parent);
        group:CtlPlace(parent, k, last);
        CtlShowPage(k, group, group.check);
        RunOnNextFrame(group.CtlAfterPlaced, group)
        last = group;
    end

    if(not anchor and last)then
        parent.spacer = parent.spacer or CreateFrame("Frame", nil, parent);
        parent.spacer:Show();
        parent.spacer:SetSize(1,1);
        parent.spacer:SetPoint("TOP", WW:un(last), "BOTTOM", 0, -CTL_LINESPACE);
    else
        if parent.spacer then parent.spacer:Hide(); end
    end

    local right = UUI().right

    if parent == right.pageCfg then
        if parent:GetTop() - last:GetTop() < 150 then
            local html = right.html
            UUI.Right.SetHTML(right, addon)
            html:SetParent(right.pageCfg)
            html:ClearAllPoints();
            html:SetPoint("TOP", WW:un(last), "BOTTOM", 0, -CTL_LINESPACE*2);
            html:SetPoint("LEFT", parent, CTL_SUBGROUP_PADDING, 0);
        end
    end
end

function CtlWipeCurrentPage(parent)
    local skipped = 0

    while(true)do
        local child = select(skipped+1, parent:GetChildren());
        if(not child) then break;end

        if(child._type)then
            CtlRelease(child);
        else
            skipped = skipped + 1;
        end
    end
end

StaticPopupDialogs["163UIUI_CONFIRM"] = {preferredIndex = 3,
    text = "%1$s",
    button1 = YES,
    button2 = CANCEL,
    OnAccept = function(self, data)
        CtlRegularSaveValue(data[1], data[2], data[3], 1);
    end,

    OnCancel = function(self, data)
        local cfg = data[3] or data[1]._cfg

        if cfg.type == "checkbox" then
            UUI.Right.ShowPageBucket(UUI().right.addonName)
        elseif cfg.type ~= "button" and cfg.var ~= 1 then
            data[1]:CtlLoadValue(U1LoadDBValue(cfg))
        end
    end,

    hideOnEscape = 1,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
}

function CtlRegularSaveValue(control, value, providedCfg, onAccept)
    local cfg = providedCfg or control._cfg

    if cfg.confirm and not onAccept then
        StaticPopup_Show("163UIUI_CONFIRM", cfg.confirm, nil, {control, value, providedCfg})

        return;
    end

    if(cfg.var) then
        local old = U1SaveDBValue(cfg, value)

        if cfg.reload then
            local encode = U1EncodeNIL(value)

            if old~=encode then
                U1ChangeReloadList(cfg._path, true, old, encode)
                UUI.ReloadFlash(control, value)
            end
        end
    end

    if(cfg.callback) then
        if not providedCfg then
            local needLower = cfg.lower;
            if needLower == nil then needLower = (cfg.type == "button") end
            if needLower then UUI.Raise(false); end
        end

        U1CfgCallBack(cfg, value, false);
    end
end

function CtlUpdateSearchText(control, fontstring, old, text)

    if(text=="")then
        fontstring:SetText(old);
    else
        local pattern = nocase(text);

        if(old:find(pattern)) then
            fontstring:SetText(old:gsub(pattern, "|cff00ff00%0|r"));
        else
            if control._type=="subgroup" then
                local info = U1GetAddonInfo(control._cfg)
                local searched = control._cfg:find(pattern) or (info.title and U1SearchPinyin(info.title, pattern))

                if searched then
                    fontstring:SetText("|cff00ff00"..old.."|r")
                else
                    fontstring:SetText(old)
                end
            else
                fontstring:SetText(old);
            end
        end
    end
end

function CtlSearchPage(page, text)
    local num = select("#", page:GetChildren());

    for i=1, num do
        local child = select(i, page:GetChildren());

        if(child.CtlOnSearch) then
            child:CtlOnSearch(text);
        end
    end
end
