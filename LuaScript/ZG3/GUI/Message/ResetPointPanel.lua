local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")



local ResetPointPanel = {

}

local this = ResetPointPanel
local M = ResetPointPanel

function M.Awake(go)
    this.obj = go

	this.ResetCostNumLabel = UIUtils.FindChildComponent(go, "ResetBG/ResetLabel02", UILabel)
	UnityClassUtils.LogUtils.Debug(this.ResetCostNumLabel)
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_RESET_POINT_CLOSE, this.OnCloseButtonClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_RESET_POINT_COMFIRM, this.OnConfirmButtonClick)
end

function M.Start()

end

function M.OnDestroy()

end

function M.OnShow(msg)
	this.ResetCostNumLabel.text = UnityClassUtils.GameConfig.ResetBlueprintCost 
	if UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(UnityClassUtils.GameConfig.ResetBlueprintCost) then
		this.ResetCostNumLabel.color = UnityClassUtils.ColorGoldBlue
	else
		this.ResetCostNumLabel.color = UnityClassUtils.ColorGoldRed
	end
end


function M.OnCloseButtonClick()
	UnityClassUtils.LogUtils.Debug("close")
	PanelManager.Close(PanelId.RESET_POINT, nil)
end

function M.OnConfirmButtonClick()
	UnityClassUtils.LogUtils.Debug("confirm")
	if not UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(UnityClassUtils.GameConfig.ResetBlueprintCost) then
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
		this.OnCloseButtonClick()
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
		return
	end
	UnityClassUtils.HeroMgr.Instance:SendBluePrintMessage(-1, 3)
	this.OnCloseButtonClick()
end

return ResetPointPanel