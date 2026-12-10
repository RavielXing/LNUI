local AF = select(2, ...)
local hooksecurefunc = hooksecurefunc
local STATUS_IDLE = "idle"
local STATUS_READY = "ready"
local STATUS_PROCESSING = "processing"
local AF_OnUpdateExecutorMixin = {}

function AF_OnUpdateExecutorMixin:Submit(tasks, useKey)
    self:Hide()

    if useKey then
        for k in next, tasks do
            self.queue:push(k)
        end
    else
        for _, v in next, tasks do
            self.queue:push(v)
        end
    end

    self.totalTasks = self.queue:size()
    self:Show()
end

function AF_OnUpdateExecutorMixin:AddTask(task)
    self:Hide()
    self.queue:push(task)
    self.totalTasks = self.queue:size()
end

function AF_OnUpdateExecutorMixin:Pause()
    self:Hide()
end

function AF_OnUpdateExecutorMixin:Execute()
    self.totalTasks = self.queue:size()
    self:Show()
end

function AF_OnUpdateExecutorMixin:RunImmediately()
    local task = self.queue:pop()

    while task do
        self:Run(task, self.queue:size(), self.totalTasks)
        task = self.queue:pop()
    end
end

function AF_OnUpdateExecutorMixin:Clear()
    self:Hide()

    if self.totalTasks ~= 0 then
        self.totalTasks = 0
        self.queue:clear()
    end
end

function AF_OnUpdateExecutorMixin:OnUpdate()

    if self.status == STATUS_READY then
        self.status = STATUS_PROCESSING
        local tasksExecuted = 0

        while tasksExecuted < self.tasksPerFrame and self.queue:size() > 0 do
            local task = self.queue:pop()

            if task then
                self:Run(task, self.queue:size(), self.totalTasks)
                tasksExecuted = tasksExecuted + 1
            else
                break
            end
        end

        if self.queue:size() == 0 then
            self:Hide()

            if self.Finish then
                self:Finish(self.totalTasks)
            end
        else
            self.status = STATUS_READY
        end
    end
end

function AF_OnUpdateExecutorMixin:OnShow()
    self.status = STATUS_READY
end

function AF_OnUpdateExecutorMixin:OnHide()

    if self.status == STATUS_READY and self.queue:size() == 0 then
        self.totalTasks = 0
        self.queue:clear()
    end

    self.status = STATUS_IDLE
end

function AF.BuildOnUpdateExecutor(taskHandler, onFinish, tasksPerFrame)
    local executor = CreateFrame("Frame")
    executor:Hide()
    Mixin(executor, AF_OnUpdateExecutorMixin)
    executor.totalTasks = 0
    executor.tasksPerFrame = tasksPerFrame or 1
    executor.status = STATUS_IDLE
    executor.queue = AF.NewQueue()
    executor.Run = taskHandler
    executor.Finish = onFinish
    executor:SetScript("OnUpdate", executor.OnUpdate)
    executor:SetScript("OnShow", executor.OnShow)
    executor:SetScript("OnHide", executor.OnHide)

    return executor
end
