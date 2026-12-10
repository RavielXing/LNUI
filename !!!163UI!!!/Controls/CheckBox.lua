local type = "checkbox"
local methods = {}

function methods:CtlDisable()
    self:EnableOrDisable(nil);
end

function methods:CtlEnable()
    self:EnableOrDisable(1);
end

local function deepChange(control, checked)

    if(#control._cfg > 0) then
        for _,cfg in ipairs(control._cfg) do
            cfg._ctl:CtlSetEnabled(checked);

            if #cfg > 0 then
                deepChange(cfg._ctl, checked and not cfg._ctl:IsChildrenDisabled());
            end
        end
    end
end

function methods:CtlPlace(parent, cfg, last)
    CtlRegularAnchor(self, parent, cfg, last);
    CtlRegularTip(self, cfg);
    self:SetIcon(cfg.ldbIcon);
    self:SetText(cfg.text, CtlGetLeftPadding(self));
end

function methods:CtlLoadValue(v)
    self:SetChecked(v)
end

function methods:CtlSaveValue()
    CtlRegularSaveValue(self, self:GetChecked());
end

function methods:IsChildrenDisabled()
    return not (self:IsEnabled() and self:GetChecked());
end

function methods:CtlOnSearch(text)
    CtlUpdateSearchText(self, self.text, self._cfg.text, text)
end

local function OnClick(self)
    local checked = self:GetChecked();
    self:CtlSaveValue();
    deepChange(self, checked);
end

local creator = function()
    local control = CoreUICreateCheckButtonWithIcon(nil, nil, 18, 16):Set3Fonts("CtlFontSmall");
    CtlExtend(control);
    CtlExtend(control, methods);
    control:SetScript("OnClick", OnClick);

    return control:un();
end

CtlRegister(type, creator)