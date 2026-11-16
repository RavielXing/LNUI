
local TABLE_NAME = "LFF_GLOBAL_STRINGS";
local TABLE_MINOR = 4;

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

if ((LibFroznFunctions:GetTableVersion(TABLE_NAME) or 0) >= TABLE_MINOR) then
	return;
end

LFF_GLOBAL_STRINGS.zhTW = {
	["RENOWN_REWARD_MOUNT_NAME_FORMAT"] = "坐騎： %s",
	["TIPTAC_SUBZONE"] = "子區域",
	["TIPTAC_TIPTAC_DEVELOPER"] = "插件開發者 %s",
	["TIPTAC_TARGETED_BY"] = "目標為"
}
