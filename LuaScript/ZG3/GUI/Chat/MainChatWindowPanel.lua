local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local yield = coroutine.yield
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType

local MainChatWindowPanel = 
{
    baseCellHeight = 100,
--    extraLineHeight = 16,
--    tableHeight = 0,
    lastMsgTimestamp = "0",
    --咱也不知道为什么是455，但是是disp的localPosition.y和tableHeight的基础差
    --好像，是，和，Disp长度，差了个聊天框的高？
--    dispPanelOffY = 455,
--    newMessageNum = 0,
    --此id用于记录点击翻译，点击时能知道玩家点的是哪个
    messageCurrentIndex = 0,
    messageOriginalIndex = 0,
    -- 0:world 1:clan 2:friend
    currentType = -1,
    canSendMessage = false,
}
local M = MainChatWindowPanel
local this = MainChatWindowPanel


function M.Awake(go)
    this.ItemHead = 1
    this.ItemTrail = 1
    this.ItemTable = {}
    this.currentData = nil
--Button
    this.obj = go

    --template
    this.SelfChatCellTemplate = UIUtils.FindChildGo(go, "OwnChat")
    this.OtherChatCellTemplate = UIUtils.FindChildGo(go, "OtherChat")
--chatCell
    this.NoClanPanelGo = UIUtils.FindChildGo(go, "ChatWindow/NoClanPanel")

    this.DispPanel = UIUtils.FindChildComponent(go, "ChatWindow/DispPanel", UIPanel)
    this.DispSpringPanel = this.DispPanel:GetComponent(typeof(SpringPanel)) -- 手动添加过了
    this.DispScrollView = this.DispPanel:GetComponent(typeof(UIScrollView))
    this.DispTable = UIUtils.FindChildComponent(go, "ChatWindow/DispPanel/DispTable", UITable)
    this.UIInput = UIUtils.FindChildComponent(go, "ChatWindow/ChatBG/ChatBottomBG/ChatTypeBG", UIInput)
    this.InputLabel = UIUtils.FindChildComponent(go, "ChatWindow/ChatBG/ChatBottomBG/ChatLabel", UILabel)

    this.SendIcon = UIUtils.FindChildComponent(go, "ChatWindow/ChatBG/SendButton", UISprite)

    this.WorldToggle = UIUtils.FindChildComponent(go, "ChannelSwitching/WorldButton", UIToggle)
    this.ClanToggle = UIUtils.FindChildComponent(go, "ChannelSwitching/TeamButton", UIToggle)

--    this.NewMessageObj = UIUtils.FindChildGo(go, "GameObject/Unider")
--    this.NewMessageNumLabel = UIUtils.FindChildComponent(go, "GameObject/Unider/MessageLabel", UILabel)

    this.worldData = UnityClassUtils.ChatController.Instance.All_Country_ChatData
    this.clanData = UnityClassUtils.ChatController.Instance.All_Aliance_ChatData
end

function M.Initialize()
    if this.SelfChatCellTemplate.activeSelf then
        this.SelfChatCellTemplate:SetActive(false)
    end
    if this.OtherChatCellTemplate.activeSelf then
        this.OtherChatCellTemplate:SetActive(false)
    end
--    this.tableHeight = this.DispPanel.transform.localPosition.y
end

function M.OnShow(msg)
    -- this.lastMsgTimestamp = "0"

    this.myClanInfo = UnityClassUtils.ClanMgr.Instance.MyClanInfo

    if this.myClanInfo ~= nil then
        this.OnTeamChannelClick()
    else
        this.OnWorldChannelClick()
    end

--    if this.NewMessageObj.activeSelf then
--        this.NewMessageObj:SetActive(false)
--    end
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORLD_CHANNEL, this.OnWorldChannelClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FRIEND_CHANNEL, this.OnFriendChannelClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TEAM_CHANNEL, this.OnTeamChannelClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLOSE_CHAT_MAIN, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SEND_CHAT_MESSAGE, this.OnSendMessageClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_EMPTY, this.OnMaskButtonClick)
--    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_CLICK_NEW_MESSAGE, this.OnNewMessageButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TRANSLATE, this.OnTranslateClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_PANEL_JOIN_CLAN, this.OnJoinClanClick)
    
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_MESSAGE, this.RecieveNewMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_FURNITURE_UPDATE_FINISHED, this.RefreshSendBtnState)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_TRANSLATE, this.RefreshTranslate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_REFRESH_CELL_FINISHED, this.AfterRefreshChatCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_CLAN_MESSAGE, this.RecieveNewClanMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_CLAN_TRANSLATE, this.RefreshClanTranslate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ENTER_CLAN_STATE_UPDATE, this.RefreshEnterClanState)
end

function M.UnRegisterMessage()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORLD_CHANNEL, this.OnWorldChannelClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_FRIEND_CHANNEL, this.OnFriendChannelClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TEAM_CHANNEL, this.OnTeamChannelClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_CHAT_MAIN, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SEND_CHAT_MESSAGE, this.OnSendMessageClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CHAT_EMPTY, this.OnMaskButtonClick)
--    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CHAT_CLICK_NEW_MESSAGE, this.OnNewMessageButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TRANSLATE, this.OnTranslateClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CHAT_PANEL_JOIN_CLAN, this.OnJoinClanClick)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RECEIVE_NEW_MESSAGE, this.RecieveNewMessage)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_FURNITURE_UPDATE_FINISHED, this.RefreshSendBtnState)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RECEIVE_TRANSLATE, this.RefreshTranslate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CHAT_REFRESH_CELL_FINISHED, this.AfterRefreshChatCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RECEIVE_NEW_CLAN_MESSAGE, this.RecieveNewClanMessage)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RECEIVE_CLAN_TRANSLATE, this.RefreshClanTranslate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_ENTER_CLAN_STATE_UPDATE, this.RefreshEnterClanState)
end

--function M.Update()
--    if this.newMessageNum > 0 
--        and this.tableHeight - this.baseCellHeight * 1.5 <= this.DispPanel.transform.localPosition.y + this.dispPanelOffY then
--        if this.NewMessageObj.activeSelf then
--            this.NewMessageObj:SetActive(false)
--        end
--        this.newMessageNum = 0
--    end
--end

function M.OnClose()
    this.ResetAllData()
    this.currentType = -1
    this.UnRegisterMessage()
end

function M.OnDestroy()

end

function M.ResetAllData()
    this.lastMsgTimestamp = "0"
    this.messageCurrentIndex = 0
    this.messageOriginalIndex = 0
    this.ItemHead = 1
    this.ItemTrail = 1

    local count = this.DispTable.transform.childCount
    if count > 0 then
        for i = count - 1, 0, -1 do
            NGUITools.DestroyImmediate(this.DispTable.transform:GetChild(i).gameObject)
        end
    end
    this.DispTable:Reposition()
    this.DispScrollView:ResetPosition()
    this.ItemTable = {}
end

function M.InitDispPanel(isOpen)
    --这个其实是Refresh
    if this.currentData == nil or this.currentData.Count <= 0 then
        UnityClassUtils.LogUtils.Debug("----------------RefreshDispPanel is Empty--------------------")
        return
    end
    -- local tempTotleJumpHeight = 0
    -- 为了在删除最上面一条时 能取到正确对应的数据 数据最大为51条 但是go最多50条
    local startIndex = this.currentData.Count > 50 and 1 or 0
    local endIndex = this.currentData.Count > 50 and 50 or this.currentData.Count - 1
    for i = startIndex, endIndex do
        if this.lastMsgTimestamp < tostring(this.currentData[i].time) then
            this.AddNewChatCellItem(this.currentData[i], isOpen)
            -- local newItemHeight = this.AddNewChatCellItem(this.currentData[i])
            -- UnityClassUtils.LogUtils.Debug("newItemHeight:"..tostring(newItemHeight))
            -- tempTotleJumpHeight = tempTotleJumpHeight + newItemHeight
            this.lastMsgTimestamp = tostring(this.currentData[i].time)
        end
    end
    -- if (nil ~= isOpen and isOpen) 
    --     or this.IsSelfCell 
    --     --不是很懂为什么会差个tempTotleJumpHeight
    --     or this.tableHeight - this.baseCellHeight * 2 - tempTotleJumpHeight < this.DispPanel.transform.localPosition.y + this.dispPanelOffY then
    --     this.JumpToDispButton(tempTotleJumpHeight)
    --     if this.NewMessageObj.activeSelf then
    --         this.NewMessageObj:SetActive(false)
    --         this.newMessageNum = 0
    --     end
    -- else
    --     this.tableHeight = this.tableHeight + tempTotleJumpHeight
    --     if not this.NewMessageObj.activeSelf then
    --         this.NewMessageObj:SetActive(true)
    --     end
    --     this.newMessageNum = this.newMessageNum + 1
    --     this.NewMessageNumLabel.text = UnityClassUtils.LanguageString.GetLang("1001011", this.newMessageNum)
    -- end
end

function M.RecieveNewMessage(msg)
    if this.currentType ~= 0 then
        return
    end
    
    this.InitDispPanel(false)
end

function M.RecieveNewClanMessage(msg)
    if this.currentType ~= 1 or this.myClanInfo == nil then
        return
    end

    this.InitDispPanel(false)
end

function M.AddNewChatCellItem(data, isOpen)
    local chatCellTemplate = this.OtherChatCellTemplate
    local isSelfCell = data.ID == tostring(UnityClassUtils.GameDataMgr.Instance.myId)
    if isSelfCell then
        chatCellTemplate = this.SelfChatCellTemplate
    end
    local tempDestroyCellHeight = 0
    if this.ItemTrail - this.ItemHead >= 50 then
        local tempDestroyObj = this.ItemTable[1]
        table.remove(this.ItemTable, this.ItemHead)
        --this.ItemHead = this.ItemHead + 1
        this.ItemTrail = this.ItemTrail - 1
        local tempDestroyCellLabel = nil
        local tempDestroyCellTranslateLabel = nil
        local isMyCell = this.currentData[0].ID == tostring(UnityClassUtils.GameDataMgr.Instance.myId)
        if nil == tempDestroyObj and false == isMyCell then
            tempDestroyCellLabel = UIUtils.FindChildComponent(tempDestroyObj, "ChatBG/GameObject/Table/ChatLabel", UILabel)
            tempDestroyCellTranslateLabel = UIUtils.FindChildComponent(tempDestroyObj, "ChatBG/GameObject/Table/Translation/ChatLabel", UILabel)
            tempDestroyCellHeight = tempDestroyCellLabel.height + tempDestroyCellTranslateLabel.height + this.baseCellHeight
        elseif nil == tempDestroyObj and true == isMyCell then
            tempDestroyCellLabel = UIUtils.FindChildComponent(tempDestroyObj, "ChatBG/ChatLabel", UILabel)
            tempDestroyCellHeight = tempDestroyCellLabel.height + this.baseCellHeight
        end
        NGUITools.Destroy(tempDestroyObj)
    end
    local obj = NGUITools.AddChild(this.DispTable.gameObject, chatCellTemplate)
    table.insert(this.ItemTable, this.ItemTrail, obj)
    --UnityClassUtils.LogUtils.Debug("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
    --UnityClassUtils.LogUtils.Debug(this.ItemTrail)
    --UnityClassUtils.LogUtils.Debug(this.ItemHead)
    this.ItemTrail = this.ItemTrail + 1
    --此id用于记录点击翻译，点击时能知道玩家点的是哪个
    this.messageCurrentIndex = this.messageCurrentIndex + 1
    if false == isSelfCell then
        local newCellTranslateButton = UIUtils.FindChildGo(obj, "ChatBG/Btn_Translation")
        newCellTranslateButton.name = tostring(this.messageCurrentIndex)
    end
    -- local originCellTranslateButton = UIUtils.FindChildGo(this.ItemTable[1], "ChatBG/GameObject/Btn_Translation")
    -- this.messageOriginalIndex = tonumber(originCellTranslateButton.name)
    this.messageOriginalIndex = this.messageCurrentIndex - (this.ItemTrail - 1) + 1
    local resetPos = false
    if isOpen then
        resetPos = true
    else
        resetPos = isSelfCell
    end
    this.RefreshChatCell(obj, data, isSelfCell, this.messageCurrentIndex, resetPos, tempDestroyCellHeight)
    -- return this.RefreshChatCell(obj, data, isSelfCell, this.messageCurrentIndex) - tempDestroyCellHeight
end

function M.AfterRefreshChatCell(msg)
    local chatCellObj = msg.Body[0]
    local isSelf = msg.Body[1]
    local tempTotleJumpHeight = msg.Body[2]
    local NameLabel = UIUtils.FindChildComponent(chatCellObj, "NameLabel", UILabel)
    if false == isSelf then 
        local ChatCellTable = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table", UITable)
        ChatCellTable:Reposition()
    end
    this.DispTable:Reposition()
    if tonumber(tempTotleJumpHeight) > -0.000001 and tonumber(tempTotleJumpHeight) < 0.000001 then

    else
        this.DispScrollView:ResetPosition()
    end
    if isSelf then 
        local ChatCellLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/ChatLabel", UILabel)
        local bc = NameLabel.gameObject:GetComponent(typeof(UnityEngine.BoxCollider))
        --8是Label单行16的一半。偷个懒，要出包啦
        bc.center = Vector3.New(bc.center.x, bc.center.y - ChatCellLabel.height / 2 + 8, 0)
        bc.size = Vector3.New(bc.size.x, ChatCellLabel.height + this.baseCellHeight, 0)
    else
        local ChatCellLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/ChatLabel", UILabel)
        local ChatCellTranslateLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/Translation/ChatLabel", UILabel)
        local bc = NameLabel.gameObject:GetComponent(typeof(UnityEngine.BoxCollider))
        --8是Label单行16的一半。偷个懒，要出包啦
        bc.center = Vector3.New(bc.center.x, bc.center.y - (ChatCellLabel.height + ChatCellTranslateLabel.height) / 2 + 8, 0)
        bc.size = Vector3.New(bc.size.x, ChatCellLabel.height + ChatCellTranslateLabel.height + this.baseCellHeight, 0)
    end

    -- if (nil ~= isOpen and isOpen) 
    --     or this.IsSelfCell 
    --     --不是很懂为什么会差个tempTotleJumpHeight
    --     or this.tableHeight - this.baseCellHeight * 2 - tempTotleJumpHeight < this.DispPanel.transform.localPosition.y + this.dispPanelOffY then
    --     this.JumpToDispButton(tempTotleJumpHeight)
    --     if this.NewMessageObj.activeSelf then
    --         this.NewMessageObj:SetActive(false)
    --         this.newMessageNum = 0
    --     end
    -- else
    --     this.tableHeight = this.tableHeight + tempTotleJumpHeight
    --     if not this.NewMessageObj.activeSelf then
    --         this.NewMessageObj:SetActive(true)
    --     end
    --     this.newMessageNum = this.newMessageNum + 1
    --     this.NewMessageNumLabel.text = UnityClassUtils.LanguageString.GetLang("1001011", this.newMessageNum)
    -- end
end

function M.RefreshChatCell(chatCellObj, data, isSelf, index, resetPos, tempDestroyCellHeight)
    --判空什么的丢外面
    --typeof(data) == UnityClassUtils.ChatMsgModel
    if isSelf then
        local HeadPortrait = UIUtils.FindChildComponent(chatCellObj, "HeadPortrait", UISprite)
        local NameLabel = UIUtils.FindChildComponent(chatCellObj, "NameLabel", UILabel)
        local ChatCellBG = UIUtils.FindChildComponent(chatCellObj, "ChatBG", UISprite)
        local ChatCellLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/ChatLabel", UILabel)
        local Timelabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/timeLabel", UILabel)

        --HeadPortrait.spriteName = 
        NameLabel.text = data.Name
        ChatCellLabel.text = data.Message
        Timelabel.text = UnityClassUtils.ChatController.Instance:GetTimeStringByData(data)
        --得先改label再根据label去修改BG
        --ChatCellBG.
        --然后因为Enum的关系，咱就很无耻的丢给C#去玩啦
        UnityClassUtils.ChatController.Instance:ResetChatCell(chatCellObj, isSelf, index, resetPos, tempDestroyCellHeight)
        -- this.DispTable:Reposition()
        -- local bc = NameLabel.gameObject:GetComponent(typeof(UnityEngine.BoxCollider))
        -- --8是Label单行16的一半。偷个懒，要出包啦
        -- bc.center = Vector3.New(bc.center.x, bc.center.y - ChatCellLabel.height / 2 + 8, 0)
        -- bc.size = Vector3.New(bc.size.x, ChatCellLabel.height + this.baseCellHeight, 0)
        -- return ChatCellLabel.height + this.baseCellHeight
    else
        local HeadPortrait = UIUtils.FindChildComponent(chatCellObj, "HeadPortrait", UISprite)
        local NameLabel = UIUtils.FindChildComponent(chatCellObj, "NameLabel", UILabel)
        local ChatCellBG = UIUtils.FindChildComponent(chatCellObj, "ChatBG", UISprite)
        local ChatCellTable = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table", UITable)
        local ChatCellLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/ChatLabel", UILabel)
        local ChatCellTranslateLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/Translation/ChatLabel", UILabel)
        local Timelabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/timeLabel", UILabel)

        if data.ID == "-1" then
            HeadPortrait.gameObject:SetActive(false)
        else
            HeadPortrait.gameObject:SetActive(true)
        end

        --HeadPortrait.spriteName = 
        NameLabel.text = data.Name
        ChatCellLabel.text = data.Message
        ChatCellTranslateLabel.text = data.TranslateMessage
        Timelabel.text = UnityClassUtils.ChatController.Instance:GetTimeStringByData(data)
        --得先改label再根据label去修改BG
        --ChatCellBG.
        --然后因为Enum的关系，咱就很无耻的丢给C#去玩啦
        UnityClassUtils.ChatController.Instance:ResetChatCell(chatCellObj, isSelf, index, resetPos, tempDestroyCellHeight)
        -- ChatCellTable:Reposition()
        -- this.DispTable:Reposition()
        -- local bc = NameLabel.gameObject:GetComponent(typeof(UnityEngine.BoxCollider))
        -- --8是Label单行16的一半。偷个懒，要出包啦
        -- bc.center = Vector3.New(bc.center.x, bc.center.y - (ChatCellLabel.height + ChatCellTranslateLabel.height) / 2 + 8, 0)
        -- bc.size = Vector3.New(bc.size.x, ChatCellLabel.height + ChatCellTranslateLabel.height + this.baseCellHeight, 0)
        -- return ChatCellLabel.height + ChatCellTranslateLabel.height + this.baseCellHeight
    end
end

--function M.JumpToDispButton(newItemHeight)
--    this.tableHeight = this.tableHeight + newItemHeight
--    if this.tableHeight > this.DispPanel:GetViewSize().y then
--        -- local tempOffset = this.DispPanel.clipOffset
--        -- this.DispPanel.clipOffset = Vector2.New(tempOffset.x, this.DispPanel:GetViewSize().y - this.tableHeight)
--        local tempPosition = this.DispPanel.transform.localPosition
--        -- this.DispPanel.transform.localPosition = Vector3.New(tempPosition.x, this.tableHeight - this.DispPanel:GetViewSize().y + 15, tempPosition.z)
--        if this.DispSpringPanel ~= nil then
--            this.DispSpringPanel.target = Vector3.New(tempPosition.x, this.tableHeight - this.DispPanel:GetViewSize().y, tempPosition.z)
--            this.DispSpringPanel.enabled = true
--        end
--    end
--end

function M.RefreshSendBtnState()
    if UnityClassUtils.FurnitureMgr.Instance:JudgeShowChatMain() then
        this.canSendMessage = true
        if this.currentType == 1 and this.myClanInfo == nil then
            this.SendIcon.spriteName = UnityClassUtils.ButtonGrayBgName
        else
            this.SendIcon.spriteName = UnityClassUtils.ButtonBlueBgName
        end
    else
        this.canSendMessage = false
        this.SendIcon.spriteName = UnityClassUtils.ButtonGrayBgName
    end
end

function M.RefreshEnterClanState()
    this.myClanInfo = UnityClassUtils.ClanMgr.Instance.MyClanInfo
    
    if this.currentType ~= 1 then
        return
    end

    this.RefreshSendBtnState()
    this.ResetAllData()

    if this.myClanInfo == nil then
        if not this.NoClanPanelGo.activeSelf then
            this.NoClanPanelGo:SetActive(true)
        end
        if this.DispPanel.gameObject.activeSelf then
            this.DispPanel.gameObject:SetActive(false)
        end
    else
        if this.NoClanPanelGo.activeSelf then
            this.NoClanPanelGo:SetActive(false)
        end
        if not this.DispPanel.gameObject.activeSelf then
            this.DispPanel.gameObject:SetActive(true)
        end
        this.InitDispPanel(true)
    end
end

--Button

function M.OnWorldChannelClick()
    if this.currentType == 0 then
        return
    end
    
    if this.NoClanPanelGo.activeSelf then
        this.NoClanPanelGo:SetActive(false)
    end
    if not this.DispPanel.gameObject.activeSelf then
        this.DispPanel.gameObject:SetActive(true)
    end
    this.ResetAllData()
    this.currentType = 0
    this.WorldToggle.value = true
    this.currentData = this.worldData
    this.RefreshSendBtnState()
    this.InitDispPanel(true)
end

function M.OnTeamChannelClick()
    if this.currentType == 1 then
        return
    end

    this.ResetAllData()
    this.currentType = 1
    this.ClanToggle.value = true
    this.currentData = this.clanData
    this.RefreshSendBtnState()
    if this.myClanInfo == nil then
        if not this.NoClanPanelGo.activeSelf then
            this.NoClanPanelGo:SetActive(true)
        end
        if this.DispPanel.gameObject.activeSelf then
            this.DispPanel.gameObject:SetActive(false)
        end
    else
        if this.NoClanPanelGo.activeSelf then
            this.NoClanPanelGo:SetActive(false)
        end
        if not this.DispPanel.gameObject.activeSelf then
            this.DispPanel.gameObject:SetActive(true)
        end
        this.InitDispPanel(true)
    end
end

function M.OnFriendChannelClick()
    if nil ~= GuiMgr.Instance.bubbleMsgPanel then
    GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, UnityClassUtils.LanguageString.GetLang("1000367"))
    end
end

function M.OnCloseButtonClick()
    
    PanelManager.Close(PanelId.CHAT_MAIN, nil)
    --UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
end

function M.OnSendMessageClick()
    --判空
    if not this.canSendMessage then
        local tempContent = UnityClassUtils.LanguageString.GetLang("1000368")
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, tempContent)
        return
    end

    if this.currentType == 1 and this.myClanInfo == nil then
        return
    end

    local messageContent = this.InputLabel.text
    if nil == messageContent or "" == messageContent or "TYPE..." == messageContent then
        UnityClassUtils.LogUtils.Debug("----------------OnSendMessageClick Message Empty---------------------")
        return
    end
    -- UnityClassUtils.LogUtils.Debug(messageContent)
    UnityClassUtils.ChatController.Instance:SendCountryMessage(messageContent, this.currentType)
    this.UIInput.value = ""
    this.InputLabel.text = ""
end

function M.OnMaskButtonClick()

end
--function M.OnNewMessageButtonClick()
--    if this.NewMessageObj.activeSelf then
--        this.NewMessageObj:SetActive(false)
--    end
--    this.newMessageNum = 0
--    this.JumpToDispButton(0)
--end

function M.OnJoinClanClick()
    this.OnCloseButtonClick()
    PanelManager.CheckShow(PanelId.UNION_ESTABLISH_PANEL)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.FRONT)
end

function M.OnTranslateClick(msg)
    local clickedCellIndex = tonumber(msg.target.name)
    if clickedCellIndex < this.messageOriginalIndex then
        return
    end

    local tempOffset = this.currentData.Count > 50 and 1 or 0
    local clickedData = this.currentData[clickedCellIndex - this.messageOriginalIndex + tempOffset]--多存了一条，加1（条件：总量大于50）
    local chatCellObj = this.ItemTable[clickedCellIndex - this.messageOriginalIndex + 1]
    local ChatCellTable = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table", UITable)
    local ChatTranslationObj = UIUtils.FindChildGo(chatCellObj, "ChatBG/GameObject/Table/Translation")
    local ChatCellTranslateLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/Translation/ChatLabel", UILabel)
    if false == ChatTranslationObj.activeSelf then
        ChatTranslationObj:SetActive(true)
    end
    if msg.target.activeSelf then
        msg.target:SetActive(false)
    end
    ChatCellTranslateLabel.text = clickedData.TranslateMessage
    this.RefreshChatCell(chatCellObj, clickedData, false, clickedCellIndex, false, 0)
    -- ChatCellTable:Reposition()
    -- this.DispTable:Reposition()  
end

function M.RefreshTranslate(msg)
    if this.currentType ~= 0 then
        return
    end

    this.OnGetTranslate(msg)
end

function M.RefreshClanTranslate(msg)
    if this.currentType ~= 1 or this.myClanInfo == nil then
        return
    end

    this.OnGetTranslate(msg)
end

function M.OnGetTranslate(msg)
    local updateCellIndex = tonumber(msg.Body)
    local chatCellObj = this.ItemTable[updateCellIndex]
    if (chatCellObj == nil) then
        return
    end

    local tempOffset = this.currentData.Count > 50 and 1 or 0
    local data = this.currentData[updateCellIndex - 1 + tempOffset]--多存了一条，加1（条件：总量大于50）
    local NameLabel = UIUtils.FindChildComponent(chatCellObj, "NameLabel", UILabel)
    -- local ChatCellTable = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table", UITable)
    -- local ChatCellLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/ChatLabel", UILabel)
    local ChatCellTranslateLabel = UIUtils.FindChildComponent(chatCellObj, "ChatBG/GameObject/Table/Translation/ChatLabel", UILabel)
    ChatCellTranslateLabel.text = data.TranslateMessage
    this.RefreshChatCell(chatCellObj, data, false, updateCellIndex - 1 + this.messageOriginalIndex, false, 0)
    -- ChatCellTable:Reposition()
    -- this.DispTable:Reposition()        
    -- local bc = NameLabel.gameObject:GetComponent(typeof(UnityEngine.BoxCollider))
    -- --8是Label单行16的一半。偷个懒，要出包啦
    -- bc.center = Vector3.New(bc.center.x, bc.center.y - (ChatCellLabel.height + ChatCellTranslateLabel.height) / 2 + 8, 0)
    -- bc.size = Vector3.New(bc.size.x, ChatCellLabel.height + ChatCellTranslateLabel.height + this.baseCellHeight, 0)
end

return MainChatWindowPanel