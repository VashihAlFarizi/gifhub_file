local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local EventConstants = require("ZG3/Constants/EventConstants")
local TimeMgr = ZG3.Manager.TimeManager.Instance
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local WorldCityType = ZG3.World.CITY_TYPE
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local RaidConfig = LTConfig.RaidConfig
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local LanguageString = ZG3.Language.LanguageString
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local FieldResourcesPanel = {
	cityName = nil,
}

local this = FieldResourcesPanel
local M = FieldResourcesPanel

function M.Awake(go)
    this.obj = go

    this.bgSprite = UIUtils.FindChildComponent(go, "ResourcesPanelBG/BgImage", UISprite)
    this.bgName = UIUtils.FindChildComponent(go, "ResourcesPanelBG/BgImage/ImageBG/Label", UILabel)
    this.bgDes = UIUtils.FindChildComponent(go, "ResourcesPanelBG/BgImage/DescribeBG/DescribeLabel", UILabel)

	this.MonsterDifficultyGrid = UIUtils.FindChildGo(go, "ResourcesAmountBG/MonsterIcon/GridFG")
	this.TreeDifficultyGrid = UIUtils.FindChildGo(go, "ResourcesAmountBG/TreeIcon/GridFG")
	this.MinenralDifficultyGrid = UIUtils.FindChildGo(go, "ResourcesAmountBG/MinenralIcon/GridFG")
	this.MetalDifficultyGrid = UIUtils.FindChildGo(go, "ResourcesAmountBG/MetalIcon/GridFG")
	this.SupplyDifficultyGrid = UIUtils.FindChildGo(go, "ResourcesAmountBG/SupplyIcon/GridFG")

    this.ObtainPanelSV = UIUtils.FindChildComponent(go, "ObtainPanel", UIScrollView)
    this.ObtainPanelGrid = UIUtils.FindChildComponent(go, "ObtainPanel/Grid", UIGrid)
    this.ObtainTemplate = UIUtils.FindChildGo(go, "Multiplexing/PropBG")
    this.BossSprite = UIUtils.FindChildComponent(go, "ResourcesPanelBG/BgImage/ImageBG/Boss", UISprite)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FIELD_RESOURCES_PANEL_OBTAIN_ITEM, this.OnClickObtainItem)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FIELD_RESOURCES_PANEL_OBTAIN_DES, this.OnClickObtainDes)
end

function M.Start()

end

function M.OnDestroy()
	
end

function M.OnShow(msg)
	UnityClassUtils.LogUtils.Debug(msg.Body)

	this.cityName = msg.Body

	local worldCity = WorldMapMgr:GetWorldCity(this.cityName)
    if (worldCity == nil) then
        return
    end

    --只有副本会用到
    local cityRaidId = worldCity.raidId
    local raidConfig = RaidConfig.GetConfig(cityRaidId)
    if (raidConfig == nil) then
    	return
    end

    this.bgSprite.spriteName = tostring(raidConfig.ResourceType)
    this.bgName.text = LanguageString.GetLang(raidConfig.Name)
    this.bgDes.text = LanguageString.GetLang(raidConfig.Desc)

    this.UpdateProgress(this.MonsterDifficultyGrid, raidConfig.Monster)
    this.UpdateProgress(this.TreeDifficultyGrid, raidConfig.Tree)
    this.UpdateProgress(this.MinenralDifficultyGrid, raidConfig.Mineral)
    this.UpdateProgress(this.MetalDifficultyGrid, raidConfig.Metal)
    this.UpdateProgress(this.SupplyDifficultyGrid, raidConfig.Supply)

    if this.BossSprite.gameObject.activeSelf ~= (raidConfig.IsBoss == true) then
        this.BossSprite.gameObject:SetActive(raidConfig.IsBoss == true)
    end
    this.CreateObtainPanel(raidConfig)
end

function M.UpdateProgress(go, value)
	for i=1,3 do
		local progressFor = UIUtils.FindChildGo(go, "strip"..i)
		local avtive = (i <= value) and true or false
		progressFor:SetActive(avtive)
	end
end

function M.OnSendMessage(go)
    --动画播完回调，关闭自己
    UnityClassUtils.LogUtils.Debug("OnSendMessage")
    PanelManager.Close(PanelId.FIELD_RESOURCE, nil)
end

function M.CreateObtainPanel(raidConfig)
    if raidConfig == nil or raidConfig.ItemPreview == nil or raidConfig.ItemPreview == "" or raidConfig.Rare == nil or raidConfig.Rare == "" then
        return
    end

    local itemMap = UnityClassUtils.StrSplit(raidConfig.ItemPreview, ";")
    local rareMap = UnityClassUtils.StrSplit(raidConfig.Rare, ";")

    if #itemMap <= 0 or #rareMap <= 0 or #itemMap ~= #rareMap then
        return
    end

    for i = 1, #itemMap do
        if itemMap[i] ~= nil and itemMap[i] ~= "" and rareMap[i] ~= nil and rareMap[i] ~= "" then
            this.CreateOneObtainItem(tonumber(itemMap[i]), tonumber(rareMap[i]))
        end
    end

    this.ObtainPanelGrid:Reposition()
    this.ObtainPanelSV:ResetPosition()
end

function M.CreateOneObtainItem(itemId, rareId)
    local itemCfg = UnityClassUtils.ItemConfig.GetConfig(itemId)
    if itemCfg == nil then
        return
    end
    
    local oneItem = NGUITools.AddChild(this.ObtainPanelGrid.gameObject, this.ObtainTemplate)
    if oneItem.activeSelf == false then
        oneItem:SetActive(true)
    end
    oneItem.name = tostring(itemId)

    local propIcon = UIUtils.FindChildComponent(oneItem, "PropIcon", UISprite)
    local aboveIcon = UIUtils.FindChildComponent(oneItem, "PropIcon/AboveIcon", UISprite)
    local propLevel = UIUtils.FindChildComponent(oneItem, "PropLevel", UISprite)

    UnityClassUtils.SetSprite(propIcon, itemCfg.Id)
    if itemCfg.Categry == 6 then
        UnityClassUtils.SetSprite(aboveIcon, itemCfg.RelatedId)
    else
        aboveIcon.spriteName = ""
    end
    propLevel.spriteName = this.GetLevelBG(tostring(rareId))
end

function M.GetLevelBG(levelString)
    if levelString == "1" then
        return ""
    elseif levelString == "2" then
        return "Shop_Bg_Frame_Blue"
    elseif levelString == "3" then
        return "Shop_Bg_Frame_Purple"
    elseif levelString == "4" then
        return "Shop_Bg_Frame_Yellow"
    end
    return ""
end

function M.OnClickObtainItem(msg)
    if msg == nil or msg.target == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, { tonumber(msg.target.name), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height})
end

function M.OnClickObtainDes(msg)
    if msg == nil or msg.target == nil then
        return
    end
    
    PanelManager.CheckShow(PanelId.TIPS, { 0, msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height, nil, "1001868" })
end

return FieldResourcesPanel