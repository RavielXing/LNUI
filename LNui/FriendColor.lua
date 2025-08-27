local _, ns = ...
local _, _, _, mygame = GetBuildInfo()

-- 创建游戏版本映射表，提高可读性和维护性
local GAME_VERSION_MAP = {
    [1] = "",           -- 正式服
    [14] = "CTM-",      -- 大地的裂变
    [11] = "WLK-",      -- 巫妖王之怒
    [2] = "(怀旧60)-",  -- 经典怀旧服
}

-- 预先定义常用函数本地引用，提高性能
local Ambiguate = Ambiguate
local strsplit = strsplit
local RAID_CLASS_COLORS = RAID_CLASS_COLORS
local C_BattleNet = C_BattleNet

-- 修改后的主函数
hooksecurefunc("FriendsFrame_UpdateFriendButton", function(friendbutton)
    if not friendbutton.id or friendbutton.buttonType == 3 then return end
    
    local accountInfo = C_BattleNet.GetFriendAccountInfo(friendbutton.id)
    if not accountInfo or not accountInfo.gameAccountInfo then return end
    
    local gameAccountInfo = accountInfo.gameAccountInfo
    
    -- 提取所需信息
    local areaName = gameAccountInfo.areaName              -- 区域名
    local realmDisplayName = gameAccountInfo.realmDisplayName -- 服务器
    local characterName = gameAccountInfo.characterName    -- 角色名
    local bnname = Ambiguate(accountInfo.battleTag or "", "short") -- 战网名
    local className = gameAccountInfo.className            -- 职业名
    local level = gameAccountInfo.characterLevel           -- 等级
    local gamename = gameAccountInfo.wowProjectID          -- 游戏ID
    local rich = gameAccountInfo.richPresence              -- 丰富信息
    
    -- 处理标题栏
    if characterName and className then
        for k, v in pairs(LOCALIZED_CLASS_NAMES_MALE) do
            if v == className then
                local classColor = RAID_CLASS_COLORS[k].colorStr
                friendbutton.name:SetText(bnname .. "|c" .. classColor .. " (" .. characterName .. ")|r    ")
                break -- 找到匹配后立即退出循环
            end
        end
    end
    
    -- 处理信息栏
    if areaName then
        local versionPrefix = GAME_VERSION_MAP[gamename] or ""
        local realmInfo = realmDisplayName or ""
        
        -- 处理怀旧服服务器名称
        if not realmDisplayName and rich and (gamename == 14 or gamename == 11 or gamename == 2) then
            local _, fwq = strsplit("-", rich)
            realmInfo = fwq or ""
        end
        
        -- 构建信息文本
        local infoText = versionPrefix .. areaName
        if realmInfo ~= "" then
            infoText = infoText .. "-" .. realmInfo
        end
        if level then
            infoText = infoText .. "-" .. level
        end
        
        friendbutton.info:SetText(infoText)
    end
    
    -- 对比游戏版本设置透明度
    if mygame > 90000 then
        local alpha = (not gamename or gamename == 1) and 1 or 0.4
        friendbutton.name:SetAlpha(alpha)
        friendbutton.info:SetAlpha(alpha)
    end
end)