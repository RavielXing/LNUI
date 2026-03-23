-- zhCN.lua (Simplified Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhCN")
if not L then return end

-- 核心
L["Cannot open options in combat."] = "战斗中无法打开选项。"
L["MiniCC test command is unavailable."] = "MiniCC 测试命令不可用。"

-- 分类名称
L["Action Bars"] = "动作条"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "单位框架"
L["Party / Raid Frames"] = "小队 / 团队框架"
L["CooldownManager"] = "冷却管理器"
L["MiniCC"] = "MiniCC"
L["Others"] = "其他"
L["Profiles"] = "配置文件"

-- 分组标题
L["General"] = "常规"
L["Typography (Cooldown Numbers)"] = "字体 (冷却数字)"
L["Swipe Animation"] = "扫光动画"
L["Stack Counters / Charges"] = "堆叠计数 / 层数"
L["Maintenance"] = "维护"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷却管理器 查看器"
L["MiniCC Frame Types"] = "MiniCC 框架类型"

-- 开关与设置
L["Enable %s"] = "启用 %s"
L["Toggle styling for this category."] = "切换此分类的样式。"
L["Font Face"] = "字体"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Only Mine"] = "仅限自身"
L["Compact Party / Raid Aura Text"] = "精简小队 / 团队光环文本"
L["Enable Party Aura Text"] = "启用小队光环文本"
L["Enable Raid Aura Text"] = "启用团队光环文本"
L["Enables styled countdown text on Party / Raid Frames. When disabled, both party and raid aura text styling are turned off."] = "在小队/团队框架上启用样式化的倒计时文本。禁用后，小队和团队的光环文本样式都将关闭。"
L["Also apply styled countdown text to Blizzard CompactRaidFrame buff and debuff icons. Requires Party / Raid Frames to be enabled."] = "同时将样式化倒计时文本应用于暴雪精简团队框架的增益和减益图标。需要启用小队/团队框架。"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文本（如果你只想要扫光边缘或堆叠计数，这很有用）。"
L["Only show cooldown timer text on your own auras. Uses Blizzard's large-aura heuristic instead of a direct sourceUnit check."] = "仅在你自己的光环上显示冷却计时器文本。使用暴雪的大型光环启发式判断，而不是直接检查来源单位。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪精简小队框架的增益和减益图标上显示样式化倒计时文本。禁用此选项将隐藏小队框架上的光环倒计时文本。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪精简团队框架的增益和减益图标上显示样式化倒计时文本。禁用此选项将隐藏团队框架上的光环倒计时文本。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X轴偏移"
L["Offset Y"] = "Y轴偏移"
L["Buff / Debuff Size"] = "增益 / 减益大小"
L["Defensive Buff Size"] = "防御增益大小"
L["Essential Viewer Size"] = "核心查看器大小"
L["Utility Viewer Size"] = "实用查看器大小"
L["Buff Icon Viewer Size"] = "增益图标查看器大小"
L["CC Text Size"] = "控场文本大小"
L["Nameplates Text Size"] = "姓名板文本大小"
L["Portraits Text Size"] = "头像文本大小"
L["Alerts / Overlay Text Size"] = "警报 / 叠加文本大小"
L["Toggle Test Icons"] = "切换测试图标"
L["Show Swipe Animation"] = "显示扫光动画"
L["Shows the dark overlay that sweeps during a cooldown."] = "显示冷却期间扫过的暗色覆盖层。"
L["Show Swipe Edge"] = "显示扫光边缘"
L["Shows the white line indicating cooldown progress."] = "显示指示冷却进度的白线。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "扫光线的缩放比例（1.0 = 默认）。"
L["Swipe Shade Alpha"] = "扫光阴影透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明, 100% = 全黑。"
L["Customize Stack Text"] = "自定义堆叠文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数（例如，2层献祭）。"
L["Hide Charge Timers"] = "隐藏充能计时器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "充能恢复时隐藏计时器（仅在所有充能消耗殆尽时显示计时器）。"
L["Hide Stack Text"] = "隐藏堆叠文本"
L["Hide stacks and charges entirely."] = "完全隐藏堆叠数和充能数。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "将此分类恢复为默认设置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用 /minicc test 切换 MiniCC 内置的测试图标。"

-- 描边值
L["None"] = "无"
L["Thick"] = "粗"
L["Mono"] = "单色"

-- 锚点值
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- 常规选项卡
L["Factory Reset (All)"] = "恢复出厂设置 (全部)"
L["Resets the entire profile to default values and reloads the UI."] = "将整个配置文件重置为默认值并重新加载界面。"
L["Import / Export"] = "导入 / 导出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "将活动中的 AceDB 配置文件导出为可分享的字符串，或导入字符串以替换当前配置文件设置。"
L["Export current profile"] = "导出当前配置"
L["Generate export"] = "生成导出"
L["Export code"] = "导出代码"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成一个导出字符串，然后点击此框内部并使用 Ctrl+C 复制。"
L["Import profile"] = "导入配置"
L["Import code"] = "导入代码"
L["Paste an exported string here, then click Import."] = "在此处粘贴导出的字符串，然后点击导入。"
L["Import"] = "导入"
L["Importing will overwrite the current profile settings. Continue?"] = "导入将覆盖当前配置文件设置。是否继续？"
L["Export string generated. Copy it with Ctrl+C."] = "导出字符串已生成。使用 Ctrl+C 复制。"
L["Profile import completed."] = "配置文件导入完成。"
L["No active profile available."] = "没有可用的活动配置文件。"
L["Failed to encode export string."] = "编码导出字符串失败。"
L["Paste an import string first."] = "请先粘贴一个导入字符串。"
L["Invalid import string format."] = "无效的导入字符串格式。"
L["Failed to decode import string."] = "解码导入字符串失败。"
L["Failed to decompress import string."] = "解压导入字符串失败。"
L["Failed to deserialize import string."] = "反序列化导入字符串失败。"

-- 横幅
L["BANNER_DESC"] = "您的冷却计时器极简配置。在左侧选择一个分类开始。"

-- 聊天信息
L["%s settings reset."] = "%s 设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加载界面..."

-- 状态指示器
L["ON"] = "开启"
L["OFF"] = "关闭"

-- 总览面板
L["Enable categories styling"] = "启用分类样式"
L["LIVE_CONTROLS_DESC"] = "更改即时生效。仅保持启用您实际使用的分类，以获得更整洁的设置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "“启用小队/团队框架”是该分类的总开关。启用“团队光环文本”会将相同样式扩展到暴雪团队框架。"

-- 链接
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接以在浏览器中打开 CurseForge 项目页面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接以在 CurseForge 上查看 Anahkas 的其他项目。"

-- 帮助
L["Help & Support"] = "帮助与支持"
L["Project"] = "项目"
L["Useful Addons"] = "实用插件"
L["Support & Feedback"] = "支持与反馈"
L["MCE_HELP_INTRO"] = "快速项目链接以及几个值得一试的插件。"
L["HELP_SUPPORT_DESC"] = "我们始终欢迎您的建议和反馈。\n\n如果您发现错误或有功能想法，请随时在 CurseForge 上留言或发送私信。"
L["HELP_COMPANION_DESC"] = "与 MiniCE 搭配使用的精选插件。"
L["HELP_MINICC_DESC"] = "紧凑型控场追踪器。MiniCE 也可以为其文本设置样式。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "复制此链接以在浏览器中打开 MiniCC CurseForge 页面。"
L["HELP_PVPTAB_DESC"] = "使 TAB 键在 PvP 中仅选中玩家。非常适合竞技场和战场。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "复制此链接以在 CurseForge 上打开 Smart PvP Tab Targeting。"

-- 快速切换面板
L["QUICK_TOGGLES_DESC"] = "在一个地方切换您的主要冷却分类。"

-- 危险区域 / 维护
L["DANGER_ZONE_DESC"] = "此操作无法撤销。您的配置文件将被完全重置，界面将重新加载。"
L["MAINTENANCE_DESC"] = "将此分类恢复为出厂默认值。其他分类不受影响。"

-- 分类描述
L["ACTIONBAR_DESC"] = "自定义主动作条上的冷却计时器，包括 Bartender4、Dominos 和 ElvUI 动作条。"
L["NAMEPLATE_DESC"] = "为敌方和友方姓名板（Plater、KuiNameplates 等）上显示的冷却计时器设置样式。"
L["UNITFRAME_DESC"] = "调整玩家、目标和焦点单位框架上的冷却计时器样式。"
L["COOLDOWNMANAGER_DESC"] = "为冷却管理器查看器设置统一的图标样式。倒计时文本大小可以为核心、实用和增益图标查看器独立设置。"
L["MINICC_DESC"] = "为 MiniCC 冷却图标提供专用样式。当 MiniCC 加载后，支持 MiniCC 控场图标、姓名板、头像以及覆盖样式模块。"
L["OTHERS_DESC"] = "用于其他分类不包含的冷却计时器（背包、菜单、杂项插件）。"

-- 动态文本颜色
L["Dynamic Text Colors"] = "动态文本颜色"
L["Color by Remaining Time"] = "根据剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态改变倒计时文本的颜色。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余的冷却持续时间更改文本颜色。启用后将覆盖上面的静态颜色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "将相同的剩余时间阈值应用于每个启用的 MiniCE 分类，包括精简小队/团队光环文本。当暴雪暴露秘密值时，将使用跨午夜安全的持续时间处理。"
L["Behavior"] = "行为"
L["Expiring Soon"] = "即将结束"
L["Short Duration"] = "短时"
L["Long Duration"] = "长时"
L["Advanced Threshold Settings"] = "高级阈值设置"
L["Threshold Colors"] = "阈值颜色"
L["THRESHOLD_COLORS_DESC"] = "每个波段定义了该剩余时间范围所使用的截止值和颜色。"
L["Threshold (seconds)"] = "阈值（秒）"
L["Threshold Transition Offset"] = "阈值过渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移动下一个颜色波段的起始点。负值会使其切换略微提前。"
L["Beyond Thresholds Color"] = "超出阈值颜色"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "当剩余时间超过所有阈值时使用的颜色。"

-- 缩写
L["Abbreviate Above"] = "超过后缩写"
L["Abbreviate Above (seconds)"] = "超过后缩写（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超过此阈值的冷却数字将被缩写（例如 5m 而不是 300）。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷却数字何时切换到缩写格式。超过此阈值的计时器将显示为缩短的值，如 5m 或 1h。"