    local detailsFramework = DetailsFramework

    local frame = CreateFrame("frame", "DetailsFrameworkScrollBarExample", UIParent)
    frame:SetSize(200, 500)
    frame:SetPoint("center", UIParent, "center", 0, 0)

    local amountOfLines = 10
    local lineHeight = 20

    local refresFunc = function(self, data, offset, totalLines)
        for i = 1, totalLines do
            local index = i + offset
            local thisData = data[index]
            if (thisData) then
                local line = self:GetLine(i)
                --update the line with the data
                line.NameText:SetText(thisData.name)
                line:Show()
            end
        end
    end

    local createLineFunc = function(self, index)
        local line = CreateFrame("button", "$parentLine" .. index, self)
        line:SetPoint("topleft", self, "topleft", 0, lineHeight * index * -1)
        line:SetPoint("topright", self, "topright", 0, lineHeight * index * -1)
        line:SetHeight(lineHeight)

        local nameText = line:CreateFontString(nil, "overlay", "GameFontNormal")
        nameText:SetPoint("left", line, "left", 2, 0)
        line.NameText = nameText

        return line
    end

    local dataPlaceholder = {}

    local scrollBox = detailsFramework:CreateScrollBox(frame, "$parentScrollbox", refresFunc, dataPlaceholder, 1, 1, amountOfLines, lineHeight)
    scrollBox:SetPoint("topleft", frame, "topleft", 0, 0)
    scrollBox:SetPoint("bottomright", frame, "bottomright", 0, 0)
    detailsFramework:ReskinSlider(scrollBox)

    frame.ScrollBox = scrollBox

    for i = 1, amountOfLines do
        scrollBox:CreateLine(createLineFunc)
    end

    local newData = {
        {name = "Sarah"},
        {name = "John"},
        {name = "Michael"},
        {name = "Jessica"},
        {name = "Daniel"},
    }
    scrollBox:SetData(newData)

    scrollBox:Refresh()

    function scrollBox:RefreshMe()
        local newData = {
            {name = "Priest"},
            {name = "Warlock"},
            {name = "Warrior"},
        }
        self:SetData(newData)
        self:Refresh()
    end
