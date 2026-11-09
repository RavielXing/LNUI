
local _, Core = ...


local SkinRoot = Core.SKIN_BASE

local SetSkinPoint = Core.SetSkinPoint


function Core.Skin_Text(Layer, Region, Button, Skin)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	local Default = SkinRoot[Layer]

	Default = Default[_mcfg.SubType] or Default

	local Skin_Wrap = (Skin.Wrap and true) or false

	Region:SetJustifyH(Skin.JustifyH or Default.JustifyH)
	Region:SetJustifyV(Skin.JustifyV or Default.JustifyV)
	Region:SetWordWrap(Skin_Wrap)
	Region:SetDrawLayer(Skin.DrawLayer or Default.DrawLayer)
	Region:SetSize(_mcfg:GetScaleSize(Skin.Width or Default.Width, Skin.Height or Default.Height))

	SetSkinPoint(Region, Button, Skin, nil, Button, Default)
end
