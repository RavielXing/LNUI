-- zhCN.lua (Simplified Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhCN")
if not L then return end

L["Cannot open options in combat."] = "不能在战斗中打开选项。"

-- Category Names
L["Action Bars"] = "动作条"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "单位框体"
L["CooldownManager"] = "冷却管理器"
L["Others"] = "其他"

-- Group Headers
L["General"] = "通用"
L["State"] = "状态"
L["Typography (Cooldown Numbers)"] = "字体（冷却数字）"
L["Swipe Animation"] = "扫过动画"
L["Stack Counters / Charges"] = "层数计数/充能"
L["Maintenance"] = "维护"
L["Performance & Detection"] = "性能与检测"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷却管理器视图"

-- Toggles & Settings
L["Enable %s"] = "启用 %s"
L["Toggle styling for this category."] = "切换此类别的样式。"
L["Font Face"] = "字体"
L["Game Default"] = "游戏默认"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文本（如果您只想显示扫过边缘或层数，则很有用）。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "重要视图大小"
L["Utility Viewer Size"] = "实用视图大小"
L["Buff Icon Viewer Size"] = "增益图标视图大小"
L["Show Swipe Edge"] = "显示扫过边缘"
L["Shows the white line indicating cooldown progress."] = "显示指示冷却进度的白线。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "扫过线的缩放（1.0 = 默认）。"
L["Customize Stack Text"] = "自定义层数文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数器（例如，燃烧的2层）。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "将此类别恢复为默认设置。"

-- Outline Values
L["None"] = "无"
L["Thick"] = "粗"
L["Mono"] = "单色"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- General Tab
L["Scan Depth"] = "扫描深度"
L["How deep the addon looks into UI frames to find cooldowns."] = "插件在UI框架中查找冷却的深度。"
L["Factory Reset (All)"] = "恢复出厂设置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "将整个配置文件重置为默认值并重新加载UI。"

-- Banner
L["BANNER_DESC"] = "您的冷却简约配置。从左侧选择一个类别开始。"

-- Scan Depth Help
L["SCAN_DEPTH_HELP"] = "\n|cff00ff00< 10|r : 高效（默认UI）\n|cfffff56910 - 15|r : 中等（Bartender， Dominos）\n|cffffa500> 15|r : 深度（ElvUI，复杂框架）"

-- Chat Messages
L["%s settings reset."] = "%s 设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重载UI..."
L["Global Scan Depth changed. A /reload is recommended."] = "全局扫描深度已更改。建议执行 /reload。"

-- Status Indicators
L["ON"] = "开启"
L["OFF"] = "关闭"
L["Category Status"] = "类别状态"

-- Tools
L["Tools"] = "工具"
L["Force Refresh"] = "强制刷新"
L["Force a full rescan of all cooldown frames."] = "强制重新扫描所有冷却框架。"
L["Full refresh completed."] = "完全刷新完成。"

-- Links
L["Links"] = "链接"
L["LINKS_DESC"] = "有用的项目链接，用于更新、更新日志和下载。"
L["CurseForge URL"] = "CurseForge网址"
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接以在浏览器中打开CurseForge项目页面。"
L["Developer Page"] = "开发者页面"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接以查看Anahkas在CurseForge上的其他项目。"

-- Help
L["Help"] = "帮助"
L["Project Information"] = "项目信息"
L["Development Status"] = "开发状态"
L["HELP_ABOUT_DESC"] = "MinimalistCooldownEdge是一个轻量级的冷却样式插件，专注于清晰度、性能和简洁界面。"
L["HELP_DEVELOPMENT_DESC"] = "此插件仍在积极开发中，并会不断改进。"
L["HELP_FEEDBACK_DESC"] = "欢迎提出建议、反馈和评论，这将有助于塑造未来的改进。"

-- Quick Toggles Dashboard
L["Quick Toggles"] = "快速开关"
L["QUICK_TOGGLES_DESC"] = "一览启用或禁用类别。更改即时生效。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作无法撤销。您的配置文件将被完全重置，UI将重新加载。"
L["MAINTENANCE_DESC"] = "将此类别恢复为出厂默认设置。其他类别不受影响。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定义主动作条上的冷却，包括Bartender4、Dominos和ElvUI动作条。"
L["NAMEPLATE_DESC"] = "样式化敌方和友方姓名板上显示的冷却（Plater， KuiNameplates等）。"
L["UNITFRAME_DESC"] = "调整玩家、目标、焦点单位框体上的冷却样式。"
L["COOLDOWNMANAGER_DESC"] = "冷却管理器视图的共享图标样式。可以为重要视图、实用视图和增益图标视图独立设置倒计时文字大小。"
L["OTHERS_DESC"] = "其他不属于上述类别的冷却的统称（背包、菜单、杂项插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "动态文本颜色"
L["Color by Remaining Time"] = "按剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态更改倒计时文本颜色。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余冷却时长更改文本颜色。启用后将覆盖上面的静态颜色。"
L["Expiring Soon"] = "即将结束"
L["Short Duration"] = "短持续时间"
L["Long Duration"] = "长持续时间"
L["Beyond Thresholds"] = "超出阈值"
L["Threshold (seconds)"] = "阈值（秒）"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "当剩余时间超过所有阈值时使用的颜色。"