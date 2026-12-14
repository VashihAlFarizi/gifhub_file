local UIUtils = require("ZG3/Utils/UIUtils")
local LogUtils = LTClient.Utils.LogUtils
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils
local UIButtonEvent = ZG3.UIMainButtonEvent
local LuaUtils = ZG3.Utils.LuaUtils
local NetworkUtils = ZG3.Utils.NetworkUtils
local PlayerAnimation = ZG3.Action.PlayerAnimation
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local GameDataMgr = ZG3.Engine.GameDataMgr
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local EquipmentMgr = ZG3.Manager.EquipmentMgr.Instance
local PlayerItemMgr = ZG3.Game.PlayerItemManager.Instance
local ItemConfig = LTConfig.ItemConfig
local FurnitureConfig = LTConfig.FurnitureConfig
local GatherMgr = ZG3.Manager.GatherMgr.Instance
local BluePrintPanel = require("ZG3/GUI/BluePrintUI/BluePrintPanel")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PetMgr = ZG3.Manager.PetMgr
local GuideData = ZG3.Controller.GuideData
local GuideController = ZG3.Controller.GuideController.Instance
local GuideConfig = LTConfig.GuideConfig
local NormalNpcConfig=LTConfig.NormalNpcConfig
local InteractFurnitureParaConfig=LTConfig.InteractFurnitureParaConfig

local MainUIButtonsPanel = {
	Spr_enduranceBarMin = 0, 	--别问咱为什么，反正这个值用着。好吧，结果是因为九宫切图Sliced的问题
	ColorBlue = Color.New(0/255, 231/255, 22/255, 1),
	ColorRed = Color.New(211/255, 82/255, 82/255, 1),

	DefaultIconRate = 0.7775,
}

local M = MainUIButtonsPanel
local this = MainUIButtonsPanel

function M.Awake(go)

	this.obj = go
	--uibutton
	this.Btn_fushou = UIUtils.FindChildComponent(go, "Btn_fushou", UISprite)
	this.Btn_food = UIUtils.FindChildComponent(go, "Btn_food", UISprite)
	-- this.Btn_obj = UIUtils.FindChildComponent(go, "Btn_obj", UIButton)
	-- this.Btn_character = UIUtils.FindChildComponent(go, "Btn_character", UIButton)
	-- this.Btn_inventory = UIUtils.FindChildComponent(go, "Btn_inventory", UIButton)
	-- this.Btn_blueprints = UIUtils.FindChildComponent(go, "Btn_blueprints", UIButton)

	--uisprite
    this.Btn_attack = UIUtils.FindChildComponent(go, "Btn_attack", UISprite)
    this.Btn_Attack_Scale = UIUtils.FindChildComponent(go, "Btn_attack", UIButtonScale)
	this.Spr_attack = UIUtils.FindChildComponent(go, "Btn_attack/Spr_attack", UISprite)
	this.Spr_endurance = UIUtils.FindChildComponent(go, "Btn_attack/Durability", UISprite)
	this.AttackSelect = UIUtils.FindChildGo(go, "Btn_attack/Spr_select")
	--this.Spr_endurance = UIUtils.FindChildComponent(go, "Btn_attack/EnduranceWeapons", UISprite)
	this.Spr_fushou = UIUtils.FindChildComponent(go, "Btn_fushou/Spr_fushou", UISprite)
	this.Spr_SubEndurance = UIUtils.FindChildComponent(go, "Btn_fushou/Durability", UISprite)
	this.Spr_food = UIUtils.FindChildComponent(go, "Btn_food/Spr_food", UISprite)
	this.Spr_obj = UIUtils.FindChildComponent(go, "Btn_obj/Spr_obj", UISprite)
	this.Spr_select = UIUtils.FindChildComponent(go, "Btn_obj/Spr_select", UISprite)

	this.InventoryWhiteBG = UIUtils.FindChildComponent(go, "Btn_inventory/SpriteWhiteBG", UISprite)
	this.InventoryColorBG = UIUtils.FindChildComponent(go, "Btn_inventory/Sprite", UISprite)
	--uilabel
	this.Lab_food = UIUtils.FindChildComponent(go, "Btn_food/Lab_food", UILabel)
	this.Spr_blueprints = UIUtils.FindChildComponent(go, "T_BluePrintBtn/Spr_blueprints", UISprite)
	this.FoodCDIcon = UIUtils.FindChildComponent(go, "Btn_food/ItemCD", UISprite)

	--可装备提示
	this.Spr_Prompt = UIUtils.FindChildComponent(go, "Btn_character/Spr_Prompt", UISprite)

	--Chat
	this.ChatObj = UIUtils.FindChildGo(go, "MainChatPanel")
	this.ChatNameLabel = UIUtils.FindChildComponent(go, "MainChatPanel/UnderBG/ChatBG/NameLabel", UILabel)
	this.ChatContentLabel = UIUtils.FindChildComponent(go, "MainChatPanel/UnderBG/ChatBG/ChatLabel", UILabel)

	--Shop
	this.IconPrompt = UIUtils.FindChildGo(go, "Btn_Shop/IconPrompt")
	this.NewShopIcon = UIUtils.FindChildGo(go, "Btn_Shop/IconNew")
   

	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ATTACK_PRESSDOWN, this.QuickMenuHandler)--被攻击目标按钮
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ATTACK_PRESSUP, this.QuickMenuHandler)--被攻击目标按钮
    -- PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_ATTACK, this.OnAttackClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_FUSHOU, this.OnFushouClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_FOOD, this.OnFoodClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_OBJ, this.OnObjClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_OBJ_PRESSDOWN, this.QuickMenuHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_OBJ_PRESSUP, this.QuickMenuHandler)
    -- PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_CHARACTER, this.OnCharacterClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_INVENTORY, this.OnInventoryClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_BLUEPRINTS, this.OnBlueprintsClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_CHAT, this.OnChatMainClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_SHOP, this.OnShopMainClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_SNEAK, this.OnSneakClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_ALIANCE, this.OnAllianceClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnWeaponsUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_DURABILITY_UPDATE, this.OnDurabilityUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.OnFoodUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.OnInventoryLoadUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnInventoryLoadUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnFoodUpdate)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_CAN_EQUIO_STATE_UPDATE, this.OnUpdateEquipState)

    --可操作的obj变化
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_OPT_OBJ_UPDATE, this.OnObjUpdate)
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_OPT_GRASS_SELECT_UPDATE, this.OnAttackSelectUpdate)
    
    --PLAYER_BLUEPRINTS_CHANGE
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_BLUEPRINTS_CHANGE, this.OnBlueprintsPointUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_OPERATION_CALLBACK, this.OnBlueprintsPointUpdate)

    --PLAYER_INFO_CHANGE 死亡后ui更新
    --并不是好嘛！！！	slc
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_INFO_CHANGE, this.OnFoodUpdate)
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_INFO_CHANGE, this.OnWeaponsUpdate)

	--死亡后更新
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_REVIVE_UPDATE, this.InitializeObjWhenDead)

	--Open Chat Main
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_FURNITURE_UPDATE_FINISHED, this.RefreshChatMainActive)
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_MESSAGE, this.OnChatUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RECEIVE_NEW_CLAN_MESSAGE, this.OnChatClanUpdate)

	--Shop Main
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshShopMainHint)
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_NEW_HINT, this.RefreshShopNewHint)
    
end

function M.Start()
	this.OnWeaponsUpdate()
	this.OnFoodUpdate()
	this.OnObjUpdate(nil)
	this.OnBlueprintsPointUpdate(nil)
	this.OnInventoryLoadUpdate()
	this.RefreshChatMainActive()
	this.OnChatUpdate()
    this.OnChatClanUpdate()
	this.OnUpdateEquipState(nil)
	this.RefreshShopNewHint()
	this.RefreshShopMainHint()
	this.canUseFood = true
end

function M.OnInventoryLoadUpdate()
	local usedGrid = UIItemOperationUtils.cellDatas.Count
    local tempMaxLoad = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
    local tempNewVersionMax = math.floor(tempMaxLoad / UnityClassUtils.GameConfig.StandardWeight)
    local rate = math.min(usedGrid / tempNewVersionMax, 1.0)
	this.InventoryWhiteBG.fillAmount = rate
	this.InventoryColorBG.fillAmount = rate
end

function M.OnDurabilityUpdate()
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	if (hero == nil) then
		return
	end

	--主武器
	local equipSlot6Id = hero.equipSlot6
	if (equipSlot6Id > 0) then
		--有装备
		local equipment = EquipmentMgr:GetEquipById(equipSlot6Id)
		if (equipment == nil) then
			UnityClassUtils.LogUtils.Debug("equipment is nil, Id:"..equipSlot6Id)
			return
		end
		UnityClassUtils.SetSprite(this.Spr_attack, equipment.itemId)
		this.Spr_endurance.fillAmount = 1 - equipment.durability / equipment.durableMax
		--[[
		this.Spr_endurance.fillAmount = 1 - this.Spr_enduranceBarMin + (equipment.durability / equipment.durableMax) * (1 - this.Spr_enduranceBarMin)
		if this.Spr_endurance.fillAmount > this.Spr_enduranceBarMin + 0.2 * (1 - this.Spr_enduranceBarMin) then
			this.Spr_endurance.color = this.ColorBlue
		else
			this.Spr_endurance.color = this.ColorRed
		end
		]]
	else
		--无装备，显示手
		this.Spr_attack.spriteName = "Icon_unarmed"
		this.Spr_endurance.fillAmount = 0
	end

    if GameDataMgr.Instance.myPlayerUnit.IsRideOn == true then
        this.Btn_attack.color = UnityClassUtils.ColorTranslucence
		this.Btn_Attack_Scale.enabled = false
    else
        this.Btn_attack.color = UnityClassUtils.ColorWhite
		this.Btn_Attack_Scale.enabled = true
    end
end

function M.OnWeaponsUpdate()
	--食物 数量 --没有隐藏
	--副手--有的话显示，否则隐藏
	--主武器 -- 没有显示手
	if not this.Btn_fushou.gameObject.activeSelf then
		this.Btn_fushou.gameObject:SetActive(true)
	end
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	local tempButtonScale = UIUtils.FindChildComponent(this.obj, "Btn_fushou", UIButtonScale)
	if (hero == nil) then
		this.Btn_fushou.color = UnityClassUtils.ColorTranslucence
		tempButtonScale.enabled = false
		this.Spr_fushou.spriteName = "Icon_Equip03"
		this.Spr_fushou.height = 21.6
		this.Spr_fushou.width = 79.2
		this.Spr_SubEndurance.fillAmount = 0
		return
	end

	this.OnDurabilityUpdate()
	--[[
	为什么代码要写两遍？？？
	--主武器
	local equipSlot6Id = hero.equipSlot6
	if (equipSlot6Id > 0) then
		--有装备
		local equipment = EquipmentMgr:GetEquipById(equipSlot6Id)
		if (equipment == nil) then
			UnityClassUtils.LogUtils.Debug("equipment is nil, Id:"..equipSlot6Id)
			return
		end

		UnityClassUtils.SetSprite(this.Spr_attack, equipment.itemId)
		this.Spr_endurance.fillAmount = this.Spr_enduranceBarMin + (equipment.durability / equipment.durableMax) * (1 - this.Spr_enduranceBarMin)
		if this.Spr_endurance.fillAmount > this.Spr_enduranceBarMin + 0.2 * (1 - this.Spr_enduranceBarMin) then
			this.Spr_endurance.color = this.ColorBlue
		else
			this.Spr_endurance.color = this.ColorRed
		end
	else
		--无装备，显示手
		this.Spr_attack.spriteName = "Icon_unarmed"
		this.Spr_endurance.fillAmount = 0
	end
	]]
	--副手
	local equipSlot7Id = hero.equipSlot7
	if (equipSlot7Id > 0) then
		--有装备
		local equipment = EquipmentMgr:GetEquipById(equipSlot7Id)
		if (equipment == nil) then
			UnityClassUtils.LogUtils.Debug("equipment is nil, Id:"..equipSlot7Id)
			return
		end
        if GameDataMgr.Instance.myPlayerUnit.IsRideOn == true then
            this.Btn_fushou.color = UnityClassUtils.ColorTranslucence
		    tempButtonScale.enabled = false
        else
            this.Btn_fushou.color = UnityClassUtils.ColorWhite
		    tempButtonScale.enabled = true
        end
        UnityClassUtils.SetSprite(this.Spr_fushou, equipment.itemId)
		this.Spr_fushou.height = 80
		this.Spr_fushou.width = 80
		this.Spr_SubEndurance.fillAmount = 1 - equipment.durability / equipment.durableMax
	else
		this.Btn_fushou.color = UnityClassUtils.ColorTranslucence
		tempButtonScale.enabled = false
		this.Spr_fushou.spriteName = "Icon_Equip03"
		this.Spr_fushou.height = 21.6
		this.Spr_fushou.width = 79.2
		this.Spr_SubEndurance.fillAmount = 0
	end

end

function M.OnFoodUpdate()
	if not this.Btn_food.gameObject.activeSelf then
		this.Btn_food.gameObject:SetActive(true)
	end
	local tempButtonScale = UIUtils.FindChildComponent(this.obj, "Btn_food", UIButtonScale)
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	if (hero == nil) then
		this.Btn_food.color = UnityClassUtils.ColorTranslucence
		tempButtonScale.enabled = false
		this.Spr_food.spriteName = "Icon_Equip01"
		--美术要求特殊大小
		--this.Spr_food:MakePixelPerfect()
		this.Spr_food.width = 52
		this.Spr_food.height = 52
		this.Lab_food.text = ""
		return
	end

	local equipSlot8Id = hero.equipSlot8  -- itemid
	if equipSlot8Id > 0 then

		local packItem = PlayerItemMgr:GetItem(equipSlot8Id)
		--其实这段nil的逻辑没啥用，但是就是做个以防万一
		if packItem ~= nil and packItem.m_ItemTotalCount <= 0 then
			packItem = nil
		end

		if packItem == nil then
			this.Btn_food.color = UnityClassUtils.ColorTranslucence
			tempButtonScale.enabled = false
			this.Spr_food.spriteName = "Icon_Equip01"
			--this.Spr_food:MakePixelPerfect()
			this.Spr_food.width = 52
			this.Spr_food.height = 52
			this.Lab_food.text = ""
		else
			this.Btn_food.color = UnityClassUtils.ColorWhite
			tempButtonScale.enabled = true
			UnityClassUtils.SetSprite(this.Spr_food, packItem.m_ItemID)
			this.Spr_food.height = 80
			this.Spr_food.width = 80
			this.Lab_food.text = tostring(packItem.m_ItemTotalCount)
		end
	else
		this.Btn_food.color = UnityClassUtils.ColorTranslucence
		tempButtonScale.enabled = false
		this.Spr_food.spriteName = "Icon_Equip01"
		--this.Spr_food:MakePixelPerfect()
		this.Spr_food.width = 52
		this.Spr_food.height = 52
		this.Lab_food.text = ""
	end

end

function M.InitializeObjWhenDead()
	this.OnObjUpdate(nil)
	this.OnInventoryLoadUpdate()
end

function M.OnObjUpdate(msg)
	if msg ~= nil and msg.Body ~= nil and msg.Body ~= "" then
		this.Spr_obj.spriteName = msg.Body
	else
		this.Spr_obj.spriteName = "Main_Icon_Choose"
	end
	if (GatherMgr.CurrentOptFurnitureId + GatherMgr.CurrentOptBuildingId + GatherMgr.CurrentGatherId > 0 or tostring(GatherMgr.CurrentPetId) ~= "0" or tostring(GatherMgr.CurrentVehicleId) ~= "0" or tostring(GatherMgr.CurrentNPCId) ~= "0") then
		if not this.Spr_select.gameObject.activeSelf then
			this.Spr_select.gameObject:SetActive(true)
		end
		--在这里判断是不是进入了什么的范围
		if GatherMgr.CurrentNPCId~=0 then
			local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(GatherMgr.CurrentNPCId)
			if unit==nil then return end
			local configId=unit.ClientData.SubType
			local currentGuide = GuideController:GetCurrentGuideData()
			if currentGuide~=nil and currentGuide:ChceckIsComplete()==false then
				if currentGuide.guideConfigId~=0 then
					local guideConfig = GuideConfig.GetConfig(currentGuide.guideConfigId)
					if guideConfig.Type==5 then
						if guideConfig.CompCond~=nil and guideConfig.CompCond~="" then
							local tab=UnityClassUtils.StrSplit(guideConfig.CompCond, ",")
							if tab~=nil and #tab>1 then
								if guideConfig.Type==5 and tab[1]==tostring(configId) then
									--当前的任务就是靠近这个npc
									--结束这个引导了
									currentGuide.owneNum=1
									GuideController:UpdateAndCheckState()
								end
							end
						end
					end
				end
			end
		end
	elseif this.Spr_select.gameObject.activeSelf then
		this.Spr_select.gameObject:SetActive(false)
	end
	-- UnityClassUtils.LogUtils.Debug("can opt furniture:"..GatherMgr.CurrentOptFurnitureId)
	-- UnityClassUtils.LogUtils.Debug("can opt building:"..GatherMgr.CurrentOptBuildingId)
	-- UnityClassUtils.LogUtils.Debug("can opt gather:"..GatherMgr.CurrentGatherId)
	-- UnityClassUtils.LogUtils.Debug("can opt pet:"..tostring(GatherMgr.CurrentPetId))
end

function M.OnAttackSelectUpdate(msg)
	if GameDataMgr.Instance.myPlayerUnit.IsRideOn == true then
        if this.AttackSelect.gameObject.activeSelf then
		    this.AttackSelect.gameObject:SetActive(false)
        end
        return
    end

    if GatherMgr.CanCutGrass then
		if not this.AttackSelect.gameObject.activeSelf then
			this.AttackSelect.gameObject:SetActive(true)
		end
	elseif this.AttackSelect.gameObject.activeSelf then
		this.AttackSelect.gameObject:SetActive(false)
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

function M.RefreshShopMainHint()
	if UnityClassUtils.ShopItemMgr.Instance.m_ShopSupplyList.Count > 0 and not this.NewShopIcon.activeSelf then
		if not this.IconPrompt.activeSelf then
			this.IconPrompt:SetActive(true)
		end
	else
		if this.IconPrompt.activeSelf then
			this.IconPrompt:SetActive(false)
		end
	end
end
function M.RefreshShopNewHint()
	if UnityClassUtils.ShopItemMgr.Instance:IsShowMainNew() then
		if not this.NewShopIcon.activeSelf then
			this.NewShopIcon:SetActive(true)
		end
	else
		if this.NewShopIcon.activeSelf then
			this.NewShopIcon:SetActive(false)
		end
	end
end

-- /// <summary>
-- /// 蓝图点数更新 
-- /// </summary>
function M.OnBlueprintsPointUpdate(msg)
	--研发点数
	local blueprintsPoint = GameDataMgr.Instance.myProfile.bluePrintPoint
	this.Spr_blueprints.gameObject:SetActive(BluePrintPanel.HideShowRightButtonHint(HeroMgr.BluePrintList))
	--this.Spr_blueprints.gameObject:SetActive(blueprintsPoint > 0)
end

--是否可装备提示
function M.OnUpdateEquipState(msg)
	local state = EquipmentMgr:CanShowTip(-1)
	this.Spr_Prompt.gameObject:SetActive(state == 1)
end

function M.OnAttackClick(msg)

	local myUnit = GameDataMgr.Instance.myPlayerUnit
	
	if myUnit.IsDead then
		return
	end
	 
	myUnit.AnimationControl.MainAnimation.gameObject:GetComponent(typeof(PlayerAnimation)):CrossFadeTemp("attack_36_70")	
	
	local units = GameDataMgr.Instance.playerUnits:GetUnits()
	
	local checkDistance = 5
	local distance = checkDistance
	local targetID = nil
	for i = 1, units.Count do
		if units[i - 1].Id ~= GameDataMgr.Instance.myId and units[i - 1].IsDead == false then
			local dis = Vector3.Distance(myUnit.LocalPosition, units[i - 1].LocalPosition)
			if dis < distance then
				distance = dis
				targetID = units[i - 1].Id
			end
		end
	end

	if targetID ~= nil then
		if GameDataMgr.Instance.TestNetwork then
			NetworkUtils.SendAttackRequest(tostring(GameDataMgr.Instance.myId), tostring(targetID))
		end
	end
end

local btnHandler =
{
	[EventConstants.BC_MESSAGE_ATTACK_PRESSDOWN] = function(msg)
		if GameDataMgr.Instance.myPlayerUnit.IsRideOn ~= true then
            ZG3.Engine.FightManager.QuickMenuAttack()
		    GameDataMgr.Instance.myPlayerUnit.State.OpenNormalAttack = true
        end
    	-- if GameDataMgr.lockEnemyModel>0 then
    	-- 	FightManager.SetNormalSkillProjectorState(true)
    	-- end
	end,
	[EventConstants.BC_MESSAGE_ATTACK_PRESSUP] = function(msg)
		if GameDataMgr.Instance.myPlayerUnit.IsRideOn ~= true then
            GameDataMgr.Instance.myPlayerUnit.State.OpenNormalAttack = false
        end
		-- if GameDataMgr.lockEnemyModel>0 then
    	-- 	FightManager.SetNormalSkillProjectorState(false)
    	-- end
	end,
    [EventConstants.BC_MESSAGE_CLICK_OBJ_PRESSDOWN] = function(msg)
		GatherMgr.IsPressingGatherBtn = true
	end,
    [EventConstants.BC_MESSAGE_CLICK_OBJ_PRESSUP] = function(msg)
		GatherMgr.IsPressingGatherBtn = false
	end,
}

function M.QuickMenuHandler(msg)
    btnHandler[msg.eventId](msg)
end

function M.OnFushouClick(msg)
	UnityClassUtils.LogUtils.Debug("-----panel OnFushouClick ")

    if GameDataMgr.Instance.myPlayerUnit.IsRideOn == true then
        return
    end

	--去世界
	-- ZG3.Manager.RaidManager.Instance:TryEnterRaid(LTConfig.RaidConfig.World)

	-- local hero = HeroMgr:GetHero(ZG3.Engine.GameDataMgr.Instance.myProfile.mainHeroId)
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end

    if hero.equipSlot7 > 0 then
    	HeroMgr:SwapEquipment(hero.heroId, hero.equipSlot7)
    	--[[
    else
    	PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, 7)
	 	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
	 	]]
    end

end

function M.OnFoodClick(msg)
	if not this.canUseFood then
		return
	end
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	if (hero == nil) then
		return
	end

	local equipSlot8Id = hero.equipSlot8  -- itemid
	if (equipSlot8Id > 0) then
		local packItem = PlayerItemMgr:GetItem(equipSlot8Id)
		if packItem ~= nil and packItem.m_ItemTotalCount > 0 then
			PlayerItemMgr:UseSupplyItem(equipSlot8Id, hero.heroId, 1, 0)
		end
	end
end

function M.OnObjClick(msg)
	-- UnityClassUtils.LogUtils.Debug("can opt furniture:"..GatherMgr.CurrentOptFurnitureId)
	-- UnityClassUtils.LogUtils.Debug("can opt building:"..GatherMgr.CurrentOptBuildingId)
	-- UnityClassUtils.LogUtils.Debug("can opt gather:"..GatherMgr.CurrentGatherId)
	-- UnityClassUtils.LogUtils.Debug("can opt pet:"..tostring(GatherMgr.CurrentPetId))
	
    if GameDataMgr.Instance.IsInAuto then
        GameDataMgr.Instance:SendServerToChangeAutoState()
    end

    if GameDataMgr.Instance.myPlayerUnit.IsRideOn == true then
        GameDataMgr.Instance.myPlayerUnit:RideOffRequest()
	elseif (GatherMgr.CurrentOptFurnitureId > 0) then
		local furniture = UnityClassUtils.FurnitureMgr.Instance:GetFurnitureById(GatherMgr.CurrentOptFurnitureId)
		if (furniture == nil) then return end
		if (not furniture:CanWork()) then
			--显示修复提示
			PanelManager.CheckShow(PanelId.SHOWER_PROMPT_PANEL, {
				GatherMgr.SCENE_ENTITY_TYPE_1,
				GatherMgr.CurrentOptFurnitureId,
				2,
				"1000352",--修理
				"1001135",
				"1000242",
				"1000241",
				nil,
				nil
				})
			return
		end

		local itemConfig = ItemConfig.GetConfig(furniture.userFurniture.itemId)

		-- 宠物小屋的特殊条件-->宠物名字
		if (ItemCategryConstants.ItemCategry_3 == itemConfig.Categry and 5 == itemConfig.Type) then --宠物小屋
			--宠物名字
			local pet = PetMgr.Instance:GetMyPet(GameDataMgr.Instance.myProfile.mainPetId)
			if (pet == nil) then
				return
			end
			if (string.len(pet.name) == 0) then	--提示取名字
				PanelManager.CheckShow(PanelId.CHANGE_PET_NAME, {GameDataMgr.Instance.myProfile.mainPetId})
				return
			end
		end
		--print(" 操作type "..itemConfig.Type.."_"..itemConfig.SubType)
		--判断建筑是否为仓库/箱子/升级建筑
		if itemConfig.Type == 1 then
			GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
			PanelManager.CheckShow(PanelId.WORKBENCH, GatherMgr.CurrentOptFurnitureId)
		elseif itemConfig.Type == 2 then
			--从0开始，跟c#同步
			local dataTable = {}
			dataTable[0] = 1
			dataTable[1] = GatherMgr.CurrentOptFurnitureId
			GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
			PanelManager.CheckShow(PanelId.BOX, dataTable)
		elseif itemConfig.Type == 3 then
			GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
			PanelManager.CheckShow(PanelId.FURNITURE_UPDATE_OVERVIEW, GatherMgr.CurrentOptFurnitureId)
		elseif itemConfig.Type == 5 then	--打开宠物小屋
			GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
			PanelManager.CheckShow(PanelId.PET_HOUSE, 1)
		elseif itemConfig.Type == 4 then	--互动类家具
			-- 互动类统一弹这个?
			--print(" CurrentOptFurnitureId "..GatherMgr.CurrentOptFurnitureId)
			if(itemConfig.SubType == 1) then
				--洗澡
				PanelManager.CheckShow(PanelId.SHOWER_PROMPT_PANEL, {
					GatherMgr.SCENE_ENTITY_TYPE_1,
					GatherMgr.CurrentOptFurnitureId,
					1,
					"1000883",
					"1000884",--材料提示
					"1000242",--取消
					"1000883",--洗澡
					nil,
					nil
					})
			else
				--睡觉
				--todo 状态判定
				local furniture = UnityClassUtils.FurnitureMgr.Instance:GetFurnitureById(GatherMgr.CurrentOptFurnitureId)
				if(furniture == nil ) then return end
				--cd 中 飘字提示
				local cdTime = furniture:GetCDLeftTime()
				if(cdTime>0) then
					local content = UnityClassUtils.LanguageString.GetLang("1002182")
	        		UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
					return 
				end

				local itemConfig = ItemConfig.GetConfig(furniture.userFurniture.itemId)
				if(itemConfig == nil ) then return end
				local furnitureConfig = FurnitureConfig.GetConfig(itemConfig.RelatedId)
				if(furnitureConfig == nil ) then return end
				local interactFurnitureParaConfig = InteractFurnitureParaConfig.GetConfig(furnitureConfig.InteractPara)
				if(interactFurnitureParaConfig == nil ) then return end

				local needItems = furniture:GetFunctionNeedItems().Count				
				if(needItems>0) then
					PanelManager.CheckShow(PanelId.SHOWER_PROMPT_PANEL, {
						GatherMgr.SCENE_ENTITY_TYPE_1,
						GatherMgr.CurrentOptFurnitureId,
						1,
						interactFurnitureParaConfig.ConsumeTitle,
						interactFurnitureParaConfig.ConsumeDesc,--材料提示
						"1000242",--取消
						interactFurnitureParaConfig.ConsumeTitle,--洗澡
						nil,
						nil
						})
				else
					-- 没有条件的直接进行交互
					UnityClassUtils.FurnitureMgr.Instance:DoFunction(GatherMgr.CurrentOptFurnitureId)
				end
				
				
			end			
		elseif itemConfig.Type == 6 then
            if UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
                PanelManager.CheckShow(PanelId.UNION_ESTABLISH_PANEL)
            else
                PanelManager.CheckShow(PanelId.UNION_INFOMATION_PANEL)
            end
            GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        end
	elseif (GatherMgr.CurrentOptBuildingId > 0) then
		local building = UnityClassUtils.BuildingManager.Instance:GetBuildingById(GatherMgr.CurrentOptBuildingId)
		if (building == nil) then return end
		if (not building:CanWork()) then
			--显示修复提示
			PanelManager.CheckShow(PanelId.SHOWER_PROMPT_PANEL, {
				GatherMgr.SCENE_ENTITY_TYPE_2,
				GatherMgr.CurrentOptBuildingId,
				2,
				"1000352",--修理
				"1001135",
				"1000242",
				"1000241",
				nil,
				nil
				})
			return
		end
	elseif (tostring(GatherMgr.CurrentPetId) ~= "0") then	--宠物
		if PetMgr.Instance:PickupFirstPet(true) then
			return
		end
		--宠物名字
		local pet = PetMgr.Instance:GetMyPet(GameDataMgr.Instance.myProfile.mainPetId)
		if (pet == nil) then
			return
		end
		if (string.len(pet.name) == 0) then	--提示取名字
			PanelManager.CheckShow(PanelId.CHANGE_PET_NAME, {GameDataMgr.Instance.myProfile.mainPetId})
			return
		end
		--打开宠物小屋
		GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
		PanelManager.CheckShow(PanelId.PET_HOUSE, nil)
	elseif (tostring(GatherMgr.CurrentVehicleId) ~= "0") then    --载具
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
		PanelManager.CheckShow(PanelId.MOTOR_BAG_PANEL, GatherMgr.CurrentVehicleId)
	elseif (tostring(GatherMgr.CurrentNPCId) ~= "0") then
		--点击了npc,首先获取npc的静态id
		local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(GatherMgr.CurrentNPCId)
		if unit==nil then return end
		local configId=unit.ClientData.SubType
		UnityClassUtils.LogUtils.Debug("click npc say")
		local isGuide=false
		local conersaionId=nil
		local currentGuide = GuideController:GetCurrentGuideData()
		if currentGuide~=nil and currentGuide:ChceckIsComplete()==false then
			if currentGuide.guideConfigId~=0 then
				local guideConfig = GuideConfig.GetConfig(currentGuide.guideConfigId)
				if guideConfig.CompCond~=nil and guideConfig.CompCond~="" then
					local tab=UnityClassUtils.StrSplit(guideConfig.CompCond, ",")
					if tab~=nil and #tab>1 then
						if guideConfig.Type==4 and tab[1]==tostring(configId) then
							--当前的任务就是和这个npc对话
							isGuide=true
							conersaionId=guideConfig.DialogActionId
						end
					end
				end
			end
		end
		if isGuide==false then
			--普通对话，对话内容是
			local normalNpc=NormalNpcConfig.GetConfig(configId)
			local chat=normalNpc.Chat
			local len=#chat
			math.randomseed(tostring(os.time()):reverse():sub(1, 6))  
			local num=math.random(len)
			local dialogid=chat[num]
			conersaionId=dialogid
		end
		--判断当前的任务是不是包含和npc对话
		--把这两个参数传过去
		PanelManager.CheckShow(PanelId.NPC_CHATDIALOG, {isGuide,conersaionId,configId})
    end

--	if (GatherMgr.CurrentGatherId > 0) then
-- 		--GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
--		GatherMgr:Gather()
--	end
	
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

function M.RefreshChatMainActive()
	--[[
	if UnityClassUtils.FurnitureMgr.Instance:JudgeShowChatMain() then
		if not this.ChatObj.activeSelf then
			this.ChatObj:SetActive(true)
		end
	else
		if this.ChatObj.activeSelf then
			this.ChatObj:SetActive(false)
		end
	end
	]]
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

function M.OnShopMainClick()
	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.SHOP_MAIN, nil)
end

function M.OnSneakClick(msg)
    GameDataMgr.Instance.myPlayerUnit:OnChangeCurSneakState()
end

function M.OnAllianceClick(msg)
    -- 敬请期待
--	if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
--		local content = UnityClassUtils.LanguageString.GetLang("1001235")
--        UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
--    end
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

function M.OnStartCD()
    this.canUseFood = false
end

function M.OnRefreshCD(msg)
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	if (hero == nil) then
		return
	end
	if hero.equipSlot8 > 0 then
    	UIItemOperationUtils.RefreshSingleCD(hero.equipSlot8, this.FoodCDIcon, msg.Body)
    end
end

function M.OnFinishCD(msg)
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
	if (hero == nil) then
		return
	end
	if hero.equipSlot8 > 0 then
    	UIItemOperationUtils.RefreshSingleCD(hero.equipSlot8, this.FoodCDIcon, msg.Body)
    end

    this.canUseFood = true
end

return MainUIButtonsPanel