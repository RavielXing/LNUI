U1PLUG["CopyFriendList"] = function()
    -- 本地化文本
    local L = {
        title = (LOCALE_zhCN and "好友复制") or "好友復製",
        tooltipTitle = (LOCALE_zhCN and "点击复制同帐号好友") or "點擊復製同帳號好友",
        tooltipText = (LOCALE_zhCN and "点击鼠标按钮会弹出已记录好友的同帐号角色，选中可将其好友复制到本角色中。\n \n撤销上次复制功能可用来删除刚刚复制的好友。") 
            or "點擊鼠標按鈕會彈出已記錄好友的同帳號角色，選中可將其好友復製到本角色中。\n \n撤銷上次復製功能可用來刪除剛剛復製的好友。",
        confirmText = (LOCALE_zhCN and "将要添加 <%s> 下 %d 位好友\n完成后你将会有 %d 位好友") 
            or "將要添加 <%s> 下 %d 位好友\n完成後你將會有 %d 位好友",
        undo = (LOCALE_zhCN and "撤销上次复制") or "撤銷上次復製"
    }

    -- 初始化数据库
    U1DBG = U1DBG or {}
    U1DBG.friendlist = U1DBG.friendlist or {}

    local currentUser = ('%s - %s'):format(GetRealmName(), UnitName('player'))
    local waitingList = {}
    local menuFrame = CreateFrame('Frame')
    local myRealm = GetRealmName()
    local myself = string.format('%s - %s', myRealm, UnitName('player'))

    -- 创建按钮
    local button = WW:Button(nil, FriendsListFrame):ALL(FriendsFrameIcon)
        :AddFrameLevel(2, FriendsListFrame)
        :RegisterForClicks('AnyUp')
        :SetScript('OnClick', function(self, key)
            ToggleDropDownMenu(1, nil, menuFrame, self, 0, 0)
        end)
        :CreateTexture():SetTexture([[Interface\Minimap\UI-Minimap-ZoomButton-Highlight]]):TL(-10, 8):BR(8, -10):ToTexture("Highlight"):up()
        :un()

    CoreUIEnableTooltip(button, L.tooltipTitle, L.tooltipText)

    -- 判断是否应该显示的角色
    local function shouldShow(key)
        if key == myself then return false end

        local realm, player = key:match('^(.*) %- (.*)$')
        return (realm and realm == myRealm) and player or nil
    end

    -- 复制好友函数
    local function copyFriends(_, name)
        wipe(waitingList)

        local source = U1DBG.friendlist[currentUser] or {}
        local target = U1DBG.friendlist[name] or {}

        for name in pairs(target) do
            if not source[name] then
                table.insert(waitingList, name)
            end
        end

        local currentCount = C_FriendList.GetNumFriends()
        local futureCount = #waitingList

        StaticPopupDialogs.U1_COPY_FRIEND_LIST_CONFIRM.text = L.confirmText:format(name, futureCount, currentCount + futureCount)
        StaticPopup_Show('U1_COPY_FRIEND_LIST_CONFIRM')
    end

    -- 撤销复制
    local function restoreFriends()
        for _, name in ipairs(waitingList) do
            RemoveFriend(name)
        end
        wipe(waitingList)
    end

    -- 初始化下拉菜单
    menuFrame.displayMode = 'MENU'
    menuFrame.initialize = function()
        local info = UIDropDownMenu_CreateInfo()
        
        -- 标题
        info.isTitle = true
        info.notCheckable = true
        info.text = L.title
        UIDropDownMenu_AddButton(info)
        
        -- 角色列表
        info.isTitle = nil
        info.notCheckable = true
        
        for key in pairs(U1DBG.friendlist) do
            local playerName = shouldShow(key)
            if playerName then
                info.text = playerName
                info.func = copyFriends
                info.arg1 = key
                UIDropDownMenu_AddButton(info)
            end
        end
        
        -- 分隔线
        info.disabled = true
        info.text = ""
        UIDropDownMenu_AddButton(info)
        
        -- 撤销按钮
        info.disabled = nil
        info.notCheckable = true
        info.text = L.undo
        info.func = restoreFriends
        UIDropDownMenu_AddButton(info)
    end

    -- 确认对话框
    StaticPopupDialogs.U1_COPY_FRIEND_LIST_CONFIRM = {
        preferredIndex = 3,
        button1 = YES,
        button2 = NO,
        OnAccept = function(self)
            for _, name in ipairs(waitingList) do
                C_FriendList.AddFriend(name)
            end
        end,
        hideOnEscape = true,
        timeout = 0,
        whileDead = true,
    }

    -- 好友列表更新处理
    local function updateFriendList()
        U1DBG.friendlist[myself] = U1DBG.friendlist[myself] or {}
        local list = U1DBG.friendlist[myself]
        
        wipe(list)
        
        local numFriends = C_FriendList.GetNumFriends()
        if numFriends == 0 then return end
        
        for i = 1, numFriends do
            local info = C_FriendList.GetFriendInfoByIndex(i)
            if info and info.name then
                list[info.name] = true
            end
        end
    end

    -- 初始化函数
    local function initialize()
        CoreOnEvent('FRIENDLIST_UPDATE', updateFriendList)
        CoreScheduleTimer(nil, 10, C_FriendList.ShowFriends)
        return true
    end

    -- 启动初始化
    if IsLoggedIn() then
        initialize()
    else
        CoreOnEvent('PLAYER_ENTERING_WORLD', initialize)
    end
end