local _, ns = ...

-- Translations specific to the Midsummer Fire Festival AddOn
if ns.locale == "zhCN" then
	ns.L[ "AddOn Description" ] = "%e帮助%s仲夏火焰节%e的成就和任务"
	ns.L[ "Midsummer Fire Festival" ] = "仲夏火焰节"
	ns.L[ "Thief's Reward" ] = "盗贼的奖励"

elseif ns.locale == "zhTW" then
	ns.L[ "AddOn Description" ] = "%eHelp for the %s仲夏火焰節%e achievements and quests"
	ns.L[ "Midsummer Fire Festival" ] = "仲夏火焰節"
	ns.L[ "Thief's Reward" ] = "盜賊的獎勵"

else
	ns.L[ "AddOn Description" ] = "%eHelp for the %sMidsummer Fire Festival%e achievements and quests"
end