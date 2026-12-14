local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local Utils = require('ZG3/Utils/Utils')
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local LanguageString = ZG3.Language.LanguageString
local GuiUtils = ZG3.Utils.GuiUtils
local ShopMain = require("ZG3/GUI/Shop/UIShopMainPanel")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance

local ChatEjectPanel = 
{
	isChatDialog = false
}
local M = ChatEjectPanel
local this = ChatEjectPanel

function M.Awake(go)

	this.TitleLabel = go.transform:Find("PlacementBG/PlacementTopBG/PropLabel"):GetComponent(typeof(UILabel))
	--文字
	this.tipContentLabel = go.transform:Find("PlacementBG/Label"):GetComponent(typeof(UILabel))
	--图片
	this.tipImgSpr = go.transform:Find("PlacementBG/PropBG/Prop"):GetComponent(typeof(UISprite))

	this.ConfirmButtonLabel = go.transform:Find("PlacementBG/Btn_Confirm/Btn_Label"):GetComponent(typeof(UILabel))


    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_EJECT_CLOSE, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_EJECT_CLOSE_WITHOUT_MESSAGE, this.OnCloseButtonClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_CHAT, this.ChatMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_OUT, this.OutMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_CHECK_ENTER_RAID, this.CheckEnterRaid)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE, this.CheckPetHouse)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE_CLOSE, this.CheckPetHouseClose)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_LACK_MONEY, this.LackMoneyMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_WORLD_LACK_MONEY, this.WorldLackMoneyMessage)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CHAT_EJECT_SHOP_LACK_MONEY, this.ShopLackMoneyMessage)

end

function M.Initialize()

end

--[[
[1]   string  TitleContent
[2]	  string  ItemConfigID
[3]   string  LabelContent
[4]   string  ConfirmBtnLabel
[5]   string  ConfirmMessage
[6]   string  ContentParam_1
[7]   var     MessageParam_1
[8]   string  CloseMessage
]]
function M.OnShow(msg)
    if nil == msg.Body then
    	return
    end
    this.TitleLabel.text = LanguageString.GetLang(msg.data[1])
    --之后改
    UnityClassUtils.SetSprite(this.tipImgSpr, msg.data[2])
    this.tipContentLabel.text = LanguageString.GetLang(msg.data[3], msg.data[6])
    this.ConfirmButtonLabel.text = LanguageString.GetLang(msg.data[4])
    this.confirmMessageID = msg.data[5]
    this.messageParam_1 = msg.data[7]
    this.closeMessageID = msg.data[8]
end

function M.Start()

end

function M.Update()

end

function M.OnDestroy()

end

--Button
function M.OnConfirmButtonClick()
    if nil ~= this.confirmMessageID and this.confirmMessageID ~= "" then
        MessageManager.SendMessage(this.confirmMessageID, nil)
    end
    PanelManager.Close(PanelId.CHAT_MESSAGE, nil)
end


function M.OnCloseButtonClick()
    if nil ~= this.closeMessageID and this.closeMessageID ~= "" then
        MessageManager.SendMessage(this.closeMessageID, nil)
    end
    PanelManager.Close(PanelId.CHAT_MESSAGE, nil)
end

function M.ChatMessage()

    local itemId = UnityClassUtils.GameConfig.UnlockChatFurniture
    local bpId = 0
    local itemCfg = UnityClassUtils.ItemConfig.GetConfig(itemId)
        if itemCfg ~= nil then
            bpId = itemCfg.BluePrintId
        end
    -- print(itemId.."|"..bpId)
    local radio = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(itemId, 1)
    if Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId) then
        if radio then
            BuildModeMgr:Enter(itemId) 
        else
            --在家但是背包没有电台
            if bpId>0 then
                GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
                PanelManager.CheckShow(PanelId.BLUEPRINT, bpId)
            end
        end
    else
        --有 不在家
        if radio then 
            local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1001671")
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
        else
            --不在家但是背包没有电台
            if bpId>0 then
                GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
                PanelManager.CheckShow(PanelId.BLUEPRINT, bpId)
            end
        end
        
    end   
end

function M.OutMessage()
	--UnityClassUtils.GatherMgr:GoToWorld()
end

function M.CheckEnterRaid()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.BLUEPRINT, this.messageParam_1)
end

function M.CheckPetHouse()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.Close(PanelId.BAG)
    PanelManager.CheckShow(PanelId.BLUEPRINT, this.messageParam_1)
end

function M.CheckPetHouseClose()
    --GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
end

function M.LackMoneyMessage()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
    end
end

function M.WorldLackMoneyMessage()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
    end
end

function M.ShopLackMoneyMessage()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        if nil == UnityClassUtils.ShopMain then
            PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        else
            UnityClassUtils.ShopMain.OnClickTab(3)
        end
    end
end
return ChatEjectPanel