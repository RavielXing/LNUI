local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhCN")
if not L then return end

L["ForeverAuras"] = true
L["FOREVERAURAS_DESC"] = "为 ForeverAuras 图标倒计时设置样式，包括克隆体。倒计时可见性和滑动动画仍由 ForeverAuras 控制。"

L["Shrink text to fit icons"] = true
L["FIT_TEXT_DESC"] = "将配置的文字大小视为最大值，在小图标上缩小计时器文字。使用固定的短计时器样本以实现可读且稳定的尺寸。较长的计时器格式可能会超出小图标范围。"

L["MINIAURAS_COUNTDOWN_COLORS_NOTICE"] = "MiniAuras 拥有倒计时阈值颜色。请在 MiniAuras > 杂项 > 倒计时颜色 中配置。"
L["MYDRS_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。在此分类启用时替换 MyDRs 冷却滑动透明度设置；100% 与 MyDRs 自身绘制的滑动效果一致。"
L["MINIAURAS_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。适用于所有 MiniAuras 模块组；80% 与 MiniAuras 自身绘制的滑动效果一致。"
L["SHACKLED_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。Shackled 绘制的是暴雪默认的普通滑动效果，因此这里只是重新为其着色。"

-- 核心
L["Show login messages"] = true
L["LOGIN_MESSAGES_DESC"] = "在登录时或插件加载时在聊天框中显示 MiniCE 的插件兼容性提示。禁用这些消息不会影响冲突保护功能。"
L["MiniAuras test command is unavailable."] = true
L["MyDRs test command is unavailable."] = true
L["Toggle MyDRs' built-in test icons using /mydrs test."] = true
L["sArena slash command is unavailable."] = true

-- 分类名称
L["Action Bars"] = "动作条"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "单位框架"
L["Player Auras"] = "玩家光环"
L["Party / Raid Frames"] = "小队 / 团队框架"
L["CooldownManager"] = true
L["CooldownManagerCentered"] = true
L["HealerCC"] = true
L["MiniAuras"] = true
L["MyDRs"] = true
L["sArena"] = true
L["TellMeWhen"] = true
L["Shackled"] = true
L["Profiles"] = "配置文件"
L["ShinyAuras"] = true
L["Dominos"] = true
L["ElvUI"] = true

-- 分组标题
L["General"] = "通用"
L["Typography (Cooldown Numbers)"] = "字体排版（冷却数字）"
L["Swipe Animation"] = "滑动动画"
L["Swipe Edge"] = "滑动边缘"
L["Stack Counters / Charges"] = "层数计数器 / 充能"
L["Maintenance"] = "维护"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "定位"
L["CooldownManager Viewers"] = "CooldownManager 查看器"
L["MiniAuras Frame Types"] = "MiniAuras 框架类型"
L["MiniAuras Module Groups"] = "MiniAuras 模块组"
L["sArena Cooldown Types"] = "sArena 冷却类型"
L["Aura Targets"] = "光环目标"
L["Buff Styling"] = "增益样式"
L["Debuff Styling"] = "减益样式"
L["External Defensive Buffs Styling"] = "外部防御增益样式"

-- 开关与设置
L["Enable %s"] = "启用 %s"
L["Toggle styling for this category."] = "切换此分类的样式。"
L["Style Buffs"] = "增益样式"
L["Style Debuffs"] = "减益样式"
L["Style External Defensive Buffs"] = "外部防御增益样式"
L["Style Blizzard's default player buff buttons."] = "为暴雪默认的玩家增益按钮设置样式。"
L["Style Blizzard's default player debuff buttons."] = "为暴雪默认的玩家减益按钮设置样式。"
L["Style Blizzard's external defensive buff buttons."] = "为暴雪的外部防御增益按钮设置样式。"
L["Enable Stance Button Styling"] = "启用姿态按钮样式"
L["Styles Blizzard stance button cooldowns using the Action Bars settings. Threshold colors are never applied to stance buttons."] = "使用动作条设置为暴雪姿态按钮冷却设置样式。阈值颜色永远不会应用于姿态按钮。"
L["Font Face"] = "字体"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Timer Inside Icon"] = "计时器在图标内"
L["Place the aura timer in the center of the icon instead of Blizzard's default outside position."] = "将光环计时器放置在图标中心，而非暴雪默认的外部位置。"
L["Hide Swipe"] = "隐藏滑动"
L["Only Mine (Timer Text)"] = "仅自己（计时器文字）"
L["Aura Visibility"] = "光环可见性"
L["Only My Debuffs"] = "仅我的减益"
L["Only My Buffs"] = "仅我的增益"
L["Disable fading/blinking"] = "禁用渐隐/闪烁"
L["Compact Party / Raid Aura Text"] = "紧凑小队 / 团队光环文字"
L["Enable Party Aura Text"] = "启用小队光环文字"
L["Enable Raid Aura Text"] = "启用团队光环文字"
L["Enables styled countdown text on Party / Raid Frames. When disabled, both party and raid aura text styling are turned off."] = "在小队 / 团队框架上启用样式化倒计时文字。禁用时，小队和团队光环文字样式均会关闭。"
L["Also apply styled countdown text to Blizzard CompactRaidFrame buff and debuff icons. Requires Party / Raid Frames to be enabled."] = "同时将样式化倒计时文字应用于暴雪 CompactRaidFrame 增益和减益图标。需要启用小队 / 团队框架。"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文字（如果你只需要滑动边缘或层数则很有用）。"
L["Hide the swipe animation for this frame group (countdown text still shows)."] = "隐藏此框架组的滑动动画（倒计时文字仍然显示）。"
L["Only show cooldown timer text on your own auras. Uses Blizzard's large-aura heuristic instead of a direct sourceUnit check."] = "仅在你自己施放的光环上显示冷却计时器文字。使用暴雪的大型光环启发式判断而非直接的 sourceUnit 检查。"
L["UNITFRAME_ONLY_MINE_DESC"] = "仅显示你施放的光环的冷却计时器文字。MiniCE 在 WoW 12.1 的目标/焦点容器使用暴雪的玩家过滤器；兼容的插件和旧版框架使用其组元数据或大型光环回退方案。"
L["UNITFRAME_ONLY_MINE_DEBUFFS_DESC"] = "隐藏其他玩家施放在目标和焦点框架上的减益。MiniCE 在 WoW 12.1 拥有这些光环容器，因此暴雪自身的减益过滤器不再能触及它们。"
L["UNITFRAME_ONLY_MINE_BUFFS_DESC"] = "隐藏其他玩家施放在目标和焦点框架上的增益。MiniCE 在 WoW 12.1 拥有这些光环容器，因此暴雪自身的增益过滤器不再能触及它们。"
L["Debuffs Directly Below the Frame"] = "减益直接在框架下方"
L["UNITFRAME_DEBUFFS_BELOW_FRAME_DESC"] = "在暴雪目标和焦点框架正下方的一行中开始显示减益。"
L["Buff Placement"] = "增益位置"
L["Follow Blizzard's Setting"] = "跟随暴雪设置"
L["Always Above the Frame"] = "始终在框架上方"
L["Below Debuffs"] = "在减益下方"
L["Cast Bar"] = "施法条"
L["Reposition Cast Bar"] = "重新定位施法条"
L["UNITFRAME_CASTBAR_REPOSITION_DESC"] = "将目标和焦点施法条锚定在最后一行增益/减益下方。MiniCE 在 WoW 12.1 拥有这些光环容器，因此暴雪的施法条否则会固定在框架上并与其重叠。"
L["Keeps player aura buttons fully opaque when they are close to expiring."] = "当玩家光环按钮即将到期时保持完全不透明。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪 CompactPartyFrame 增益和减益图标上显示样式化倒计时文字。禁用此项将隐藏小队框架上的光环倒计时文字。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪 CompactRaidFrame 增益和减益图标上显示样式化倒计时文字。禁用此项将隐藏团队框架上的光环倒计时文字。"
L["When a CooldownManager slot is temporarily showing aura time, use a dedicated buff color instead of remaining-time threshold colors."] = "当 CooldownManager 槽位临时显示光环时间时，使用专用的增益颜色而非剩余时间阈值颜色。"
L["Applied while the slot is showing aura duration. When the aura ends and the slot switches back to cooldown time, threshold colors resume."] = "在槽位显示光环持续时间时应用。当光环结束且槽位切换回冷却时间时，阈值颜色恢复。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X 偏移"
L["Offset Y"] = "Y 偏移"
L["Buff / Debuff Size"] = "增益 / 减益大小"
L["Defensive Buff Size"] = "防御增益大小"
L["Use Buff Color"] = "使用增益颜色"
L["Buff Color"] = "增益颜色"
L["Essential Viewer"] = "核心查看器"
L["Utility Viewer"] = "功能查看器"
L["Buff Icon Viewer"] = "增益图标查看器"
L["Essential Viewer Size"] = "核心查看器大小"
L["Utility Viewer Size"] = "功能查看器大小"
L["Buff Icon Viewer Size"] = "增益图标查看器大小"
L["Essential Viewer Stack Size"] = "核心查看器层数大小"
L["Utility Viewer Stack Size"] = "功能查看器层数大小"
L["Buff Icon Viewer Stack Size"] = "增益图标查看器层数大小"
L["CC Text Size"] = "控制文字大小"
L["CC Frames Text Size"] = "控制框架文字大小"
L["CC / Friendly Frames Text Size"] = "控制 / 友方框架文字大小"
L["Raid Frame Auras Text Size"] = "团队框架光环文字大小"
L["Class Icon Text Size"] = "职业图标文字大小"
L["DR Cooldown Text Size"] = "递减冷却文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "头像文字大小"
L["Alerts / Overlay Text Size"] = "警报 / 覆盖层文字大小"
L["Alerts / Trackers / Custom Auras Text Size"] = "警报 / 追踪器 / 自定义光环文字大小"
L["Trinket / Racial Text Size"] = "饰品 / 种族文字大小"
L["Toggle Test Icons"] = "切换测试图标"
L["Show Test Frames"] = "显示测试框架"
L["Hide Test Frames"] = "隐藏测试框架"
L["Show Swipe Animation"] = "显示滑动动画"
L["Shows the dark overlay that sweeps during a cooldown."] = "显示冷却期间扫过的深色覆盖层。"
L["Show Swipe Edge"] = "显示滑动边缘"
L["Shows the white line indicating cooldown progress."] = "显示指示冷却进度的白线。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "滑动线条的缩放（1.0 = 默认）。"
L["Swipe Shade Alpha"] = "滑动阴影透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明，100% = 全黑。"
L["Reverse Swipe"] = "反转滑动"
L["Reverse the swipe direction so the shade fills in the opposite direction."] = "反转滑动方向，使阴影从相反方向填充。"
L["Customize Stack Text"] = "自定义层数文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数器（例如，2 层燃烧）。"
L["Hide Charge Timers"] = "隐藏充能计时器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "在充能恢复时隐藏计时器（仅在所有充能耗尽时显示计时器）。"
L["Hide Stack Text"] = "隐藏层数文字"
L["Hide stacks and charges entirely."] = "完全隐藏层数和充能。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "将此分类恢复为默认设置。"
L["Toggle MiniAuras' built-in test icons using /miniauras test."] = "使用 /miniauras test 切换 MiniAuras 的内置测试图标。"
L["MiniAuras text settings are grouped by module family so similar widgets share the same countdown size."] = "MiniAuras 文字设置按模块系列分组，以便类似的控件共享相同的倒计时大小。"
L["Applies to MiniAuras CC module (enemy crowd controls)."] = "适用于 MiniAuras 控制模块（敌方群体控制）。"
L["Applies to MiniAuras CC, Friendly CDs, and Friendly Indicators modules."] = "适用于 MiniAuras 控制、友方冷却和友方指示器模块。"
L["Applies to the MiniAuras Raid Frame Auras module."] = "适用于 MiniAuras 团队框架光环模块。"
L["Applies to MiniAuras portrait icons."] = "适用于 MiniAuras 头像图标。"
L["Applies to MiniAuras Alerts, Healer CC, Kick Timer, Precognition, Trinkets, and Custom Auras modules."] = "适用于 MiniAuras 警报、治疗控制、打断计时器、预判、饰品和自定义光环模块。"
L["Show sArena test frames using /sarena test."] = "使用 /sarena test 显示 sArena 测试框架。"
L["Hide sArena test frames using /sarena hide."] = "使用 /sarena hide 隐藏 sArena 测试框架。"

-- 描边值
L["None"] = "无"
L["Thick"] = "粗"
L["Mono"] = "等宽"

-- 锚点值
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "中心"
L["Top"] = "顶部"
L["Bottom"] = "底部"
L["Left"] = "左侧"
L["Right"] = "右侧"

-- 通用标签页
L["Factory Reset (All)"] = "恢复出厂设置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "将整个配置文件重置为默认值并重载界面。"
L["Import / Export"] = "导入 / 导出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "将当前 AceDB 配置文件导出为可分享的字符串，或导入字符串以替换当前配置文件设置。"
L["Export current profile"] = "导出当前配置文件"
L["Generate export"] = "生成导出"
L["Export code"] = "导出代码"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成导出字符串，然后点击此框内部并使用 Ctrl+C 复制。"
L["Import profile"] = "导入配置文件"
L["Import code"] = "导入代码"
L["Paste an exported string here, then click Import."] = "在此粘贴导出的字符串，然后点击导入。"
L["Import"] = "导入"
L["Importing will overwrite the current profile settings. Continue?"] = "导入将覆盖当前配置文件设置。是否继续？"
L["Export string generated. Copy it with Ctrl+C."] = "导出字符串已生成。使用 Ctrl+C 复制。"
L["Profile import completed."] = "配置文件导入完成。"
L["No active profile available."] = "没有可用的活动配置文件。"
L["Failed to encode export string."] = "导出字符串编码失败。"
L["Paste an import string first."] = "请先粘贴导入字符串。"
L["Invalid import string format."] = "导入字符串格式无效。"
L["Failed to decode import string."] = "导入字符串解码失败。"
L["Failed to decompress import string."] = "导入字符串解压失败。"
L["Failed to deserialize import string."] = "导入字符串反序列化失败。"
L["Import string is too large."] = "导入字符串过大。"
L["Import profile contains invalid data."] = "导入配置文件包含无效数据。"
L["Failed to apply imported profile."] = "应用导入的配置文件失败。"

-- 横幅
L["BANNER_DESC"] = "极简的冷却配置。在左侧选择一个分类开始。"

-- 聊天消息
L["%s settings reset."] = "%s 设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重载界面..."
L["Some changes require a UI reload to be fully applied.\n\nReload the interface now?"] = "某些更改需要重载界面才能完全生效。\n\n现在重载界面吗？"

-- 状态指示
L["ON"] = "开"
L["OFF"] = "关"
L["Retired"] = "已退役"

-- 通用仪表板
L["Enable categories styling"] = "启用分类样式"
L["Addon Integrations"] = "插件集成"
L["LIVE_CONTROLS_DESC"] = "更改立即生效。仅保留你实际使用的分类以获得更简洁的设置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "启用小队 / 团队框架充当此分类的总开关。启用团队光环文字将相同的样式扩展到暴雪团队框架。"
L["PARTY_RAID_FRAMES_RETIRED_DESC"] = "小队 / 团队框架支持已退役。自暴雪补丁 12.0.5 起，MiniCE 不再挂钩或设置紧凑小队和团队框架的样式。"
L["PARTY_RAID_FRAMES_AURAS_TITLE"] = "开发中的新插件：团队框架光环"
L["PARTY_RAID_FRAMES_AURAS_DESC"] = "团队框架光环现已在 CurseForge 上可用。它与 MiniCE 保持独立，因为它使用自己的覆盖框架而非设置暴雪现有图标的样式，这使其更适合作为独立插件。"
L["ADDON_INTEGRATIONS_DESC"] = "启用或禁用将外部冷却路由到 MiniCE 分类的可选插件桥接。"
L["Routes ShinyAuras cooldowns through the Unit Frames category. Disable this if you want ShinyAuras to keep its native countdowns untouched."] = "通过单位框架分类路由 ShinyAuras 冷却。如果你希望 ShinyAuras 保持其原生倒计时不变，请禁用此项。"
L["Routes supported Dominos action bar cooldowns through the Action Bars category. Disable this if you want Dominos to keep its native cooldown styling untouched."] = "通过动作条分类路由支持的 Dominos 动作条冷却。如果你希望 Dominos 保持其原生冷却样式不变，请禁用此项。"
L["Routes supported Bartender4 action bar cooldowns through the Action Bars category. Disable this if you want Bartender4 to keep its native cooldown styling untouched."] = "通过动作条分类路由支持的 Bartender4 动作条冷却。如果你希望 Bartender4 保持其原生冷却样式不变，请禁用此项。"
L["Routes supported ElvUI action bar, unit frame, and nameplate cooldowns through MiniCE categories. Disable this if you want ElvUI to keep its native cooldown styling untouched."] = "通过 MiniCE 分类路由支持的 ElvUI 动作条、单位框架和姓名板冷却。如果你希望 ElvUI 保持其原生冷却样式不变，请禁用此项。"
L["CooldownManagerCentered also styles %s. This may add a small performance cost. Disable CMC timer fonts if you want MiniCE to remain the only owner of those viewer timers."] = "CooldownManagerCentered 也会为 %s 设置样式。这可能会增加少量性能开销。如果你希望 MiniCE 保持为这些查看器计时器的唯一所有者，请禁用 CMC 计时器字体。"

-- 链接
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接以在浏览器中打开 CurseForge 项目页面。"
L["Copy this link to open Raid Frame Auras on CurseForge."] = "复制此链接以在 CurseForge 上打开团队框架光环。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接以在 CurseForge 上查看 Anahkas 的其他项目。"

-- 帮助
L["Help & Support"] = "帮助与支持"
L["Project"] = "项目"
L["Useful Addons"] = "实用插件"
L["Support & Feedback"] = "支持与反馈"
L["MCE_HELP_INTRO"] = "快速项目链接以及几个值得一试的插件。"
L["HELP_SUPPORT_DESC"] = "建议和反馈始终欢迎。\n\n如果你发现错误或有功能想法，请随时在 CurseForge 上留言或发送私信。"
L["HELP_COMPANION_DESC"] = "与 MiniCE 搭配良好的精选插件。"
L["HELP_MINIAURAS_DESC"] = "自定义光环、群体控制、冷却和 PvP 显示套件。MiniCE 也可以为其冷却文字设置样式。"
L["Copy this link to open the MiniAuras CurseForge page in your browser."] = "复制此链接以在浏览器中打开 MiniAuras 的 CurseForge 页面。"
L["HELP_PVPTAB_DESC"] = "在 PvP 中使 TAB 仅 targeting 玩家。非常适合竞技场和战场。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "复制此链接以在 CurseForge 上打开 Smart PvP Tab Targeting。"
L["HELP_ARENADR_DESC"] = "在竞技场中直接在姓名板上追踪敌方递减。"
L["Copy this link to open ArenaDR Nameplates on CurseForge."] = "复制此链接以在 CurseForge 上打开 ArenaDR Nameplates。"

-- 快速切换仪表板
L["QUICK_TOGGLES_DESC"] = "在一个地方切换你的主要冷却分类。"

-- 危险区域 / 维护
L["DANGER_ZONE_DESC"] = "此操作无法撤销。你的配置文件将被完全重置，界面将重载。"
L["MAINTENANCE_DESC"] = "将此分类恢复为出厂默认值。其他分类不受影响。"

-- 分类描述
L["ACTIONBAR_DESC"] = "为动作条上的冷却设置样式。"
L["NAMEPLATE_DESC"] = "为敌方和友方姓名板上的冷却设置样式。"
L["UNITFRAME_DESC"] = "为目标、焦点和支持的单位框架上的光环冷却设置样式。"
L["BETTERBLIZZFRAMES_UNITFRAME_CONFLICT_WARNING"] = "BetterBlizzFrames 已激活，因此 MiniCE 的单位框架样式已被禁用以防止可能的冲突。专用的 BetterBlizzFrames 适配器即将推出。"
L["BETTERBLIZZPLATES_NAMEPLATE_CONFLICT_WARNING"] = "BetterBlizzPlates 已激活，因此 MiniCE 的姓名板样式已被禁用以防止可能的冲突。"
L["PLAYERAURA_DESC"] = "为暴雪玩家增益和减益冷却设置样式。"
L["COOLDOWNMANAGER_DESC"] = "为 CooldownManager 图标冷却设置样式。"
L["HEALERCC_DESC"] = "为友方和敌方 HealerCC 警报冷却设置样式。"
L["MINIAURAS_DESC"] = "为 MiniAuras 冷却图标设置样式。"
L["MYDRS_DESC"] = "为 MyDRs 递减图标冷却设置样式。MyDRs 保留其自身的递减状态标签（50% / 免疫）。"
L["SARENA_DESC"] = "为 sArena_Reloaded 冷却计时器设置样式。"
L["TELLMEWHEN_DESC"] = "为 TellMeWhen 冷却文字和滑动边缘设置样式。"
L["TELLMEWHEN_TIMER_OPTIONS_NOTICE"] = "计时器可见性、计时器文字、阴影方向和 GCD 显示仍由 TellMeWhen 控制。滑动边缘可见性和厚度在此处控制。"
L["TELLMEWHEN_EDGE_SCALE_DESC"] = "当 MiniCE 启用 TellMeWhen 滑动边缘时缩放该边缘。"
L["SHACKLED_DESC"] = "为 Shackled 的敌方控制追踪器图标冷却设置样式。Shackled 绘制自己的剩余时间文字；MiniCE 接管其字体、大小、颜色和滑动效果。"

-- 动态文字颜色
L["Dynamic Text Colors"] = "动态文字颜色"
L["Color by Remaining Time"] = "按剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态为倒计时文字着色。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余冷却持续时间更改文字颜色。启用时覆盖上方的静态颜色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "剩余时间阈值可以按活动的 MiniCE 分类允许或阻止。当暴雪暴露秘密值时使用 Midnight 安全的持续时间处理。"
L["Allow Threshold Colors"] = "允许阈值颜色"
L["Allows the global \"Color by Remaining Time\" thresholds to override this category's static text color."] = "允许全局“按剩余时间着色”阈值覆盖此分类的静态文字颜色。"
L["Behavior"] = "行为"
L["Expiring Soon"] = "即将到期"
L["Short Duration"] = "短持续时间"
L["Long Duration"] = "长持续时间"
L["Advanced Threshold Settings"] = "高级阈值设置"
L["Threshold Colors"] = "阈值颜色"
L["THRESHOLD_COLORS_DESC"] = "每个区间定义该剩余时间范围使用的截止值和颜色。"
L["Threshold (seconds)"] = "阈值（秒）"
L["Threshold Transition Offset"] = "阈值过渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移动每个下一个颜色区间的起点。负值会稍微提前切换。"
L["Beyond Thresholds Color"] = "超出阈值颜色"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "当剩余时间超过所有阈值时使用的颜色。"

-- 缩写
L["Abbreviate Above"] = "缩写阈值"
L["Abbreviate Above (seconds)"] = "缩写阈值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超过此阈值的冷却数字将被缩写（例如 5m 而非 300）。"
L["Show Tenths Below (seconds)"] = "显示小数阈值（秒）"
L["Cooldown numbers below this threshold will show one decimal place (e.g. 8.7). Set 0 to disable."] = "低于此阈值的冷却数字将显示一位小数（例如 8.7）。设为 0 以禁用。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷却数字何时切换为缩写格式。超过此阈值的计时器显示缩短值，如 5m 或 1h。"

-- 性能警告
L["PERF_WARNING_DESC"] = "此功能可能影响性能并导致帧率下降。仅在性能强劲的配置上使用。"

-- 字体选项
L["Game Default"] = "游戏默认"