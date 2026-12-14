local Screen = UnityEngine.Screen
local MessageConfig = LTConfig.MessageConfig
local GameConfig = LTConfig.GameConfig
local Time = UnityEngine.Time
-- local ChatChannelId = require("ZG3/GUI/ChannelChat/ChatChannelId")
local MessageTipsConfig = LTConfig.MessageTipsConfig
local MessageNewerGuideConfig = LTConfig.MessageNewerGuideConfig
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local DisplayMessageId = require("ZG3/GUI/Message/DisplayMessageId")
local GameDataMgr = ZG3.Engine.GameDataMgr
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local LingConfig = LTConfig.LingConfig
local SkillConfig = LTConfig.SkillConfig
local GameObject = UnityEngine.GameObject
local GuiUtils = ZG3.Utils.GuiUtils

local DisplayMessageMgr = 
{
    cds = {},   --存储每条cd
    lastTipsIdx = -1, --上一次显示的tipsId
    tips = {},
    tipsCount = 0,  --tips数量
    SAID = "说：",
    isActive = true, --若flase，则禁止所有消息
}
local this = DisplayMessageMgr

function DisplayMessageMgr:GetInstance()
    if self.instance == nil then
        -- private constructor
        local constructor = function()
            local obj = {}
            setmetatable(obj, self)
            self.__index = self
            return obj
        end
        
        self.instance = constructor()
    end
    
    return self.instance
end

--拼接字符串内容
function DisplayMessageMgr.GetContent(prototype, ...)
    return string.format(prototype, ...)
end

--获取配表的自定义配置
function DisplayMessageMgr.MakeMessagePreference(config)
    --实际屏幕大小
    local ScreenActiveHeight = LuaUIMgr.uiRoot.activeHeight
    local ScreenActiveWidth = ScreenActiveHeight * Screen.width * 1.0 / Screen.height
        
    local PanelSize = {
        x = -1,
        y = -1,
    }
    if #config.PanelSize == 2 then
        PanelSize.x = config.PanelSize[1] * ScreenActiveWidth
        PanelSize.y = config.PanelSize[2] * ScreenActiveHeight
    end
    
    local PanelPos = {
        x = -1,
        y = -1,
    }
    if #config.PanelPos == 2 then
        PanelPos.x = config.PanelPos[1] * ScreenActiveWidth
        PanelPos.y = config.PanelPos[2] * ScreenActiveHeight
    end
    
    preference = {
        FontSize = config.FontSize,
        Font = config.Font,
        PanelSizeX = PanelSize.x,
        PanelSizeY = PanelSize.y,
        PanelPosX = PanelPos.x,
        PanelPosY = PanelPos.y,
        RelativeLayer = config.RelativeLayer,
    }
    return preference;
end

--判断配表里相同mid的消息是否还在CD
function DisplayMessageMgr.InCD(mid, cd)
    if this.cds[mid] ~= nil then
        local last = this.cds[mid]
        return Time.time - last < cd
    else
        return false
    end
end
        
--对外接口显示一条message,读取配表message id
function DisplayMessageMgr.ShowMessage(mid, leftCallback, rightCallback, ...)
    local config = MessageConfig.GetConfig(mid)
    if this.InCD(mid, config.CD) == true then
        print("该消息还处于CD中")
        return
    end
    this.cds[mid] = Time.time

    local preference = this.MakeMessagePreference(config)
    -- --测试
    -- local ScreenActiveHeight = ZG3.GUI.GuiMgr.Instance.uiRoot.activeHeight
    -- local ScreenActiveWidth = ScreenActiveHeight * Screen.width * 1.0 / Screen.height
    -- local preference = {
    --     FontSize = 40,
    --     Font = "Default",
    --     PanelSizeX = 0.8 * ScreenActiveWidth,
    --     PanelSizeY = 0.4 * ScreenActiveHeight,
    --     PanelPosX = 0.5 * ScreenActiveWidth,
    --     PanelPosY = 0.5 * ScreenActiveHeight,
    --     RelativeLayer = -3,
    -- }
    local content = this.GetContent(config.Content, ...);
    --读取配表里的数组
    for i = 1, #config.DisplayMode do
        local msgType = config.DisplayMode[i]
        if msgType == DisplayMessageId.SELECT then
            this.ShowMessageContent(content, msgType, config.HideMessageAfter, leftCallback, rightCallback, config.ModalBoxButton[1], config.ModalBoxButton[2], preference)
        elseif msgType == DisplayMessageId.CONFIRM then
            this.ShowMessageContent(content, msgType, config.HideMessageAfter, leftCallback, rightCallback, config.ModalBoxButton[1], nil, preference)
        else
            this.ShowMessageContent(content, msgType, config.HideMessageAfter, leftCallback, rightCallback, nil, nil, preference);
        end
    end
end

--对外接口显示一条常用message, 直接传递message content
--<param name="content">message内容</param>
--<param name="type">message显示类型</param>
--<param name="autoHide">自动隐藏时间</param>
--<param name="leftCallback">模态窗口左侧按钮回调</param>
--<param name="rightCallback">模态窗口右侧按钮回调</param>
--<param name="leftString">模态窗口左侧按钮提示文字，默认值null以区分按钮上不想显示文字的情况</param>
--<param name="rightString">模态窗口右侧按钮提示文字，默认值null以区分按钮上不想显示文字的情况</param>
--<param name="senderId">消息发送者的pid</param>
function DisplayMessageMgr.ShowMessageContent(content, msgType, autoHide, leftCallback, rightCallback, leftString, rightString, preference, senderId)
    if not this.isActive and msgType ~= DisplayMessageId.CONFIRM and msgType ~= DisplayMessageId.SELECT then
        return
    end
    --默认值
    if msgType == nil then
        msgType = DisplayMessageId.QUEUE
    end
    if autoHide == nil then
        autoHide = GameConfig.HideMessageAfter
    end
    
    if msgType == DisplayMessageId.QUEUE then
        LuaUIMgr.commonQueueMessage.ShowAutoHideMessage(content, autoHide, preference)
    elseif msgType == DisplayMessageId.ANNOUNCEMENT_BOTTOM then
        LuaUIMgr.commonAnnounceBottomMessage.ShowAutoHideMessage(content, autoHide, preference)
    elseif msgType == DisplayMessageId.SELECT then
        LuaUIMgr.commonBombBox.Init(leftString, rightString, content, leftCallback, rightCallback, 2, preference)
    elseif msgType == DisplayMessageId.CONFIRM then
        LuaUIMgr.commonBombBox.Init(leftString, rightString, content, leftCallback, rightCallback, 1, preference)
    elseif msgType == DisplayMessageId.CHAT_UNION then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.UNION, preference, senderId)
    elseif msgType == DisplayMessageId.CHAT_BATTLE then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.BATTLE, preference, senderId)
    elseif msgType == DisplayMessageId.CHAT_SYSTEM then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.SYSTEM, preference, senderId)
    elseif msgType == DisplayMessageId.CHAT_TEAM then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.TEAM, preference, senderId)
    elseif msgType == DisplayMessageId.CHAT_MONITOR then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.MONITOR, preference, senderId)
    elseif msgType == DisplayMessageId.CHAT_WORLD then
        -- LuaUIMgr.channelChatPanel.AddNewChatBoth(content, ChatChannelId.WORLD, preference, senderId)
    end
    
end

--对外接口显示一条特殊消息
function DisplayMessageMgr.ShowMessageSpecial(msgType, autoHide, ...)
    if autoHide == nil then
        autoHide = GameConfig.HideMessageAfter
    end
    if msgType == DisplayMessageId.PVP_KILL then
        LuaUIMgr.specialMsgAll.ShowPvpKillMsg(autoHide, ...)
    elseif msgType == DisplayMessageId.PVP_ASSIST then
        LuaUIMgr.specialMsgAll.ShowPvpAssistMsg(autoHide, ...)
    elseif msgType == DisplayMessageId.PVP_COKILL then
        LuaUIMgr.specialMsgAll.ShowPvpCoKillMsg(autoHide, ...)
    end
end

-- 显示战斗记录
-- displayMode表示显示的消息类型 1代表主动消息 2代表被动消息 3代表影响随从的被动消息
function DisplayMessageMgr.ShowBattleLog(messageId, unitName, displayMode, skillId, cardId, amount, minionName)
    --print('ShowBattleLog', messageId, playerId, isPositive, skillId, cardId, amount)
    local skillOrCardName = ''
    if cardId ~= 0 then
        local cardCfg = LingConfig.GetConfig(cardId)
        if cardCfg then
            skillOrCardName = cardCfg.Name
        end
    else
        local skillCfg = SkillConfig.GetConfig(skillId)
        if skillCfg then
            skillOrCardName = skillCfg.Name
        end
    end
    if displayMode == 1 then
        this.ShowMessage(messageId, nil, nil, Mathf.Round(amount), skillOrCardName, unitName)
    elseif displayMode == 2 then
        this.ShowMessage(messageId, nil, nil,  Mathf.Round(amount), unitName, skillOrCardName)
    else
        this.ShowMessage(messageId, nil, nil, Mathf.Round(amount), minionName, unitName, skillOrCardName)
    end
end


------------------------------其他辅助功能------------------------------
--消息堆叠工具
--<param> autoHideTime：每条消息持续时间 </param>
--<param> MSG_MAX_NUM：最多显示多少条消息 </param>
--<param> table：存储singleMsg的UITable </param>
--<param> singleMsg：单个msg的UI控件 </param>
--<param> msgs：管理当前所有消息的变量 </param>
function DisplayMessageMgr.QueueMsg(autoHideTime, MSG_MAX_NUM, table, singleMsg, msgs)
	--先释放已有的go：保留不超过MSG_MAX_NUM-1个已有的go
	local msgCount = #msgs
	if msgCount >= MSG_MAX_NUM then
		for i = MSG_MAX_NUM,msgCount,1 do
			GameObject.DestroyImmediate(msgs[i])
			msgs[i] = nil
		end
		msgCount = MSG_MAX_NUM - 1
	end
	--按照下标顺序重新组织已有go（1最新，2次新，依次类推）
	msgCount = msgCount + 1
	for i = msgCount, 2 , -1 do
		msgs[i] = msgs[i-1]
	end
	--插入新消息，下标为1（最新）
	local msgTemp = NGUITools.AddChild(table.gameObject, singleMsg.gameObject)
	msgTemp:SetActive(true)
	msgs[1] = msgTemp
	-- 重设自动消失时间
	local labelTween = msgTemp.gameObject:GetComponent(typeof(TweenAlpha))
	labelTween.delay = autoHideTime
	GuiUtils.PlayTweensForward(msgTemp.gameObject, true)
	--根据名字顺序对go重新进行排序
	for i = 1, msgCount, 1 do
		msgs[i].name = tostring(i)
	end
	table:Reposition()
    --返回最新生成的控件
	return msgTemp
end

--读取配置信息
function DisplayMessageMgr.InitConfig()
    this.InitTips()
end

-- 初始化配置信息，因为根据等级随机显示tips需要先读取到所有信息缓存进来，有必要时可以关联升级的事件，再升级后重新初始化
function DisplayMessageMgr.InitTips()
    this.lastTipsIdx = -1
    this.tips = {}
    this.tipsCount = 0
    local level = GameDataMgr.Instance.myPlayerInfo.InfoLogin.Level
    --只挑选符合等级的tips
    local count = MessageTipsConfig.count
    for i=0,count-1 do
        local cfg = MessageTipsConfig.LoadAt(i)
        if level >= cfg.MinGrade and level <= cfg.MaxGrade then
            this.tipsCount = this.tipsCount + 1
            this.tips[this.tipsCount] = cfg.Content
        end
    end 
end

--获取一条随机Tips
function DisplayMessageMgr.GetRandomTips()
    if this.tipsCount == 0 then
        return ""
    end
    if this.tipsCount == 1 then
        return this.tips[1]
    end
    local tipsIdx = UnityEngine.Random.Range(1, this.tipsCount + 1)
    while tipsIdx == this.lastTipsIdx do
        tipsIdx = UnityEngine.Random.Range(1, this.tipsCount + 1)
    end
    this.lastTipsIdx = tipsIdx
    return this.tips[tipsIdx]
end
       

--显示新手引导的消息
--<param name="go">需要显示引导的控件</param>
--<param name="messageId">新手引导消息的messageId</param>
function DisplayMessageMgr.ShowGuideMessage(go, messageId, ...)
    local config = MessageNewerGuideConfig.GetConfig(messageId)
    local content = this.GetContent(config.Content, ...);
    PanelManager.CheckShow(PanelId.GUIDE_MESSAGE, {go = go, content = content})
end


--返回带玩家名字的聊天信息
--<param name="msg">聊天消息</param>
--<param name="fromName">消息的发送者名称</param>
--<returns></returns>
function DisplayMessageMgr.FormatChatMessage(msg, fromName)
    --如果没有名称，则取自己的名称
    if fromName == nil or string.len(fromName) == 0 then
        fromName = GameDataMgr.Instance.myPlayerInfo.InfoLogin.Name
    end 
    local content = nil
    if string.len(fromName) > 0 then
        content = fromName .. this.SAID .. msg
    else
        content = msg
    end
    return content
end


function DisplayMessageMgr.ChannelId2DisplayMessageId(id)
    local ret = 0
    -- if id == ChatChannelId.WORLD then
    --     ret = DisplayMessageId.CHAT_WORLD
    -- elseif id == ChatChannelId.UNION then
    --     ret = DisplayMessageId.CHAT_UNION
    -- elseif id == ChatChannelId.TEAM then
    --     ret = DisplayMessageId.CHAT_TEAM
    -- elseif id == ChatChannelId.SYSTEM then
    --     ret = DisplayMessageId.CHAT_SYSTEM
    -- elseif id == ChatChannelId.BATTLE then
    --     ret = DisplayMessageId.CHAT_BATTLE
    -- elseif id == ChatChannelId.MONITOR then
    --     ret = DisplayMessageId.CHAT_MONITOR
    -- end
    return ret
end

function DisplayMessageMgr.SetState(isActive)
    this.isActive = isActive
end

return DisplayMessageMgr:GetInstance()
