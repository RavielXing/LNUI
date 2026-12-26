local statusBarsFixed = false

local function FixAchievementComparison()

    if statusBarsFixed then
        return
    end

    local updateStatusBars = AchievementFrameComparison_UpdateStatusBars

    if type(updateStatusBars) ~= "function" then
        return
    end

    statusBarsFixed = true

    -- 对比面板没打开时暴雪会用字符串 "summary" 调用它，GetCategoryNumAchievements 只认数字分类 ID，会直接报 Usage 错误
    -- 总览在暴雪代码里的分类 ID 是 ACHIEVEMENT_COMPARISON_SUMMARY_ID，即 -1
    AchievementFrameComparison_UpdateStatusBars = function(categoryID, ...)

        if type(categoryID) ~= "number" then
            pcall(updateStatusBars, ACHIEVEMENT_COMPARISON_SUMMARY_ID or -1)
            return
        end

        return updateStatusBars(categoryID, ...)
    end
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_AchievementUI", FixAchievementComparison)
