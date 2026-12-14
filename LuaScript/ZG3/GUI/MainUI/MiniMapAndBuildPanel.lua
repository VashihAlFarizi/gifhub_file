local UIUtils = require("ZG3/Utils/UIUtils")
local LogUtils = LTClient.Utils.LogUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local PlayerItemMgr = ZG3.Game.PlayerItemManager
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local Utils = require('ZG3/Utils/Utils')
local GameDataMgr = ZG3.Engine.GameDataMgr
local LanguageString = ZG3.Language.LanguageString
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType

local MiniMapAndBuildPanel = {
	
}

M = MiniMapAndBuildPanel
this = MiniMapAndBuildPanel

function M.Awake(go)
	
	this.Btn_build = UIUtils.FindChildComponent(go, "Btn_build", UIButton)
	this.Spr_canbuild = UIUtils.FindChildComponent(go, "Btn_build/Spr_canbuild", UISprite)


	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_BUILD, this.OnBuildClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_FurnitureLogo_Update, this.FurnitureLogo_Update)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BLUE_PRINT_CONDITION_CHANGE, this.FurnitureLogo_Update)
    

    this.OnMiniMapUpdate()

	--Spr_canbuild
	this.FurnitureLogo_Update()
end

function M.OnStart()
end

function M.Destroy()

end

function M.OnMiniMapUpdate()

end
--显示/隐藏 建造家具标识
function M.FurnitureLogo_Update()
	this.Spr_canbuild.gameObject:SetActive(PlayerItemMgr.Instance:CanBuildingItem() or UIItemOperationUtils.furnitureCellDatas.Count > 0 or UnityClassUtils.BuildingBlueprintMgr.Instance:IsCanDoBuildDrawing())
end


function M.OnBuildClick(msg)
	--open build scene
    -- LogUtils.Debug("-----Btn_build click 2")

    -- BuildModeMgr.startTime = UnityEngine.Time.realtimeSinceStartup

    -- PanelManager.CheckShow(PanelId.BUILDING_LIST, nil)
    if WorldMapMgr:IsInClanRaid() then
        local msgContent = LanguageString.GetLang("1002558")
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    elseif Utils.CheckInHomeRaid(GameDataMgr.Instance.CurrentRaidId) then
        BuildModeMgr:Enter()
    end
end

return MiniMapAndBuildPanel