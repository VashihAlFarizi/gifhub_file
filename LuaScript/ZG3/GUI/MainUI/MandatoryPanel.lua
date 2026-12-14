local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local TimeMgr = ZG3.Manager.TimeManager.Instance
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local TimeUtils = ZG3.Utils.TimeUtils
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GuiUtils = ZG3.Utils.GuiUtils
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local GuiMgr = ZG3.GUI.GuiMgr
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")


local MandatoryPanel ={

}

local  M = MandatoryPanel
local this = MandatoryPanel

function M.Awake(go)
    this.obj = go
    this.ProMptBG = go.transform:Find("ProMptBG")
    this.SurvivalBG = go.transform:Find("SurvivalBG")
    this.BtnGet = go.transform:Find("SurvivalBG/BtnReceive")
    this.BtnGetComp = this.BtnGet:GetComponent(typeof(UIButton))
    this.BtnGetLabel = go.transform:Find("SurvivalBG/BtnReceive/ReceiveLabel"):GetComponent(typeof(UILabel))
    this.BtnGetLabel.text = UnityClassUtils.LanguageString.GetLang("1001829",tostring(UnityClassUtils.GameConfig.ManualFreeEnergyNum))
    
    this.ProMptBGBtnGetLabel = go.transform:Find("ProMptBG/Btn_Get/CancelLabel"):GetComponent(typeof(UILabel))
    this.ProMptBGBtnGetLabel.text = UnityClassUtils.LanguageString.GetLang("1001830")

    this.BtnClose = go.transform:Find("SurvivalBG/BtnClose")
    
    this.ReceiveLabel = this.BtnGet.transform:Find("ReceiveLabel"):GetComponent(typeof(UILabel))
    this.BtnPoint = this.SurvivalBG.transform:Find("BtnPoint")
    this.LeftTimeLabel = this.BtnPoint.transform:Find("Label"):GetComponent(typeof(UILabel))
    this.State = 0 -- 0 默认 1 可领取  2 已经领取 
    this.LeftTime=0
    
    this.tip0 = this.SurvivalBG.transform:Find("Dialogue01")
    this.tip0Label = this.tip0.transform:Find("DialogueBG/Label"):GetComponent(typeof(UILabel))
    this.tip1 = this.SurvivalBG.transform:Find("Dialogue02")
    this.tip1Label = this.tip1.transform:Find("DialogueBG/Label"):GetComponent(typeof(UILabel))
    this.tip2 = this.SurvivalBG.transform:Find("Dialogue03")
    this.tip2Label = this.tip2.transform:Find("DialogueBG/Label"):GetComponent(typeof(UILabel))

    this.ObjTips ={}
    this.ObjTips[1] = this.tip0;
    this.ObjTips[2] = this.tip1;
    this.ObjTips[3] = this.tip2;

    this.ObjTipLabels ={}
    this.ObjTipLabels[1] = this.tip0Label;
    this.ObjTipLabels[2] = this.tip1Label;
    this.ObjTipLabels[3] = this.tip2Label;

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLOSE_MANDATORY, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_GET_MANDATORY, this.OnClickGetEnergy)
    
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CANCEL_MANDATORY, this.OnCloseCancelClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOW_MANDATORY_PANEL, this.OnOpenMandatoryPanel)
   
    MessageManager.AddMessageListener(EventConstants.MESSAGE_MANDATORY_GET_ENERGY,this.OnGetEnergySuccess)

end

function M.RefreshUi(path)

    if path ==1 then
        --体力不足的提示
        this.ProMptBG.gameObject:SetActive(true)
        this.SurvivalBG.gameObject:SetActive(false)
    elseif path ==2 then
        this.ShowTips()
    end
end
function M.ShowTips()
    --世界入口 或者 体力不足提示跳转
    this.ProMptBG.gameObject:SetActive(false)
    this.SurvivalBG.gameObject:SetActive(true)
    local energyInfo = GameDataMgr.energyInfo
    --新手礼包可领取的次数
    local freeTime=UnityClassUtils.GameConfig.ManualFreeEnergyTimes
    --print("GetByTutorialTime"..GameDataMgr.GetEnergyByTutorialTime)
    if GameDataMgr.GetEnergyByTutorialTime<freeTime  then
        --可领取
        this.State = 1
        --this.UnityClassUtils.LanguageString.GetLang("1001552") --领取1001829
        --todo 倒计时 
        this.BtnClose.gameObject:SetActive(false)
        this.BtnGet.gameObject:SetActive(true)
        this.BtnPoint.gameObject:SetActive(true)
        this.BtnGetComp.isEnabled = false
        if(this.LeftTime<=0) then
            this.LeftTime = UnityClassUtils.GameConfig.ManualCountdown
            this.LeftTimeLabel.text = this.LeftTime;
            this.TickTimer=CoroutineMgr.StartCoroutine(this.Tick)
        end
    else
        --已经领取
        this.State = 2
        this.BtnClose.gameObject:SetActive(true)
        this.BtnGet.gameObject:SetActive(false)
        this.BtnPoint.gameObject:SetActive(false)
        --UnityClassUtils.LanguageString.GetLang("1000161") --确定
    end
end

function M.Tick()
    -- UnityClassUtils.LogUtils.Debug("1 fillAmount:"..this.currentProgress)
    while this.LeftTime>0 do
        local yield = coroutine.yield
        yield(WaitableUtils.WaitTime(1))
        this.LeftTime = this.LeftTime-1;
        --print("LeftTime"..this.LeftTime)
        if(this.LeftTime>0) then
            if(this.BtnPoint~=nil) then
                this.BtnPoint.gameObject:SetActive(true)
            end
            if(this.LeftTimeLabel.text~=nil) then
                this.LeftTimeLabel.text = this.LeftTime;
            end
        else
            if(this.BtnPoint~=nil) then
                this.BtnPoint.gameObject:SetActive(false)
                this.BtnGetComp.isEnabled = true
            end
            CoroutineMgr.CancelCoroutine(this.TickTimer)
        end
    end
end

function M.Start()
    
end

function M.OnShow(msg)
    

    this.RefreshUi(msg.Body)

    --刷新提示的内容
    local tips =UnityClassUtils.StrSplit(UnityClassUtils.GameConfig.ManualTips, ";") 
    --print("tips"..#tips)
    math.randomseed(os.time())
    local index = math.random(1, #tips)
    --print("index"..index)
    local randomTip = tips[index]
    local tipArray = UnityClassUtils.StrSplit(randomTip, ",")
    local length=#tipArray
    --print("length"..length)
    for i = 1, length do
        this.ObjTips[i].gameObject:SetActive(true)
        this.ObjTipLabels[i].text = UnityClassUtils.LanguageString.GetLang(tipArray[i])
    end
    --隐藏多余的
    --print("total length"..#this.ObjTips)
    for i = length+1, #this.ObjTips do
        this.ObjTips[i].gameObject:SetActive(false)
    end
end

function M.OnClose()
    --print("注销事件")
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_MANDATORY, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CANCEL_MANDATORY, this.OnCloseCancelClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_GET_MANDATORY, this.OnClickGetEnergy)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOW_MANDATORY_PANEL, this.OnOpenMandatoryPanel)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_MANDATORY_GET_ENERGY, this.OnGetEnergySuccess)
    
    if(this.TickTimer~=nil) then
        CoroutineMgr.CancelCoroutine(this.TickTimer)
    end
end

function M.OnCloseButtonClick()
    if(this.LeftTime>0) then
        return 
    end
    PanelManager.Close(PanelId.MANDATORY_PANEL,nil)
end
function M.OnCloseCancelClick()
    PanelManager.CheckShow(PanelId.BUY_VITALITY)
	UnityEngine.PlayerPrefs.SetInt(ZG3.Constants.PlayerPrefsKeyConstants.CANCEL_ENERGY_MANDATORY,1)
    UnityEngine.PlayerPrefs.Save()
    PanelManager.Close(PanelId.MANDATORY_PANEL)
end

function M.OnClickGetEnergy()
    if this.LeftTime>0 then
        return
    end
    UnityClassUtils.GameDataMgr.Instance:SendMessageGetTutorialEnergy()
end

function M.OnGetEnergySuccess()
    --local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000191")
    --GuiMgr.Instance.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg.."+"..UnityClassUtils.GameConfig.ManualFreeEnergyNum)
    this.RefreshUi(2)
end

function M.OnOpenMandatoryPanel()
    this.RefreshUi(2)
end

return MandatoryPanel