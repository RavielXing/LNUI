
local MOD_NAME = "TipTac"
local tt = _G[MOD_NAME]

if not tt then
    return
end

local function SafeGetName(frame)
    if not frame or type(frame) ~= "table" then
        return ""
    end
    local success, name = pcall(function()
        if frame.GetName and type(frame.GetName) == "function" then
            return frame:GetName() or ""
        end
        return ""
    end)
    return success and name or ""
end

local originalSetScaleToTip = tt.SetScaleToTip
local _scaleRecursionFlag = false

tt.SetScaleToTip = function(self, tip, noFireGroupEvent)
    if _scaleRecursionFlag then
        return
    end

    _scaleRecursionFlag = true

    originalSetScaleToTip(self, tip, noFireGroupEvent)

    _scaleRecursionFlag = false
end

local function fixShoppingTooltipHandlers()
    if tt.TT_ExtendedConfig and tt.TT_ExtendedConfig.tipsToModify and 
       tt.TT_ExtendedConfig.tipsToModify[MOD_NAME] and
       tt.TT_ExtendedConfig.tipsToModify[MOD_NAME].frames then

        local frames = tt.TT_ExtendedConfig.tipsToModify[MOD_NAME].frames

        if frames["ShoppingTooltip1"] and frames["ShoppingTooltip1"].hookFnForFrame then
            frames["ShoppingTooltip1"].hookFnForFrame = function(TT_CacheForFrames, tip)
                local clearedFlag = false
                tip:HookScript("OnTooltipCleared", function(tip)
                    if not clearedFlag then
                        clearedFlag = true
                        if tip.ClearHandlerInfo then
                            tip:ClearHandlerInfo()
                        end
                    end
                end)
                tip:HookScript("OnShow", function()
                    clearedFlag = false
                end)
            end
        end

        if frames["ShoppingTooltip2"] and frames["ShoppingTooltip2"].hookFnForFrame then
            frames["ShoppingTooltip2"].hookFnForFrame = function(TT_CacheForFrames, tip)
                local clearedFlag = false
                tip:HookScript("OnTooltipCleared", function(tip)
                    if not clearedFlag then
                        clearedFlag = true
                        if tip.ClearHandlerInfo then
                            tip:ClearHandlerInfo()
                        end
                    end
                end)
                tip:HookScript("OnShow", function()
                    clearedFlag = false
                end)
            end
        end

        if frames["ItemRefShoppingTooltip1"] and frames["ItemRefShoppingTooltip1"].hookFnForFrame then
            frames["ItemRefShoppingTooltip1"].hookFnForFrame = function(TT_CacheForFrames, tip)
                local clearedFlag = false
                tip:HookScript("OnTooltipCleared", function(tip)
                    if not clearedFlag then
                        clearedFlag = true
                        if tip.ClearHandlerInfo then
                            tip:ClearHandlerInfo()
                        end
                    end
                end)
                tip:HookScript("OnShow", function()
                    clearedFlag = false
                end)
            end
        end

        if frames["ItemRefShoppingTooltip2"] and frames["ItemRefShoppingTooltip2"].hookFnForFrame then
            frames["ItemRefShoppingTooltip2"].hookFnForFrame = function(TT_CacheForFrames, tip)
                local clearedFlag = false
                tip:HookScript("OnTooltipCleared", function(tip)
                    if not clearedFlag then
                        clearedFlag = true
                        if tip.ClearHandlerInfo then
                            tip:ClearHandlerInfo()
                        end
                    end
                end)
                tip:HookScript("OnShow", function()
                    clearedFlag = false
                end)
            end
        end
    end
end

fixShoppingTooltipHandlers()

local originalSetCurrentDisplayParams = tt.SetCurrentDisplayParams
local _lastItemDisplayTime = {}
local _itemCooldown = 0.083 

tt.SetCurrentDisplayParams = function(self, tip, tipContent)
    local tipName = SafeGetName(tip)

    if tipContent == 4 or tipName:match("ShoppingTooltip") then
        local now = GetTime()
        local lastTime = _lastItemDisplayTime[tipName] or 0

        if now - lastTime < _itemCooldown then
            return
        end

        _lastItemDisplayTime[tipName] = now
    end

    return originalSetCurrentDisplayParams(self, tip, tipContent)
end

local _resizeTimers = {}

local function debouncedResize(tip)
    local tipName = SafeGetName(tip)

    if tipName == "" or not tipName:match("ShoppingTooltip") then
        return false
    end

    if _resizeTimers[tipName] then
        _resizeTimers[tipName]:Cancel()
    end

    _resizeTimers[tipName] = C_Timer.NewTimer(0.033, function()
        _resizeTimers[tipName] = nil
    end)

    return true
end

local function applyToExistingShoppingTooltips()
    for i = 1, 2 do
        local tip = _G["ShoppingTooltip" .. i]
        if tip and tip.HookScript and not tip._ttResizeFixed then
            tip._ttResizeFixed = true
            tip:HookScript("OnSizeChanged", function(frame)
                debouncedResize(frame)
            end)
        end
    end
end

C_Timer.NewTimer(0.5, applyToExistingShoppingTooltips)

local originalSetPaddingToTip = tt.SetPaddingToTip
local _lastPaddingTime = {}

tt.SetPaddingToTip = function(self, tip)
    local tipName = SafeGetName(tip)

    if tipName:match("ShoppingTooltip") then
        local now = GetTime()
        local lastTime = _lastPaddingTime[tipName] or 0

        if now - lastTime < 0.083 then
            return
        end

        _lastPaddingTime[tipName] = now
    end

    return originalSetPaddingToTip(self, tip)
end
