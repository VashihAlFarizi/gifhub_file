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
local TimeUtils = ZG3.Utils.TimeUtils

local UIPetBagPanel = 
{
    openType = 0,   --打开的类型：1（家里的箱子）;2(采集物箱子、尸体等)
    openUUID = 0,   --打开对象的唯一id

    DOUBLE_CLICK_LIMIT_TIME = 0.3,
    doubleClickTime = 0.3,

    TEMP_PET_BAG_TARGET_NUM = 3,--改这个没用，在OnShow里面读表。不过暂时写死，可以随便改
    TEMP_PET_BAG_MAX_NUM = 4,

    PET_FOLLOW_BG_NAME = "Pet_Btn_Green",
    PET_REST_BG_NAME = "Pet_Btn_Grey",
    PET_HOME_BG_NAME = "Pet_Btn_Red",

    PET_FOLLOW_LABEL_CONTENT = "1000855",
    PET_REST_LABEL_CONTENT = "1000821",
    PET_HOME_LABEL_CONTENT = "1000854",

    MaxPetFeatureCount = 5,
}
local M = UIPetBagPanel
local this = UIPetBagPanel


function M.Awake(go)
--Button
    this.obj = go

    this.UseButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton", UISprite)
    this.UseButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
    this.SplitButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton", UISprite)
    this.SplitButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton/SplitLabel", UILabel)
    this.TransferAllButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton", UISprite)
    this.TransferAllButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton/TransferAllLabel", UILabel)
    this.TakeAllButtonSprite = UIUtils.FindChildComponent(go, "RightSynthesizedTable/TakeAllButton/", UISprite)
    this.TakeAllButtonLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/TakeAllButton/TakeAllLabel", UILabel)

    this.CellTemplate = UIUtils.FindChildGo(go, "DragPanel/CellTemplate")
--RoleStatus
    this.HungryvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HungryBG/HungryvalueLabel", UILabel)
    this.ThirstyvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/ThirstyBG/ThirstyvalueLabel", UILabel)
    this.HpvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HpBG/HpvalueLabel", UILabel)
--load
    --this.LoadLabel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightLabel1", UILabel)
    --this.LoadSlider = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightBG", UISlider)

    --this.BoxLoadLabel = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListBG/NumberLabel", UILabel)
--UseLabel
    this.UseLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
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
--PetInfo
    local tempRightObj = UIUtils.FindChildGo(go, "RightSynthesizedTable")
    this.PetAvatar = UIUtils.FindChildComponent(tempRightObj, "PetBG/PetSprite", UISprite)--not used
    this.TitleLabel = UIUtils.FindChildComponent(tempRightObj, "PetBG/PetLabel", UILabel)
    this.SideTitleLabel = UIUtils.FindChildComponent(tempRightObj, "PetBG/PetHomeLabel", UILabel)

    this.PetMainIcon = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetIcon", UISprite)

    this.PetStateBtnBG = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetRestBG", UISprite)
    this.PetStateBtnIcon = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetRestBG/PetIconSprite", UISprite)
    this.PetStateBtnLabel = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetRestBG/RestLabel", UILabel)

    this.PetFoodBG = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/CellBG", UISprite)
    this.PetFoodBC = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/CellBG", UnityEngine.BoxCollider)
    this.PetFoodNullIcon = UIUtils.FindChildGo(tempRightObj, "PetCellBG/CellBG/PetIcon")
    --为了统一数据，就，作为Table啦
    this.PetFoodIcon = {UIUtils.FindChildComponent(tempRightObj, "PetCellBG/CellBG/PropIcon", UISprite)}
    this.PetFoodLabel = {UIUtils.FindChildComponent(tempRightObj, "PetCellBG/CellBG/NumberLabel", UILabel)}

    this.PetHungrySlider = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetHungry/HungryBG", UISlider)
    this.PetHungryLabel = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetHungry/HungryLabel", UILabel)

    this.RedPoint = UIUtils.FindChildGo(tempRightObj, "PetCellBG/PetExplore_Btn/RedPoint")
    this.PetFeaturesGrid = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/PetFeatures", UIGrid)
    this.SummonDiamonds = UIUtils.FindChildGo(tempRightObj, "PetCellBG/Diamonds")
    this.SummonDiamondLabel = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/Diamonds/Label", UILabel)
    this.ExpeditionBG = UIUtils.FindChildGo(tempRightObj, "PetCellBG/ExpeditionBG")
    this.ExpeditionLabel = UIUtils.FindChildComponent(tempRightObj, "PetCellBG/ExpeditionBG/ExpeditionLabel", UILabel)

--PetBagCellProperty
--偷个懒，用box的代码
    this.BoxCellTemplate = UIUtils.FindChildGo(go, "DragPanel/PetCellTemplate")
    this.boxCellParent = UIUtils.FindChildComponent(tempRightObj, "CompositeInterfaceBG/PetBagContain", UIGrid)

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
    -- PanelManager.CheckShow(PanelId.BOX, { 0 = 1, 1 = GatherMgr.CurrentOptFurnitureId} )

    --1.背包打开
    --其他.宠物小屋打开
    if msg.Body ~= nil then
        this.openType = msg.Body
    end

    this.boxCellDatas = UnityClassUtils.PetMgr.Instance.PackItems
    this.petFoodData = UnityClassUtils.PetMgr.Instance.BowlItem
    this.IsSelectBagCell = 0

    this.UpdateRoleStatus()
    this.ResetBagCell()
    this.ResetBoxCell()
    this.ResetFoodCell()
    this.OnGoldUpdate()
    this.GetCurrentPetInfo()
    this.myPetTaskCfgId = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskCfgIdByPetId(this.myPet.petId)
    this.RefreshPetInfo()
    this.RefreshPetStateIcon()

    if this.openType == 1 then
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang("1000305")
        this.SideTitleLabel.text = UnityClassUtils.LanguageString.GetLang("1000068")
    else--if this.openType == 2 then
        this.TitleLabel.text = this.myPet.name --偷懒，要放在this.GetCurrentPetInfo()，不然没this.myPet
        this.SideTitleLabel.text = UnityClassUtils.LanguageString.GetLang("1000297")
    end

    this.InitPetFeatures()
    this.RefreshTaskRedPoint()
    this.RefreshPetTaskCountDown()

    --lua里面没有继承诶。只能每个里面都写了？
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    UnityClassUtils.LogUtils.Debug("OnShow_1")
    this.commonJudgeTable = {false, false, false}
    this.IsBagCell = false
    this.isClickShowTips = false
    -- this.EasyTouchStartListener = UnityClassUtils.LuaUtils.ListenTouchStart(this.HandleTouchStart)
    -- this.EasyTouchUpListener = UnityClassUtils.LuaUtils.ListenTouchUp(this.HandleTouchUp)

    --不需要Unregister。自动清除所有，在destroy的时候
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_USE, this.OnUseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_SPLIT, this.OnSplitButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_DESTROY, this.OnDestroyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TAKEALL, this.OnTakeallButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TRANSFERALL, this.OnTransferallButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_CHANGE_PET_STATE, this.OnChangeStateButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_USE_PET_FOOD, this.OnUsePetFoodButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_OPEN, this.OnOpenPetTaskPanelClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PET_RESET_CELL, this.ResetBoxCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PET_RESET_FOOD_CELL, this.ResetFoodCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PET_SPLIT, this.BoxSplitCallback)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PET_REFRESH_PET_INFO, this.RefreshPetInfo)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PET_REFRESH_PET_STATE, this.RefreshPetStateIcon)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)
    
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_BAG_FEATURE_CLICK, this.OnFeatureClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ONE_PET_TASK_UPDATE, this.OnPetTaskUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ONE_PET_TASK_COUNT_DOWN, this.OnPetTaskCountDown)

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
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_USE, this.OnUseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_SPLIT, this.OnSplitButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_DESTROY, this.OnDestroyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_TAKEALL, this.OnTakeallButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_TRANSFERALL, this.OnTransferallButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_CHANGE_PET_STATE, this.OnChangeStateButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_USE_PET_FOOD, this.OnUsePetFoodButtonClick)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_PET_RESET_CELL, this.ResetBoxCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_PET_RESET_FOOD_CELL, this.ResetFoodCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_PET_SPLIT, this.BoxSplitCallback)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_PET_REFRESH_PET_INFO, this.RefreshPetInfo)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_PET_REFRESH_PET_STATE, this.RefreshPetStateIcon)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_BAG_FEATURE_CLICK, this.OnFeatureClick)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_ONE_PET_TASK_UPDATE, this.OnPetTaskUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_ONE_PET_TASK_COUNT_DOWN, this.OnPetTaskCountDown)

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
    if (this.currentCellID == nil
        or this.currentCellID == -1) then
        return
    end
    if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
        this.doubleClickTime = this.doubleClickTime + Time.deltaTime
    else
        if this.isClickShowTips then
            this.isClickShowTips = false
            if this.IsSelectBagCell == 0 then
                if (UIItemOperationUtils.cellDatas == nil
                    or UIItemOperationUtils.cellDatas.Count == 0) then
                    return
                end
                PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
                    this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
            elseif this.IsSelectBagCell == 1 then
                if (this.boxCellDatas == nil
                    or this.boxCellDatas.Count == 0) then
                    return
                end
                PanelManager.CheckShow(PanelId.TIPS, {this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID,
                    this.currentSelectCell.parent.position, this.boxCellIcon[this.currentCellID].width, this.boxCellIcon[this.currentCellID].height})
            elseif this.IsSelectBagCell == 2 then
                if this.petFoodData ~= nil then
                    PanelManager.CheckShow(PanelId.TIPS, {this.petFoodData.m_ItemID,
                        this.currentSelectCell.parent.position, this.PetFoodIcon[1].width, this.PetFoodIcon[1].height})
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
                        if (UIItemOperationUtils.cellDatas == nil
                            or UIItemOperationUtils.cellDatas.Count == 0) then
                            return
                        end
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1])
                    elseif this.isPointerOnBoxPanel then
                        if (this.boxCellDatas == nil
                            or this.boxCellDatas.Count == 0) then
                            return
                        end
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, this.boxCellDatas[this.GetCurrentBoxID() - 1])
                    elseif this.isPointerOnFoodCell then
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, this.petFoodData)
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
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.PetFoodIcon[1], 
                            this.PetFoodLabel[1], this.finger)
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
        if this.petFoodData ~= nil then
            this.currentCellID = this.featureCellID

            this.currentSelectCell = this.PetFoodIcon[this.featureCellID].transform
            this.JudgeCellItemUseable(this.petFoodData.m_ItemCategry, 
                this.petFoodData.m_ItemType)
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
        if (this.currentCellID ~= nil and this.petFoodData ~= nil) then
            tempCellData = this.petFoodData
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

function M.JudgeTakeAllButton()
    if this.boxCellDatas.Count > 0 then
        this.TakeAllButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.TakeAllButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.TakeAllButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.TakeAllButtonLabel.color = UnityClassUtils.ColorGray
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
    this.isPointerOnFoodCell = UIItemOperationUtils.IsPointerDownOnBoxColliders({this.PetFoodBC}, this.startPos)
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
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.PetFoodIcon)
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
                local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_PET_BAG_MAX_NUM)
                this.MoveItemUtil(tempCellData, tempMoveNum, 1, -1, 2102)

            elseif UIItemOperationUtils.IsPointerDownOnBoxColliders({this.PetFoodBC}, this.upPos) then
                local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
                if tempCellData.m_ItemID == 10010026 then
                    local tempMoveNum = UIItemOperationUtils.SingleCellMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.petFoodData)
                    this.MoveItemUtil(tempCellData, tempMoveNum, 1, -2, 2102)
                end
            end
        elseif this.isPointerOnBoxPanel then
            if UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
                local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                this.MoveItemUtil(tempCellData, tempMoveNum, -1, 1, 1002)
            elseif UIItemOperationUtils.IsPointerDownOnBoxColliders({this.PetFoodBC}, this.upPos) then
                local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                if tempCellData.m_ItemID == 10010026 then
                    local tempMoveNum = UIItemOperationUtils.SingleCellMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.petFoodData)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -1, -2, 2102)
                end
            end
        elseif this.isPointerOnFoodCell then
            if this.petFoodData ~= nil then
                if UIItemOperationUtils.IsPointerDownOnGrids({this.boxCellParent}, this.upPos) then
                    local tempCellData = this.petFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_PET_BAG_MAX_NUM)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -2, -1, 2102)

                elseif UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
                    local tempCellData = this.petFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -2, 1, 1002)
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
            if this.petFoodData ~= nil then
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
            this.PetFoodIcon[1], this.PetFoodLabel[1])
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
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, this.TEMP_PET_BAG_MAX_NUM)
                    if tempCellData.m_ItemID == 10010026 then
                        this.MoveItemUtil(tempCellData, tempMoveNum, 1, -2, 2102)
                    else
                        this.MoveItemUtil(tempCellData, tempMoveNum, 1, -1, 2102)
                    end
                end
            elseif this.isPointerOnBoxPanel then
                if this.boxCellDatas.Count >= this.currentCellID then
                    local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -1, 1, 1002)
                end
            elseif this.isPointerOnFoodCell then
                if this.petFoodData ~= nil then
                    local tempCellData = this.petFoodData
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    this.MoveItemUtil(tempCellData, tempMoveNum, -2, 1, 1002)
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

function M.MoveItemUtil(itemData, moveNum, sourceID, targetID, errorCodeId)
    if moveNum <= 0 then
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(errorCodeId, "")
    else
        UIItemOperationUtils.ItemMoveMessage(itemData, moveNum, sourceID, targetID, 0)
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
    this.tempTargetCellCount = this.TEMP_PET_BAG_MAX_NUM

    if this.tempTargetCellCount >= this.boxCellCount + 1 then
        for i = this.boxCellCount + 1, this.tempTargetCellCount do
            if #this.boxCellObj >= i then  --table中没有key值才可以这么用
                this.boxCellCount = this.boxCellCount + 1
                this.boxCellObj[i]:SetActive(true)
                this.InitPetBoxCellInfo(this.boxCellCount)
                
                this.boxCellParent:Reposition()
            else
                this.boxCellCount = this.boxCellCount + 1
                local obj = NGUITools.AddChild(this.boxCellParent.gameObject, this.BoxCellTemplate)
                obj:SetActive(true)
                obj.name = string.format("PetCell_%d", i)
                table.insert(this.boxCellObj, this.boxCellCount, obj)
                table.insert(this.boxCellBG, this.boxCellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.boxCellEndurance, this.boxCellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.boxCellIcon, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.boxCellLabel, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.boxCellSelectOuter, this.boxCellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                table.insert(this.boxCellLock, this.boxCellCount, UIUtils.FindChildGo(obj, "LockIcon"))
                this.InitPetBoxCellInfo(this.boxCellCount)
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
    this.boxCellDatas = UnityClassUtils.PetMgr.Instance.PackItems
    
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
    this.JudgeTakeAllButton()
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
    this.petFoodData = UnityClassUtils.PetMgr.Instance.BowlItem
    if nil == this.petFoodData then
        if not this.PetFoodNullIcon.activeSelf then
            this.PetFoodNullIcon:SetActive(true)
        end
        if this.PetFoodIcon[1].gameObject.activeSelf then
            this.PetFoodIcon[1].gameObject:SetActive(false)
        end
        if this.PetFoodLabel[1].gameObject.activeSelf then
            this.PetFoodLabel[1].gameObject:SetActive(false)
        end
    else
        if this.PetFoodNullIcon.activeSelf then
            this.PetFoodNullIcon:SetActive(false)
        end
        if not this.PetFoodIcon[1].gameObject.activeSelf then
            this.PetFoodIcon[1].gameObject:SetActive(true)
        end
        if not this.PetFoodLabel[1].gameObject.activeSelf then
            this.PetFoodLabel[1].gameObject:SetActive(true)
        end
        UnityClassUtils.SetSprite(this.PetFoodIcon[1], this.petFoodData.m_ItemID)
        this.PetFoodLabel[1].text = this.petFoodData.m_ItemCount
    end
end

function M.InitPetBoxCellInfo(boxCellID)
    if boxCellID <= this.TEMP_PET_BAG_TARGET_NUM then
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

--end Loading Cells

function M.GetCurrentPetInfo()
    this.myPet = UnityClassUtils.PetMgr.Instance:GetMyPet(UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId)
    if nil == this.myPet then
        return false
    end
    return true
end

function M.RefreshPetInfo()
    if nil == this.myPet then
        if not this.GetCurrentPetInfo() then
            UnityClassUtils.LogUtils.Debug("")
            return
        end
    end
    local tempPetConfig = UnityClassUtils.EnemyConfig.GetConfig(this.myPet.petId)
    if nil == tempPetConfig then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    local tempPetMaxHungry = this.myPet:getMaxHungry(0) --这里应该填宠物等级
    this.PetHungryLabel.text =  this.myPet.hunger.."/"..tempPetMaxHungry
    this.PetHungrySlider.value = this.myPet.hunger / tempPetMaxHungry
end

function M.RefreshPetStateIcon(msg)
    --是要改变成的状态
    if nil == this.myPet then
        if not this.GetCurrentPetInfo() then
            UnityClassUtils.LogUtils.Debug("")
            return
        end
    end
    if nil ~= msg and nil ~= msg.Body and msg.Body then
        this.OnCloseButtonClick()
        return
    end
    this.myPetState = this.myPet.state
    if this.myPetState == 2 then
        --在家和在外面的表现不一样
        if UnityClassUtils.GameDataMgr.Instance.CurrentRaidId ~= UnityClassUtils.RaidConfig.Home then
            this.PetStateBtnBG.spriteName = this.PET_HOME_BG_NAME
            --this.PetStateBtnIcon.spriteName = 
            this.PetStateBtnLabel.text = UnityClassUtils.LanguageString.GetLang(this.PET_HOME_LABEL_CONTENT)
        else
            this.PetStateBtnBG.spriteName = this.PET_REST_BG_NAME
            --this.PetStateBtnIcon.spriteName = 
            this.PetStateBtnLabel.text = UnityClassUtils.LanguageString.GetLang(this.PET_REST_LABEL_CONTENT)
        end
    elseif this.myPetState == 3 then
        this.PetStateBtnBG.spriteName = this.PET_FOLLOW_BG_NAME
        if this.myPetTaskCfgId > 0 then
            local taskState = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.myPetTaskCfgId)
            if taskState == 1 then
                this.PetStateBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1001546")
            elseif taskState == 2 then
                this.PetStateBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1001552")
            end
        end
    elseif this.myPetState == 1 and UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home then
        this.PetStateBtnBG.spriteName = this.PET_FOLLOW_BG_NAME
        --this.PetStateBtnIcon.spriteName = 
        this.PetStateBtnLabel.text = UnityClassUtils.LanguageString.GetLang(this.PET_FOLLOW_LABEL_CONTENT)
    else
        UnityClassUtils.LogUtils.Debug("")
    end
end

--Button sudatto
function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.PET_HOUSE, nil)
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
        tempDeleteData = this.petFoodData
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIPetBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local currentCellCategry = tempDeleteData.m_ItemCategry
    local currentCellType = tempDeleteData.m_ItemType
    local sourceID = this.IsSelectBagCell == 0 and 1 or (this.isPointerOnBoxPanel and -1 or -2)
    if currentCellCategry == 1 and currentCellType == 2 then
        UIItemOperationUtils.UseSupplyItem(tempDeleteData.m_ItemID, this.PlayerHero.heroId, sourceID, 0)
    elseif currentCellCategry == 2 then
        UIItemOperationUtils.UseEquipmentItem(this.PlayerHero.heroId, tempDeleteData.m_ItemType, tempDeleteData.m_EquipUUID, sourceID, 0)
        if this.IsSelectBagCell == 0 then
            PanelManager.Close(PanelId.PET_HOUSE, nil)
            PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
        end
    elseif UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home and (currentCellCategry == 3 or currentCellCategry == 4) then     
        PanelManager.Close(PanelId.PET_HOUSE, nil)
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
        tempCellData = this.petFoodData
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
        EventConstants.MESSAGE_PET_SPLIT,
        true
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, splitData)
end

function M.BoxSplitCallback(msg)
    UnityClassUtils.LogUtils.Debug("######################")
    if this.currentCellID ~= nil and this.currentCellID > 0 then
        local tempCellData
        if this.IsSelectBagCell == 0 then
            tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        elseif this.IsSelectBagCell == 1 then
            tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        elseif this.IsSelectBagCell == 2 then
            tempCellData = this.petFoodData
        end

        local itemCount = msg.Body
        if this.IsSelectBagCell == 0 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, 1, -1, 0)
        elseif this.IsSelectBagCell == 1 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, -1, 1, 0)
        elseif this.IsSelectBagCell == 2 then
            UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, -2, 1, 0)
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
        tempDeleteData = this.petFoodData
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
        tempDeleteData = this.petFoodData
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIPetBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local itemCount = msg.Body
    --UnityClassUtils.LogUtils.Debug("DeleteItemCallback Body:"..itemCount)

    --删除逻辑 只有操作采集箱子才走新的,其他都走老的
    if (this.IsSelectBagCell ~= 0 and this.openType == 2) then
        UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 4, this.GetGatherItem(tempDeleteData, itemCount))

    else

        local itemSource = (this.IsSelectBagCell == 0) and 1 or (this.isPointerOnBoxPanel and -1 or -2)

        if(UnityClassUtils.IsItemUseUUID(tempDeleteData)) then
            if tempDeleteData.m_EquipUUID > 0 then
                UIItemOperationUtils.DeleteItem(tempDeleteData.m_EquipUUID, itemCount, tempDeleteData.m_ItemCategry, itemSource, 0)
            end
        else
            UIItemOperationUtils.DeleteItem(tempDeleteData.m_ItemID, itemCount, tempDeleteData.m_ItemCategry, itemSource, 0)
        end

    end

end

--拿到背包,用背包的格子来验证可以拿多少东西
function M.OnTakeallButtonClick()
    if this.boxCellDatas.Count <= 0 then --没东西
        --其实应该显示置灰的
        return
    end
    --this.boxCellDatas --右边数据,已排序
    --UIItemOperationUtils.cellDatas --左边数据,背包

    local maxGridCount = math.floor(this.maxLoadValue / UnityClassUtils.GameConfig.StandardWeight)

    --先遍历背包数据看总格子占用+剩余可以放的东西信息
    local leftGrid = maxGridCount - UIItemOperationUtils.cellDatas.Count
    local leftItemTable = {}
    for i=0,UIItemOperationUtils.cellDatas.Count-1 do
        local tempData = UIItemOperationUtils.cellDatas[i]
        if (not UnityClassUtils.IsUseOneGrid(tempData)) then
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

    UnityClassUtils.LogUtils.Debug("leftGrid : "..leftGrid)
    if (leftGrid >= 0) then --老版本那种超了格子上限的直接提示满了
        if (this.boxCellDatas.Count > 0) then
            for i=0, this.boxCellDatas.Count-1 do
                local tempDeleteData = this.boxCellDatas[i]
                if (UnityClassUtils.IsUseOneGrid(tempDeleteData)) then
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
        --UnityClassUtils.LogUtils.Debug("this.furnitureID + 1 : "..this.furnitureID + 1)
        pickItemTable = UIItemOperationUtils.MergeCellItems(pickItemTable)
        UIItemOperationUtils.TakeAllMessage(pickItemTable, -1, 1, 0)
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
    end
end

--一键放入 家具或者采集物箱子
function M.OnTransferallButtonClick()
    if this.loadValue <= 0 then
        --其实应该显示置灰的
        return
    end

    --this.boxCellDatas --右边数据,已排序
    --UIItemOperationUtils.cellDatas --左边数据,背包

    local maxGridCount = this.TEMP_PET_BAG_TARGET_NUM

    --先遍历背包数据看总格子占用+剩余可以放的东西信息
    local leftGrid =  maxGridCount - this.boxCellDatas.Count
    local leftItemTable = {}
    for i=0,this.boxCellDatas.Count-1 do
        local tempData = this.boxCellDatas[i]
        if (not UnityClassUtils.IsUseOneGrid(tempData)) then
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
                if (UnityClassUtils.IsUseOneGrid(tempDeleteData)) then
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
        UIItemOperationUtils.TakeAllMessage(pickItemTable, 1, -1, 0)
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(2102, "")
    end
end

---获取采集箱子传给服务器的count属性值
function M.GetGatherItemCountValue(tempDeleteData, itemCount)

    if(tempDeleteData == nil) then
        return itemCount
    end

    if(UnityClassUtils.IsDurabilityItem(tempDeleteData)) then
        --TODO:耐久度 dic这里取不到值.
        --UnityClassUtils.LogUtils.Debug("size:"..tempDeleteData.m_ItemValueMap.Count)
        local durability = tempDeleteData.m_ItemValueMap:get_Item(ZG3ItemValueType.EEndure)
        --UnityClassUtils.LogUtils.Debug("耐久度:"..durability)
        return durability
    else
        return itemCount
    end

end

---获取采集箱子减少或者删除传给服务器的packitem列表
function M.GetGatherItem(tempDeleteData, itemCount)

    local itemSpec = common.ItemSpec.New()
    itemSpec.itemId = tempDeleteData.m_ItemID
    itemSpec.itemCount = this.GetGatherItemCountValue(tempDeleteData, itemCount)

    local pickItemList = {}--System.Collections.Generic.List.New()
    table.insert(pickItemList, itemSpec)
    return pickItemList

end

---获取采集箱子物品增加传给服务器的packitem列表,这里装备的需要单独处理
function M.GetGatherItemForPutin(tempDeleteData, itemCount)

    local itemSpec = common.ItemSpec.New()
    itemSpec.itemId = tempDeleteData.m_ItemID
    itemSpec.itemCount = itemCount
    if (UnityClassUtils.IsUseOneGrid(tempDeleteData)) then
        itemSpec.itemId = tempDeleteData.m_EquipUUID
        itemSpec.itemCount = 1
    end

    local pickItemList = {}--System.Collections.Generic.List.New()
    table.insert(pickItemList, itemSpec)
    return pickItemList

end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.PET_HOUSE)
    end
end

function M.OnChangeStateButtonClick()
    local tempTargetState = 0
    --这货肯定不是nil了，如果它存在的话。就不在去获取了
    if this.myPet == nil then
        UnityClassUtils.LogUtils.Debug("")
        return 
    end
    if this.myPet.state == 0 or this.myPet.state == 2 then
        tempTargetState = 1
        UnityClassUtils.PetMgr.Instance:SendChangeStateMessage(UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId, tempTargetState)
    elseif this.myPet.state == 1 then
        if this.myPet.hunger <= 0 then
            local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000859", this.myPet.name)
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
            return
        end
        tempTargetState = 2
        UnityClassUtils.PetMgr.Instance:SendChangeStateMessage(UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId, tempTargetState)
    elseif this.myPet.state == 3 then
        if this.myPetTaskCfgId > 0 then
            local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.myPetTaskCfgId)
            if state == 1 or state == 2 then
                PanelManager.Close(PanelId.PET_HOUSE, nil)
                PanelManager.CheckShow(PanelId.PET_EXPEDITION_PANEL, this.myPetTaskCfgId)
            end
        end
    end
end

function M.OnUsePetFoodButtonClick()
    if this.petFoodData == nil or this.petFoodData.m_ItemCount <= 0 then
        UnityClassUtils.LogUtils.Debug("")
        return 
    end
    if UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId <= 0 then
        UnityClassUtils.LogUtils.Debug("")
        return 
    end
    UnityClassUtils.PetMgr.Instance:SendEatMessage()
end
--end Button sudatto

function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
end

function M.GetCurrentBoxID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, this.boxCellDatas)
end

function M.OnOpenPetTaskPanelClick()
    PanelManager.Close(PanelId.PET_HOUSE, nil)
    PanelManager.CheckShow(PanelId.PET_EXPEDITION_PANEL)
end

function M.InitPetFeatures()
    local tempPetConfig = UnityClassUtils.EnemyConfig.GetConfig(this.myPet.petId)
    if tempPetConfig == nil then
        return
    end

    local unlockedFeatureList = UnityClassUtils.PetTaskMgr.Instance:GetPetFeaturesByCfgId(tempPetConfig.Id, true)
    local lockedFeatureList = UnityClassUtils.PetTaskMgr.Instance:GetPetFeaturesByCfgId(tempPetConfig.Id, false)
    for i = 1, this.MaxPetFeatureCount do
        local oneFeatureSpr = UIUtils.FindChildComponent(this.PetFeaturesGrid.gameObject, tostring(i), UISprite)
        if unlockedFeatureList:Contains(i) then
            if oneFeatureSpr.gameObject.activeSelf == false then
                oneFeatureSpr.gameObject:SetActive(true)
            end
            oneFeatureSpr.spriteName = "Pet_Features_0" .. i
        elseif lockedFeatureList:Contains(i) then
            if oneFeatureSpr.gameObject.activeSelf == false then
                oneFeatureSpr.gameObject:SetActive(true)
            end
            oneFeatureSpr.spriteName = "Pet_Features_0" .. i .. "_gray"
        else
            if oneFeatureSpr.gameObject.activeSelf == true then
                oneFeatureSpr.gameObject:SetActive(false)
            end
        end
    end
    this.PetFeaturesGrid:Reposition()
end

function M.OnPetTaskUpdate(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    this.RefreshTaskRedPoint()

    local taskCfgId = tonumber(msg.Body)
    if tonumber(this.myPetTaskCfgId) ~= taskCfgId then
        return
    end

    this.RefreshPetStateIcon()
    this.RefreshPetTaskCountDown()
end

function M.OnPetTaskCountDown(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    local taskCfgId = tonumber(msg.Body)
    if tonumber(this.myPetTaskCfgId) ~= taskCfgId then
        return
    end

    this.RefreshPetTaskCountDown()
end

function M.RefreshTaskRedPoint()
    if UnityClassUtils.PetTaskMgr.Instance:HaveCanRewardTask() == true then
        if this.RedPoint.activeSelf == false then
            this.RedPoint:SetActive(true)
        end
    else
        if this.RedPoint.activeSelf == true then
            this.RedPoint:SetActive(false)
        end
    end
end

function M.RefreshPetTaskCountDown()
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.myPetTaskCfgId)
    if state == 0 then
        if this.ExpeditionBG.activeSelf == true then
            this.ExpeditionBG:SetActive(false)
        end
        if this.SummonDiamonds.activeSelf == true then
            this.SummonDiamonds:SetActive(false)
        end
    elseif state == 1 then
        if this.ExpeditionBG.activeSelf == false then
            this.ExpeditionBG:SetActive(true)
        end
        local leftTime = TimeUtils.GetTimeSymbolDesc(UnityClassUtils.PetTaskMgr.Instance:GetTaskLeftTime(this.myPetTaskCfgId))
        this.ExpeditionLabel.text = UnityClassUtils.LanguageString.GetLang("1001550", leftTime)
        if this.SummonDiamonds.activeSelf == false then
            this.SummonDiamonds:SetActive(true)
        end
        this.SummonDiamondLabel.text = "X" .. tostring(UnityClassUtils.PetTaskMgr.Instance:GetNeedDiamondCount(this.myPetTaskCfgId))
    elseif state == 2 then
        if this.ExpeditionBG.activeSelf == false then
            this.ExpeditionBG:SetActive(true)
        end
        this.ExpeditionLabel.text = UnityClassUtils.LanguageString.GetLang("1001551")

        if this.SummonDiamonds.activeSelf == true then
            this.SummonDiamonds:SetActive(false)
        end
    end
end

function M.OnFeatureClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, { tonumber(msg.target.name), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height, true })
end

return UIPetBagPanel