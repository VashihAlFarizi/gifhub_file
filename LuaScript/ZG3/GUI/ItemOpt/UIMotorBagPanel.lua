local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local MessageManager = require("ZG3/Manager/MessageManager")

local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized

local ZG3ItemValueType = LT.Game.ZG3ItemValueType

local UIMotorBagPanel = 
{
    DOUBLE_CLICK_LIMIT_TIME = 0.3,
    doubleClickTime = 0.3,

    TEMP_MOTOR_BAG_TARGET_NUM = 4,--改这个没用，在OnShow里面读表。不过暂时写死，可以随便改
    TEMP_MOTOR_BAG_MAX_NUM = 8,
}

local M = UIMotorBagPanel
local this = UIMotorBagPanel

function M.Awake(go)
--Button
    this.obj = go

    this.UseButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton", UISprite)
    this.UseButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
    this.SplitButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton", UISprite)
    this.SplitButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton/SplitLabel", UILabel)
    this.TransferAllButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton", UISprite)
    this.TransferAllButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton/TransferAllLabel", UILabel)

    this.CellTemplate = UIUtils.FindChildGo(go, "DragPanel/CellTemplate")
--RoleStatus
    this.HungryvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HungryBG/HungryvalueLabel", UILabel)
    this.ThirstyvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/ThirstyBG/ThirstyvalueLabel", UILabel)
    this.HpvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HpBG/HpvalueLabel", UILabel)

    this.MoneyLabel = UIUtils.FindChildComponent(go, "interfacetop/ZGoldBG/Label", UILabel)

--CellProperty
    this.dragItemIcon = UIUtils.FindChildComponent(go, "DragPanel/DragItemIcon", UISprite)
    this.cellParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player/Table", UIGrid)
    this.cellPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIPanel)
    this.cellScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIScrollView)
    this.cellSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", SpringPanel)

    this.bagParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player/Table", UIGrid)
    this.bagPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIPanel)
    this.bagScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIScrollView)
    this.bagSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", SpringPanel)

    this.cellCount = 0
    this.CellObj = {}
    this.CellBG = {}
    this.CellEndurance = {}
    this.CellIcon = {}
    this.CellLabel = {}
    this.CellSelectOuter = {}
    this.CellItemCD = {}
--MotorInfo
    local tempRightObj = UIUtils.FindChildGo(go, "RightSynthesizedTable")

    this.MotorFoodBG = UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/CellBG", UISprite)
    this.MotorFoodBC = UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/CellBG", UnityEngine.BoxCollider)
    this.MotorFoodNullIcon = UIUtils.FindChildGo(tempRightObj, "MotorCellBG/CellBG/FuelIcon")
    --为了统一数据，就，作为Table啦
    this.MotorFoodIcon = {UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/CellBG/PropIcon", UISprite)}
    this.MotorFoodLabel = {UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/CellBG/NumberLabel", UILabel)}

    this.MotorOilSlider = UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/MotorFuel/MotorFuelBG/Sprite", UISprite)
    this.MotorOilLabel = UIUtils.FindChildComponent(tempRightObj, "MotorCellBG/MotorFuel/FuelLabel", UILabel)

--MotorBagCellProperty
--偷个懒，用box的代码
    this.BoxCellTemplate = UIUtils.FindChildGo(go, "DragPanel/MotorCellTemplate")
    this.boxCellParent = UIUtils.FindChildComponent(tempRightObj, "CompositeInterfaceBG/MotorBagContain", UIGrid)

    this.boxCellCount = 0
    this.boxCellBG = {}
    this.boxCellEndurance = {}
    this.boxCellObj = {}
    this.boxCellIcon = {}
    this.boxCellLabel = {}
    this.boxCellSelectOuter = {}
    this.boxCellLock = {}
    this.boxCellItemCD = {}
end

function M.Initialize()
end

function M.OnShow(msg)
    --lua里面没有继承诶。只能每个里面都写了？
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, false}

    this.VehicleUid = msg.Body
    this.VehicleUniqueId = UnityClassUtils.VehicleManager.Instance:GetUniqueIdByUid(this.VehicleUid)

    this.PlayerHero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)

    --有些东西还是需要加在OnShow的时候
    if this.currentCellID ~= nil and this.currentCellID >= 0 then
        if #this.CellSelectOuter >= this.currentCellID and this.CellSelectOuter[this.currentCellID].activeSelf then
            this.CellSelectOuter[this.currentCellID]:SetActive(false)
        end
        if #this.boxCellSelectOuter >= this.currentCellID and this.boxCellSelectOuter[this.currentCellID].activeSelf then
            this.boxCellSelectOuter[this.currentCellID]:SetActive(false)
        end
    end

    this.boxCellDatas = UnityClassUtils.VehicleManager.Instance:GetPackItemsByDBId(this.VehicleUniqueId)
    this.motorFoodData = UnityClassUtils.VehicleManager.Instance:GetBowlItemByDBId(this.VehicleUniqueId)
    this.IsSelectBagCell = 0

    this.UpdateRoleStatus()
    this.ResetBagCell()
    this.ResetBoxCell()
    this.ResetFoodCell()
    this.OnGoldUpdate()
    this.RefreshMotorInfo()

    this.IsBagCell = false
    this.isClickShowTips = false
    -- this.EasyTouchStartListener = UnityClassUtils.LuaUtils.ListenTouchStart(this.HandleTouchStart)
    -- this.EasyTouchUpListener = UnityClassUtils.LuaUtils.ListenTouchUp(this.HandleTouchUp)

    --不需要Unregister。自动清除所有，在destroy的时候
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_USE, this.OnUseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_SPLIT, this.OnSplitButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_DESTROY, this.OnDestroyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_DRIVE, this.OnDriveButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_TRANSFERALL, this.OnTransferallButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MOTOR_BAG_USE_OIL, this.OnUseMotorFoodButtonClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MOTOR_BAG_RESET_CELL, this.ResetBoxCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MOTOR_BAG_RESET_OIL_CELL, this.ResetFoodCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MOTOR_BAG_SPLIT, this.BoxSplitCallback)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_REFRESH_MOTOR_INFO, this.RefreshMotorInfo)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)

    if this.cellCount >= 1 and UIItemOperationUtils.cellDatas.Count >= 1 then
        this.currentCellID = 1
        this.currentSelectCell = this.CellIcon[1].transform
        this.currentSelectCellParent = this.currentSelectCell.parent
        this.CellSelectOuter[1]:SetActive(true)
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        this.JudgeCellItemSplittable()
        this.IsBagCell = true
        this.IsSelectBagCell = 0
    end

    this.featureCellID = -1
    this.doubleClickTime = this.DOUBLE_CLICK_LIMIT_TIME
end

function M.Start()
     this.CellTemplate:SetActive(false)
     this.BoxCellTemplate:SetActive(false)
     UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

local function UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_USE, this.OnUseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_SPLIT, this.OnSplitButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_DESTROY, this.OnDestroyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_DRIVE, this.OnDriveButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_TRANSFERALL, this.OnTransferallButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MOTOR_BAG_USE_OIL, this.OnUseMotorFoodButtonClick)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_MOTOR_BAG_RESET_CELL, this.ResetBoxCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_MOTOR_BAG_RESET_OIL_CELL, this.ResetFoodCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_MOTOR_BAG_SPLIT, this.BoxSplitCallback)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_REFRESH_MOTOR_INFO, this.RefreshMotorInfo)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)

    -- if this.EasyTouchStartListener then
    --     UnityClassUtils.LuaUtils.RemoveTouchStartListener(this.EasyTouchStartListener)
    --     this.EasyTouchStartListener = nil
    -- end
    -- if this.EasyTouchUpListener then
    --     UnityClassUtils.LuaUtils.RemoveTouchUpListener(this.EasyTouchUpListener)
    --     this.EasyTouchUpListener = nil
    -- end
end

function M.Update()
    if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
        this.doubleClickTime = this.doubleClickTime + Time.deltaTime
    else
        if this.isClickShowTips then
            this.isClickShowTips = false
            if this.IsSelectBagCell == 0 then
                PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
                    this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
            elseif this.IsSelectBagCell == 1 then
                PanelManager.CheckShow(PanelId.TIPS, {this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID,
                    this.currentSelectCell.parent.position, this.boxCellIcon[this.currentCellID].width, this.boxCellIcon[this.currentCellID].height})
            elseif this.IsSelectBagCell == 2 then
                if this.motorFoodData ~= nil then
                    PanelManager.CheckShow(PanelId.TIPS, {this.motorFoodData.m_ItemID,
                        this.currentSelectCell.parent.position, this.MotorFoodIcon[1].width, this.MotorFoodIcon[1].height})
                end
            end
        end
    end
    if this.commonJudgeTable[1] and (this.isPointerOnPanel or this.isPointerOnBoxPanel or this.isPointerOnFoodCell or this.featureCellID ~= nil or this.featureCellID ~= -1) then
        if not this.commonJudgeTable[2] then
            if this.featureSelectCell == nil or this.featureCellID == nil then
                this.commonJudgeTable[2] = true
                this.commonJudgeTable[3] = false
            else
                
                if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
                    this.commonJudgeTable[2], this.commonJudgeTable[3] = UIItemOperationUtils.JudgeDragOrMove(this.featureSelectCell, this.finger)
                end
                if this.commonJudgeTable[3] then
                    if this.featureSelectCell ~= this.currentSelectCell then
                        this.FeatureReplaceCurrentCell()
                    end
                    if this.IsBagCell then
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1])
                    elseif this.isPointerOnBoxPanel then
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, this.boxCellDatas[this.GetCurrentBoxID() - 1])
                    elseif this.isPointerOnFoodCell then
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, this.motorFoodData)
                    end
                    UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
                end
            end
        end
        if this.commonJudgeTable[2] then
            --move
            if this.cellSpringPanel.enabled then
                this.cellSpringPanel.enabled = false
            end
            if not this.commonJudgeTable[3] then
                --panel的move？不存在的
            else --drag
                if nil ~= this.currentSelectCell then
                    if this.IsBagCell then
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.CellIcon[this.currentCellID], 
                            this.CellLabel[this.currentCellID], this.finger)
                    elseif this.isPointerOnBoxPanel then
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.boxCellIcon[this.currentCellID], 
                            this.boxCellLabel[this.currentCellID], this.finger)
                    elseif this.isPointerOnFoodCell then
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.MotorFoodIcon[1], 
                            this.MotorFoodLabel[1], this.finger)
                    end
                end
            end
        end
    end
end

function M.OnClose()
    UnReigsterEvents()
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.UpdateRoleStatus()
    if this.PlayerHero.hunger < UIItemOperationUtils.playerStateThreshold then
        this.HungryvalueLabel.color = UnityClassUtils.ColorRed
    else
        this.HungryvalueLabel.color = UnityClassUtils.ColorWhite
    end

    if this.PlayerHero.thirst < UIItemOperationUtils.playerStateThreshold then
        this.ThirstyvalueLabel.color = UnityClassUtils.ColorRed
    else
        this.ThirstyvalueLabel.color = UnityClassUtils.ColorWhite
    end

    this.HungryvalueLabel.text = this.PlayerHero.hunger
    this.ThirstyvalueLabel.text = this.PlayerHero.thirst
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnHpUpdate(msg)
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnGoldUpdate(msg)
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.OnStartCD()
    if this.IsBagCell then
        if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        end
    else
        if this.boxCellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID, 
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemCategry, 
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemType)
        end
    end
end

function M.OnRefreshCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
    UIItemOperationUtils.RefreshItemCD(this.boxCellDatas, this.boxCellItemCD, msg.Body)
end

function M.OnFinishCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
    UIItemOperationUtils.RefreshItemCD(this.boxCellDatas, this.boxCellItemCD, msg.Body)
    if this.IsBagCell then
        if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        end
    else
        if this.boxCellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID, 
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemCategry, 
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemType)
        end
    end
end

function M.FeatureReplaceCurrentCell()
    if this.featureCellID < 0 then
        return 
    end
    if this.IsBagCell then
        if this.featureCellID > UIItemOperationUtils.cellDatas.Count then
            return
        end
    elseif this.isPointerOnBoxPanel then
        if this.featureCellID > this.boxCellDatas.Count then
            return
        end
    elseif this.isPointerOnFoodCell then
        if this.featureCellID > 1 then
            return
        end
    end

    if this.currentCellID ~= nil and this.currentCellID ~= -1 then
        if #this.CellSelectOuter >= this.currentCellID and this.CellSelectOuter[this.currentCellID].activeSelf then
            this.CellSelectOuter[this.currentCellID]:SetActive(false)
        end
        if #this.boxCellSelectOuter >= this.currentCellID and this.boxCellSelectOuter[this.currentCellID].activeSelf then
            this.boxCellSelectOuter[this.currentCellID]:SetActive(false)
        end
    end

    if this.IsBagCell then
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.CellIcon[this.featureCellID].transform
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        this.currentSelectCellParent = this.currentSelectCell.parent

        this.CellSelectOuter[this.currentCellID]:SetActive(true)
        this.IsSelectBagCell = 0
        this.JudgeCellItemSplittable()
    elseif this.isPointerOnBoxPanel then
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.boxCellIcon[this.featureCellID].transform
        this.JudgeCellItemUseable(this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID,
            this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemCategry, 
            this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemType)
        this.currentSelectCellParent = this.currentSelectCell.parent

        if #this.boxCellSelectOuter >= this.currentCellID then
            this.boxCellSelectOuter[this.currentCellID]:SetActive(true)
        end
        this.IsSelectBagCell = 1
        this.JudgeCellItemSplittable()
    elseif this.isPointerOnFoodCell then
        if this.motorFoodData ~= nil then
            this.currentCellID = this.featureCellID

            this.currentSelectCell = this.MotorFoodIcon[this.featureCellID].transform
            this.JudgeCellItemUseable(this.motorFoodData.m_ItemCategry, 
                this.motorFoodData.m_ItemType)
            this.currentSelectCellParent = this.currentSelectCell.parent

            --this.boxCellSelectOuter[this.currentCellID]:SetActive(true)
            this.IsSelectBagCell = 2
            this.JudgeCellItemSplittable()
        else
            this.IsSelectBagCell = 2
        end
    end
end

function M.JudgeCellItemUseable(itemID, itemCategry, itemType)
    if (itemCategry == 1 and itemType == 2 
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(itemID) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(itemID) == 0)
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(0) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(0) == 0))
        or (itemCategry == 2)
        or ((itemCategry == 3 or itemCategry == 4) and UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home) 
        or (itemCategry == 6 and this.IsSelectBagCell == 0)
        then
        this.currentCellUseable = true
    else
        this.currentCellUseable = false
    end
    --判断和表现，不需要分开的吧
    if this.currentCellUseable then
        this.UseButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.UseButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.UseButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.UseButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.JudgeCellItemSplittable()
    this.currentCellSplittable = false
    if this.IsSelectBagCell == 0 then
        if (this.currentCellID ~= nil and this.currentCellID <= UIItemOperationUtils.cellDatas.Count) then
            tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        else
            tempCellData = nil
        end
    elseif this.IsSelectBagCell == 1 then
        if (this.currentCellID ~= nil and this.currentCellID <= this.boxCellDatas.Count) then
            tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        else
            tempCellData = nil
        end
    elseif this.IsSelectBagCell == 2 then
        if (this.currentCellID ~= nil and this.motorFoodData ~= nil) then
            tempCellData = this.motorFoodData
        else
            tempCellData = nil
        end
    end

    if nil ~= tempCellData and tempCellData.m_ItemCount >= 1 and tempCellData.m_ItemCategry ~= 2 then
        this.currentCellSplittable = true
    end

    if this.currentCellSplittable then
        this.SplitButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.SplitButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.SplitButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.SplitButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.JudgeTransferAllButton()
    if this.loadValue > 0 then
        this.TransferAllButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.TransferAllButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.TransferAllButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.TransferAllButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.HandleTouchStart(gesture)
    if nil ~= this.finger then
        return
    end
    this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便
    this.commonJudgeTable, this.startPos = UIItemOperationUtils.HandleTouchStart(gesture)

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.startPos)
    this.isPointerOnBoxPanel = UIItemOperationUtils.IsPointerDownOnGrids({this.boxCellParent}, this.startPos)
    this.isPointerOnFoodCell = UIItemOperationUtils.IsPointerDownOnBoxColliders({this.MotorFoodBC}, this.startPos)
    if this.isPointerOnPanel then
        this.startPanelPos = this.cellPanel.transform.localPosition
        this.startPanelOffest = this.cellPanel.clipOffset

        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1]  = 
            UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.CellIcon)
        this.IsBagCell = true
    elseif this.isPointerOnBoxPanel then
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.boxCellIcon)
        this.IsBagCell = false
    elseif this.isPointerOnFoodCell then
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.MotorFoodIcon)
        this.IsBagCell = false
    end

    if this.featureCellID ~= nil and this.featureCellID > 0 then
        this.finger = 0
    end
end

function M.HandleTouchUp(gesture)
    this.commonJudgeTable[1] = false
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false

    if this.finger == nil then
        return
    end
    this.upPos = UIItemOperationUtils.GetTouchPosition(this.finger)

    --这里是处理拖拽吧，上面已经把feature更新为current了
    if this.currentCellID ~= nil and this.currentCellID > 0 and this.commonJudgeTable[3] then
        if this.IsBagCell then
            if UIItemOperationUtils.IsPointerDownOnGrids({this.boxCellParent}, this.upPos) then
                local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
                local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_MOTOR_BAG_MAX_NUM)
                this.MoveItemUtil(tempCellData, tempMoveNum, 0, this.VehicleUniqueId, 7, 2102)

            elseif UIItemOperationUtils.IsPointerDownOnBoxColliders({this.MotorFoodBC}, this.upPos) then
                local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
                if tempCellData.m_ItemID == 10010031 then
                    local tempMoveNum = UIItemOperationUtils.SingleCellMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.motorFoodData)
                    this.MoveItemUtil(tempCellData, tempMoveNum, 0, this.VehicleUniqueId, 8, 2102)
                end
            end
        elseif this.isPointerOnBoxPanel then
            if UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
                local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                this.MoveItemUtil(tempCellData, tempMoveNum, this.VehicleUniqueId, 0, 7, 1002)
            elseif UIItemOperationUtils.IsPointerDownOnBoxColliders({this.MotorFoodBC}, this.upPos) then
                local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                if tempCellData.m_ItemID == 10010031 then
                    local tempMoveNum = UIItemOperationUtils.SingleCellMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.motorFoodData)
                    this.MoveItemUtil(tempCellData, tempMoveNum, this.VehicleUniqueId, -this.VehicleUniqueId, 9, 2102)
                end
            end
        elseif this.isPointerOnFoodCell then
            if this.motorFoodData ~= nil then
                if UIItemOperationUtils.IsPointerDownOnGrids({this.boxCellParent}, this.upPos) then
                    local tempCellData = this.motorFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_MOTOR_BAG_MAX_NUM)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -this.VehicleUniqueId, this.VehicleUniqueId, 9, 2102)

                elseif UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
                    local tempCellData = this.motorFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, this.VehicleUniqueId, 0, 8, 1002)
                end
            end
        end
    end

    if this.commonJudgeTable[3] then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drop")
    elseif not this.tempHasMoved then
        if this.IsBagCell then
            if this.featureCellID <= UIItemOperationUtils.cellDatas.Count  then
                UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
            end
        elseif this.isPointerOnBoxPanel then
            if this.featureCellID <= this.boxCellDatas.Count then
                UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
            end
        elseif this.isPointerOnFoodCell then
            if this.motorFoodData ~= nil then
                UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
            end
        end
    end

    if this.IsBagCell then
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID])
    elseif this.isPointerOnBoxPanel then
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.boxCellIcon[this.currentCellID], this.boxCellLabel[this.currentCellID])
    elseif this.isPointerOnFoodCell then
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.MotorFoodIcon[1], this.MotorFoodLabel[1])
    end

    if this.tempHasMoved then

    else 
        --选中
        if this.featureSelectCell ~= this.currentSelectCell then
            this.isClickShowTips = false
            this.FeatureReplaceCurrentCell()
        --双击
        elseif this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
            this.isClickShowTips = false
            if this.IsBagCell then
                if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
                    local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_MOTOR_BAG_MAX_NUM)
                    if tempCellData.m_ItemID == 10010031 then
                        this.MoveItemUtil(tempCellData, tempMoveNum, 0, this.VehicleUniqueId, 8, 2102)
                    else
                        this.MoveItemUtil(tempCellData, tempMoveNum, 0, this.VehicleUniqueId, 7, 2102)
                    end
                end
            elseif this.isPointerOnBoxPanel then
                if this.boxCellDatas.Count >= this.currentCellID then
                    local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, this.VehicleUniqueId, 0, 7, 1002)
                end
            elseif this.isPointerOnFoodCell then
                if this.motorFoodData ~= nil then
                    local tempCellData = this.motorFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, this.VehicleUniqueId, 0, 8, 1002)
                end
            end
        --显示Tips(因为点击相同)
        else
            this.isClickShowTips = true
        end
        this.doubleClickTime = 0
    end
    this.finger = nil
    this.commonJudgeTable[3] = false
end

function M.MoveItemUtil(itemData, moveNum, sourceID, targetID, optType, errorCodeId)
    if moveNum <= 0 then
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(errorCodeId, "")
    else
        UIItemOperationUtils.ItemMoveMessage(itemData, moveNum, sourceID, targetID, optType)
    end
end

--Loading Cells
function M.CreateBagCell()
    this.tempTargetCellCount = UIItemOperationUtils.GetTargetBaseCellNum(UIItemOperationUtils.cellDatas.Count)
    
    if this.tempTargetCellCount >= this.cellCount + 1 then
        for i = this.cellCount + 1, this.tempTargetCellCount do
            local tempCellParent = UIItemOperationUtils.GetTargetCellParent(#this.CellObj + 1, this.cellParent, this.bagParent)
            if #this.CellObj >= i then  --table中没有key值才可以这么用
                this.cellCount = this.cellCount + 1
                this.CellObj[i]:SetActive(true)
                UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount])
                tempCellParent:Reposition()
            else
                this.cellCount = this.cellCount + 1
                local obj = NGUITools.AddChild(tempCellParent.gameObject, this.CellTemplate)
                obj:SetActive(true)
                obj.name = string.format("BagCell_%d", i)
                table.insert(this.CellObj, this.cellCount, obj)
                table.insert(this.CellBG, this.cellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.CellEndurance, this.cellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.CellLabel, this.cellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount])
            end
        end
    --minus
    else
        if this.tempTargetCellCount + 1 <= this.cellCount then
            for i = this.tempTargetCellCount + 1, this.cellCount do
                this.CellObj[i]:SetActive(false)
            end
            this.cellCount = this.tempTargetCellCount
        end
    end
    this.cellParent:Reposition()
    this.bagParent:Reposition()
    UIItemOperationUtils.RefreshCellBGColor(this.CellBG)
end

function M.CreateBoxCell()
    this.tempTargetCellCount = this.TEMP_MOTOR_BAG_MAX_NUM

    if this.tempTargetCellCount >= this.boxCellCount + 1 then
        for i = this.boxCellCount + 1, this.tempTargetCellCount do
            if #this.boxCellObj >= i then  --table中没有key值才可以这么用
                this.boxCellCount = this.boxCellCount + 1
                this.boxCellObj[i]:SetActive(true)
                this.InitMotorBoxCellInfo(this.boxCellCount)
                
                this.boxCellParent:Reposition()
            else
                this.boxCellCount = this.boxCellCount + 1
                local obj = NGUITools.AddChild(this.boxCellParent.gameObject, this.BoxCellTemplate)
                obj:SetActive(true)
                obj.name = string.format("MotorCell_%d", i)
                table.insert(this.boxCellObj, this.boxCellCount, obj)
                table.insert(this.boxCellBG, this.boxCellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.boxCellEndurance, this.boxCellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.boxCellIcon, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.boxCellLabel, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.boxCellSelectOuter, this.boxCellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                table.insert(this.boxCellLock, this.boxCellCount, UIUtils.FindChildGo(obj, "LockIcon"))
                this.InitMotorBoxCellInfo(this.boxCellCount)
            end
        end
    --minus
    else
        if this.tempTargetCellCount + 1 <= this.boxCellCount then
            for i = this.tempTargetCellCount + 1, this.boxCellCount do
                this.boxCellObj[i]:SetActive(false)
            end
            this.boxCellCount = this.tempTargetCellCount
        end
    end
    this.boxCellParent:Reposition()
end

function M.ResetBagCell()
    if this.IsSelectBagCell == 0 
        and UIItemOperationUtils.cellDatas.Count > 0 
        and nil ~= this.featureCellID
        and this.featureCellID > UIItemOperationUtils.cellDatas.Count then
        this.featureCellID = UIItemOperationUtils.cellDatas.Count
        this.FeatureReplaceCurrentCell()
    end
    this.CreateBagCell()
    if this.cellCount > 0 then
        for i = 1, this.cellCount do
            UIItemOperationUtils.InitCellInfo(i, this.CellIcon[i], this.CellLabel[i], this.CellBG[i], this.CellEndurance[i])
            if i <= UIItemOperationUtils.cellDatas.Count and
                UIItemOperationUtils.cellDatas[i - 1].m_ItemCategry == 1 and 
                UIItemOperationUtils.cellDatas[i - 1].m_ItemType == 2 then
                table.insert(this.CellItemCD, i, UIUtils.FindChildComponent(this.CellObj[i], "ItemCD", UISprite))
            else
                if nil ~= this.CellItemCD[i] then
                    this.CellItemCD[i].fillAmount = 0
                end
                this.CellItemCD[i] = nil
            end
        end
    end
    this.loadValue = UnityClassUtils.PlayerItemMgr.Instance.PlayerLoad
    this.maxLoadValue = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
    this.spareLoadValue = this.maxLoadValue - this.loadValue
    this.maxCellNum = math.floor(this.maxLoadValue / UnityClassUtils.GameConfig.StandardWeight)
    
    -- local usedGridNum = UIItemOperationUtils.cellDatas.Count
    -- this.LoadLabel.text = string.format("%d/%d", usedGridNum, this.maxCellNum)
    -- this.LoadSlider.value = usedGridNum / this.maxCellNum


    if this.IsBagCell and this.currentCellID ~= nil and this.currentCellID ~= -1 and this.currentCellID > UIItemOperationUtils.cellDatas.Count and this.CellSelectOuter[this.currentCellID] ~= nil then
        this.CellSelectOuter[this.currentCellID]:SetActive(false)
    end
    this.JudgeTransferAllButton()
    if nil ~= this.IsBagCell and this.IsBagCell then
        if (this.currentCellID ~= nil and this.currentCellID <= UIItemOperationUtils.cellDatas.Count) then
            this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry
                , UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        else
            this.JudgeCellItemUseable(nil, nil, nil)
        end
        this.JudgeCellItemSplittable()
    end
end


function M.ResetBoxCell()--还是要，分开。比较明确
    this.boxCellDatas = UnityClassUtils.VehicleManager.Instance:GetPackItemsByDBId(this.VehicleUniqueId)
    
    if not this.IsSelectBagCell == 1 
        and this.boxCellDatas.Count > 0 
        and nil ~= this.featureCellID
        and this.featureCellID > this.boxCellDatas.Count then
        this.featureCellID = this.boxCellDatas.Count
        this.FeatureReplaceCurrentCell()
    end

    this.CreateBoxCell()

    if this.boxCellCount > 0 then
        for i = 1, this.boxCellCount do
            UIItemOperationUtils.InitBoxCellInfo(i, this.boxCellIcon[i], this.boxCellLabel[i], this.boxCellBG[i], this.boxCellEndurance[i], this.boxCellDatas)
            if i <= this.boxCellDatas.Count and
                this.boxCellDatas[i - 1].m_ItemCategry == 1 and 
                this.boxCellDatas[i - 1].m_ItemType == 2 then
                table.insert(this.boxCellItemCD, i, UIUtils.FindChildComponent(this.boxCellObj[i], "ItemCD", UISprite))
            else
                if nil ~= this.boxCellItemCD[i] then
                    this.boxCellItemCD[i].fillAmount = 0
                end
                this.boxCellItemCD[i] = nil
            end
        end
    end

    if not this.IsBagCell and this.currentCellID ~= nil and this.currentCellID ~= -1 and this.currentCellID > this.boxCellDatas.Count and #this.boxCellSelectOuter >= this.currentCellID then
        this.boxCellSelectOuter[this.currentCellID]:SetActive(false)
    end

    if nil ~= this.IsBagCell and not this.IsBagCell then

        if (this.currentCellID ~= nil and this.currentCellID <= this.boxCellDatas.Count) then
            this.JudgeCellItemUseable(this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID,
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemCategry, 
                this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemType)
        else
            this.JudgeCellItemUseable(nil, nil, nil)
        end
        this.JudgeCellItemSplittable()
    end
end

function M.ResetFoodCell()
    this.motorFoodData = UnityClassUtils.VehicleManager.Instance:GetBowlItemByDBId(this.VehicleUniqueId)
    if nil == this.motorFoodData then
        if not this.MotorFoodNullIcon.activeSelf then
            this.MotorFoodNullIcon:SetActive(true)
        end
        if this.MotorFoodIcon[1].gameObject.activeSelf then
            this.MotorFoodIcon[1].gameObject:SetActive(false)
        end
        if this.MotorFoodLabel[1].gameObject.activeSelf then
            this.MotorFoodLabel[1].gameObject:SetActive(false)
        end
    else
        if this.MotorFoodNullIcon.activeSelf then
            this.MotorFoodNullIcon:SetActive(false)
        end
        if not this.MotorFoodIcon[1].gameObject.activeSelf then
            this.MotorFoodIcon[1].gameObject:SetActive(true)
        end
        if not this.MotorFoodLabel[1].gameObject.activeSelf then
            this.MotorFoodLabel[1].gameObject:SetActive(true)
        end
        UnityClassUtils.SetSprite(this.MotorFoodIcon[1], this.motorFoodData.m_ItemID)
        this.MotorFoodLabel[1].text = this.motorFoodData.m_ItemCount
    end
end

function M.InitMotorBoxCellInfo(boxCellID)
    if boxCellID <= this.TEMP_MOTOR_BAG_TARGET_NUM then
        this.boxCellBG[boxCellID].color = UnityClassUtils.ColorWhite
        if this.boxCellLock[boxCellID].activeSelf then
            this.boxCellLock[boxCellID]:SetActive(false)
        end
    else
        this.boxCellBG[boxCellID].color = UnityClassUtils.ColorPetBagTranslucence
        if not this.boxCellLock[boxCellID].activeSelf then
            this.boxCellLock[boxCellID]:SetActive(true)
        end
        this.boxCellIcon[boxCellID].spriteName = " "
        if this.boxCellEndurance[boxCellID].gameObject.activeSelf then
            this.boxCellEndurance[boxCellID].gameObject:SetActive(false)
        end
        this.boxCellLabel[boxCellID].text = ""
    end
    if this.boxCellSelectOuter[boxCellID] ~= nil and this.boxCellSelectOuter[boxCellID].activeSelf then
        this.boxCellSelectOuter[boxCellID]:SetActive(false)
    end
end

function M.RecoverBagCellPosition()
    this.cellSpringPanel.enabled = false
    this.cellPanel.transform.localPosition = UIItemOperationUtils.cellPanelBaseTransform
    this.cellPanel.clipOffset = UIItemOperationUtils.cellPanelBaseOffset
end

function M.RefreshMotorInfo()
    local curOil = UnityClassUtils.VehicleManager.Instance:GetVehicleOilByDBId(this.VehicleUniqueId)
    local maxOil = UnityClassUtils.VehicleManager.Instance:GetVehicleMaxOilByDBId(this.VehicleUniqueId)
    this.MotorOilLabel.text =  tostring(curOil).."/"..tostring(maxOil)
    this.MotorOilSlider.fillAmount = curOil / maxOil
end

--Button sudatto
function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.MOTOR_BAG_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
end

function M.OnUseButtonClick()
    if not this.currentCellUseable then
        return
    end
    local maxSize = 0
    if this.IsSelectBagCell == 0 then
        maxSize = UIItemOperationUtils.cellDatas.Count
    elseif this.IsSelectBagCell == 1 then
        maxSize = this.boxCellDatas.Count
    elseif this.IsSelectBagCell == 2 then
        maxSize = 1
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempDeleteData
    if this.IsSelectBagCell == 0 then
        tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    elseif this.IsSelectBagCell == 1 then
        tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
    elseif this.IsSelectBagCell == 2 then
        tempDeleteData = this.motorFoodData
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIMotorBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local currentCellCategry = tempDeleteData.m_ItemCategry
    local currentCellType = tempDeleteData.m_ItemType
    local sourceID = this.IsSelectBagCell == 0 and 1 or this.VehicleUniqueId
    local optType = this.IsSelectBagCell == 0 and 0 or (this.isPointerOnBoxPanel and 7 or 8)
    if currentCellCategry == 1 and currentCellType == 2 then
        UIItemOperationUtils.UseSupplyItem(tempDeleteData.m_ItemID, this.PlayerHero.heroId, sourceID, optType)
    elseif currentCellCategry == 2 then
        UIItemOperationUtils.UseEquipmentItem(this.PlayerHero.heroId, tempDeleteData.m_ItemType, tempDeleteData.m_EquipUUID, sourceID, optType)
        if this.IsSelectBagCell == 0 then
            PanelManager.Close(PanelId.MOTOR_BAG_PANEL, nil)
            PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
        end
    elseif UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home and (currentCellCategry == 3 or currentCellCategry == 4) then     
        PanelManager.Close(PanelId.MOTOR_BAG_PANEL, nil)
        UIItemOperationUtils.UseFurnitureItem(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID)
    elseif currentCellCategry == 6 and this.IsSelectBagCell == 0 then
        local tempRelatedItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempDeleteData.m_ItemID)
        if nil == tempRelatedItemConfig then
            UnityClassUtils.LogUtils.Debug("[UIBagPanel] nil drawing related ID : "..tempRelatedItemConfig.BluePrintId)
            return
        end
        if tempDeleteData.m_ItemType ~= 7 then
            PanelManager.Close(PanelId.BAG, nil)
            PanelManager.CheckShow(PanelId.BLUEPRINT, {tempRelatedItemConfig.BluePrintId, true})
        else
            PanelManager.Close(PanelId.BAG, nil)
            PanelManager.CheckShow(PanelId.BLUEPRINT, tempRelatedItemConfig.BluePrintId)
        end
    end
end

function M.OnSplitButtonClick()
    UnityClassUtils.LogUtils.Debug("split")
    if this.currentSelectCell == nil or not this.currentCellSplittable then
        return
    end

    local maxSize = 0
    if this.IsSelectBagCell == 0 then
        maxSize = UIItemOperationUtils.cellDatas.Count
    elseif this.IsSelectBagCell == 1 then
        maxSize = this.boxCellDatas.Count
    elseif this.IsSelectBagCell == 2 then
        maxSize = 1
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempCellData = nil
    local tempSplitNum = nil
    if this.IsSelectBagCell == 0 then
        tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        tempSplitNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, #this.boxCellObj)
    elseif this.IsSelectBagCell == 1 then
        tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        tempSplitNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
    elseif this.IsSelectBagCell == 2 then
        tempCellData = this.motorFoodData
        tempSplitNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
    end
    if tempSplitNum > tempCellData.m_ItemCount then
        tempSplitNum = tempCellData.m_ItemCount
    end
    tempSplitNum = math.floor(tempSplitNum)

    local splitData = 
    {
        UnityClassUtils.ItemConfig.GetConfig(tonumber(tempCellData.m_ItemID)).Id,
        1,   --minNum
        tempSplitNum,     --maxNum
        math.ceil(tempSplitNum / 2),     --primaryNum
        EventConstants.MESSAGE_MOTOR_BAG_SPLIT,
        true
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, splitData)
end

function M.BoxSplitCallback(msg)
    if this.currentCellID ~= nil and this.currentCellID > 0 then
        local tempCellData
        if this.IsSelectBagCell == 0 then
            tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        elseif this.IsSelectBagCell == 1 then
            tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        elseif this.IsSelectBagCell == 2 then
            tempCellData = this.motorFoodData
        end

        local itemCount = msg.Body
        if this.IsSelectBagCell == 0 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, 0, this.VehicleUniqueId, 7)
        elseif this.IsSelectBagCell == 1 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, this.VehicleUniqueId, 0, 7)
        elseif this.IsSelectBagCell == 2 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, this.VehicleUniqueId, 0, 8)
        end
        
    end
end

function M.OnDestroyButtonClick()
    UnityClassUtils.LogUtils.Debug("destroy")
    if this.currentSelectCell == nil then
        return
    end

    local maxSize = 0
    if this.IsSelectBagCell == 0 then
        maxSize = UIItemOperationUtils.cellDatas.Count
    elseif this.IsSelectBagCell == 1 then
        maxSize = this.boxCellDatas.Count
    elseif this.IsSelectBagCell == 2 then
        maxSize = 1
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempDeleteData = nil
    if this.IsSelectBagCell == 0 then
        if nil ~= UIItemOperationUtils.cellDatas and UIItemOperationUtils.cellDatas.Count > 0 then
            tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        end
    elseif this.IsSelectBagCell == 1 then
        if nil ~= this.boxCellDatas and this.boxCellDatas.Count > 0 then
            tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        end
    elseif this.IsSelectBagCell == 2 then
        tempDeleteData = this.motorFoodData
    end
    if nil == tempDeleteData then
        return
    end
    local deleteData = 
    {
        tempDeleteData.m_ItemID,
        1,   --minNum
        tempDeleteData.m_ItemCount,     --maxNum
        tempDeleteData.m_ItemCount, --primaryNum
        EventConstants.MESSAGE_DELETE_ITEM,
        false
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, deleteData)
end

function M.DeleteItemCallback(msg)
    local tempDeleteData 
    if this.IsSelectBagCell == 0 then
        tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    elseif this.IsSelectBagCell == 1 then
        tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
    elseif this.IsSelectBagCell == 2 then
        tempDeleteData = this.motorFoodData
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIMotorBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local itemCount = msg.Body

    --删除逻辑
    local itemSource = (this.IsSelectBagCell == 0) and 1 or this.VehicleUniqueId
    local optType = (this.IsSelectBagCell == 0) and 0 or (this.isPointerOnBoxPanel and 7 or 8)

    if(UnityClassUtils.IsItemUseUUID(tempDeleteData)) then
        if tempDeleteData.m_EquipUUID > 0 then
            UIItemOperationUtils.DeleteItem(tempDeleteData.m_EquipUUID, itemCount, tempDeleteData.m_ItemCategry, itemSource, optType)
        end
    else
        UIItemOperationUtils.DeleteItem(tempDeleteData.m_ItemID, itemCount, tempDeleteData.m_ItemCategry, itemSource, optType)
    end
end

function M.OnDriveButtonClick()
    this.OnCloseButtonClick()
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit:RideOnRequest(this.VehicleUid);
    return
end

--一键放入 家具或者采集物箱子
function M.OnTransferallButtonClick()
    if this.loadValue <= 0 then
        --其实应该显示置灰的
        return
    end

    --this.boxCellDatas --右边数据,已排序
    --UIItemOperationUtils.cellDatas --左边数据,背包

    local maxGridCount = this.TEMP_MOTOR_BAG_TARGET_NUM

    --先遍历背包数据看总格子占用+剩余可以放的东西信息
    local leftGrid =  maxGridCount - this.boxCellDatas.Count
    local leftItemTable = {}
    for i=0,this.boxCellDatas.Count-1 do
        local tempData = this.boxCellDatas[i]
        if (not UnityClassUtils.IsItemUseUUID(tempData)) then
            local thisItemWeight = tempData.m_ItemCount * tempData.m_ItemLoad
            local usedGridNumFloat = thisItemWeight / UnityClassUtils.GameConfig.StandardWeight
            local usedGridNumInt = math.ceil(usedGridNumFloat)
            if (usedGridNumFloat < usedGridNumInt) then --还有空余的
                local leftCount = (UnityClassUtils.GameConfig.StandardWeight - thisItemWeight % UnityClassUtils.GameConfig.StandardWeight) / tempData.m_ItemLoad
                leftItemTable[tempData.m_ItemID] = leftCount
            end
        end
    end

    local pickItemTable = {}

    if (leftGrid >= 0) then --老版本那种超了格子上限的直接提示满了

        if (UIItemOperationUtils.cellDatas.Count > 0) then
            for i=0, UIItemOperationUtils.cellDatas.Count-1 do
                local tempDeleteData = UIItemOperationUtils.cellDatas[i]
                if (UnityClassUtils.IsItemUseUUID(tempDeleteData)) then
                    if (leftGrid > 0) then
                        leftGrid = leftGrid - 1 --减少一格
                        local itemSpec = common.ItemSpec.New()
                        itemSpec.itemId = tempDeleteData.m_EquipUUID
                        itemSpec.itemCount = 1
                        table.insert(pickItemTable, itemSpec)
                    end
                else
                    local canTakeCount = 0
                    --看看具体要几个格子
                    local boxThisItemCount = tempDeleteData.m_ItemCount
                    local oneGridItemCount = UnityClassUtils.GameConfig.StandardWeight / tempDeleteData.m_ItemLoad
                    while (boxThisItemCount > 0 and leftGrid >= 0) 
                    do
                        local leftItemCount = leftItemTable[tempDeleteData.m_ItemID]
                        if (leftItemCount ~= nil and leftItemCount > 0) then
                            if (boxThisItemCount <= leftItemCount) then --可以全部放进去
                                canTakeCount = canTakeCount + boxThisItemCount
                                leftItemTable[tempDeleteData.m_ItemID] = leftItemCount - boxThisItemCount
                                boxThisItemCount = 0
                            else --先把当前格子塞满
                                boxThisItemCount = boxThisItemCount - leftItemCount
                                canTakeCount = canTakeCount + leftItemCount
                                leftItemTable[tempDeleteData.m_ItemID] = 0
                            end
                        end

                        --再看剩余的,需要新开辟格子
                        if (boxThisItemCount > 0 and leftGrid > 0) then
                            leftGrid = leftGrid - 1 --减少一格
                            if (boxThisItemCount < oneGridItemCount) then
                                canTakeCount = canTakeCount + boxThisItemCount
                                leftItemTable[tempDeleteData.m_ItemID] = oneGridItemCount - boxThisItemCount
                                boxThisItemCount = 0
                            else
                                boxThisItemCount = boxThisItemCount - oneGridItemCount
                                canTakeCount = canTakeCount + oneGridItemCount
                            end
                        else
                            --跳出while
                            break
                        end
                    end

                    if (canTakeCount > 0) then
                        local itemSpec = common.ItemSpec.New()
                        itemSpec.itemId = tempDeleteData.m_ItemID
                        itemSpec.itemCount = canTakeCount
                        table.insert(pickItemTable, itemSpec)
                    end

                end
            end
        end
    end

    if #pickItemTable > 0 then
        pickItemTable = UIItemOperationUtils.MergeCellItems(pickItemTable)
        UIItemOperationUtils.TakeAllMessage(pickItemTable, 0, this.VehicleUniqueId, 7)
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(2102, "")
    end
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.MOTOR_BAG_PANEL, nil)
    end
end

function M.OnUseMotorFoodButtonClick()
    if this.motorFoodData == nil or this.motorFoodData.m_ItemCount <= 0 then
        return 
    end

    UnityClassUtils.VehicleManager.Instance:SendUseOilMessage(this.VehicleUniqueId)
end
--end Button sudatto

function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
end

function M.GetCurrentBoxID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, this.boxCellDatas)
end

return UIMotorBagPanel