local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")



local BuyVitalityPanel = {

}

local this = BuyVitalityPanel
local M = BuyVitalityPanel

function M.Awake(go)
    this.obj = go
	
	local tempBG = UIUtils.FindChildGo(go, "BuyEnergyBG")

	--this.VitalityTitleLabel = UIUtils.FindChildComponent(tempBG, "TopBG/BuyEnergyLabel", UILabel)
	this.VitalityPreDescLabel = UIUtils.FindChildComponent(tempBG, "TopBG/DoyouLabel", UILabel)
	this.VitalityCostNumLabel = UIUtils.FindChildComponent(tempBG, "TopBG/CostNumLabel", UILabel)
	this.VitalitySubDescLabel = UIUtils.FindChildComponent(tempBG, "TopBG/TobuyLabel", UILabel)
	this.VitalityHaveLabel = UIUtils.FindChildComponent(tempBG, "TopBG/YouhaveLabel", UILabel)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_VITALITY_CLOSE, this.OnCloseButtonClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_VITALITY_CONFIRM, this.OnConfirmButtonClick)
end

function M.Start()

end

function M.OnDestroy()
	

end

function M.OnShow(msg)
	if nil == msg.Body then
		this.targetItemID = 10099999
	else
		this.targetItemID = msg.Body[1]
	end

	this.ItemData = UnityClassUtils.ItemConfig.GetConfig(this.targetItemID)
	if nil == this.ItemData then
		this.OnCloseButtonClick()
		return
	end

	this.ConsumableData = UnityClassUtils.ConsumableConfig.GetConfig(this.ItemData.RelatedId)
	if nil == this.ConsumableData then
		this.OnCloseButtonClick()
		return 
	end

	if UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(this.ItemData.Cost) then
		this.VitalityCostNumLabel.color = UnityClassUtils.ColorGoldBlue
	else
		this.VitalityCostNumLabel.color = UnityClassUtils.ColorGoldRed
	end
	this.VitalityPreDescLabel.text = UnityClassUtils.LanguageString.GetLang("1000238")
	this.VitalityCostNumLabel.text = this.ItemData.Cost
	this.VitalitySubDescLabel.text = UnityClassUtils.LanguageString.GetLang("1000239", this.ConsumableData.Energy)
	this.VitalityHaveLabel.text = UnityClassUtils.LanguageString.GetLang("1000240", UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end


function M.OnCloseButtonClick()
	UnityClassUtils.LogUtils.Debug("close")
	PanelManager.Close(PanelId.BUY_VITALITY, nil)
end

function M.OnConfirmButtonClick()
	UnityClassUtils.LogUtils.Debug("confirm")
	if not UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(this.ItemData.Cost) then
		local tempData = 
        {
            "1001012", 
            10099998,
            "1001013", 
            "1001014",
            EventConstants.MESSAGE_CHAT_EJECT_WORLD_LACK_MONEY,
            nil,
            nil,
            nil,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
	else
		UnityClassUtils.GameDataMgr.Instance:SendBuyVitalityMessage(10099999, 1, this.ItemData.Cost)
	end
	this.OnCloseButtonClick()
end

return BuyVitalityPanel