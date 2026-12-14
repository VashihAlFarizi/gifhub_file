local UIUtils = require("ZG3/Utils/UIUtils")
-- local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local Furniture = ZG3.Build.Furniture
local MessageManager = require("ZG3/Manager/MessageManager")
local PlayerItemMgr = ZG3.Game.PlayerItemManager.Instance
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ServerErrorCode = ZG3.Constants.ServerErrorCode
local GuiMgr = ZG3.GUI.GuiMgr
local Language = ZG3.Language
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local BUILDING_STATE = ZG3.Build.BUILDING_STATE

local M= {
    buildConfigId = 0,
    state = 0,
    buildType = 0,--建筑1 家具2
    --btnPosTable = {},
    --BTNS_Y = 36,
    --BTNS_DISTANCE = 86,
}

local this = M 

--地板 墙放置好后只能拆除或者升级 TODO:UI



function M.Awake(go)
	this.gameObject = go

	this.Btn_rotate = UIUtils.FindChildGo(go, "Btn_rotate")
    this.Btn_take = UIUtils.FindChildGo(go, "Btn_take")

    this.Btn_LevelUp = UIUtils.FindChildGo(go, "Btn_levelup")
    this.needItem = {}
    this.needItemIcon = {}
    this.needItemCount = {}
    for i = 1, 2 do
        this.needItem[i] = UIUtils.FindChildGo(go, "Btn_levelup/NeedBG" .. i)
        this.needItemIcon[i] = UIUtils.FindChildComponent(go, "Btn_levelup/NeedBG" .. i .. "/Prop", UISprite)
        this.needItemCount[i] = UIUtils.FindChildComponent(go, "Btn_levelup/NeedBG" .. i .. "/NumberLabel", UILabel)
    end

    -- 修复
    this.Btn_fix = UIUtils.FindChildGo(go, "Btn_fix")
    this.fixNeedItem = {}
    this.fixNeedItemIcon = {}
    this.fixNeedItemCount = {}
    for i = 1, 2 do
        this.fixNeedItem[i] = UIUtils.FindChildGo(go, "Btn_fix/NeedBG" .. i)
        this.fixNeedItemIcon[i] = UIUtils.FindChildComponent(go, "Btn_fix/NeedBG" .. i .. "/Prop", UISprite)
        this.fixNeedItemCount[i] = UIUtils.FindChildComponent(go, "Btn_fix/NeedBG" .. i .. "/NumberLabel", UILabel)
    end
    this.fixProgress = UIUtils.FindChildComponent(go, "Btn_fix/BuildLifeBG", UISlider)
    this.HPLabel = UIUtils.FindChildComponent(go, "Btn_fix/HPLabel", UILabel)

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROTATE_BUILDING, this.OnRotateBuildingClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAKE_BUILD, this.OnTakeBuildingClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_LEVEL_UP_BUILD, this.OnLevelUpBuildingClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_REPAIR_BUILD, this.OnRepairBuildingClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BUILDINGMENU_CHANGE, this.ToggleBuildingMenu)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BUILDINGMENU_REFRESH, this.RefreshBuildingMenu)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BUILDINGMENU_REFRESH_HP, this.RefreshBuildingMenuHp)
end

function M.Start()
    
end

function M.Update()
	
end

function M.OnShow(msg)    
    this.buildConfigId = msg.data[0]
    local buildingGO = msg.data[1]
    this.state = msg.data[2]
    this.buildType = msg.data[3]
    this.buildId = msg.data[4]
    local offsetHeight = msg.data[5]
    this.buildGlobalId = tostring(msg.data[6])  --建筑的新属性全局唯一id
    
    local follow = this.gameObject:GetComponent(typeof(TargetPosition))
    if (follow == nil) then
        follow = this.gameObject:AddComponent(typeof(TargetPosition))
    end
    follow.target = buildingGO.transform
    follow.targetHeight = offsetHeight

    this.DoRefreshBuildingMenu()
end

function M.Destroy()

end

function M.OnRotateBuildingClick(msg)
    UnityClassUtils.LogUtils.Debug("-----Btn_rotate click ")
    BuildModeMgr:RotateBuilding()
end

function M.OnTakeBuildingClick(msg)
    UnityClassUtils.LogUtils.Debug("-----OnTakeBuildingClick click ")

    local furnitureItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.buildConfigId)
    --验证此家具是否能回收
    if furnitureItemConfig.Categry == ItemCategryConstants.ItemCategry_3 then
        local furnitureConfig = UnityClassUtils.FurnitureConfig.GetConfig(furnitureItemConfig.RelatedId)
        local canRetrieve = furnitureConfig.CanRetrieve
        UnityClassUtils.LogUtils.Debug("furnitureItemConfig.Type=============="..furnitureItemConfig.Type)
        if (canRetrieve == false) then
            if (GuiMgr.Instance.bubbleMsgPanel ~= nil) then
                local msgContent = Language.LanguageString.GetLang("1000338")
                GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
            end

        --验证负重
        elseif (not PlayerItemMgr:CheckWeight(this.buildConfigId..",1")) then
            if (GuiMgr.Instance.bubbleMsgPanel ~= nil) then
                GuiMgr.Instance.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.WEIGHT_NOT_ENOUGH,nil)
            end
        --如果是工作台,,判断是否正在工作
        elseif(furnitureItemConfig.Type == 1)then
            BuildModeMgr:TakeBuilding(1)

        --如果是箱子,判断箱子里面是否有东西
        elseif(furnitureItemConfig.Type == 2)then
            BuildModeMgr:TakeBuilding(2)

        --除了箱子和工作台的其他物品
        else 
            BuildModeMgr:TakeBuilding(3)
        end
    elseif furnitureItemConfig.Categry == ItemCategryConstants.ItemCategry_4 then
        local buildingConfig = UnityClassUtils.BuildingConfig.GetConfig(furnitureItemConfig.RelatedId)
        local canRetrieve = buildingConfig.CanRetrieve
        if (canRetrieve == false) then
            if (GuiMgr.Instance.bubbleMsgPanel ~= nil) then
                local msgContent = Language.LanguageString.GetLang("1000338")
                GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
            end
        elseif (not PlayerItemMgr:CheckWeight(this.buildConfigId..",1")) then
            if (GuiMgr.Instance.bubbleMsgPanel ~= nil) then
                GuiMgr.Instance.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.WEIGHT_NOT_ENOUGH,nil)
            end
        else
            BuildModeMgr:RemoveBuilding()
        end
    elseif furnitureItemConfig.Categry == ItemCategryConstants.ItemCategry_7 then
        if (PlayerItemMgr:CheckWeight(this.buildConfigId..",1")) then
            BuildModeMgr:TakeDrawing()
        else
            if (GuiMgr.Instance.bubbleMsgPanel ~= nil) then
                GuiMgr.Instance.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.WEIGHT_NOT_ENOUGH,nil)
            end
        end
    end
end

function M.OnLevelUpBuildingClick(msg)
    if this.buildType == 1 then
        UnityClassUtils.BuildingManager.Instance:SendUpgradeBuilding(this.buildId)
    end
end

function M.OnRepairBuildingClick(msg)
    if (not this.canRepair) then
        if (GuiMgr.Instance.bubbleMsgPanel ~= nil and this.lessItemId ~= nil) then
            local lackItemCfg = UnityClassUtils.ItemConfig.GetConfig(this.lessItemId)
            if (lackItemCfg ~= null) then
                local lackItemName = Language.LanguageString.GetLang(lackItemCfg.Name)
                local tempBillBoardMsg = Language.LanguageString.GetLang("1000376", lackItemName)
                GuiMgr.Instance.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
            end
        end
        return
    end
    BuildModeMgr:Repair(this.buildGlobalId)
end

function M.ToggleBuildingMenu(msg)

    -- 切换建筑菜单显示隐藏,为啥之前逻辑这么复杂？待验证 by jinpeng
    this.gameObject:SetActive(msg.Body)

    -- this.Btn_take:SetActive(msg.Body)
    -- if this.buildType == 2 then
    --     this.Btn_rotate:SetActive(msg.Body)
    --     this.Btn_LevelUp:SetActive(false)
    -- else
    --     this.Btn_rotate:SetActive(false)
    --     if msg.Body then
    --         this.RefreshLevelUpNeedItems()
    --     else
    --         this.Btn_LevelUp:SetActive(false)
    --     end
    -- end
end

function M.RefreshBuildingMenu(msg)
    -- 纯粹刷新建筑菜单,不需要关系整个菜单是否显示
    if (this.buildGlobalId ~= tostring(msg.Body)) then
        return
    end

    this.DoRefreshBuildingMenu()
end

-- 所有按钮显示刷新等
function M.DoRefreshBuildingMenu()

    --如果是破损状态只显示破损的，其他的都隐藏
    if (this.buildType == 1) then
        this.building = UnityClassUtils.BuildingManager.Instance:GetBuildingById(this.buildId)
    elseif (this.buildType ==2) then
        this.building = UnityClassUtils.FurnitureMgr.Instance:GetFurnitureById(this.buildId)
    else
        this.building = UnityClassUtils.BuildingBlueprintMgr.Instance:GetBuildingBlueprintById(this.buildId)
    end

    if (this.building == nil) then
        return
    end
    if this.buildType == 3 then
        if (this.building.DrawingState == 0) then
            -- 正常状态逻辑
            if (this.Btn_fix.activeSelf) then
                this.Btn_fix:SetActive(false)
            end
            if (this.state == 0 or this.state == 2) then
                local isEmpty = this.building:CheckIsEmpty()
                this.Btn_rotate:SetActive(true and isEmpty)
                this.Btn_take:SetActive(true)
            end
            this.RefreshLevelUpNeedItems()
        elseif (this.building.DrawingState == 1) then
            -- 受损
            if (this.Btn_LevelUp.activeSelf) then
                this.Btn_LevelUp:SetActive(false)
            end
            if (this.Btn_rotate.activeSelf) then
                this.Btn_rotate:SetActive(false)
            end
            if (this.Btn_take.activeSelf) then
                this.Btn_take:SetActive(false)
            end
            if (not this.Btn_fix.activeSelf) then
                this.Btn_fix:SetActive(false)
            end
        else
            if (this.Btn_LevelUp.activeSelf) then
                this.Btn_LevelUp:SetActive(false)
            end
            if (this.Btn_rotate.activeSelf) then
                this.Btn_rotate:SetActive(false)
            end
            if (this.Btn_take.activeSelf) then
                this.Btn_take:SetActive(false)
            end
            if (not this.Btn_fix.activeSelf) then
                this.Btn_fix:SetActive(true)
            end
        end
    else
        if (this.building.BuildingState == BUILDING_STATE.BUILDING_STATE_NORMAL) then
            -- 正常状态逻辑
            if (this.Btn_fix.activeSelf) then
                this.Btn_fix:SetActive(false)
            end
            if (this.state == 0 or this.state == 2) then
                this.Btn_rotate:SetActive(this.buildType == 2 or this.buildType ==3)
                this.Btn_take:SetActive(true)
            end
            this.RefreshLevelUpNeedItems()
        else
            -- 受损
            if (this.Btn_LevelUp.activeSelf) then
                this.Btn_LevelUp:SetActive(false)
            end
            if (this.Btn_rotate.activeSelf) then
                this.Btn_rotate:SetActive(false)
            end
            if (this.Btn_take.activeSelf) then
                this.Btn_take:SetActive(false)
            end
            if (not this.Btn_fix.activeSelf) then
                this.Btn_fix:SetActive(true)
            end
    
            this.fixProgress.value = (this.building:GetHp() / this.building:GetHpMax())
            this.HPLabel.text = string.format("%d/%d", this.building:GetHp(), this.building:GetHpMax())
    
            local repairNeedItems = this.building:GetRepairNeedItems()
            if (repairNeedItems == nil) then
                for i = 1, 2 do
                    this.fixNeedItem[i]:SetActive(false)
                end
                return
            end
    
            local repairItemCatogry = 0
            local iter = repairNeedItems:GetEnumerator() 
    
            this.canRepair = true
            this.lessItemId = nil
    
            while iter:MoveNext() do
    
                repairItemCatogry = repairItemCatogry + 1
    
                local itemId = iter.Current.Key
                local itemCount = iter.Current.Value
    
                this.fixNeedItem[repairItemCatogry]:SetActive(true)
                UnityClassUtils.SetSprite(this.fixNeedItemIcon[repairItemCatogry], itemId)
    
                this.fixNeedItemCount[repairItemCatogry].text = tostring(itemCount)
                local myNeedItem = PlayerItemMgr:GetItem(itemId)
                if myNeedItem == nil or myNeedItem.m_ItemTotalCount < itemCount then
                    this.fixNeedItemCount[repairItemCatogry].color = UnityClassUtils.ColorRed
                    this.canRepair = false
                    if (this.lessItemId == nil) then
                        this.lessItemId = itemId
                    end
                else
                    this.fixNeedItemCount[repairItemCatogry].color = UnityClassUtils.ColorWhite
                end                      
            end
    
            if (repairNeedItems.Count < #this.fixNeedItem) then
                for i=repairNeedItems.Count+1,#this.fixNeedItem do
                    this.fixNeedItem[i]:SetActive(false)
                end
            end
    
        end
    end
end

function M.RefreshBuildingMenuHp(msg)
    -- 纯粹刷新建筑菜单,不需要关系整个菜单是否显示
    if (this.buildGlobalId ~= tostring(msg.Body)) then
        return
    end

    if (this.building == nil or not this.Btn_fix.activeSelf) then
        return
    end
    
    this.fixProgress.value = (this.building:GetHp() / this.building:GetHpMax())
    this.HPLabel.text = string.format("%d/%d", this.building:GetHp(), this.building:GetHpMax())

end

function M.RefreshLevelUpNeedItems()
    if this.buildType ~= 1 then
        this.Btn_LevelUp:SetActive(false)
        return
    end

    local itemCfg = UnityClassUtils.ItemConfig.GetConfig(this.buildConfigId)
    local buildingCfg = UnityClassUtils.BuildingConfig.GetConfig(itemCfg.RelatedId)
    if tonumber(buildingCfg.NextLevelId) == 0 then
        this.Btn_LevelUp:SetActive(false)
        return
    end

    local needItemDicCount = UnityClassUtils.BuildingManager.Instance:GetBuildingLevelUpNeedItemsCount(this.buildId)
    if needItemDicCount <= 0 then
        this.Btn_LevelUp:SetActive(false)
        return
    end

    this.Btn_LevelUp:SetActive(true)

    for i = 1, 2 do
        local needItemKV = UnityClassUtils.BuildingManager.Instance:GetBuildingLevelUpNeedItemByIndex(this.buildId, i)
        if tonumber(needItemKV.Key) == 0 or tonumber(needItemKV.Value) == 0 then
            this.needItem[i]:SetActive(false)
        else
            this.needItem[i]:SetActive(true)
            UnityClassUtils.SetSprite(this.needItemIcon[i], needItemKV.Key)

            this.needItemCount[i].text = tostring(needItemKV.Value)
            local myNeedItem = PlayerItemMgr:GetItem(needItemKV.Key)
            if myNeedItem == nil or myNeedItem.m_ItemTotalCount < tonumber(needItemKV.Value) then
                this.needItemCount[i].color = UnityClassUtils.ColorRed
            else
                this.needItemCount[i].color = UnityClassUtils.ColorWhite
            end
        end
    end
end

return M
