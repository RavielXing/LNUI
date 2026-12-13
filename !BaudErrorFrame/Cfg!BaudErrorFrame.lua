U1RegisterAddon("!BaudErrorFrame", {
    title = LOCALE_zhCN and "错误提示增强" or "錯誤提示增強",
    tags = {TAG_MANAGEMENT},
    protected = 1, --无法被关闭
    optionsAfterVar = 1,
    desc = LOCALE_zhCN and "收集插件错误的信息并静默保存，不弹出暴雪错误框，防止影响正常游戏，同时可以屏蔽'介面导致动作失效'的对话框。左键点击小地图按钮查看错误列表，右键点击打开设置。`支持 /bef 命令：/bef 打开列表、/bef clear 清空、/bef option 打开设置、/bef test 生成测试错误、/bef <序号> 在聊天框输出该条错误详情。" or "收集插件錯誤的信息並靜默保存，不彈出暴雪錯誤框，防止影響正常遊戲，同時可以屏蔽'介面導致動作失效'的對話框。左鍵點擊小地圖按鈕查看錯誤列表，右鍵點擊打開設置。`支援 /bef 命令：/bef 打開列表、/bef clear 清空、/bef option 打開設置、/bef test 生成測試錯誤、/bef <序號> 在聊天框輸出該條錯誤詳情。",
    load = "NORMAL",
    defaultEnable = 1,
    icon = [[Interface\Icons\INV_Inscription_Pigment_Bug04]],
    minimap = "LibDBIcon10_BaudErrorFrame",
    pics = 1,
    {
        type = "button",
        text = LOCALE_zhCN and "打开错误列表" or "打開錯誤列表",
        callback = function(cfg, v, loading)
            if BaudErrorFrame then
                BaudErrorFrame:Show();
            end
        end,
    },
    {
        type = "button",
        text = LOCALE_zhCN and "插件设置（音效、存档等）" or "插件設置（音效、存檔等）",
        callback = function(cfg, v, loading)
            if BaudErrorFrameOpenOptions then
                BaudErrorFrameOpenOptions();
            end
        end,
    },
    {
        var = "chatmessage",
        text = LOCALE_zhCN and "在聊天窗中显示错误" or "在聊天窗中顯示錯誤",
        getvalue = function() return BaudErrorFrameConfig["Messages"] end,
        default = false,
        callback = function(cfg, v, loading)
            BaudErrorFrameConfig["Messages"] = v;
        end,
    },
    {
        getvalue = function() return BaudErrorFrameConfig["PlaySound"] end,
        var = "PlaySound",
        text = LOCALE_zhCN and "发生错误时播放音效" or "發生錯誤時播放音效",
        callback = function(cfg, v, loading)
            BaudErrorFrameConfig["PlaySound"] = v;
        end,
    },
});