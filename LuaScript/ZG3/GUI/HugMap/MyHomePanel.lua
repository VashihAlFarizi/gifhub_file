local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local EventConstants = require("ZG3/Constants/EventConstants")
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local WorldCityType = ZG3.World.CITY_TYPE
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local RaidConfig = LTConfig.RaidConfig
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local LanguageString = ZG3.Language.LanguageString
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local MyHomePanel = {
	cityName = nil,
}

local M = MyHomePanel
local this = MyHomePanel

function M.Awake(go)
    this.obj = go
	
	local tempBG = UIUtils.FindChildGo(go, "HomeBG")
	this.HomeTitleLabel = UIUtils.FindChildComponent(tempBG, "HomeBG/Label", UILabel)
	this.HomeDesLabel = UIUtils.FindChildComponent(tempBG, "DescribeBG/DescribeLabel", UILabel)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MYHOME_CHECK_INVADED, this.OnCheckButtonClick)
end

function M.Start()
	
end

function M.OnDestroy()
	
end

function M.OnShow(msg)
	this.cityName = msg.Body

	local worldCity = WorldMapMgr:GetWorldCity(this.cityName)
    if (worldCity == nil) then
        return
    end

    local cityRaidId = worldCity.raidId
    local raidConfig = RaidConfig.GetConfig(cityRaidId)
    if (raidConfig == nil) then
    	return
    end

    this.HomeTitleLabel.text = WorldMapMgr:GetNeighborName(cityRaidId)
    this.HomeDesLabel.text = LanguageString.GetLang(raidConfig.Desc)
end

function M.OnSendMessage(go)
    --动画播完回调，关闭自己
    UnityClassUtils.LogUtils.Debug("OnSendMessage")
    PanelManager.Close(PanelId.MYHOME, nil)
end

function M.OnCheckButtonClick()
	UnityClassUtils.LogUtils.Debug("check")
end

return MyHomePanel