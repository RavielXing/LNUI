
local TABLE_NAME = "LFF_GLOBAL_STRINGS";
local TABLE_MINOR = 4; 

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

if ((LibFroznFunctions:GetTableVersion(TABLE_NAME) or 0) >= TABLE_MINOR) then
	return;
end

LFF_GLOBAL_STRINGS.zhCN = {
	["RENOWN_REWARD_MOUNT_NAME_FORMAT"] = "坐骑： %s",
	["TIPTAC_SUBZONE"] = "子区域",
	["TIPTAC_TIPTAC_DEVELOPER"] = "插件开发者 %s",
	["TIPTAC_TARGETED_BY"] = "目标"
}
