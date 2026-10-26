local _, GF = ...

-- The view owns all geometry, font faces and skin primitives. The controller owns
-- application lifecycle; no native applicant read or action is performed here.
local View = {}
GF.FloatingApplicantView = View
local STYLE = GF.FLOATING_APPLICANT_STYLE
local function text(key, fallback) return (GF.L and GF.L[key]) or fallback end
local function rect(x, y, w, h) return { x=x, y=y, width=w, height=h } end
local function place(frame, parent, r)
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", parent, "TOPLEFT", r.x, -r.y)
	frame:SetSize(r.width, r.height)
end
function View:GetLayout(count, inviteWidth, declineWidth)
	local header = count > 1 and STYLE.groupHeaderHeight or 0
	local height = STYLE.topInset + STYLE.bottomInset + header + count * STYLE.memberHeight
		+ math.max(0, count - 1) * STYLE.memberGap + STYLE.footerGap + STYLE.footerHeight
	local inner = STYLE.width - STYLE.inset * 2
	local footerY = height - STYLE.bottomInset - STYLE.footerHeight
	local rejectX = STYLE.width - STYLE.inset - declineWidth
	local inviteX = rejectX - STYLE.actionGap - inviteWidth
	local layout = { width=STYLE.width, height=height, members={},
		header=rect(STYLE.inset+19,STYLE.topInset,inner-19,15),
		partyIcon=rect(STYLE.inset,STYLE.topInset,14,14),
		note=rect(STYLE.inset,footerY,math.max(1,inviteX-STYLE.inset-8),STYLE.footerHeight),
		status=rect(STYLE.inset,footerY,inner,STYLE.footerHeight),
		accept=rect(inviteX,footerY+1.5,inviteWidth,STYLE.actionSize),
		decline=rect(rejectX,footerY+1.5,declineWidth,STYLE.actionSize),
	}
	for i=1,count do
		layout.members[i] = rect(STYLE.inset,STYLE.topInset+header+(i-1)*(STYLE.memberHeight+STYLE.memberGap),inner,STYLE.memberHeight)
	end
	return layout
end
function View:GetMemberLayout()
	local inner = STYLE.width - STYLE.inset * 2
	local textX = STYLE.portraitSize + 10
	local portraitScale = STYLE.portraitSize / 48
	local iconInset = (STYLE.portraitSize - 36 * portraitScale) / 2
	local metricX = inner - STYLE.metricWidth
	return {
		-- Same 52x48 frame, 36x36 opening and (+5,+3) optical offset as the
		-- warband card; keep all native ornament inside the member row.
		icon=rect(iconInset+5*portraitScale,iconInset-3*portraitScale,36*portraitScale,36*portraitScale),
		iconBorder=rect((STYLE.portraitSize-52*portraitScale)/2,0,52*portraitScale,STYLE.portraitSize),
		role=rect(STYLE.portraitSize-13,STYLE.portraitSize-17,17,17),
		title=rect(textX,2.5,metricX-textX-10,21),
		detail=rect(textX,25.5,metricX-textX-10,17),
		score=rect(metricX,4,STYLE.metricWidth,18), ilvl=rect(metricX,22,STYLE.metricWidth,18),
		divider=rect(0,STYLE.memberHeight+STYLE.memberGap/2-2,inner,4),
	}
end
function View:GetFontPath()
	local locale = type(GetLocale) == "function" and GetLocale() or "enUS"
	return STYLE.fontPaths[locale] or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end
local function font(parent, size, justify)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	-- This approved skin uses the native tooltip sans face. Do not register it
	-- with TypographyService: user-selected calligraphy/scale would change layout.
	fs:SetFont(View:GetFontPath(), size, "")
	fs:SetJustifyH(justify or "LEFT")
	fs:SetJustifyV("MIDDLE")
	fs:SetWordWrap(false)
	fs:SetShadowColor(0,0,0,0.45)
	fs:SetShadowOffset(0,-0.5)
	return fs
end
-- Inputs are UIParent units; outputs are in the scaled bubble's coordinates.
-- The anchor is permanent: no visible-tooltip geometry participates in layout.
function View:GetStackPlacement(layout, centerX, launcherBottom, screenWidth, screenHeight, scale)
	local inset = STYLE.screenInset
	local firstHeight = self:GetLayout(1, 0, 0).height * scale
	local width = STYLE.width * scale
	local x = layout.x and layout.x * screenWidth or centerX - width / 2
	local top = layout.y and layout.y * screenHeight
		or launcherBottom - (STYLE.launcherGap + STYLE.tooltipLaneHeight) * scale
	x = math.max(inset, math.min(x, screenWidth - width - inset))
	top = math.max(firstHeight + inset, math.min(top, screenHeight - inset))
	local up = layout.growth == "UP"
	local anchorY = up and top - firstHeight or top
	local available = up and screenHeight - inset - anchorY or anchorY - inset
	return x / scale, anchorY / scale, math.max(firstHeight, available) / scale, up
end
local function skin(card)
	-- Exact settings-section chrome, including its native cut corners. Apply
	-- transparency uniformly so the nine slices have no opaque inner strips.
	GF.GFUI.ApplyControlCardChrome(card, {
		state="normal", displayMargin=GF.CONTROL_FRAME_DISPLAY_MARGIN, alpha=0.88,
	})
end

local function colorText(color, value)
	if color and color.WrapTextInColorCode then return color:WrapTextInColorCode(value) end
	if color then
		return string.format("|cff%02x%02x%02x%s|r",
			math.floor((color.r or 1) * 255 + 0.5),
			math.floor((color.g or 1) * 255 + 0.5),
			math.floor((color.b or 1) * 255 + 0.5), value)
	end
	return value
end

function View:GetScoreText(member)
	-- Use the exact applicant data/rules: PvP/general ratings already carry the
	-- builder's rarity color; Mythic+ uses the same native overall-score palette
	-- as ApplicantMemberBlock, never the search-result threshold bands.
	if member.ratingKind == "level" then
		return tostring(member.ratingValue or "-")
	end
	local score, color = member.ratingValue, member.ratingColor
	if member.ratingKind == "mplus" then
		score = member.ratingDetail and member.ratingDetail.overall
		if score and score > 0 and C_ChallengeMode
			and C_ChallengeMode.GetDungeonScoreRarityColor then
			color = C_ChallengeMode.GetDungeonScoreRarityColor(score)
		end
	end
	if score == nil or (member.ratingKind == "mplus" and score <= 0) then
		return text("FLOAT_APPLICANT_NO_SCORE", "暂无分数")
	end
	local value = tostring(score)
	local blacklisted = member.isBlacklisted or member.blacklistEntry ~= nil
	if not blacklisted or (member.ratingKind == "mplus" and member.grayed) then
		return colorText(color, text("FLOAT_APPLICANT_SCORE", "评分 %s"):format(value))
	end
	return text("FLOAT_APPLICANT_SCORE", "评分 %s"):format(value)
end


local function makeMember(card)
	local row=CreateFrame("Button",nil,card)
	row.card=card
	row.icon=row:CreateTexture(nil,"ARTWORK")
	row.icon:SetTexCoord(0.07,0.93,0.07,0.93)
	row.iconMask=row:CreateMaskTexture()
	row.iconMask:SetTexture(STYLE.portraitMask,"CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
	row.iconMask:SetAllPoints(row.icon)
	row.icon:AddMaskTexture(row.iconMask)
	row.iconBorder=row:CreateTexture(nil,"OVERLAY")
	local nativeBorder=GF.GFUI.TrySetAtlas(row.iconBorder,STYLE.portraitAtlas,false)
	if not nativeBorder then row.iconBorder:SetTexture("Interface\\Common\\WhiteIconFrame") end
	row.iconBorder:SetDesaturated(false)
	row.iconBorder:SetBlendMode("BLEND")
	row.iconBorder:SetVertexColor(1,1,1,1)
	row.role=row:CreateTexture(nil,"OVERLAY",nil,2)
	row.title=font(row,STYLE.fontSize)
	row.detail=font(row,STYLE.detailFontSize)
	row.detail:SetTextColor(206/255,199/255,181/255)
	row.score=font(row,STYLE.detailFontSize,"RIGHT")
	row.ilvl=font(row,STYLE.detailFontSize,"RIGHT")
	row.ilvl:SetTextColor(227/255,220/255,203/255)
	row.divider=row:CreateTexture(nil,"ARTWORK")
	GF.GFUI.TrySetAtlas(row.divider,STYLE.dividerAtlas,false)
	row.divider:SetAlpha(0.2)
	for key,r in pairs(View:GetMemberLayout()) do place(row[key],row,r) end
	if not nativeBorder then place(row.iconBorder,row,View:GetMemberLayout().icon) end
	row:SetScript("OnEnter",card.handlers.onEnter)
	row:SetScript("OnLeave",card.handlers.onLeave)
	row:SetScript("OnHide",card.handlers.onLeave)
	return row
end
local function refreshAction(button)
	local enabled=button:IsEnabled()
	local state=not enabled and "disabled" or button.pressed and "pressed"
		or button.hovered and "hover" or "normal"
	local visual=GF.COMMON_BUTTON_VISUALS[state]
	local primary=button.action=="invite"
	-- Use the existing dark cut-corner control texture. Invitation keeps a
	-- gold outline; decline is quiet until hovered. Text stays inside the hitbox.
	GF.GFUI.ApplyCompactControlChrome(button,
		enabled and (primary or button.hovered) and "highlighted" or "normal", {
			displayMargin=6,
			color=visual.textureColor,
			centerColor=state=="pressed" and {0.7,0.7,0.7,1} or {1,1,1,0.94},
		})
	local c=state=="normal" and not primary and {0.75,0.72,0.64,1} or visual.textColor
	button.bubbleLabel:SetTextColor(c[1],c[2],c[3],c[4])
	c=visual.iconColor
	button.icon:SetVertexColor(c[1],c[2],c[3],c[4])
	local offset=visual.textOffset
	local padding=GF.COMMON_BUTTON_STYLE.textPadding
	local labelX=padding+STYLE.actionIconSize+STYLE.actionTextGap
	place(button.icon,button,rect(padding+offset[1],
		(STYLE.actionSize-STYLE.actionIconSize)/2-offset[2],STYLE.actionIconSize,STYLE.actionIconSize))
	place(button.bubbleLabel,button,rect(labelX+offset[1],-offset[2],
		math.max(1,(button.bubbleWidth or STYLE.actionSize)-labelX-padding),STYLE.actionSize))
	button:SetAlpha(enabled and 1 or 0.6)
end
local function actionTooltip(button)
	if button.card.exiting then return end
	local state=button.card.actionState
	if not state then return end
	local reason=button.action=="invite" and state.inviteBlockReason or state.declineBlockReason
	if reason and GF.GFUI.ShowApplicantBlockTooltip then GF.GFUI.ShowApplicantBlockTooltip(button,reason)
	else
		GF.GFUI.BeginGameTooltipAbove(button)
		GF.GFUI.SetTooltipText(button.action=="invite" and state.inviteTooltip or state.declineTooltip)
		GF.GFUI.ShowGameTooltip()
	end
end
local function makeAction(card, action, iconAtlas)
	local holder=CreateFrame("Frame",nil,card)
	local button=CreateFrame("Button",nil,holder)
	button:SetAllPoints(holder)
	button:SetMotionScriptsWhileDisabled(true)
	button.card,button.action=card,action
	button.icon=button:CreateTexture(nil,"OVERLAY")
	GF.GFUI.TrySetAtlas(button.icon,iconAtlas,false)
	button.icon:SetVertexColor(1,1,1,1)
	place(button.icon,button,rect(GF.COMMON_BUTTON_STYLE.textPadding,
		(STYLE.actionSize-STYLE.actionIconSize)/2,STYLE.actionIconSize,STYLE.actionIconSize))
	button.bubbleLabel=font(button,STYLE.detailFontSize)
	button.bubbleLabel:SetTextColor(225/255,196/255,119/255)
	button:SetScript("OnEnter",function(self) self.hovered=true;refreshAction(self);actionTooltip(self) end)
	button:SetScript("OnLeave",function(self) self.hovered=nil;self.pressed=nil;refreshAction(self);card.handlers.onLeave(self) end)
	button:SetScript("OnMouseDown",function(self,key) if key=="LeftButton" then self.pressed=true;refreshAction(self) end end)
	button:SetScript("OnMouseUp",function(self) self.pressed=nil;refreshAction(self) end)
	button:SetScript("OnEnable",refreshAction)
	button:SetScript("OnDisable",function(self) self.pressed=nil;refreshAction(self) end)
	button:SetScript("OnHide",function(self) self.hovered=nil;self.pressed=nil;refreshAction(self);card.handlers.onLeave(self) end)
	button:SetScript("OnClick",function(self) card.handlers.onAction(card,action) end)
	refreshAction(button)
	return holder,button
end
function View:CreateCard(parent, handlers)
	local card=CreateFrame("Frame",nil,parent)
	card.handlers,card.members=handlers,{}
	card.header=font(card,11)
	card.header:SetTextColor(225/255,196/255,119/255)
	card.partyIcon=card:CreateTexture(nil,"ARTWORK")
	GF.GFUI.TrySetAtlas(card.partyIcon,GF.TEAMUP_INLINE_ATLASES.group,false)
	card.note=font(card,STYLE.detailFontSize)
	card.note:SetTextColor(216/255,206/255,180/255)
	card.status=font(card,STYLE.detailFontSize,"RIGHT")
	card.acceptHolder,card.accept=makeAction(card,"invite",GF.APPLICANT_INVITE_ICON_ATLAS)
	card.declineHolder,card.decline=makeAction(card,"decline",GF.APPLICANT_DECLINE_ICON_ATLAS)
	return card
end
function View:BindCard(card,data,state)
	card.data,card.applicantID,card.actionState=data,data.applicantID,state
	local members=data.members or {};local count=#members
	card.header:SetShown(count>1);card.partyIcon:SetShown(count>1)
	card.header:SetText(text("FLOAT_APPLICANT_GROUP","%d 人同行"):format(count))
	local comment=data.comment or (members[1] and members[1].comment) or ""
	card.note:SetText(comment~="" and ("|cff8e8776"..text("FLOAT_APPLICANT_NOTE","留言").."|r "..comment) or "")
	card.accept.bubbleLabel:SetText(count>1 and text("FLOAT_APPLICANT_INVITE_GROUP","整组邀请") or text("APPLICANT_INVITE","邀请"))
	card.decline.bubbleLabel:SetText(text("APPLICANT_DECLINE","拒绝"))
	local padding=GF.COMMON_BUTTON_STYLE.textPadding
	local labelX=padding+STYLE.actionIconSize+STYLE.actionTextGap
	-- Labels already have a constrained width from creation or pool reuse.
	-- Measure the full text, with rounding room, rather than its ellipsized span.
	local inviteWidth=labelX+math.ceil(card.accept.bubbleLabel:GetUnboundedStringWidth())+1+padding
	local declineWidth=labelX+math.ceil(card.decline.bubbleLabel:GetUnboundedStringWidth())+1+padding
	card.accept.bubbleWidth,card.decline.bubbleWidth=inviteWidth,declineWidth
	local layout=self:GetLayout(count,inviteWidth,declineWidth)
	card.height,card.layout=layout.height,layout
	card:SetSize(layout.width,layout.height);skin(card)
	for _,key in ipairs({"header","partyIcon","note","status"}) do place(card[key],card,layout[key]) end
	place(card.acceptHolder,card,layout.accept);place(card.declineHolder,card,layout.decline)
	place(card.accept.bubbleLabel,card.accept,rect(labelX,0,inviteWidth-labelX-padding,STYLE.actionSize))
	place(card.decline.bubbleLabel,card.decline,rect(labelX,0,declineWidth-labelX-padding,STYLE.actionSize))
	for i,member in ipairs(members) do
		local row=card.members[i]
		if not row then row=makeMember(card);card.members[i]=row end
		row.applicantID,row.memberIdx=data.applicantID,member.memberIdx or i
		row._layoutMemberData=member;place(row,card,layout.members[i])
		local icon=GF.GFUI.ResolveSpecializationIcon(member)
		if type(icon)=="table" and icon.atlas then GF.GFUI.TrySetAtlas(row.icon,icon.atlas,false)
		else row.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark");row.icon:SetTexCoord(0.07,0.93,0.07,0.93) end
		local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[member.class]
		row.title:SetText(member.displayName or member.name or "-")
		row.title:SetTextColor(c and c.r or 1,c and c.g or 1,c and c.b or 1)
		row.detail:SetText((member.localizedClass or "")..((member.specName and member.specName~="") and (" · "..member.specName) or ""))
		row.score:SetText(self:GetScoreText(member))
		row.ilvl:SetText(text("FLOAT_APPLICANT_ILVL","装等 %s"):format(member.ilvl and member.ilvl>0 and member.ilvl or "-"))
		local role=member.role1
		local atlas=GF.ROLE_ICON_ATLAS and GF.ROLE_ICON_ATLAS[role]
		if not atlas and type(GetIconForRole)=="function" and role then atlas=GetIconForRole(role,false) end
		row.role:SetShown(atlas~=nil);if atlas then GF.GFUI.TrySetAtlas(row.role,atlas,false) end
		row.divider:SetShown(i<count);row:EnableMouse(not card.exiting);row:Show()
	end
	for i=count+1,#card.members do card.members[i]:Hide();card.members[i]._layoutMemberData=nil end
	local invited,joined=data.status=="invited",data.status=="inviteaccepted"
	card.acceptHolder:SetShown(state and state.showInvite and not invited and not joined and not card.exiting)
	card.declineHolder:SetShown(state and state.showDecline and not invited and not joined and not card.exiting)
	card.accept:SetEnabled(state and state.inviteEnabled and not card.exiting)
	card.decline:SetEnabled(state and state.declineEnabled and not card.exiting)
	refreshAction(card.accept);refreshAction(card.decline)
	local label=invited and text("FLOAT_APPLICANT_INVITED","已邀请") or joined and text("FLOAT_APPLICANT_JOINED","已入队")
		or (state and state.loading and text("FLOAT_APPLICANT_PENDING","处理中…")) or (state and state.statusText)
	card.status:SetText(label or "")
	card.status:SetTextColor(joined and 0.3 or 0.85,joined and 0.88 or 0.71,joined and 0.45 or 0.36)
end
