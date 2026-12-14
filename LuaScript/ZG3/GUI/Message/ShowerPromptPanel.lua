local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local ItemConfig = LTConfig.ItemConfig
local FurnitureConfig = LTConfig.FurnitureConfig
local InteractFurnitureParaConfig = LTConfig.InteractFurnitureParaConfig

--[[
    通用框，所有消耗某些物品进行的操作
--]] 
local ShowerPromptPanel = 
{
}
local M = ShowerPromptPanel
local this = ShowerPromptPanel


function M.Awake(go)
    this.obj = go

    this.TitleLabel = UIUtils.FindChildComponent(go, "ShowerBG/TopBG/TopLabel", UILabel)
    this.ContentLabel = UIUtils.FindChildComponent(go, "ShowerBG/ShowerLabel", UILabel)

    this.TwoButtonObj = UIUtils.FindChildGo(go, "ShowerBG/BottomObj/TwoButtonObj")
    this.TwoCancelBtnLabel = UIUtils.FindChildComponent(this.TwoButtonObj, "CancelButtonBG/CancelLabel", UILabel)
    
    -- 确认按钮
    this.TwoConfirmBtnLabel = UIUtils.FindChildComponent(this.TwoButtonObj, "OkButtonBG/OkLabel", UILabel)
    this.TwoConfirmBtnSpr = UIUtils.FindChildComponent(this.TwoButtonObj, "OkButtonBG", UISprite)

    this.ItemCellTemplate = UIUtils.FindChildGo(go, "ShowerBG/ItemCellTemplate")

    --uigrid
    this.ItemListGrid = UIUtils.FindChildComponent(go, "ShowerBG/itemList", UIGrid)

    -- this.PropSpr = UIUtils.FindChildComponent(go, "ShowerBG/PropBG/Prop", UISprite)
    -- this.NumberLabel = UIUtils.FindChildComponent(go, "ShowerBG/PropBG/NumberLabel", UILabel)

    this.luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_SHOWER_PROMPT_PANEL_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_SHOWER_PROMPT_PANEL_CANCEL, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_SHOWER_PROMPT_PANEL_COMFIRM, this.OnComfirmButtonClick)

end

function M.Initialize()

end

--通用
--[[
1:家具or建筑orother?(参考SCENE_ENTITY_TYPE_1...)
2:对应的id(如家具id)
3:修理还是洗澡性功能?(1:功能，2:修理, ...)
4:title
5:content
6:btn1-cancel lang
7:btn2-ok lang
8:btn1 cancel msg id
9:btn2 msg id
--]]
function M.OnShow(msg)
    if nil == msg.Body then
        UnityClassUtils.LogUtils.Debug("[ShowerPromptPanel] OnShow Error nil value")
        return
    end
    this.entityType = msg.Body[1]
    this.entityId = msg.Body[2]  --家具id
    if (this.entityId == nil or this.entityId <= 0) then
        return
    end
    this.actionType = msg.Body[3]
    local titleKey = msg.Body[4]
    local contentKey = msg.Body[5]
    local cancelBtnKey = msg.Body[6]
    local confirmBtnKey = msg.Body[7]
    this.cancelMessageID = msg.Body[8]
    this.confirmMessageID = msg.Body[9]

    this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(titleKey)
    this.ContentLabel.text = UnityClassUtils.LanguageString.GetLang(contentKey)
    this.TwoCancelBtnLabel.text = UnityClassUtils.LanguageString.GetLang(cancelBtnKey)
    this.TwoConfirmBtnLabel.text = UnityClassUtils.LanguageString.GetLang(confirmBtnKey)

    this.ParseItemList()

    -- 按钮状态

    UnityClassUtils.LogUtils.Debug("this.canFunction:"..tostring(this.canFunction))

    if this.canFunction then
        this.TwoConfirmBtnSpr.spriteName = UnityClassUtils.ButtonBlueBgName
        this.TwoConfirmBtnLabel.color = UnityClassUtils.ColorWhite
    else
        this.TwoConfirmBtnSpr.spriteName = UnityClassUtils.ButtonGrayBgName
        this.TwoConfirmBtnLabel.color = UnityClassUtils.ColorGray
    end

end

function M.ParseItemList()

    this.canFunction = true

    local needItems = nil
    if (this.entityType == UnityClassUtils.GatherMgr.SCENE_ENTITY_TYPE_1) then
        -- 家具类
        local furniture = UnityClassUtils.FurnitureMgr.Instance:GetFurnitureById(this.entityId)
        if (furniture == nil) then
            this.canFunction = false
            return 
        end

        if (this.actionType == 1) then
            needItems = furniture:GetFunctionNeedItems()
        elseif (this.actionType == 2) then
            needItems = furniture:GetRepairNeedItems()
        end
    elseif (this.entityType == UnityClassUtils.GatherMgr.SCENE_ENTITY_TYPE_2) then
        -- 建筑类
        local building = UnityClassUtils.BuildingManager.Instance:GetBuildingById(this.entityId)
        if (building == nil) then 
            this.canFunction = false
            return 
        end

        if (this.actionType == 1) then
            this.canFunction = false
            return  --不存在
        elseif (this.actionType == 2) then
            needItems = building:GetRepairNeedItems()
        end
    end

    local childCount = this.ItemListGrid.transform.childCount
    local size = 0
    if (needItems ~= nil) then
        size = needItems.Count
    end

    if (size > 0) then
        local itemIdx = 0
        local iter = needItems:GetEnumerator() 

        this.canRepair = true
        this.lessItemId = nil

        while iter:MoveNext() do

            local CellGO = nil
            if (itemIdx <= childCount -1) then
                --之前有，直接复用
                CellGO = this.ItemListGrid.transform:GetChild(i).gameObject
            else
                CellGO = NGUITools.AddChild(this.ItemListGrid.gameObject, this.ItemCellTemplate)
            end
            
            if (not CellGO.activeSelf) then
                CellGO:SetActive(true)
            end

            local itemId = iter.Current.Key
            local itemCount = iter.Current.Value

            this.SetCell(CellGO, itemId, itemCount)

            itemIdx = itemIdx + 1                    
        end
    else
        this.canFunction = true
    end

    if (needItems.Count < childCount) then
        for i=needItems.Count+1,childCount do
            local CellGO = this.ItemListGrid.transform:GetChild(i).gameObject
            if (CellGO.activeSelf) then
                CellGO:SetActive(false)
            end
        end
    end

    this.ItemListGrid:Reposition()

end

function M.SetCell(go, itemId, itemCount)
    
    local PropSpr = UIUtils.FindChildComponent(go, "Prop", UISprite)
    local PropLbl = UIUtils.FindChildComponent(go, "NumberLabel", UILabel)

    local owneNum = 0
    local myNeedItem = UnityClassUtils.PlayerItemMgr.Instance:GetItem(itemId)
    if (myNeedItem ~= nil) then
        owneNum = myNeedItem.m_ItemTotalCount
    end

    UnityClassUtils.SetSprite(PropSpr, itemId)
    PropLbl.text = owneNum.."/"..itemCount
    if (owneNum >= itemCount) then
        PropLbl.color = UnityClassUtils.ColorWhite
    else --不够
        PropLbl.color = UnityClassUtils.ColorRed
        this.canFunction = false
        this.lessItemId = itemId
    end

end

function M.Start()

end

function M.Update()

end

function M.OnDestroy()
    this.confirmMessageID = nil
    this.cancelMessageID = nil
end

function M.OnComfirmButtonClick()

    if (not this.canFunction) then
        if (UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel ~= nil and this.lessItemId ~= nil) then
            local lackItemCfg = UnityClassUtils.ItemConfig.GetConfig(this.lessItemId)
            if (lackItemCfg ~= null) then
                local lackItemName = UnityClassUtils.LanguageString.GetLang(lackItemCfg.Name)
                local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000376", lackItemName)
                UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
            end
        end
        return
    end

    if this.confirmMessageID ~= nil then
        MessageManager.SendMessage(this.confirmMessageID, nil)
    end
    PanelManager.Close(PanelId.SHOWER_PROMPT_PANEL)

    if (this.entityType == UnityClassUtils.GatherMgr.SCENE_ENTITY_TYPE_1) then
        -- 家具类
        local furniture = UnityClassUtils.FurnitureMgr.Instance:GetFurnitureById(this.entityId)
        if (furniture == nil) then return end

        if (this.actionType == 1) then
            -- 互动专用接口
            UnityClassUtils.FurnitureMgr.Instance:DoFunction(this.entityId)
        elseif (this.actionType == 2) then
            UnityClassUtils.BuildModeMgr.Instance:Repair(tostring(furniture:GetGlobalId()))
        end
    elseif (this.entityType == UnityClassUtils.GatherMgr.SCENE_ENTITY_TYPE_2) then
        -- 建筑类
        local building = UnityClassUtils.BuildingManager.Instance:GetBuildingById(this.entityId)
        if (building == nil) then return end

        if (this.actionType == 1) then
            return  --不存在
        elseif (this.actionType == 2) then
            UnityClassUtils.BuildModeMgr.Instance:Repair(tostring(building:GetGlobalId()))
        end
    end
    
end

function M.OnCloseButtonClick()
    if this.cancelMessageID ~= nil then
        MessageManager.SendMessage(this.cancelMessageID, nil)
    end
    PanelManager.Close(PanelId.SHOWER_PROMPT_PANEL)
end

return ShowerPromptPanel