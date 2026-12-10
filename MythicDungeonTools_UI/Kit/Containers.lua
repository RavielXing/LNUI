local _, MDT = ...
local UI = MDT.UI
local Theme, Layout = UI.Theme, UI.Layout
local Container = {}
UI.Mixins.Container = Container

function Container:kitAdopt(child)
  child.kitParent = self
  self.kitChildren[#self.kitChildren + 1] = child
  Layout.Invalidate(self)
end

function Container:kitDisown(child)

  for i, existing in ipairs(self.kitChildren) do
    if existing == child then
      table.remove(self.kitChildren, i)
      break
    end
  end

  child.kitParent = nil
  Layout.Invalidate(self)
end

function Container:ReleaseChildren()
  local children = self.kitChildren
  self.kitChildren = {}

  for i = #children, 1, -1 do
    children[i].kitParent = nil
    children[i]:Release()
  end

  Layout.Invalidate(self)
end

function Container:Find(id)

  for _, child in ipairs(self.kitChildren) do
    if child.kitProps.id == id then return child end

    if child.kitChildren then
      local found = child:Find(id)
      if found then return found end
    end
  end

  return nil
end

function Container:Batch(fn)
  Layout.Batch(self, fn)
end

function Container:kitItems(innerW, naturalWidth, gap)
  local items, flexible = {}, {}
  local used, visible, shares = 0, 0, 0

  local function measure(i, child, availW)
    local props = child.kitProps
    local measuredW, measuredH = child:kitMeasure(props.width or availW)
    local w = props.width
    if naturalWidth and not w then w = measuredW end
    items[i] = { w = w, h = props.height and Theme.Size(props.height) or measuredH, grow = props.grow }
  end

  for i, child in ipairs(self.kitChildren) do
    local props = child.kitProps

    if props.hidden then
      items[i] = { hidden = true, h = 0 }
    else
      visible = visible + 1

      if gap and not props.width and (props.grow or 0) > 0 then
        flexible[#flexible + 1] = i
        shares = shares + props.grow
      else
        measure(i, child, innerW)
        used = used + (items[i].w or 0)
      end
    end
  end

  local remaining = innerW - used - math.max(0, visible - 1) * (gap or 0)

  for _, i in ipairs(flexible) do
    local child = self.kitChildren[i]
    measure(i, child, math.max(1, remaining * child.kitProps.grow / shares))
  end

  return items
end

function Container:kitPlace(rects)

  for i, child in ipairs(self.kitChildren) do
    local rect = rects[i]

    if rect then
      child:ClearAllPoints()
      child:SetPoint("TOPLEFT", self, "TOPLEFT", rect.x, -rect.y)
      child:SetSize(math.max(0, rect.w), math.max(0, rect.h))
      if child.kitPlaced then child:kitPlaced() end
    end
  end
end

function Container:kitAutoHeight()
  return self.kitProps.autoHeight and not self.kitProps.height
end

function Container:kitApplyHeight(total)

  if self:kitAutoHeight() and math.abs(total - self:GetHeight()) > 0.01 then
    self:SetHeight(total)
    self:InvalidateLayout()
  end
end

local function surface(self)
  local props = self.kitProps

  if props.background then
    Theme.Bind(self.kitBackground, props.background)
    self.kitBackground:Show()
  else
    self.kitBackground:Hide()
  end

  if props.border then
    self.kitBorder:SetToken(props.border)
    self.kitBorder:SetShown(true)
  else
    self.kitBorder:SetShown(false)
  end
end

local function sizeChanged(self, width, height)
  if width ~= self.kitLaidOutWidth then Layout.Invalidate(self) end

  if height ~= self.kitSizedHeight then
    self.kitSizedHeight = height

    if not self:kitAutoHeight() then
      Layout.Invalidate(self)
      self:InvalidateLayout()
    end
  end
end

local function createContainer(self)
  self.kitChildren = {}
  self.kitBackground = self:CreateTexture(nil, "BACKGROUND")
  self.kitBackground:SetAllPoints()
  self.kitBorder = UI.Pixel.Border(self, "border.normal")
  UI.Script(self, "OnSizeChanged", sizeChanged)
end

local function containerProps(extra)
  local props = {
    { name = "gap", default = "sm", relayout = true },
    { name = "padding", default = nil, relayout = true },
    { name = "autoHeight", default = true, relayout = true },
    { name = "background", default = nil, set = surface },
    { name = "border", default = nil, set = surface },
    { name = "onLayout", default = nil },
  }
  for _, prop in ipairs(extra) do props[#props + 1] = prop end

  return props
end

local function measureContainer(self, availW)
  return self.kitProps.width or availW, self:GetHeight()
end

local function stackLayout(self)
  local width = self:GetWidth()
  self.kitLaidOutWidth = width
  local pad = Theme.Space(self.kitProps.padding)
  local items = self:kitItems(width - pad * 2, false)
  local rects, total = Layout.Stack(items, {
    width = width, height = (not self:kitAutoHeight()) and self:GetHeight() or nil,
    gap = Theme.Space(self.kitProps.gap), pad = pad, align = self.kitProps.align,
  })
  self:kitPlace(rects)
  self:kitApplyHeight(total)
end

UI.Define({
  name = "Stack", frameType = "Frame", mixins = { Container },
  props = containerProps({ { name = "align", default = "stretch", relayout = true } }),
  Create = function(self)
    createContainer(self)
    self.kitLayout = stackLayout
  end,

  Measure = measureContainer,
})
UI.Define({
  name = "Row", frameType = "Frame", mixins = { Container },
  props = containerProps({
    { name = "wrap", default = false, relayout = true },
    { name = "align", default = "start", relayout = true },
    { name = "valign", default = "center", relayout = true },
  }),
  Create = function(self)
    createContainer(self)
    self.kitLayout = function(row)
      local width = row:GetWidth()
      row.kitLaidOutWidth = width
      local pad = Theme.Space(row.kitProps.padding)
      local gap = Theme.Space(row.kitProps.gap)
      local items = row:kitItems(width - pad * 2, true, not row.kitProps.wrap and gap or nil)
      local fixed = not row:kitAutoHeight()
      local rects, total = Layout.Row(items, {
        width = width, gap = gap, pad = pad, wrap = row.kitProps.wrap,
        align = row.kitProps.align, valign = row.kitProps.valign,
        lineHeight = fixed and not row.kitProps.wrap and (row:GetHeight() - pad * 2) or nil,
      })
      row:kitPlace(rects)
      row:kitApplyHeight(total)
    end
  end,

  Measure = measureContainer,
})

local function ensureColumns(self, weights)
  if self.kitReleased then return end

  for i = 1, #weights do
    if not self[i] then self[i] = UI.Stack(self, { gap = self.kitProps.gap }) end
  end

  for i = #weights + 1, #self do
    self[i]:Release()
    self[i] = nil
  end
end

UI.Define({
  name = "Columns", frameType = "Frame", mixins = { Container },
  props = {
    { name = "gap", default = "lg", relayout = true },
    { name = "weights", default = { 1, 1 }, relayout = true, set = ensureColumns },
  },
  Create = function(self)
    createContainer(self)
    self.kitBackground:Hide()
    self.kitBorder:SetShown(false)
    self.kitLayout = function(columns)
      local width = columns:GetWidth()
      columns.kitLaidOutWidth = width
      local bands = Layout.Columns(width, columns.kitProps.weights, Theme.Space(columns.kitProps.gap))
      local tallest = 0

      for i, band in ipairs(bands) do
        local column = columns[i]
        column:ClearAllPoints()
        column:SetPoint("TOPLEFT", columns, "TOPLEFT", band.x, 0)
        column:SetWidth(band.w)
        tallest = math.max(tallest, column:GetHeight())
      end

      if math.abs(tallest - columns:GetHeight()) > 0.01 then
        columns:SetHeight(tallest)
        columns:InvalidateLayout()
      end
    end
  end,

  OnRelease = function(self)
    for i = 1, #self do self[i] = nil end
  end,

  Measure = measureContainer,
})

local function selectTab(self, key)
  if self.kitReleased then return end
  local tab

  for _, candidate in ipairs(self.kitProps.tabs) do
    if candidate.key == key then tab = candidate end
  end

  for _, button in ipairs(self.kitTabButtons) do button:SetSelected(button.kitTabKey == key) end
  self.content:ReleaseChildren()
  if tab and tab.build then self.content:Batch(function() tab.build(self.content) end) end
end

local function buildTabs(self, tabs)
  if self.kitReleased then return end
  self.bar:ReleaseChildren()
  self.kitTabButtons = {}

  for _, tab in ipairs(tabs) do
    local button = UI.Button(self.bar, {
      text = tab.text, variant = "ghost",
      onClick = function() self:SetSelected(tab.key) end,
    })
    button.kitTabKey = tab.key
    self.kitTabButtons[#self.kitTabButtons + 1] = button
  end
end

UI.Define({
  name = "Tabs", frameType = "Frame", mixins = { Container },
  props = {
    { name = "gap", default = "sm", relayout = true },
    { name = "autoHeight", default = true, relayout = true },
    { name = "tabs", default = {}, set = buildTabs },
    { name = "onSelect", default = nil },
    { name = "selected", default = nil, set = function(self, key)
      if self.kitReleased then return end
      key = key or (self.kitProps.tabs[1] and self.kitProps.tabs[1].key)
      self.kitProps.selected = key
      selectTab(self, key)
      self:Emit("onSelect", key)
    end },
  },
  Create = function(self)
    createContainer(self)
    self.kitBackground:Hide()
    self.kitBorder:SetShown(false)
    self.bar = UI.Row(self, { gap = "xs" })
    self.content = UI.Stack(self, { gap = "sm" })
    self.bar.kitPersistent, self.content.kitPersistent = true, true
    self.kitTabButtons = {}
    self.kitLayout = stackLayout
  end,

  OnRelease = function(self)
    self.bar:ReleaseChildren()
    self.content:ReleaseChildren()
    self.kitTabButtons = {}
  end,

  Measure = measureContainer,
})
