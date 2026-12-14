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

local WorldDiamondPanel = {
	
}

local M = WorldDiamondPanel
local this = WorldDiamondPanel


function M.Awake(go)
	this.MoneyLabel = go.transform:Find("ZGoldBG/Label"):GetComponent(typeof(UILabel))
    
    this.BtnGridsGo = go.transform:Find("BtnGrids")
    this.BtnGrids = this.BtnGridsGo.gameObject:GetComponent(typeof(UIGrid))

    this.NoviceGift = this.BtnGridsGo.transform:Find("NoviceGift")
    this.NoviceGiftTitleLabel = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/Title"):GetComponent(typeof(UILabel))
    this.NoviceGiftLabel = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/CountDownLabel"):GetComponent(typeof(UILabel))
    this.NoviceGiftIcon = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/NoviceGiftIcon"):GetComponent(typeof(UISprite))
    this.NoviceGift.name = "Gift1"
    this.NoviceGift.gameObject:SetActive(false)

    this.PushGift = this.BtnGridsGo.transform:Find("PushGift")
    this.PushGiftTitleLabel = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/Title"):GetComponent(typeof(UILabel))
    this.PushGiftLabel = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/CountDownLabel"):GetComponent(typeof(UILabel))
    this.PushGiftIcon = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/NoviceGiftIcon"):GetComponent(typeof(UISprite))
    this.PushGift.name = "Gift0"
    this.PushGift.gameObject:SetActive(false)
    
    this.BtnBook = go.transform:Find("BtnBook")

	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORLD_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_NEWER_GIFT_STATE, this.RefreshNewerCountDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORLD_DIAMOND_NEWER_CLICK, this.OnNewerClick)
    PanelMsgManager.RegisterHandler(luaComp,EventConstants.MESSAGE_MANDATORY_GET_ENERGY, this.OnGetEnergySuccess)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PUSH_GIFT_STATE, this.RefreshPushGiftCountDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORLD_DIAMOND_PUSH_GIFT_CLICK, this.OnPushGiftClick)
    this.OnGetEnergySuccess()
end

function M.Start()
	this.OnGoldUpdate()
    this.RefreshNewerCountDown(nil)
    this.RefreshPushGiftCountDown(nil)
end

function M.OnDestroy()

end

function M.OnGoldUpdate()
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
    	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
    end
end

function M.RefreshNewerCountDown(msg)
    if UnityClassUtils.NewerGiftMgr.Instance:CanShowGift() then
        if this.NoviceGift.gameObject.activeSelf == false then
            this.NoviceGift.gameObject:SetActive(true)
        end
        if msg ~= nil and msg.Body ~= nil then
            this.NoviceGiftLabel.text = msg.Body
        end
        this.exchangeId = UnityClassUtils.NewerGiftMgr.Instance.ExchangeId
        if this.exchangeId == nil or this.exchangeId == 0 then
            return
        end
        this.cfg = UnityClassUtils.ExchangeConfig.GetConfig(this.exchangeId)
        if this.cfg == nil then
            return
        end
        this.NoviceGiftTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.cfg.MiniName)
        this.NoviceGiftIcon.spriteName = this.cfg.MainUIIcon
    else
        if this.NoviceGift.gameObject.activeSelf == true then
            this.NoviceGift.gameObject:SetActive(false)
        end
    end
    if this.BtnGrids ~=nil then
        this.BtnGrids:Reposition()
    end
end

function M.OnNewerClick(msg)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT);
    PanelManager.CheckShow(PanelId.NOVICE_GIFT_PANEL, nil);
end

function M.RefreshPushGiftCountDown(msg)
    if UnityClassUtils.PushGiftMgr.Instance:CanShowGift() then
        if this.PushGift.gameObject.activeSelf == false then
            this.PushGift.gameObject:SetActive(true)
        end
        if msg ~= nil and msg.Body ~= nil then
            this.PushGiftLabel.text = msg.Body
        end
        this.pushExchangeId = UnityClassUtils.PushGiftMgr.Instance.ExchangeId
        if this.pushExchangeId == nil or this.pushExchangeId == 0 then
            return
        end
        this.pushCfg = UnityClassUtils.ExchangeConfig.GetConfig(this.pushExchangeId)
        if this.pushCfg == nil then
            return
        end
        this.PushGiftTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.pushCfg.MiniName)
        this.PushGiftIcon.spriteName = this.pushCfg.MainUIIcon
    else
        if this.PushGift.gameObject.activeSelf == true then
            this.PushGift.gameObject:SetActive(false)
        end
    end
    if this.BtnGrids ~=nil then
        this.BtnGrids:Reposition()
    end
end

function M.OnPushGiftClick(msg)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT);
    PanelManager.CheckShow(PanelId.PUSH_GIFT_PANEL, nil);
end

function M.OnGetEnergySuccess()
    local energyInfo = GameDataMgr.energyInfo 
    --新手礼包可领取的次数
    local freeTime=UnityClassUtils.GameConfig.ManualFreeEnergyTimes
    if GameDataMgr.GetEnergyByTutorialTime>0  then
        this.BtnBook.gameObject:SetActive(true)
    else
        this.BtnBook.gameObject:SetActive(false)
    end
end

return WorldDiamondPanel