local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized
local MessageManager = require("ZG3/Manager/MessageManager")

local SevenDayPanel =
{
    TOTAL_DAY_COUNT = 7,
}

local M = SevenDayPanel
local this = SevenDayPanel

function M.Awake(go)
    this.obj = go

    this.getBtnSprite = UIUtils.FindChildComponent(go, "GetButton", UISprite)
    this.countDownBtnSprite = UIUtils.FindChildComponent(go, "CountDownBtn", UISprite)
    this.countDownBtnLabel = UIUtils.FindChildComponent(go, "CountDownBtn/CountDownLabel", UILabel)
    this.itemIcon = {}
    this.itemCount = {}
    this.itemChoosed = {}
    this.itemAlreadyGet = {}
    this.itemEffect = {}
    for i = 1, this.TOTAL_DAY_COUNT do
        this.itemIcon[i] = UIUtils.FindChildComponent(go, "SevenDay/" .. i .. "/IconBG/Icon", UISprite)
        this.itemCount[i] = UIUtils.FindChildComponent(go, "SevenDay/" .. i .. "/IconBG/NumberLabel", UILabel)
        this.itemChoosed[i] = UIUtils.FindChildGo(go, "SevenDay/" .. i .. "/ChooseIcon")
        this.itemAlreadyGet[i] = UIUtils.FindChildGo(go, "SevenDay/" .. i .. "/AlreadyReceived")
        this.itemEffect[i] = UIUtils.FindChildGo(go, "SevenDay/" .. i .. "/IconBG/Effect")
    end
    this.InitItemsData()
    this.RefreshItemsData()
    this.RefreshGetBtnState(nil)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_LOGIN_ACT_PANEL_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_LOGIN_ACT_PANEL_GET, this.OnGetButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_LOGIN_ACT_STATE, this.RefreshGetBtnState)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_LOGIN_ACT_ITEM_STATE, this.RefreshItemsData)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_LOGIN_ACT_ITEM_CLICK, this.OnRewardItemClick)
end

function M.OnShow(msg)
    
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnClose()
    
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.SEVEN_DAY_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
    MessageManager.SendMessage(EventConstants.MESSAGE_LOGIN_END_OPEN_NEXT_PANEL, nil)
end

function M.OnGetButtonClick(msg)
    UnityClassUtils.LoginActMgr.Instance:SendGetRewardReq()
end

function M.InitItemsData()
    for i = 1, this.TOTAL_DAY_COUNT do
        local cfgId = UnityClassUtils.LoginActMgr.Instance:GetDataById(i)
        if cfgId ~= nil and cfgId ~= 0  then
            local cfg = UnityClassUtils.SuccessiveLoginConfig.GetConfig(cfgId)
            if cfg ~= nil then
                UnityClassUtils.SetSprite(this.itemIcon[i], cfg.ItemId)
                local itemCfg = UnityClassUtils.ItemConfig.GetConfig(cfg.ItemId)
                if itemCfg.Categry == 2 then
                    this.itemCount[i].text = "1"
                else
                    this.itemCount[i].text = cfg.Num
                end
            end
        end
    end
end

function M.RefreshItemsData()
    this.RefreshEffectShow()

    for i = 1, this.TOTAL_DAY_COUNT do
        if UnityClassUtils.LoginActMgr.Instance.CurrentDay + 1 == i then
            if this.itemChoosed[i].activeSelf == false then
                this.itemChoosed[i]:SetActive(true)
            end
        else
            if this.itemChoosed[i].activeSelf == true then
                this.itemChoosed[i]:SetActive(false)
            end
        end

        if UnityClassUtils.LoginActMgr.Instance.CurrentDay >= i then
            if this.itemAlreadyGet[i].activeSelf == false then
                this.itemAlreadyGet[i]:SetActive(true)
            end
        else
            if this.itemAlreadyGet[i].activeSelf == true then
                this.itemAlreadyGet[i]:SetActive(false)
            end
        end
    end
end

function M.RefreshGetBtnState(msg)
    this.RefreshEffectShow()

    if UnityClassUtils.LoginActMgr.Instance:CanGetGift() == true then
        if this.getBtnSprite.gameObject.activeSelf == false then
            this.getBtnSprite.gameObject:SetActive(true)
        end
        if this.countDownBtnSprite.gameObject.activeSelf == true then
            this.countDownBtnSprite.gameObject:SetActive(false)
        end
        return
    end

    if this.getBtnSprite.gameObject.activeSelf == true then
        this.getBtnSprite.gameObject:SetActive(false)
    end
    if this.countDownBtnSprite.gameObject.activeSelf == false then
        this.countDownBtnSprite.gameObject:SetActive(true)
    end

    if msg ~= nil and msg.Body ~= nil then
        this.countDownBtnLabel.text = msg.Body
    end
end

function M.RefreshEffectShow()
    local currentDay = UnityClassUtils.LoginActMgr.Instance.CurrentDay
    local canGetDay = UnityClassUtils.LoginActMgr.Instance:GetCanGetDayCount()
    local temp = false
    for i = 1, this.TOTAL_DAY_COUNT do
        if currentDay >= i then
            if this.itemEffect[i].activeSelf == true then
                this.itemEffect[i]:SetActive(false)
            end
        else
            if i == this.TOTAL_DAY_COUNT then
                if this.itemEffect[i].activeSelf == false then
                    this.itemEffect[i]:SetActive(true)
                end
            else
                if canGetDay >= i and temp == false then
                    if this.itemEffect[i].activeSelf == false then
                        this.itemEffect[i]:SetActive(true)
                    end
                    temp = true;
                else
                    if this.itemEffect[i].activeSelf == true then
                        this.itemEffect[i]:SetActive(false)
                    end
                end
            end
        end
    end
end

function M.OnRewardItemClick(msg)
    local index = tonumber(msg.target.name)
    local cfgId = UnityClassUtils.LoginActMgr.Instance:GetDataById(index)
    if cfgId == nil or cfgId == 0  then
        return
    end

    local cfg = UnityClassUtils.SuccessiveLoginConfig.GetConfig(cfgId)
    if cfg == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, {cfg.ItemId, msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height})
end

return SevenDayPanel