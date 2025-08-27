-- 地图标记命令
-- Pinup by Vger-Azjol-Nerub
-- www.vgermods.com
-- © 2020-2022 Travis Spomer. This mod is released under the Creative Commons Attribution-NonCommercial-NoDerivs 4.0 license.
-- See Readme.md for more information.

------------------------------------------------------------

local Pinup = { Version = 1.0003 }
local UpperNamesToMapIDs

-- 设置当前位置标记
Pinup.SetPinAtSelf = function()
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then
        print("无法获取当前地图ID")
        return false
    end
    
    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
    if not pos then
        print("无法获取玩家位置")
        return false
    end
    
    return Pinup.SetPin(mapID, pos.x, pos.y, false)
end

-- 设置指定位置标记
Pinup.SetPin = function(mapID, x, y, track)
    if not mapID or not x or not y then
        print("缺少必要参数")
        return false
    end
    
    if not C_Map.CanSetUserWaypointOnMap(mapID) then
        print(MAP_PIN_INVALID_MAP or "无法在此地图设置标记")
        return false
    end

    local waypoint = UiMapPoint.CreateFromCoordinates(mapID, x, y)
    if not waypoint then
        print("创建坐标点失败")
        return false
    end
    
    C_Map.SetUserWaypoint(waypoint)
    print(C_Map.GetUserWaypointHyperlink())
    
    if track then 
        C_SuperTrack.SetSuperTrackedUserWaypoint(true) 
    end
    
    return true
end

-- 通过地图名称查找地图ID
local function FindMapByName(mapName)
    if not mapName or type(mapName) ~= "string" then
        return nil
    end

    -- 首次使用时构建地图名称到ID的映射表
    if not UpperNamesToMapIDs then
        UpperNamesToMapIDs = {}
        local mapID = 1
        local subsequentInvalidMaps = 0
        
        while subsequentInvalidMaps < 10 do
            local mapInfo = C_Map.GetMapInfo(mapID)
            if mapInfo and mapInfo.name then
                local upperName = strupper(strtrim(mapInfo.name))
                if not UpperNamesToMapIDs[upperName] then
                    UpperNamesToMapIDs[upperName] = mapID
                end
                subsequentInvalidMaps = 0
            else
                subsequentInvalidMaps = subsequentInvalidMaps + 1
            end
            mapID = mapID + 1
        end
    end

    return UpperNamesToMapIDs[strupper(strtrim(mapName))]
end

-- 处理/way命令
local function WayCommand(command)
    if command == "" then
        print("用法:\n  /way 24.8 26.2\n  /way 区域名称 42.8 26.2\n  /way #地图ID 42.8 26.2")
        return
    end

    local mapID, x, y
    
    -- 检查是否使用地图ID (#123)
    if strsub(command, 1, 1) == "#" then
        local idPos, idLength, idStr, spaceStr = strfind(command, "^#(%d+)(%s+)")
        if idPos then
            mapID = tonumber(idStr)
            command = strsub(command, 1 + strlen(idStr) + strlen(spaceStr) + 1)
        end
    end

    -- 解析坐标
    local pattern = mapID and "^([%d.,]+)%s+([%d.,]+)" or "([%d.,]+)%s+([%d.,]+)"
    local xPos, yEndPos, xStr, yStr = strfind(command, pattern)
    
    if not xStr or not yStr then
        print("无法解析坐标，请检查格式")
        print("用法:\n  /way 24.8 26.2\n  /way 区域名称 42.8 26.2\n  /way #地图ID 42.8 26.2")
        return
    end
    
    -- 处理不同地区的小数点格式
    xStr = gsub(xStr, ",", ".")
    yStr = gsub(yStr, ",", ".")
    x = tonumber(xStr)
    y = tonumber(yStr)
    
    if not x or not y then
        print("坐标格式无效，请使用数字")
        return
    end

    -- 获取或解析地图信息
    if not mapID then
        local mapName
        if xPos > 1 then
            mapName = strtrim(strsub(command, 1, xPos - 1))
        end
        
        if mapName and mapName ~= "" then
            -- 使用指定地图名称
            mapID = FindMapByName(mapName)
            if not mapID then
                print("找不到名为 \"" .. mapName .. "\" 的地图")
                return
            end
        else
            -- 使用当前地图
            mapID = C_Map.GetBestMapForUnit("player")
            if not mapID then
                print("无法获取当前地图ID")
                return
            end
        end
    end

    -- 验证坐标范围
    if x < 0 or x > 100 or y < 0 or y > 100 then
        print("坐标必须在0到100之间")
        return
    end

    -- 设置标记
    Pinup.SetPin(mapID, x / 100, y / 100, true)
end

-- 处理/wayb命令
local function WayBackCommand(command)
    if command ~= "" then
        print("用法: /wayb")
        return
    end
    
    Pinup.SetPinAtSelf()
end

-- 初始化函数
local function PinupInitialize()
    -- 只注册未被占用的斜杠命令
    if not SlashCmdList["WAY"] then
        SLASH_WAY1 = "/way"
        SlashCmdList["WAY"] = WayCommand
    end
    
    if not SlashCmdList["WAYB"] then
        SLASH_WAYB1 = "/wayb"
        SlashCmdList["WAYB"] = WayBackCommand
    end
    
    if SlashCmdList["WAY"] ~= WayCommand then
        print("Pinup 没有接管 /way 命令，因为它已被其他插件占用。您现在可以卸载 Pinup。")
    end
end

-- 启动初始化
PinupInitialize()