U1PLUG["AutoLootPlus"] = function()
    -- 创建插件框架
    local addon = CreateFrame("Frame", "AutoLootPlusFrame", UIParent)
    
    -- 注册事件
    addon:RegisterEvent("LOOT_READY")
    
    -- 事件处理脚本
    addon:SetScript("OnEvent", function(self, event, ...)
        if event == "LOOT_READY" then
            -- 检查是否需要自动拾取
            if GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE") then
                -- 从后向前遍历所有可拾取物品
                for i = GetNumLootItems(), 1, -1 do
                    LootSlot(i)
                end
            end
        end
    end)
    
    -- 添加卸载函数以便于插件管理器使用
    addon.Unregister = function()
        addon:UnregisterEvent("LOOT_READY")
        addon:SetScript("OnEvent", nil)
    end
end