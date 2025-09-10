U1RegisterAddon("EventAlertMod", {
    title = LOCALE_zhCN and "技能触发图标" or "技能觸發圖標",
    defaultEnable = 0,
    load = "LOGIN", 
    tags = { TAG_COMBATINFO, TAG_GOOD },
    icon = [[Interface\AddOns\EventAlertMod\Images\eamico]],
    desc = LOCALE_zhCN and "图标式的技能特效报警，当要监控的技能满足条件时，在人物上方或下方显示对应的法术图标及时间。" or "圖標式的技能特效報警，當要監控的技能滿足條件時，在人物上方或下方顯示對應的法術圖標及時間。",
    pics = 2,

	{	--	开启设置界面
		type = 'button',
		text = '开启设置界面',
		tip = "快捷命令`/eam opt",
		callback = function(cfg, v, loading, info)
			return (SlashCmdList['EVENTALERTMOD'])'opt';
		end,
	},
	{	--	禁用鼠标提示
		text = '禁用鼠标提示',
		tip = '说明``选中此项，EAM的屏幕图标讲不会影响玩家的鼠标操作。',
		var = "EAM_DisableMouse",
		default = false,
		callback = function(cfg, v, loading, info)
			if EA_Main_Frame then
				for _, child in next, { EA_Main_Frame:GetChildren() } do
					child:EnableMouse(not v);
				end
				EA_Main_Frame:EnableMouse(not v);
			end
			if EA_Config then
				EA_Config.DisableTip = not not v;
			end
		end
	},
	{	--	是否显示死骑符文
		text = '是否显示死骑符文',
		visible = select(2, UnitClass("player")) == "DEATHKNIGHT",
		var = "DK_ShowRunes",
		default = false,
		callback = function(cfg, v, loading, info)
			EA_Config.DK_ShowRunes = v;
			if not v and not loading then
				for i = 1, 6 do
					CreateFrames_SpecialFrames_Hide(EA_SpecPower.Runes.frameindex[i]);
				end
			end
		end
	},
	{	--	技能冷却后保留图标
		text = '技能冷却后保留图标',
		tip = '说明``选中此项，则本职业-技能CD中的技能，触发冷却以后，当冷却完成仍然会留在屏幕上，而且是动画闪烁提示。',
		var = "SCD_RemoveWhenCooldown",
		default = false,
		callback = function(cfg, v, loading, info)
			EA_Config.SCD_RemoveWhenCooldown = not v;
		end
	},
	{	--	显示手工添加的法术ID
		text = "显示手工添加的法术ID",
		callback = function(cfg, v, loading, info)
		--EADef_Items[EA_CLASS_OTHER]
			local prefix, any, _, cls = { "Scd","Tar","","OTHER", },false, UnitClass("player");
			for _, p in next, prefix do
				local key = p:upper().."ITEMS";
				local def = EADef_Items[cls][key];
				if p == "OTHER" then
					p = "";
					cls = "OTHER";
					def = EADef_Items[EA_CLASS_OTHER];
				end
				local my = _G["EA_".. p .."Items"];
				for id, set in next,my and my[cls] or {  } do
					local sname = GetSpellInfo(id);
					if sname and set.enable and not def[id] then
						any = true;
						print(key, cls, id, sname);
					end
				end
			end
			if not any then
				print("没有手工添加的法术");
			end
		end
	},
	{	--	重置所有设置
		text = "重置所有设置",
		confirm = "|cffff0000设置将无法恢复！|r\n包括框体位置、自定义法术ID等！\n一般仅在大版本更新后用！\n确认重置并自动重载界面？",
		callback = function(cfg, v, loading, info)
			EA_Config,EA_Position,EA_Items,EA_AltItems,EA_TarItems,EA_ScdItems,EA_GrpItems,EA_Pos,EA_Deleted = nil;
			ReloadUI();
		end
	},

});
