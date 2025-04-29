local addonName, priviteTable = ...

local savedVariablesName = "SliceAndDanceDatabase"

local defaultSettingsExample = {
    width = 500,
    height = 500,
    name = "John",
}

local detailsFramework = DetailsFramework

local myNewAddonObject = detailsFramework:CreateNewAddOn(addonName, savedVariablesName, defaultSettingsExample)

_G.MyNewAddon = myNewAddonObject

function myNewAddonObject.OnLoad(self, profile)

end

function myNewAddonObject.OnInit(self, profile)

end