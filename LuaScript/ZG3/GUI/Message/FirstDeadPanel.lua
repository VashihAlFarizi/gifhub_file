local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local UnityApplication = UnityEngine.Application
local GuiUtils = ZG3.Utils.GuiUtils
local FirstDeadPanel = 
{
}
local M = FirstDeadPanel
local this = FirstDeadPanel


function M.Awake(go)
    this.obj = go

    this.RewardIcon = UIUtils.FindChildComponent(go, "FirstDead/FirstDeadBG/RewardIcon", UISprite)
    this.DesLabel = UIUtils.FindChildComponent(go, "FirstDead/FirstDeadBG/DesLabel", UILabel)
    this.TitleLabel = UIUtils.FindChildComponent(go, "FirstDead/FirstDeadBG/TitleLabel", UILabel)

    this.luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_FIRST_DEAD_TAKE, this.OnTakeSupplyClick)
end

function M.Initialize()
end

function M.OnShow(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    this.RefreshPanelDes(msg.Body)
end

function M.Start()
end

function M.Update()
end

function M.OnDestroy()
end

function M.RefreshPanelDes(isDeadSelf)
    if isDeadSelf == true then
        this.RewardIcon.spriteName = UnityClassUtils.GameConfig.NewbieStarvedRewardIcon
        this.DesLabel.text = UnityClassUtils.LanguageString.GetLang(UnityClassUtils.GameConfig.NewbieStarvedRewardLang1)
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(UnityClassUtils.GameConfig.NewbieStarvedRewardLang2)
    else
        this.RewardIcon.spriteName = UnityClassUtils.GameConfig.NewbieKilledRewardIcon
        this.DesLabel.text = UnityClassUtils.LanguageString.GetLang(UnityClassUtils.GameConfig.NewbieKilledRewardLang1)
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(UnityClassUtils.GameConfig.NewbieKilledRewardLang2)
    end
end

function M.OnTakeSupplyClick()
	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.Close(PanelId.FIRSTDEAD_MESSAGE, nil)
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
	    PanelManager.CheckShow(PanelId.SHOP_MAIN, true)
	end
end

return FirstDeadPanel