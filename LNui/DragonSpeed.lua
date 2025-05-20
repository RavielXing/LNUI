U1PLUG["DragonSpeed"] = function()
    -- 常量定义
    local UPDATE_INTERVAL = 1.0    -- 速度更新间隔
    local LAG_UPDATE_INTERVAL = 10 -- 延迟更新间隔
    local WIDTH, HEIGHT = 100, 20
    local BACKGROUND_OFFSET = -18
    local COLOR = {
        FAST = {0, 0.9, 1},    -- 蓝色
        MEDIUM = {1, 1, 0},    -- 黄色
        SLOW = {1, 0.3, 0.3},  -- 红色
        DEFAULT = {1, 1, 1}     -- 白色
    }
    local FACTOR = 1  -- 8.1版本系数

    -- 初始化变量
    local lastUpdate = 0
    local lastLagUpdate = 0
    local homeLatency, worldLatency

    -- 获取原始框架
    local vigorFrame = _G.EncounterBar
    
    -- 创建速度显示框架
    local speedFrame = CreateFrame("Frame", "SpeedFrame", vigorFrame)
    speedFrame:SetSize(WIDTH, HEIGHT)
    speedFrame:SetPoint("BOTTOM", vigorFrame, "BOTTOM", 0, -18)
    speedFrame:SetFrameStrata("HIGH")
    speedFrame:SetFrameLevel(10)

    -- 创建背景纹理
    speedFrame.background = speedFrame:CreateTexture(nil, "BACKGROUND")
    speedFrame.background:SetSize(WIDTH, HEIGHT)
    speedFrame.background:SetPoint("CENTER", BACKGROUND_OFFSET)
    speedFrame.background:SetTexture("Interface\\AddOns\\LNui\\bg.tga")
    speedFrame.background:SetTexCoord(0, 0.703125, 0, 0.90625)
    speedFrame.background:Hide()

    -- 创建文本显示
    speedFrame.text = speedFrame:CreateFontString(nil, "OVERLAY")
    speedFrame.text:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
    speedFrame.text:SetPoint("CENTER", BACKGROUND_OFFSET)
    speedFrame.text:SetTextColor(COLOR.FAST[1], COLOR.FAST[2], COLOR.FAST[3])
    speedFrame.text:SetText("")

    -- 核心更新函数
    local function UpdateSpeed(self, elapsed)
        lastUpdate = lastUpdate + elapsed
        lastLagUpdate = lastLagUpdate + elapsed

        -- 每10秒更新网络延迟
        if lastLagUpdate >= LAG_UPDATE_INTERVAL then
            _, _, homeLatency, worldLatency = GetNetStats()
            lastLagUpdate = 0
        end

        -- 每秒更新速度显示
        if lastUpdate >= UPDATE_INTERVAL then
            local isGliding, canGlide, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
            
            if isGliding and canGlide and forwardSpeed and forwardSpeed > 1 then
                local speedValue = forwardSpeed * FACTOR
                local displaySpeed = speedValue > 100 and ("> "..100) or math.floor(speedValue)
                
                -- 设置颜色
                if speedValue > 60 then
                    speedFrame.text:SetTextColor(COLOR.FAST[1], COLOR.FAST[2], COLOR.FAST[3])
                elseif speedValue > 45 then
                    speedFrame.text:SetTextColor(COLOR.MEDIUM[1], COLOR.MEDIUM[2], COLOR.MEDIUM[3])
                else
                    speedFrame.text:SetTextColor(COLOR.SLOW[1], COLOR.SLOW[2], COLOR.SLOW[3])
                end
                
                speedFrame.text:SetText(("%s%%"):format(displaySpeed))
                speedFrame.background:Show()
            else
                speedFrame.text:SetText("")
                speedFrame.background:Hide()
            end
            
            lastUpdate = 0
        end
    end

    -- 注册事件
    speedFrame:SetScript("OnUpdate", UpdateSpeed)

    -- 坐骑动画特效模块
    do
        local function CustomWidgetVisualization(widgetID)
            local widgetInfo = C_UIWidgetManager.GetFillUpFramesWidgetVisualizationInfo(widgetID)
            if widgetInfo and widgetInfo.shownState ~= Enum.WidgetShownState.Hidden then
                if widgetID == 4460 then
                    widgetInfo.textureKit = "dragonriding_sgvigor"
                    widgetInfo.frameTextureKit = "gold" -- 支持 dark/gold/silver/bronze
                end
                return widgetInfo
            end
        end

        local widgetTypeInfo = UIWidgetManager:GetWidgetTypeInfo(Enum.UIWidgetVisualizationType.FillUpFrames)
        if widgetTypeInfo then
            widgetTypeInfo.visInfoDataFunction = CustomWidgetVisualization
        end
    end
end