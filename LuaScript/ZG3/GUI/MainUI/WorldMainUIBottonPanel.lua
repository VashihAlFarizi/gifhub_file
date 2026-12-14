local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local RaidConfig = LTConfig.RaidConfig
local LanguageString = ZG3.Language.LanguageString
local GameDataMgr = ZG3.Engine.GameDataMgr
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local UIUtils = require("ZG3/Utils/UIUtils")
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local BluePrintPanel = require("ZG3/GUI/BluePrintUI/BluePrintPanel")
local EquipmentMgr = ZG3.Manager.EquipmentMgr.Instance
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local GuideController = ZG3.Controller.GuideController.Instance

local WorldMainUIBottonPanel = {
	
}

local M = WorldMainUIBottonPanel
local this = WorldMainUIBottonPanel

function M.Awake(go)

	--左边home图标 和 文字会有变化
	this.BottonHomeIcon = go.transform:Find("LeftNode/BottonHomeIcon"):GetComponent(typeof(UISprite))
	this.LocationTagLabel = go.transform:Find("LeftNode/LocationTagLabel"):GetComponent(typeof(UILabel))
	this.LocationLabel = go.transform:Find("LeftNode/LocationLabel"):GetComponent(typeof(UILabel))

    this.Spr_blueprints = go.transform:Find("RightNode/BlueprintsBG/IconPrompt"):GetComponent(typeof(UISprite))

    this.InventoryWhiteBG = UIUtils.FindChildComponent(go, "RightNode/BagBG/BagWhiteBGIcon", UISprite)
    this.InventoryColorBG = UIUtils.FindChildComponent(go, "RightNode/BagBG/BagColorIcon", UISprite)

    this.IconPrompt = UIUtils.FindChildGo(go, "RightNode/ShopBG/IconPrompt")
    this.HeroIconPrompt = go.transform:Find("RightNode/CharacterBG/IconPrompt"):GetComponent(typeof(UISprite))

    --Chat
    this.ChatObj = UIUtils.FindChildGo(go, "MainChatPanel")
    this.ChatNameLabel = UIUtils.FindChildComponent(go, "MainChatPanel/UnderBG/ChatBG/NameLabel", UILabel)
    this.ChatContentLabel = UIUtils.FindChildComponent(go, "MainChatPanel/UnderBG/ChatBG/ChatLabel", UILabel)


	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_CHARACTER_WORLD, this.OnCharacterClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_INVENTORY_WORLD, this.OnInventoryClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_BLUEPRINTS_WORLD, this.OnBlueprintsClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_SHOP, this.OnShopMainClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_CHAT_WORLD, this.OnChatMainClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_MOVE_TO_CURRENT_POS, this.OnMoveToCurrentPosClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORLD_MAIN_UI_CLICK_CLAN, this.OnClanBtnClick)
   
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_START_MOVE_TO_RAID, this.OnStartMoveToRaid)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_END_MOVE_TO_RAID, this.OnLocationUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_BLUEPRINTS_CHANGE, this.OnBlueprintsPointUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.OnInventoryLoadUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnInventoryLoadUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_BLUEPRINTS_CHANGE, this.OnBlueprintsPointUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_OPERATION_CALLBACK, this.OnBlueprintsPointUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshShopMainHint)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_CAN_EQUIO_STATE_UPDATE, this.OnUpdateEquipState)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_MESSAGE, this.OnChatUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_CLAN_MESSAGE, this.OnChatClanUpdate)
end

function M.Start()
    local tempRaidID = WorldMapMgr:GetWorldMoveTargetID()
    if tempRaidID < 0 then
        this.LocationTagLabel.text = LanguageString.GetLang("1000188")
        tempRaidID = GameDataMgr.Instance.LastRaidId
    else
        this.LocationTagLabel.text = LanguageString.GetLang("1000190")
    end

    local raidConfig = RaidConfig.GetConfig(tempRaidID)
    if (raidConfig == nil) then --???????
        local raidHomeConfig = RaidConfig.GetConfig(RaidConfig.Home)
        this.BottonHomeIcon.spriteName = raidHomeConfig.Icon
        this.LocationLabel.text = LanguageString.GetLang(raidHomeConfig.Name)
        return
    end

    this.BottonHomeIcon.spriteName = raidConfig.Icon
    this.LocationLabel.text = LanguageString.GetLang(raidConfig.Name)

    this.OnBlueprintsPointUpdate(nil)
    this.OnInventoryLoadUpdate()
    this.OnBlueprintsPointUpdate()
    this.RefreshShopMainHint()
    this.OnUpdateEquipState(nil)
    this.OnChatUpdate()
    this.OnChatClanUpdate()
end

--是否可装备提示
function M.OnUpdateEquipState(msg)
    local state = EquipmentMgr:CanShowTip(-1)
    this.HeroIconPrompt.gameObject:SetActive(state == 1)
end

function M.OnInventoryLoadUpdate()
    local usedGrid = UIItemOperationUtils.cellDatas.Count
    local tempMaxLoad = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
    local tempNewVersionMax = math.floor(tempMaxLoad / UnityClassUtils.GameConfig.StandardWeight)
    local rate = math.min(usedGrid / tempNewVersionMax, 1.0)
    this.InventoryWhiteBG.fillAmount = rate
    this.InventoryColorBG.fillAmount = rate
end

function M.OnBlueprintsPointUpdate(msg)
    --研发点数
    local blueprintsPoint = GameDataMgr.Instance.myProfile.bluePrintPoint
    this.Spr_blueprints.gameObject:SetActive(blueprintsPoint > 0)
end

function M.OnCharacterClick(msg)
	UnityClassUtils.LogUtils.Debug("-----panel OnCharacterClick ")
	PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, nil)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
end

function M.OnInventoryClick(msg)
	UnityClassUtils.LogUtils.Debug("-----panel OnInventoryClick ")
	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.BAG, 1)
end

function M.OnBlueprintsClick(msg)
	UnityClassUtils.LogUtils.Debug("-----panel OnBlueprintsClick ")
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.BLUEPRINT, nil)
end

function M.OnShopMainClick()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.SHOP_MAIN, nil)
end

function M.OnMoveToCurrentPosClick(msg)
    WorldMapMgr:QuickMoveToCurrentPos()
end

function M.OnStartMoveToRaid(msg)

	local raidId = msg.Body
	local raidConfig = RaidConfig.GetConfig(raidId)
    if (raidConfig == nil) then
    	return
    end

    this.BottonHomeIcon.spriteName = raidConfig.Icon
    this.LocationTagLabel.text = LanguageString.GetLang("1000190")
    this.LocationLabel.text = LanguageString.GetLang(raidConfig.Name)

end

function M.OnLocationUpdate(msg)

	local raidId = msg.Body
	local raidConfig = RaidConfig.GetConfig(raidId)
    if (raidConfig == nil) then
    	return
    end

    this.BottonHomeIcon.spriteName = raidConfig.Icon
    this.LocationTagLabel.text = LanguageString.GetLang("1000188")
    this.LocationLabel.text = LanguageString.GetLang(raidConfig.Name)

end

function M.OnBlueprintsPointUpdate(msg)
    --研发点数
    if (GameDataMgr.Instance.myProfile == nil) then
        return
    end
    local blueprintsPoint = GameDataMgr.Instance.myProfile.bluePrintPoint
    this.Spr_blueprints.gameObject:SetActive(BluePrintPanel.HideShowRightButtonHint(HeroMgr.BluePrintList))
    --this.Spr_blueprints.gameObject:SetActive(blueprintsPoint > 0)
end

function M.RefreshShopMainHint()
    if UnityClassUtils.ShopItemMgr.Instance.m_ShopSupplyList.Count > 0 then
        if not this.IconPrompt.activeSelf then
            this.IconPrompt:SetActive(true)
        end
    else
        if this.IconPrompt.activeSelf then
            this.IconPrompt:SetActive(false)
        end
    end
end

function M.OnChatUpdate()
    --[[
    if not UnityClassUtils.FurnitureMgr.Instance:JudgeShowChatMain() then
        this.ChatLabel.text = UnityClassUtils.LanguageString.GetLang("1000391")
        return
    end
    ]]
    if UnityClassUtils.ClanMgr.Instance.MyClanInfo ~= nil then
        return
    end

    if UnityClassUtils.ChatController.Instance.All_Country_ChatData.Count <= 0 then
        return
    end
    local tempChatData = UnityClassUtils.ChatController.Instance.All_Country_ChatData[UnityClassUtils.ChatController.Instance.All_Country_ChatData.Count - 1]
    this.ChatNameLabel.text = tempChatData.Name.." : "
    this.ChatContentLabel.text = tempChatData.Message
end

function M.OnChatClanUpdate()
    if UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
        return
    end

    if UnityClassUtils.ChatController.Instance.All_Aliance_ChatData.Count <= 0 then
        return
    end
    local tempChatData = UnityClassUtils.ChatController.Instance.All_Aliance_ChatData[UnityClassUtils.ChatController.Instance.All_Aliance_ChatData.Count - 1]
    this.ChatNameLabel.text = tempChatData.Name.." : "
    this.ChatContentLabel.text = tempChatData.Message
end

function M.OnChatMainClick()
    --GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)

        -- 先看聊天是否开放
    if UnityClassUtils.ChatController.Instance.ChatOpen == false then
        -- 敬请期待
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            local content = UnityClassUtils.LanguageString.GetLang("1001269")
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
        end
        return
    end
    
    if UnityClassUtils.FurnitureMgr.Instance:JudgeShowChatMain() then
        PanelManager.CheckShow(PanelId.CHAT_MAIN, nil)
    else
        --如果正在做摆放电台需要替换掉文本
        local itemId = UnityClassUtils.GameConfig.UnlockChatFurniture
        local currentGuide = GuideController:GetCurrentGuideData()
        local tipsId = "1000375"
        if currentGuide.guideType == 3 and currentGuide.configId == itemId then
            tipsId = "1001669"
        end

        local tempMessageData = 
        {
            "1000266",
            itemId,
            tipsId,
            "1000161",
            EventConstants.MESSAGE_CHAT_EJECT_CHAT,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempMessageData)
    end
end

function M.OnClanBtnClick()
    if UnityClassUtils.ClanMgr.Instance.IsUnlockClan == true then
        if UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
            PanelManager.CheckShow(PanelId.UNION_ESTABLISH_PANEL)
        else
            PanelManager.CheckShow(PanelId.UNION_INFOMATION_PANEL)
        end
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    else
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(UnityClassUtils.GameConfig.ClanUnlockCondition)
        local tempData = 
    	{
			"1000266", 
			tempItemConfig.Id, 
			"1002527", 
			"1000161",
			EventConstants.MESSAGE_CHAT_EJECT_CHECK_ENTER_RAID,
			nil,
			tempItemConfig.BluePrintId,
    	}
    	PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
    end
end

return WorldMainUIBottonPanel