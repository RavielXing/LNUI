local AF = select(2, ...)

local DEFAULT_TIMEOUT = 1

local AF_ItemLoadExecutorMixin = {}

function AF_ItemLoadExecutorMixin:Submit(items, arg)
    self.queue:push({items = items, arg = arg})
    self:ProcessNextBatch()
end



function AF_ItemLoadExecutorMixin:ProcessNextBatch()
    if not self.currentItems then
        local batch = self.queue:pop()
        if batch then
            self.currentItems = batch.items
            self.currentArg = batch.arg
            self.processedCount = 0
            self.totalItems = #batch.items

            if self.GroupStart then
                self:GroupStart(self.currentArg)
            end

            self:ProcessNextItem()

        else
            self:StopTimeout()
            self.currentItems = nil
            self.currentArg = nil
            self.currentItemID = nil
            self.currentIndex = nil
            self.processedCount = 0
            self.totalItems = 0

            if self.AllFinish then
                self:AllFinish()
            end
        end
    end
end

function AF_ItemLoadExecutorMixin:OnItemLoaded()
    self:StopTimeout()
    self.currentCancelFunc = nil

    self:Run(self.itemMixinInstance, self.currentItemID, self.currentIndex, self.totalItems, self.currentArg)

    self.processedCount = self.currentIndex
    self:ProcessNextItem()
end

function AF_ItemLoadExecutorMixin:OnItemLoadFailed()
    self:StopTimeout()

    if self.currentCancelFunc then
        self.currentCancelFunc()
        self.currentCancelFunc = nil
    end

    self:Run(nil, self.currentItemID, self.currentIndex, self.totalItems, self.currentArg)

    self.processedCount = self.currentIndex
    self.currentItemID = nil
    self.currentIndex = nil

    self:ProcessNextItem()
end

function AF_ItemLoadExecutorMixin:ProcessNextItem()
    self:StopTimeout()
    if self.currentCancelFunc then
        self.currentCancelFunc()
        self.currentCancelFunc = nil
    end

    if not self.currentItems or self.processedCount >= self.totalItems then
        if self.GroupFinish then
            self:GroupFinish(self.currentArg)
        end

        self.currentItems = nil
        self.currentArg = nil

        self:ProcessNextBatch()
        return
    end

    self.currentIndex = self.processedCount + 1
    self.currentItemID = self.currentItems[self.currentIndex]

    self:StartTimeout()

    self.itemMixinInstance:SetItemID(self.currentItemID)
    if self.itemMixinInstance:IsItemEmpty() then
        self:OnItemLoadFailed()
    else
        self.currentCancelFunc = self.itemMixinInstance:ContinueWithCancelOnItemLoad(self.onItemLoadedCallback)
    end
end

function AF_ItemLoadExecutorMixin:StartTimeout()
    self.timeoutStartTime = GetTime()
    self:Show()
end

function AF_ItemLoadExecutorMixin:StopTimeout()
    self:Hide()
    self.timeoutStartTime = nil
end

function AF_ItemLoadExecutorMixin:OnUpdate()
    if self.timeoutStartTime and GetTime() - self.timeoutStartTime >= DEFAULT_TIMEOUT then
        self:OnItemLoadFailed()
    end
end

function AF.BuildItemLoadExecutor(itemHandler, onEachGroupStart, onEachGroupFinish, onAllFinish)
    local executor = CreateFrame("Frame")
    executor:Hide()

    Mixin(executor, AF_ItemLoadExecutorMixin)

    executor.queue = AF.NewQueue()
    executor.processedCount = 0
    executor.totalItems = 0

    executor.itemMixinInstance = Item:CreateFromItemID(0)
    executor.onItemLoadedCallback = function()
        executor:OnItemLoaded()
    end

    executor.Run = itemHandler
    executor.GroupStart = onEachGroupStart
    executor.GroupFinish = onEachGroupFinish
    executor.AllFinish = onAllFinish

    executor:SetScript("OnUpdate", executor.OnUpdate)

    return executor
end