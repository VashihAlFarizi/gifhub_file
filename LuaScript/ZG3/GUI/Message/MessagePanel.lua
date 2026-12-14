local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GuiUtils = ZG3.Utils.GuiUtils
local MessageManager = require("ZG3/Manager/MessageManager")
local UnityApplication = UnityEngine.Application
local MessagePanel = 
{
}
local M = MessagePanel
local this = MessagePanel


function M.Awake(go)
    this.obj = go
    this.MessagePanelBG = UIUtils.FindChildComponent(go, "MessageBG", UISprite)

    this.TopBGObj = UIUtils.FindChildGo(go, "MessageBG/TopBG")
    this.TopLabel = UIUtils.FindChildComponent(go, "MessageBG/TopBG/TopLabel", UILabel)
    
    this.OneButtonObj = UIUtils.FindChildGo(go, "MessageBG/BottomObj/OneButtonObj")
    this.OneConfirmBtnLabel = UIUtils.FindChildComponent(go, "MessageBG/BottomObj/OneButtonObj/OkButtonBG/OkLabel", UILabel)

    this.TwoButtonObj = UIUtils.FindChildGo(go, "MessageBG/BottomObj/TwoButtonObj")
    this.TwoConfirmBtnLabel = UIUtils.FindChildComponent(go, "MessageBG/BottomObj/TwoButtonObj/OkButtonBG/OkLabel", UILabel)
    this.TwoCancelBtnLabel = UIUtils.FindChildComponent(go, "MessageBG/BottomObj/TwoButtonObj/CancelButtonBG/CancelLabel", UILabel)

    this.ContentLabel = UIUtils.FindChildComponent(go, "MessageBG/MessageLabel", UILabel)
    this.URLLabel = UIUtils.FindChildComponent(go, "MessageBG/BottomObj/HyperlinkLabel", UILabel)

    this.luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))

    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_COMFIRM, this.OnComfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_CLOSE, this.OnCloseButtonClick)

    PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_LOGIN_URL_INFO, this.LoginURLInfo)

    PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_LOGIN_APP_UPDATE_CONFIRM, this.AppUpdateConfirm)
    PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_LOGIN_APP_UPDATE_SKIP, this.AppUpdateCancle)

    PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_EXIT_GAME_CONFIRM, this.ExitGameConfirm)
    PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_EXIT_GAME_CANCEL_TOBINDACCOUNT, this.CancelExitToBind)
	PanelMsgManager.RegisterHandler(this.luaComp, EventConstants.MESSAGE_ON_GETITEM_TO_OPEN_MAILBOX, this.OnOpenMailBox)
	

--constant
    this.BaseLabelHeight = 72
    this.BaseUrlHeight = 2
    this.BaseBGHeight = 250

    this.DefaultConfirmLabel = "1000241"
    this.DefaultCancelLabel = "1000242"
end

function M.Initialize()

end

--C# 得把参数填满诶
--msg.Body 想参数喽
--[1]   string  TitleContent
--[2]   bool    isOneOrTwoBtn   true == one, false == two
--[3]   string  LabelContent
--[4]   string  ConfirmMessage
--[5]   string  CancelMessage
--[6]   bool    isShowURL
--[7]   string  URLContent
--[8]   string  targetURL
--[9]   string  confirmBtnLabel
--[10]  string  cancelBtnLabel
--[11]  string  LabelContentParam1
--[12]  string  LabelContentParam2
--[13]  string  LabelContentParam3
--[14]  bool  noCloseMessagePanel

--但是它并不跑OnShow的呀
--突然意识到，这个货，只能同时存在一个？嘛。以后再说啦
function M.OnShow(msg)

    if nil == msg.Body then
        UnityClassUtils.LogUtils.Debug("[MessagePanel] OnShow Error nil value")
        return
    end

--[[    UnityClassUtils.LogUtils.Debug("!!!!!!!!----------------------------------")
    UnityClassUtils.LogUtils.Debug(msg.Body[1])
    UnityClassUtils.LogUtils.Debug(msg.Body[2])
    UnityClassUtils.LogUtils.Debug(msg.Body[3])
    UnityClassUtils.LogUtils.Debug(msg.Body[4])
    UnityClassUtils.LogUtils.Debug(msg.Body[5])
    UnityClassUtils.LogUtils.Debug(msg.Body[6])
    UnityClassUtils.LogUtils.Debug(msg.Body[7])
    UnityClassUtils.LogUtils.Debug(msg.Body[8])
    UnityClassUtils.LogUtils.Debug(msg.Body[9])
    UnityClassUtils.LogUtils.Debug(msg.Body[10])
    UnityClassUtils.LogUtils.Debug(msg.Body[11])
    UnityClassUtils.LogUtils.Debug(msg.Body[12])
    UnityClassUtils.LogUtils.Debug(msg.Body[13])
    UnityClassUtils.LogUtils.Debug(msg.Body[14])
]]

--基础显示设置
    this.isOneOrTwoBtn = msg.Body[2]
    this.TopLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[1]))
    if msg.Body[11] ~= nil then
        if msg.Body[12] == nil then
            this.ContentLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[3]), msg.Body[11])
        else
            if msg.Body[13] == nil then
                this.ContentLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[3]), msg.Body[11], msg.Body[12])
            else
                this.ContentLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[3]), msg.Body[11], msg.Body[12], msg.Body[13])
            end
        end
    else
        this.ContentLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[3]))
    end

    if this.OneButtonObj.activeSelf ~= msg.Body[2] then
        this.OneButtonObj:SetActive(msg.Body[2])
    end
    if this.TwoButtonObj.activeSelf == msg.Body[2] then
        this.TwoButtonObj:SetActive(not msg.Body[2])
    end
    if this.URLLabel.gameObject.activeSelf ~= msg.Body[6] then
        this.URLLabel.gameObject:SetActive(msg.Body[6])
    end

--事件
    this.confirmMessageID = msg.Body[4]
    this.cancelMessageID = msg.Body[5]
    if msg.Body[6] then
        PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_URL, this.OnURLButtonClick)
        if msg.Body[7] ~= nil or msg.Body[7] == "" then
            this.URLLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[7]))
        end
    else
        this.URLLabel.text = ""
    end

    if msg.Body[8] ~= nil then
        this.targetURL = msg.Body[8]
    end
--BtnLabel
    if msg.Body[2] then
        if msg.Body[9] == nil then
            this.OneConfirmBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(this.DefaultConfirmLabel))
        else
            this.OneConfirmBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[9]))
        end
    else
        if msg.Body[9] == nil then
            this.TwoConfirmBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(this.DefaultConfirmLabel))
        else
            this.TwoConfirmBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[9]))
        end
        if msg.Body[10] == nil then
            this.TwoCancelBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(this.DefaultCancelLabel))
        else
            this.TwoCancelBtnLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(msg.Body[10]))
        end
    end

    this.noCloseMessagePanel = msg.Body[14]

--看TipsPanel设置Message高度
    --this.SetPanelSize()
end

function M.Start()

end


function M.Update()

end

function M.OnDestroy()
    this.confirmMessageID = nil
    this.cancelMessageID = nil
    this.targetURL = nil
    this.noCloseMessagePanel = nil
end

function M.SetPanelSize()
--开始不怎么复杂但是很讨厌的计算
    local deltaHeight = this.ContentLabel.height - this.BaseLabelHeight + this.URLLabel.height - this.BaseUrlHeight
    this.MessagePanelBG.height = this.BaseBGHeight + deltaHeight 


end

function M.OnComfirmButtonClick()
    --UnityClassUtils.ZG3Main.Instance.canEnterGame = true    --写死先，复用什么的以后再说
    
    -- --由于4000消息废除，先暂时用unity退出,改写ameDataMgr c#中
    -- if this.confirmMessageID == 4000 then
    --     UnityClassUtils.LogUtils.Debug("this.confirmMessageID : "..this.confirmMessageID)
    --     UnityApplication.Quit()
    -- end
    if this.confirmMessageID ~= nil then
        UnityClassUtils.LogUtils.Debug("confirmMessageID:"..this.confirmMessageID)
        MessageManager.SendMessage(this.confirmMessageID, nil)
    end

    if this.noCloseMessagePanel ~= true then
        PanelManager.Close(PanelId.MESSAGE)
    end
end

function M.OnCloseButtonClick()
    --UnityClassUtils.ZG3Main.Instance.canEnterGame = true    --写死先，复用什么的以后再说
    if this.isOneOrTwoBtn then
        this.OnComfirmButtonClick()
        return
    end

    if this.cancelMessageID ~= nil then
        UnityClassUtils.LogUtils.Debug("this.cancelMessageID : "..this.cancelMessageID)
        MessageManager.SendMessage(this.cancelMessageID, nil)
    end
    PanelManager.Close(PanelId.MESSAGE)
end

function M.OnURLButtonClick()
    --否则fb粉丝页回来进不了游戏
    if this.targetURL == nil then
        UnityClassUtils.Application.OpenURL("https://www.facebook.com/Zgirls-II-Last-One-123777631654196/")
    else
        UnityClassUtils.Application.OpenURL(this.targetURL)
    end

    --this.LoginURLInfo()
    --PanelManager.Close(PanelId.MESSAGE)
    --this.OnComfirmButtonClick()
end

function M.OnOpenMailBox()
	--打开邮箱
	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
	PanelManager.CheckShow(PanelId.SHOP_MAIN, true)
end


--这里开始是各种MeeagePanel的回调哟。虽然很可能会分散在各个地方
function M.LoginURLInfo()
    UnityClassUtils.ZG3Main.Instance.canEnterGame = true
    --PanelManager.Close(PanelId.MESSAGE)
end

function M.AppUpdateConfirm()
    if this.targetURL == nil then
        UnityClassUtils.Application.OpenURL("https://play.google.com/store/apps/details?id=com.starring.zgirls2")
    else
        UnityClassUtils.Application.OpenURL(this.targetURL)
    end
end

function M.AppUpdateCancle()
    UnityClassUtils.ZG3Main.Instance.isAppUpdateFlag = 0
end

function M.ExitGameConfirm()
    UnityClassUtils.GameDataMgr:QuitGame()
end

function M.CancelExitToBind()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.SYSTEMSETTING)
end

return MessagePanel