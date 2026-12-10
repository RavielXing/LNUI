local _,rematch = ...
local C = rematch.constants
local settings = rematch.settings
local setView, populateList, handleSelect, setupSelect, getDataHeight, updateListSpeed
local disableSearch = false
local selectFrames = {}
local allLists = {}
RematchAutoScrollBoxMixin = {}

function RematchAutoScrollBoxMixin:Setup(definition)
    assert(type(definition)=="table","Invalid AutoScrollBox definition table")
    assert(type(definition.allData)=="table","Missing allData for AutoScrollBox")
    assert(type(definition.normalTemplate)=="string" and type(definition.normalFill)=="function","Invalid AutoScrollBox normal template")
    assert(type(definition.normalHeight)=="number" and definition.normalHeight>0,"Invalid AutoScrollBox normal height")

    if self.isSetup then
        return
    end

    Mixin(self,definition)
    self.displayData = {}

    if self.allButton then
        self.allButton:SetScript("OnClick",function()
            self:ToggleAllHeaders()
            PlaySound(C.SOUND_HEADER_CLICK)
        end)
    end

    if self.searchBox then
        self.searchMask = ""
        self.searchBox:SetScript("OnTextChanged",function(editBox)
            local text = editBox:GetText()
            local newMask

            if text and text:match(rematch.constants.PET_ID_PATTERN) then
                newMask = text
            else
                newMask = rematch.utils:DesensitizeText(text)
            end

            if newMask~=self.searchMask then
                self.searchMask = newMask
                self:Update()
            end
        end)
    end

    if type(definition.selects)=="table" then
        for name,selectDefinition in pairs(definition.selects) do
            self:SetupSelect(name,selectDefinition)
        end
    end

    if type(definition.onUpdate)=="function" then
        self.ScrollBox:RegisterCallback("OnUpdate",function(...) definition.onUpdate(self,...) end)
    end

    if type(definition.onScroll)=="function" then
        self.ScrollBox:RegisterCallback("OnScroll",function(...) definition.onScroll(self,...) end)
    end

    self.ScrollBox:RegisterCallback("OnScroll",function(...)
        local _,percent,_,extent = ...

        if extent==0 then
            self.ScrollToTopButton:SetToDisable()
            self.ScrollToBottomButton:SetToDisable()
        elseif percent<0.00000001 then
            self.ScrollToTopButton:SetToDisable()
            self.ScrollToBottomButton:SetToEnable()
        elseif percent>0.99999999 then
            self.ScrollToTopButton:SetToEnable()
            self.ScrollToBottomButton:SetToDisable()
        else
            self.ScrollToTopButton:SetToEnable()
            self.ScrollToBottomButton:SetToEnable()
        end
    end)

    self.ScrollBox:RegisterCallback("OnUpdate",function(...)
        updateListSpeed(self)
    end)

    setView(self)
    self.ScrollBox:SetPanExtent(self.isCompact and self.compactHeight or self.normalHeight)
    allLists[self] = true
    updateListSpeed(self)
    self.isSetup = true
end

function RematchAutoScrollBoxMixin:Update()
    self.CaptureButton:ClearAllPoints()
    self.CaptureButton:Hide()
    populateList(self)
    self.dataProvider = CreateDataProvider()

    for _,data in ipairs(self.displayData) do
        self.dataProvider:Insert(data)
    end

    self.ScrollBox:SetDataProvider(self.dataProvider,ScrollBoxConstants.RetainScrollPosition)

    if self.allButton and self.expandedHeaders then
        self.allButton:SetEnabled(not self:IsSearching() and not self:IsHeadersLocked())
        self.allButton:SetExpanded(self:IsAnyExpanded())
    end

    if self.searchBox then
        self.searchBox:SetEnabled(not self:IsHeadersLocked())
    end

    if not self:IsScrollable() then
        local lastListButton = self:GetLastListButton()

        if lastListButton then
            self.CaptureButton:SetPoint("TOPLEFT",lastListButton,"BOTTOMLEFT")
        else
            self.CaptureButton:SetPoint("TOPLEFT",self,"TOPLEFT",5,-4)
        end

        self.CaptureButton:SetPoint("BOTTOMRIGHT",self,"BOTTOMRIGHT",-29,4)
        self.CaptureButton:Show()
    end
end

function RematchAutoScrollBoxMixin:SetSpeed(speed)

    if speed==C.MOUSE_SPEED_SLOW or speed==C.MOUSE_SPEED_NORMAL or speed==C.MOUSE_SPEED_MEDIUM or speed==C.MOUSE_SPEED_FAST then
        settings.MousewheelSpeed = speed
    else
        settings.MousewheelSpeed = C.MOUSE_SPEED_NORMAL
    end

    for list in pairs(allLists) do
        updateListSpeed(list)
    end
end

function RematchAutoScrollBoxMixin:IsScrollable()
    return self.ScrollBar:HasScrollableExtent()
end

function RematchAutoScrollBoxMixin:GetLastListButton()
    local frames = self.ScrollBox:GetFrames()

    for i=#frames,1,-1 do
        if frames[i]:IsVisible() then
            return frames[i]
        end
    end
end

function RematchAutoScrollBoxMixin:Refresh()

    for _,frame in ipairs(self.ScrollBox:GetFrames()) do
        local data = frame.data

        if not frame:IsVisible() or not data then
        elseif self.headerCriteria and self.headerCriteria(self,data) then
            self.headerFill(frame,data)
            handleSelect(self,frame)
        elseif self.placeholderCriteria and self.placeholderCriteria(self,data) then
            self.placeholderFill(frame,data)
            handleSelect(self,frame)
        elseif self.isCompact then
            self.compactFill(frame,data)
            handleSelect(self,frame)
        else
            self.normalFill(frame,data)
            handleSelect(self,frame)
        end
    end

    if self.allButton and self.expandedHeaders then
        self.allButton:SetEnabled(not self:IsSearching() and not self:IsHeadersLocked())
    end

    if self.searchBox then
        self.searchBox:SetEnabled(not self:IsHeadersLocked())
    end
end

function RematchAutoScrollBoxMixin:LockHeaders()
    self.headersLocked = true
    self:Refresh()
end

function RematchAutoScrollBoxMixin:UnlockHeaders()
    self.headersLocked = false
    self:Refresh()
end

function RematchAutoScrollBoxMixin:IsHeadersLocked()
    return self.headersLocked
end

function RematchAutoScrollBoxMixin:SetCompactMode(isCompact)
    local newCompact = isCompact and true or false

    if self:GetCompactMode()~=newCompact then
        self.isCompact = newCompact
        setView(self)
        self.ScrollBox:SetPanExtent(self.isCompact and self.compactHeight or self.normalHeight)
    end
end

function RematchAutoScrollBoxMixin:GetCompactMode()
    return self.isCompact and true or false
end

function RematchAutoScrollBoxMixin:ExpandHeader(data,collapseOthers)

    if not self:IsHeadersLocked() and self.expandedHeaders and self.headerCriteria(self,data) then
        self.searchMask = ""
        self.searchBox:SetText("")

        if collapseOthers then
            wipe(self.expandedHeaders)
        end

        self.expandedHeaders[data] = true
        self:Update()

        if self.expandedHeaders[data] then
            self:ScrollDataToTop(data)
        end
    end
end

function RematchAutoScrollBoxMixin:ToggleHeader(data)

    if self.expandedHeaders and not self:IsSearching() and not self:IsHeadersLocked() and self.headerCriteria(self,data) then
        self.expandedHeaders[data] = not self.expandedHeaders[data] or nil
        self:Update()

        if self.expandedHeaders[data] then
            self:ScrollHeaderIntoView(data)
        end
    end
end

function RematchAutoScrollBoxMixin:ToggleAllHeaders()

    if self.expandedHeaders and not self:IsSearching() and not self:IsHeadersLocked() then
        if self:IsAnyExpanded() then
            wipe(self.expandedHeaders)
        else
            for _,data in ipairs(self.allData) do
                if self.headerCriteria(self,data) then
                    self.expandedHeaders[data] = true
                end
            end
        end

        self:Update()
    end
end

function RematchAutoScrollBoxMixin:CollapseAllHeaders(noUpdate)

    if self.expandedHeaders and next(self.expandedHeaders) then
        wipe(self.expandedHeaders)

        if not noRefresh then
            self:Update()
        end
    end
end

function RematchAutoScrollBoxMixin:CollapseAllButData(data)

    if self.expandedHeaders then
        local expandedCount = 0
        local expandedData

        if rematch.utils:GetSize(self.expandedHeaders)==1 then
            for _,atData in ipairs(self.displayData) do
                if atData==data then
                    return
                end
            end
        end

        wipe(self.expandedHeaders)
        local atHeader

        for _,atData in ipairs(self.allData) do
            if self.headerCriteria(self,atData) then
                atHeader = atData
            end

            if atData==data then
                break
            end
        end

        if atHeader then
            self.expandedHeaders[atHeader] = true
        end
    end

    self:Update()
    self:ScrollDataIntoView(data)
end

function RematchAutoScrollBoxMixin:IsHeaderExpanded(data)
    return self.expandedHeaders and self.expandedHeaders[data] or false
end

function RematchAutoScrollBoxMixin:IsAnyExpanded()
    return next(self.expandedHeaders) and true or false
end

function RematchAutoScrollBoxMixin:IsSearching()
    return self.searchMask and self.searchHit and self.searchMask~="" and not disableSearch
end

function RematchAutoScrollBoxMixin:Select(name,data,noRefresh)
    local selectFrame = selectFrames[self] and selectFrames[self][name]

    if selectFrame and selectFrame.data~=data then
        selectFrame.data = data

        if not noRefresh then
            self:Refresh()
        end
    end
end

function RematchAutoScrollBoxMixin:GetSelected(name)
    local selectFrame = selectFrames[self] and selectFrames[self][name]

    if selectFrame then
        return selectFrame.data
    end
end

function RematchAutoScrollBoxMixin:SetupSelect(name,def)
    assert(type(name)=="string" and type(def)=="table","Invalid AutoScrollBox SetupSelect")

    if not selectFrames[self] then
        selectFrames[self] = {}
    end

    if name and not selectFrames[self][name] then
        selectFrames[self][name] = CreateFrame("Frame",nil,self,def.tint and "RematchAutoScrollBoxTintTemplate" or "RematchAutoScrollBoxSelectTemplate")
    end

    local selectFrame = selectFrames[self][name]

    if def.tint then
        selectFrame.Texture:SetColorTexture(def.color[1] or 1,def.color[2] or 1,def.color[3] or 1,def.color[4] or 1)
    elseif type(def.color)=="table" then
        for _,texture in ipairs(selectFrame.Textures) do
            texture:SetVertexColor(def.color[1] or 1,def.color[2] or 1,def.color[3] or 1,def.color[4] or 1)
        end
    end

    selectFrame.parentKey = def.parentKey

    if not def.tint then
        if type(def.padding)=="number" then
            selectFrame.TopLeft:SetPoint("TOPLEFT",def.padding,-def.padding)
            selectFrame.TopRight:SetPoint("TOPRIGHT",-def.padding,-def.padding)
            selectFrame.BottomLeft:SetPoint("BOTTOMLEFT",def.padding,def.padding)
            selectFrame.BottomRight:SetPoint("BOTTOMRIGHT",-def.padding,def.padding)
        end

        if type(def.padding)=="table" then
            selectFrame.TopLeft:SetPoint("TOPLEFT",def.padding[1] or 0,-def.padding[3] or 0)
            selectFrame.TopRight:SetPoint("TOPRIGHT",-def.padding[2] or 0,-def.padding[3] or 0)
            selectFrame.BottomLeft:SetPoint("BOTTOMLEFT",def.padding[1] or 0,def.padding[4] or 0)
            selectFrame.BottomRight:SetPoint("BOTTOMRIGHT",-def.padding[2] or 0,def.padding[4] or 0)
        end

        if type(def.drawLayer)=="string" then
            for _,texture in ipairs(selectFrame.Textures) do
                texture:SetDrawLayer(def.drawLayer,def.textureSubLevel)
            end
        end

        if type(def.alphaMode)=="string" then
            for _,texture in ipairs(selectFrame.Textures) do
                texture:SetBlendMode(def.alphaMode)
            end
        end
    end
end

function RematchAutoScrollBoxMixin:ScrollToTop()
    self.ScrollBox:ScrollToOffset(0,floor(self:GetHeight()+0.5))
end

function RematchAutoScrollBoxMixin:ScrollDataToTop(data)
    local height = 0

    for index,atData in ipairs(self.displayData) do
        if atData==data then
            self.ScrollBox:ScrollToOffset(height,floor(self:GetHeight()+0.5))

            return
        end

        height = height + getDataHeight(self,atData)
    end
end

function RematchAutoScrollBoxMixin:ScrollHeaderIntoView(data)

    if not data or not self.headerCriteria or not self.headerCriteria(self,data) then
        return
    end

    local height = 0
    local frameHeight = floor(self:GetHeight() + 0.5)
    local topOffset = floor(self.ScrollBox:GetDerivedScrollOffset() + 0.5)
    local bottomOffset = topOffset + frameHeight
    local headerOffset
    local contentHeight

    for index,atData in ipairs(self.displayData) do
        if headerOffset and contentHeight then
            break
        elseif atData==data then
            headerOffset = height
        elseif headerOffset and self.headerCriteria(self,atData) then
            contentHeight = height - headerOffset
        end

        height = height + getDataHeight(self,atData)
    end

    if not headerOffset then
        return
    end

    if not contentHeight then
        contentHeight = height - headerOffset
    end

    if headerOffset >= topOffset and headerOffset+contentHeight <= bottomOffset then
        return
    end

    contentHeight = contentHeight + self.headerHeight/2

    if contentHeight >= frameHeight then
        self.ScrollBox:ScrollToOffset(headerOffset,frameHeight)
    else
        local difference = headerOffset+contentHeight - bottomOffset + 8

        if difference ~= 0 then
            self.ScrollBox:ScrollToOffset(topOffset+difference,frameHeight)
        end
    end
end

function RematchAutoScrollBoxMixin:ScrollDataIntoView(data)

    if self.headerCriteria and self.headerCriteria(self,data) then
        self:ScrollHeaderIntoView(data)

        return
    end

    local found = false
    local headerID

    for _,atData in ipairs(self.allData) do
        if self.headerCriteria and self.headerCriteria(self,atData) then
            headerID = atData
        elseif data==atData then
            found = true
            break
        end
    end

    if not found then
        return
    end

    if headerID and not self.expandedHeaders[headerID] then
        self:ToggleHeader(headerID)
    end

    if self:IsDataVisible(data) then
        return
    end

    local height = 0

    for index,atData in ipairs(self.displayData) do
        if atData==data then
            local frameHeight = floor(self:GetHeight()+0.5)
            self.ScrollBox:ScrollToOffset(height-frameHeight/2+getDataHeight(self,data),frameHeight)

            return
        end

        height = height + getDataHeight(self,atData)
    end
end

function RematchAutoScrollBoxMixin:BlingData(data)

    if not self:IsDataVisible(data) then
        self:ScrollDataIntoView(data)
    end

    for _,frame in pairs(self.ScrollBox:GetFrames()) do
        if frame.data==data and frame:IsVisible() then
            self.Bling:ClearAllPoints()
            self.Bling:SetParent(frame)
            local anchorTo = frame.Back

            if not anchorTo or not anchorTo:IsVisible() then
                anchorTo = frame
            end

            self.Bling:SetPoint("TOPLEFT",anchorTo,"TOPLEFT",1,-1)
            self.Bling:SetPoint("BOTTOMRIGHT",anchorTo,"BOTTOMRIGHT",-1,1)
            self.Bling:Show()

            return
        end
    end
end

function RematchAutoScrollBoxMixin:IsDataVisible(data)

    for _,frame in pairs(self.ScrollBox:GetFrames()) do
        if frame.data==data and frame:IsVisible() then
            return true
        end
    end

    return false
end

function RematchAutoScrollBoxMixin:IsDataInView(data)
    local height = 0
    local frameHeight = floor(self:GetHeight() + 0.5)
    local topOffset = floor(self.ScrollBox:GetDerivedScrollOffset() + 0.5)
    local bottomOffset = topOffset + frameHeight

    for index,atData in ipairs(self.displayData) do
        if atData==data then
            break
        end

        height = height + getDataHeight(self,atData)
    end

    if height >= topOffset and (height + getDataHeight(self,data)) <= bottomOffset then
        return true, height, topOffset
    else
        return false, height, topOffset
    end
end

function RematchAutoScrollBoxMixin:GetDataFrame(data)

    for _,frame in pairs(self.ScrollBox:GetFrames()) do
        if frame.data==data and frame:IsVisible() then
            return frame
        end
    end
end

RematchAutoScrollBoxScrollToEndMixin = {}

function RematchAutoScrollBoxScrollToEndMixin:OnMouseDown()

    if not self.isDisabled then
        self.Texture:SetTexCoord(0,1,0.5,1)
        self.Highlight:SetTexCoord(0,1,0.5,1)
    end
end

function RematchAutoScrollBoxScrollToEndMixin:OnMouseUp()

    if not self.isDisabled then
        self.Texture:SetTexCoord(0,1,0,0.5)
        self.Highlight:SetTexCoord(0,1,0,0.5)
    end
end

function RematchAutoScrollBoxScrollToEndMixin:OnClick(button)
    local scrollBox = self:GetParent().ScrollBox
    scrollBox[self.scrollMethod](scrollBox)
    PlaySound(SOUNDKIT.IG_CHAT_BOTTOM)
end

function RematchAutoScrollBoxScrollToEndMixin:SetToEnable()

    if self.isDisabled then
        self.isDisabled = false
        self:GetScript("OnMouseUp")(self)
        self:SetAlpha(1)
        self:GetParent().ScrollBar[self.stepButton]:SetAlpha(1)
        self.Highlight:SetAlpha(0.3)
    end
end

function RematchAutoScrollBoxScrollToEndMixin:SetToDisable()

    if not self.isDisabled then
        self:GetScript("OnMouseUp")(self)
        self:SetAlpha(0.5)
        self:GetParent().ScrollBar[self.stepButton]:SetAlpha(0.5)
        self.Highlight:SetAlpha(0)
        self.isDisabled = true
    end
end

function populateList(self)
    wipe(self.displayData)
    local skip = false
    local hasHeaders = self.expandedHeaders and self.headerTemplate and self.headerCriteria and true or false
    local hasSearch = self.searchHit and self:IsSearching()

    if hasHeaders and hasSearch then
        wipe(self.expandedHeaders)
    end

    for index,data in ipairs(self.allData) do
        local add = false

        if not hasHeaders and not hasSearch then
            add = true
        elseif not hasHeaders and hasSearch then
            add = self.searchHit(self,self.searchMask,data) and true or false
        elseif hasHeaders and not hasSearch then
            if self.headerCriteria(self,data) then
                add = true
                skip = not self.expandedHeaders[data]
            elseif not skip then
                add = true
            end
        elseif hasHeaders and hasSearch then
            if self.headerCriteria(self,data) then
                add = true

                if index>1 then
                    local lastData = self.displayData[#self.displayData]

                    if self.headerCriteria(self,lastData) and not self.searchHit(self,self.searchMask,lastData) then
                        tremove(self.displayData,#self.displayData)
                    end
                end

                skip = not self.searchHit(self,self.searchMask,data)
            elseif not skip then
                add = true
            elseif self.searchHit(self,self.searchMask,data) then
                add = true
            end
        end

        if add then
            tinsert(self.displayData,data)
        end
    end

    if hasHeaders and hasSearch then
        local lastData = self.displayData[#self.displayData]

        if self.headerCriteria(self,lastData) and not self.searchHit(self,self.searchMask,lastData) then
            tremove(self.displayData,#self.displayData)
        end
    end
end

function setView(self)

    if self.view then
        self.view:Flush()
    end

    local isCompact = self.isCompact and type(self.compactFill)=="function" and type(self.compactTemplate)=="string"
    self.view = CreateScrollBoxListLinearView()
    self.view:SetElementFactory(function(factory,data)

        if self.headerCriteria and self.headerFill and self.headerTemplate and (self.headerCriteria(self,data) or data=="PrimeHeader") then
            factory(self.headerTemplate,function(button,data)
                button.data = data
                self.headerFill(button,data)
                handleSelect(self,button)
            end)
        elseif self.placeholderCriteria and self.placeholderFill and self.placeholderTemplate and (self.placeholderCriteria(self,data) or data=="PrimePlaceholder") then
            factory(self.placeholderTemplate,function(button,data)
                button.data = data
                self.placeholderFill(button,data)
                handleSelect(self,button)
            end)
        elseif isCompact then
            factory(self.compactTemplate,function(button,data)
                button.data = data
                self.compactFill(button,data)
                handleSelect(self,button)
            end)
        else
            factory(self.normalTemplate,function(button,data)
                button.data = data
                self.normalFill(button,data)
                handleSelect(self,button)
            end)
        end
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox,self.ScrollBar,self.view)

    if self.headerTemplate and self.headerCriteria then
        disableSearch = true
        self.dataProvider = CreateDataProvider()
        self.dataProvider:Insert("PrimeHeader")
        self.dataProvider:Insert("PrimeNonHeader")
        self.dataProvider:Insert("PrimePlaceholder")
        self.ScrollBox:SetDataProvider(self.dataProvider,ScrollBoxConstants.RetainScrollPosition)
        self.dataProvider:RemoveIndexRange(1,2)
        disableSearch = false
    end
end

function handleSelect(self,button)

    if selectFrames[self] then
        for _,selectFrame in pairs(selectFrames[self]) do
            if button.data and button.data==selectFrame.data then
                selectFrame:SetParent(button)
                selectFrame:SetPoint("TOPLEFT",selectFrame.parentKey and button[selectFrame.parentKey] or button,"TOPLEFT")
                selectFrame:SetPoint("BOTTOMRIGHT",selectFrame.parentKey and button[selectFrame.parentKey] or button,"BOTTOMRIGHT")
                selectFrame:Show()
                selectFrame.parent = button
            elseif selectFrame.parent==button or not selectFrame.parent then
                selectFrame:Hide()
                selectFrame.parent = nil
            end
        end
    end
end

function getDataHeight(self,data)

    if self.headerCriteria and self.headerCriteria(self,data) then
        return self.headerHeight
    elseif self.placeholderCriteria and self.placeholderCriteria(self,data) then
        return self.placeholderHeight
    elseif self.isCompact then
        return self.compactHeight
    else
        return self.normalHeight
    end
end

function updateListSpeed(list)

    if allLists[list] then
        local speed = settings.MousewheelSpeed
        local scrollBox = list.ScrollBox
        local wheelPanScalar

        if speed==C.MOUSE_SPEED_SLOW then
            wheelPanScalar = 1
        elseif speed==C.MOUSE_SPEED_NORMAL then
            wheelPanScalar = 2
        else
            local panExtent = max(scrollBox:GetPanExtent() or 0,1)
            local height = list:GetHeight()-panExtent

            if speed==C.MOUSE_SPEED_MEDIUM then
                wheelPanScalar = (height/2-(height/2)%panExtent)/panExtent
            elseif speed==C.MOUSE_SPEED_FAST then
                wheelPanScalar = (height-height%panExtent)/panExtent
            end
        end

        scrollBox.wheelPanScalar = (wheelPanScalar and wheelPanScalar>0) and wheelPanScalar or 2
    end
end
