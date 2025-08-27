U1PLUG["AddonProfilerToggle"] = function()
    -- 保存原始函数引用以便需要时恢复
    local originalIsEnabled = C_AddOnProfiler.IsEnabled
    
    -- 重写函数使其始终返回false
    C_AddOnProfiler.IsEnabled = function()
        return false
    end

end