local _, U1 = ...

CoreRegisterEvent("INIT_COMPLETED", {
    INIT_COMPLETED = function()
        if not U1DBG then return end
        local now = date("%Y%m%d")
        if now >= "20251207" and now <= "20251213" then
            local greetings = {
                {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}, {"|cff19CCF9{老农}老农整合包|r在【网易DD、黑盒工坊、新手盒子、大脚】下载位置：正式服-插件库-整合插件。|cffFF1A1A非常不建议通过用户配置分享方式下载更新。|r|cff00ff00小地图“牛头”图标，进入老农插件中心，可对所有插件进行设置。|r"}
            }
            if U1DBG.GreetingCNY ~= now then
                U1DBG.GreetingCNY = now
                local day = tonumber(now) - 20251207 + 1
                if greetings[day] then
                    C_Timer.After(3, function()
                        U1Message(#greetings[day] == 1 and greetings[day][1] or "休息时间总是过的飞快"..greetings[day][1].."，离春节假期还有N天"..greetings[day][2].."！", 1, 1, 0)
                    end)
                end
            end
        end
    end
})

--[[------------------------------------------------------------
掉线后上线可能看不到释放框，好像是8.0奥迪尔
---------------------------------------------------------------]]
CoreRegisterEvent("INIT_COMPLETED", { INIT_COMPLETED = function()
    if ( UnitIsDead("player") and not StaticPopup_Visible("DEATH") ) then
        if ( GetReleaseTimeRemaining() == 0 ) then
            StaticPopup_Show("DEATH");
            local name = StaticPopup_Visible("DEATH")
            if name then _G[name].text:SetText(DEATH_RELEASE_NOTIMER) end
        end
    end
end})

if false then
    hooksecurefunc(UnitPopupManager, "OnUpdate", function(self, elapsed)

        if ( not DropDownList1:IsShown() ) then
            return;
        end

        if ( not UnitPopup_HasVisibleMenu() ) then
            return;
        end

        local tempCount, count;
        for level, dropdownFrame in pairs(OPEN_DROPDOWNMENUS) do
            if(dropdownFrame) then
                count = 0;
                local menu = self:GetMenu(dropdownFrame.which);
                local topLevelButtons = menu:GetButtons();
                local menuButtons;
                if(level == 2) then
                    local nestedMenu = topLevelButtons[UIDROPDOWNMENU_MENU_VALUE];
                    local nestedMenusButtons = nestedMenu and nestedMenu:GetButtons();
                    menuButtons = nestedMenusButtons;
                else
                    menuButtons =  topLevelButtons;
                end
                if (menuButtons) then
                    local index = 1
                    local listId = (level > 1) and 0 or 1; --top level buton 1 is name
                    while true do
                        listId = listId + 1
                        local btn = _G["DropDownList"..level.."Button".. listId]
                        if not btn or not btn:IsShown() then
                            break
                        end
                        if btn.iconOnly then --and btn.icon == "Interface\\Common\\UI-TooltipDivider-Transparent" then
                            --seperator continue
                        else
                            local name = btn:GetText()
                            local button
                            while index <= #menuButtons do
                                if menuButtons[index]:GetText() == name then
                                    button = menuButtons[index]
                                    index = index + 1
                                    break
                                end
                                index = index + 1
                            end
                            if button then
                                local shown = button:CanShow();
                                if not shown then
                                    --算出来不显示, 实际显示了, 八成是 issecure(), 直接启用不管了
                                    --UIDropDownMenu_EnableButton(level, listId)
                                else
                                    local enable = UnitPopupSharedUtil:IsEnabled(button);
                                    if(button.isSubsectionTitle) then
                                        UIDropDownMenu_DisableButton(level, listId);
                                    elseif (not button.isSubsection) then
                                        if (enable) then
                                            UIDropDownMenu_EnableButton(level, listId);
                                        else
                                            UIDropDownMenu_DisableButton(level, listId);
                                        end
                                    else
                                        UIDropDownMenu_DisableButton(level, listId);
                                    end
                                end
                            else
                                --maybe custom added
                                break
                            end
                        end
                    end
                end
            end
        end
    end)
end