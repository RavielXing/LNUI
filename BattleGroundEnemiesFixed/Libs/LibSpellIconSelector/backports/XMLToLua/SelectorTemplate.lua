

local AddonName, Data = ...

Data.Templates = Data.Templates or {}
Data.Templates.SelectorTemplate = function(parent)
	local frame = CreateFrame("frame", nil, parent)
	Mixin(frame, Data.Mixins.BackportedSelectorMixin)
	frame.templateType = "BUTTON"
	
	frame.buttonTemplate = nil
	return frame
end
