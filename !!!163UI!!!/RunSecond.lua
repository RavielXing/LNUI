U1EnableAddOn("!!!Libs") C_AddOns.LoadAddOn("!!!Libs")
GuildControlUIRankSettingsFrameRosterLabel = GuildControlUIRankSettingsFrameRosterLabel or CreateFrame("Frame")
local optionsFuncs, optionsLists;

function CtlSharedMediaOptions(type)
    optionsFuncs = optionsFuncs or {};
    optionsLists = optionsLists or {};
    local func = optionsFuncs[type]

    if not func then
        func = function()
            local LSM = LibStub and LibStub('LibSharedMedia-3.0', true);
            local list = optionsLists[type];
            if not list then list = {} optionsLists[type] = list; end
            table.wipe(list);

            if LSM then
                for _, v in ipairs(LSM:List(type)) do
                    table.insert(list, v)
                    table.insert(list, LSM:Fetch(type, v))
                end
            end

            return list;
        end

        optionsFuncs[type] = func;
    end

    return func;
end

hooksecurefunc("StaticPopup_EscapePressed", function()

    if LibStub("AceConfigDialog-3.0"):CloseAll() then
        GameMenuFrame:Show()
    end
end)
