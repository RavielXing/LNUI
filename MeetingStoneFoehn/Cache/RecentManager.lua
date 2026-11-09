BuildEnv(...)

RecentManager = Addon:NewClass('RecentManager', Object)

RecentManager:InitAttr{
    'Code',
    'ActivityID',
    'GroupID',
    'CustomID',
    'CategoryID',

    'CategoryCode',
    'GroupCode',
    'ActivityCode',
}

function RecentManager:Constructor(activityCode)
    self.players = {}
    self.byName = {}
    self.inList = {}

    local categoryId, groupId, activityId, customId = strsplit('-', activityCode)

    self:SetCode(activityCode)
    self:SetCategoryID(tonumber(categoryId))
    self:SetGroupID(tonumber(groupId))
    self:SetActivityID(tonumber(activityId))
    self:SetCustomID(tonumber(customId))
    self:SetCategoryCode(format('%s-0-0-0', categoryId))
    self:SetGroupCode(format('%s-%s-0-0', categoryId, groupId))
    self:SetActivityCode(format('%s-%s-%s-0', categoryId, groupId, activityId))

    for _, db in ipairs(Profile:GetRecentDB(activityCode)) do
        self:AddUnit(RecentPlayer:FromDB(self, db))
    end
end

function RecentManager:GetName()
    return GetActivityName(self:GetActivityID(), self:GetCustomID())
end

function RecentManager:AddUnit(player)
    if self.inList[player] then
        return
    end
    self.inList[player] = true
    local name = player:GetName()
    if name ~= nil and not self.byName[name] then
        self.byName[name] = player
    end
    return tinsert(self.players, player)
end

function RecentManager:RemoveUnit(player)
    if not self.inList[player] then
        return
    end
    self.inList[player] = nil
    tDeleteItem(self.players, player)
    local name = player:GetName()
    if name ~= nil and self.byName[name] == player then
        self.byName[name] = nil
        for _, v in ipairs(self.players) do
            if v:GetName() == name then
                self.byName[name] = v
                break
            end
        end
    end
end

function RecentManager:GetUnit(name)
    if name ~= nil then
        return self.byName[name]
    end
    for i, v in ipairs(self.players) do
        if v:GetName() == name then
            return v
        end
    end
end


function RecentManager:IteratePlayers()
    return pairs(self.players)
end

function RecentManager:ToDB()
    local db = {}
    for i, player in ipairs(self.players) do
        if player:GetNotes() or not player:IsTimeOut() then
            tinsert(db, player:ToDB())
        end
    end
    return next(db) and db or nil
end
