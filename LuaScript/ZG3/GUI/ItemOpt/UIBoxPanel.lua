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
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance

local ZG3ItemValueType = LT.Game.ZG3ItemValueType

local UIBoxPanel = 
{
    openType = 0,   --打开的类型：1（家里的箱子）;2(采集物箱子、尸体等)
    openUUID = 0,   --打开对象的唯一id

    DOUBLE_CLICK_LIMIT_TIME = 0.3,
    doubleClickTime = 0.3,
}
local M = UIBoxPanel
local this = UIBoxPanel


function M.Awake(go)
--Button
    this.obj = go

    this.UseButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton", UISprite)
    this.UseButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
    this.SplitButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton", UISprite)
    this.SplitButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton/SplitLabel", UILabel)
    this.TransferAllButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton", UISprite)
    this.TransferAllButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/TransferAllButton/TransferAllLabel", UILabel)
    this.TakeAllButtonGo = UIUtils.FindChildGo(go, "RightBoxTable/TakeAllButton")
    this.TakeAllButtonSprite = UIUtils.FindChildComponent(go, "RightBoxTable/TakeAllButton/", UISprite)
    this.TakeAllButtonLabel = UIUtils.FindChildComponent(go, "RightBoxTable/TakeAllButton/TakeAllLabel", UILabel)
    this.TimeButtonGo = UIUtils.FindChildGo(go, "RightBoxTable/TimeButton")
    this.TimeButtonGoLabel = UIUtils.FindChildComponent(go, "RightBoxTable/TimeButton/CountDownLabel", UILabel)
	this.TakeAllButtonAnimationAlpha=go.transform:Find("RightBoxTable/TakeAllButton/Btn_tween"):GetComponent(typeof(TweenAlpha))
	this.TakeAllButtonAnimationScale=go.transform:Find("RightBoxTable/TakeAllButton/Btn_tween"):GetComponent(typeof(TweenScale))
	this.TakeAllButtonTween=go.transform:Find("RightBoxTable/TakeAllButton/Btn_tween").gameObject
    this.CellTemplate = UIUtils.FindChildGo(go, "CellTemplate")
--Title
    this.BoxTitleLabel = UIUtils.FindChildComponent(go, "RightBoxTable/BoxBG/BoxLabel", UILabel)
    this.ChestTitleLabel = UIUtils.FindChildComponent(go, "RightBoxTable/BoxBG/ChestLabel", UILabel)

--Clan Count Down
    this.ClanCountDownGo = UIUtils.FindChildGo(go, "RightBoxTable/ItemListExplainBG/DisappearTime")
    this.ClanCountDownLabel = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListExplainBG/DisappearTime/CountDownLabel", UILabel)
    this.ClanCountDownGo:SetActive(false)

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
    this.CellDurabilityBlue = {}
    this.CellItemCD = {}

--BoxCellProperty
    this.boxCellParent = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListBG/ItemListViewBG/Table", UIGrid)
    this.boxCellPanel = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListBG/ItemListViewBG", UIPanel)
    this.boxCellScrollView = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListBG/ItemListViewBG", UIScrollView)
    this.boxCellSpringPanel = UIUtils.FindChildComponent(go, "RightBoxTable/ItemListBG/ItemListViewBG", SpringPanel)

    this.boxCellCount = 0
    this.boxCellBG = {}
    this.boxCellEndurance = {}
    this.boxCellObj = {}
    this.boxCellIcon = {}
    this.boxCellLabel = {}
    this.boxCellSelectOuter = {}   
    this.boxCellDurabilityBlue = {}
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
    local datas = msg.data
    this.openType = datas[0]
    this.openUUID = datas[1]

    if (this.openType == 1) then --家具
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("character_open_box")

        UnityClassUtils.LogUtils.Debug("furnitureID : "..this.openUUID)
        this.furnitureID = this.openUUID
        this.furnitureData = UnityClassUtils.FurnitureMgr.Instance:GetUserFurnitureByID(this.furnitureID)
        this.itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.furnitureData.itemId)
        this.furnitureConfig = UnityClassUtils.FurnitureConfig.GetConfig(this.itemConfig.RelatedId)

        this.boxCellDatas = UnityClassUtils.FurnitureItemMgr.Instance:GetItemsDataByFurnitureID(this.furnitureID)     --先写死
    
        this.BoxTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.itemConfig.Name)
        this.ChestTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.furnitureConfig.Desc)
    elseif (this.openType == 2) then --采集物
        this.boxCellDatas = UnityClassUtils.GatherMgr:GetGatherItems(this.openUUID)

        UnityClassUtils.LogUtils.Debug("gatherID : "..this.openUUID)
        this.gatherID = this.openUUID
        this.gatherData = UnityClassUtils.GatherMgr.Instance:GetGatherResByGlobalId(this.openUUID).resource
        this.gatherConfig = UnityClassUtils.GatherConfig.GetConfig(this.gatherData.configId)

        if this.gatherData.uname ~= nil and this.gatherData.uname ~= "" then
            this.BoxTitleLabel.text = this.gatherData.uname
        else
            this.BoxTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.gatherConfig.Name)
        end
        
        this.ChestTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.gatherConfig.Desc)
    end
	local first_show_flag = UnityEngine.PlayerPrefs.GetInt(ZG3.Constants.PlayerPrefsKeyConstants.FIRST_TAKE_ALL, 0)
	if first_show_flag==0 then
		this.TakeAllButtonTween:SetActive(true)
		this.TakeAllButtonAnimationAlpha:ResetToBeginning()
		this.TakeAllButtonAnimationAlpha:PlayForward()
		this.TakeAllButtonAnimationScale:ResetToBeginning()
		this.TakeAllButtonAnimationScale:PlayForward()
		UnityEngine.PlayerPrefs.SetInt(ZG3.Constants.PlayerPrefsKeyConstants.FIRST_TAKE_ALL,1)
		UnityEngine.PlayerPrefs.Save()
	end

    this.UpdateRoleStatus()
    this.ResetBagCell()
    this.ResetBoxCell()
    --this.RecoverBagCellPosition()
    this.RecoverBoxCellPosition()
    this.OnGoldUpdate()
    --lua里面没有继承诶。只能每个里面都写了？
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, false}
    this.IsBagCell = false
    this.IsSelectBagCell = false
    this.isClickShowTips = false
    this.EasyTouchStartListener = UnityClassUtils.LuaUtils.ListenTouchStart(this.HandleTouchStart)
    this.EasyTouchUpListener = UnityClassUtils.LuaUtils.ListenTouchUp(this.HandleTouchUp)

    --不需要Unregister。自动清除所有，在destroy的时候
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_USE, this.OnUseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_SPLIT, this.OnSplitButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_DESTROY, this.OnDestroyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_TAKEALL, this.OnTakeallButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BOX_TRANSFERALL, this.OnTransferallButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.BC_MESSAGE_BOX_CLOSE, this.OnCheckClose)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BOX_RESET_CELL, this.ResetBoxCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BOX_SPLIT, this.BoxSplitCallback)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CLAN_REWARD_NEXT_GET_COUNT_DOWN, this.ClanCountDown)

    if this.cellCount >= 1 and UIItemOperationUtils.cellDatas.Count >= 1 then
        this.IsBagCell = true
        this.IsSelectBagCell = true
        this.currentCellID = 1
        this.currentSelectCell = this.CellIcon[1].transform
        this.currentSelectCellParent = this.currentSelectCell.parent
        this.CellSelectOuter[1]:SetActive(true)
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        this.JudgeCellItemSplittable()

    end

    this.featureCellID = -1
    this.doubleClickTime = this.DOUBLE_CLICK_LIMIT_TIME

    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.Start()
     this.CellTemplate:SetActive(false)
end


local function UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_USE, this.OnUseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_SPLIT, this.OnSplitButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_DESTROY, this.OnDestroyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_TAKEALL, this.OnTakeallButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BOX_TRANSFERALL, this.OnTransferallButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)

    MessageManager.RemoveMessageListener(EventConstants.BC_MESSAGE_BOX_CLOSE, this.OnCheckClose)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_BOX_RESET_CELL, this.ResetBoxCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    --MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_BOX_SPLIT, this.BoxSplitCallback)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CLAN_REWARD_NEXT_GET_COUNT_DOWN, this.ClanCountDown)

    if this.EasyTouchStartListener then
        UnityClassUtils.LuaUtils.RemoveTouchStartListener(this.EasyTouchStartListener)
        this.EasyTouchStartListener = nil
    end
    if this.EasyTouchUpListener then
        UnityClassUtils.LuaUtils.RemoveTouchUpListener(this.EasyTouchUpListener)
        this.EasyTouchUpListener = nil
    end
end

function M.Update()
    this.OnUpdateBoxCountDown()
    
    if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
        this.doubleClickTime = this.doubleClickTime + Time.deltaTime
    else
        if this.isClickShowTips then
            this.isClickShowTips = false
            --它报错喽，所以做个越界措施喽
            if this.IsBagCell then
                if UIItemOperationUtils.cellDatas.Count > 0 then
                    local tempCruCellID = UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
                    PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[tempCruCellID - 1].m_ItemID,
                        this.currentSelectCell.parent.position, this.CellIcon[tempCruCellID].width, this.CellIcon[tempCruCellID].height})
                end
            else
                if this.boxCellDatas.Count > 0 then
                    local tempCruCellID = UnityClassUtils.GetMaxCount(this.currentCellID, this.boxCellDatas)
                    PanelManager.CheckShow(PanelId.TIPS, {this.boxCellDatas[tempCruCellID - 1].m_ItemID,
                        this.currentSelectCell.parent.position, this.boxCellIcon[tempCruCellID].width, this.boxCellIcon[tempCruCellID].height})
                end
            end
        end
    end
    if this.commonJudgeTable[1] and (this.isPointerOnPanel or this.isPointerOnBoxPanel or this.featureCellID ~= nil or this.featureCellID ~= -1) then
        if not this.commonJudgeTable[2] then
            --[[
            if this.deltaTime < UIItemOperationUtils.dispTipTime then 
                this.deltaTime = this.deltaTime + Time.deltaTime
                if this.deltaTime >= UIItemOperationUtils.dispTipTime then
                    if this.featureSelectCell ~= this.currentSelectCell then
                        UnityClassUtils.LogUtils.Debug("------------------------------------")
                        this.FeatureReplaceCurrentCell()
                    end
                    if this.IsBagCell then
                        PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
                            this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
                    else
                        PanelManager.CheckShow(PanelId.TIPS, {this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID,
                            this.currentSelectCell.parent.position, this.boxCellIcon[this.currentCellID].width, this.boxCellIcon[this.currentCellID].height})
                    end
                end
            end
            ]]
            if this.featureSelectCell == nil or this.featureCellID == nil then
                this.commonJudgeTable[2] = true
                this.commonJudgeTable[3] = false
            else
                
                if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
                    this.commonJudgeTable[2], this.commonJudgeTable[3] = UIItemOperationUtils.JudgeDragOrMove(this.featureSelectCell, this.finger)
                --[[
                    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
                        this.deltaTime = 0
                        PanelManager.Close(PanelId.TIPS, nil)
                    end
                ]]
                end
                if this.commonJudgeTable[3] then
                    if this.featureSelectCell ~= this.currentSelectCell then
                        this.FeatureReplaceCurrentCell()
                    end
                    if this.IsBagCell then
                        if UIItemOperationUtils.cellDatas.Count > 0 then
                            UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1])
                        end
                    else
                        if this.boxCellDatas.Count > 0 then
                            UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, this.boxCellDatas[this.GetCurrentBoxID() - 1])
                        end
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
            if this.boxCellSpringPanel.enabled then
                this.boxCellSpringPanel.enabled = false
            end
            if not this.commonJudgeTable[3] then
                if this.IsBagCell then
                    --UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.cellPanel, this.finger)
                    --this.cellScrollView:UpdateScrollbars(true)
                else
                    if #this.boxCellObj > UIItemOperationUtils.BASE_BAG_ROW * UIItemOperationUtils.BASE_BAG_COL then
                        UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.boxCellPanel, this.finger)
                        this.boxCellScrollView:UpdateScrollbars(true)
                    end
                end
            else --drag
                if nil ~= this.currentSelectCell then
                    if this.IsBagCell then
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.CellIcon[this.currentCellID], 
                            this.CellLabel[this.currentCellID], this.finger)
                    else
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.boxCellIcon[this.currentCellID], 
                            this.boxCellLabel[this.currentCellID], this.finger)
                    end
                end
            end
        end
    end
end

function M.OnClose()
    UnReigsterEvents()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
    this.ClanCountDownGo:SetActive(false)
end

function M.OnDestroy()
    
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
        if nil == UIItemOperationUtils.cellDatas or this.featureCellID > UIItemOperationUtils.cellDatas.Count then
            return
        end
    else
        if nil == this.boxCellDatas or this.featureCellID > this.boxCellDatas.Count then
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
        this.IsSelectBagCell = true
        this.JudgeCellItemSplittable()
    else
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.boxCellIcon[this.featureCellID].transform
        this.JudgeCellItemUseable(this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemID, 
            this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemCategry,
            this.boxCellDatas[this.GetCurrentBoxID() - 1].m_ItemType)
        this.currentSelectCellParent = this.currentSelectCell.parent

        if #this.boxCellSelectOuter >= this.currentCellID then
            this.boxCellSelectOuter[this.currentCellID]:SetActive(true)
        end

        this.IsSelectBagCell = false
        this.JudgeCellItemSplittable()
    end
end

function M.JudgeCellItemUseable(itemID, itemCategry, itemType)
    if nil == itemID or nil == itemCategry or nil == itemType then
        this.currentCellUseable = false
    else
        if (itemCategry == 1 and itemType == 2 
                and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(itemID) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(itemID) == 0)
                and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(0) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(0) == 0))
            or (itemCategry == 2)
            or ((itemCategry == 3 or itemCategry == 4) and UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home) 
            or (itemCategry == 6 and this.IsBagCell)
            then
            this.currentCellUseable = true
        else
            this.currentCellUseable = false
        end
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
    if this.IsSelectBagCell then
        if (this.currentCellID ~= nil and this.currentCellID <= UIItemOperationUtils.cellDatas.Count) then
            tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        else
            tempCellData = nil
        end
    else
        if (this.currentCellID ~= nil and nil ~= this.boxCellDatas and this.currentCellID <= this.boxCellDatas.Count) then
            tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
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
    if this.boxLoadValue > 0 then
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
    this.isDelayClose = false
    if nil ~= this.finger then
        return
    end
    this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便

    this.commonJudgeTable, this.startPos = UIItemOperationUtils.HandleTouchStart(gesture)

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.startPos)
    this.isPointerOnBoxPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.boxCellPanel}, this.startPos)

    if this.isPointerOnPanel then
        this.startPanelPos = this.cellPanel.transform.localPosition
        this.startPanelOffest = this.cellPanel.clipOffset

        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1]  = 
            UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.CellIcon)
        this.IsBagCell = true
    else 
        this.startPanelPos = this.boxCellPanel.transform.localPosition
        this.startPanelOffest = this.boxCellPanel.clipOffset
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.boxCellIcon)
        this.IsBagCell = false
    end

    if this.featureCellID ~= nil and this.featureCellID > 0 then
        this.finger = gesture.fingerIndex
    end
end

function M.HandleTouchUp(gesture)
    this.commonJudgeTable[1] = false;
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false;
    if this.finger == nil then
        return
    end
--[[
    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
        PanelManager.Close(PanelId.TIPS, nil)
    end
]]
    this.upPos = UIItemOperationUtils.GetTouchPosition(this.finger)

    --这里是处理拖拽吧，上面已经把feature更新为current了
    if this.currentCellID ~= nil and this.currentCellID > 0 and this.commonJudgeTable[3] then
        if this.IsBagCell then
            if UIItemOperationUtils.IsPointerDownOnPanel({this.boxCellPanel}, this.upPos) then
                if UIItemOperationUtils.cellDatas ~= nil and UIItemOperationUtils.cellDatas.Count > 0 then
                    local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, #this.boxCellObj)
                    
                    if tempMoveNum <= 0 then
                        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
                        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(2102, "")
                        end
                    else
                        if (this.openType == 1) then
                            UIItemOperationUtils.ItemMoveMessage(tempCellData,tempMoveNum, 1, this.furnitureID + 1, 0)
                        elseif (this.openType == 2) then --放进采集物箱子
                            if this.gatherData:CanUseGatherBoxItems() then
                                UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 2, this.GetGatherItemForPutin(tempCellData, tempMoveNum))
                            end
                        end
                    end
                end
            end
        else
            if UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
                if this.boxCellDatas ~= nil and this.boxCellDatas.Count > 0 then
                    local tempCruCellID = UnityClassUtils.GetMaxCount(this.currentCellID, this.boxCellDatas)
                    local tempCellData = this.boxCellDatas[tempCruCellID - 1]
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                    if tempMoveNum <= 0 then
                        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
                        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
                        end
                    else
                        if (this.openType == 1) then
                            UIItemOperationUtils.ItemMoveMessage(tempCellData, tempMoveNum, this.furnitureID + 1, 1, 0) --this.furnitureID + 1
                        elseif (this.openType == 2) then --从采集物箱子取出
                            if this.gatherData:CanUseGatherBoxItems() then
                                UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 1, this.GetGatherItem(tempCellData, tempMoveNum))
                            end
                        end    
                    end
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
        else
            if this.boxCellDatas ~= nil and this.featureCellID <= this.boxCellDatas.Count then
                UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
            end
        end
    end

    if this.IsBagCell then
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID])
    else
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.boxCellIcon[this.currentCellID], this.boxCellLabel[this.currentCellID])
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
                    local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, #this.boxCellObj)
                    if tempMoveNum <= 0 then
                        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
                        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(2102, "")
                        end
                    else
                        if (this.openType == 1) then
                            UIItemOperationUtils.ItemMoveMessage(tempCellData,tempMoveNum, 1, this.furnitureID + 1, 0)
                        elseif (this.openType == 2) then --放进采集物箱子
                            if this.gatherData:CanUseGatherBoxItems() then
                                UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 2, this.GetGatherItemForPutin(tempCellData, tempMoveNum))
                            end
                        end
                    end
                end
            elseif this.boxCellDatas ~= nil and this.boxCellDatas.Count >= this.currentCellID then
                local tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
                local tempMoveNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, UIItemOperationUtils.cellDatas, this.maxCellNum)
                if tempMoveNum <= 0 then
                    UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
                    if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                        UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
                    end
                else    
                    if (this.openType == 1) then
                        UIItemOperationUtils.ItemMoveMessage(tempCellData, tempMoveNum, this.furnitureID + 1, 1, 0) --this.furnitureID + 1
                    elseif (this.openType == 2) then --从采集物箱子取出
                        if this.gatherData:CanUseGatherBoxItems() then
                            UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 1, this.GetGatherItem(tempCellData, tempMoveNum))
                        end
                    end 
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
                table.insert(this.CellDurabilityBlue, this.cellCount, UIUtils.FindChildGo(obj, "DurabilityBlue"))
                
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
    if this.openType == 1 then
        this.boxMaxLoadValue = this.furnitureConfig.Weight
    elseif this.openType == 2 then
        this.boxMaxLoadValue = this.gatherConfig.Weight
    end
    local tempNewVersionMax = math.floor(this.boxMaxLoadValue / UnityClassUtils.GameConfig.StandardWeight)
    tempNewVersionMax = math.max(tempNewVersionMax, this.boxCellDatas.Count)
    this.tempTargetCellCount = UIItemOperationUtils.GetTargetBoxCellNum(tempNewVersionMax)

    if this.tempTargetCellCount >= this.boxCellCount + 1 then
        for i = this.boxCellCount + 1, this.tempTargetCellCount do
            if #this.boxCellObj >= i then  --table中没有key值才可以这么用
                this.boxCellCount = this.boxCellCount + 1
                this.boxCellObj[i]:SetActive(true)
                UIItemOperationUtils.InitBoxCellInfo(this.boxCellCount, this.boxCellIcon[this.boxCellCount], 
                    this.boxCellLabel[this.boxCellCount], this.boxCellBG[this.boxCellCount], this.boxCellEndurance[this.boxCellCount], this.boxCellDatas)
                this.boxCellParent:Reposition()
            else
                this.boxCellCount = this.boxCellCount + 1
                local obj = NGUITools.AddChild(this.boxCellParent.gameObject, this.CellTemplate)
                obj:SetActive(true)
                obj.name = string.format("BagCell_%d", i)
                table.insert(this.boxCellObj, this.boxCellCount, obj)
                table.insert(this.boxCellBG, this.boxCellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.boxCellEndurance, this.boxCellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.boxCellIcon, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.boxCellLabel, this.boxCellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.boxCellSelectOuter, this.boxCellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                table.insert(this.boxCellDurabilityBlue, this.boxCellCount, UIUtils.FindChildGo(obj, "DurabilityBlue"))
                
                UIItemOperationUtils.InitBoxCellInfo(this.boxCellCount, this.boxCellIcon[this.boxCellCount], 
                    this.boxCellLabel[this.boxCellCount], this.boxCellBG[this.boxCellCount], this.boxCellEndurance[this.boxCellCount], this.boxCellDatas)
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
    for i = 1, #this.boxCellBG do
        if i <= tempNewVersionMax then
            this.boxCellBG[i].color = UnityClassUtils.ColorWhite
        else
            this.boxCellBG[i].color = UnityClassUtils.ColorBagEmpty
        end
    end
    this.boxCellParent:Reposition()
end

function M.ResetBagCell()
    if this.IsBagCell and
        UIItemOperationUtils.cellDatas.Count > 0 
        and nil ~= this.featureCellID
        and this.featureCellID > UIItemOperationUtils.cellDatas.Count then
        this.featureCellID = UIItemOperationUtils.cellDatas.Count
        this.FeatureReplaceCurrentCell()
    end
    this.CreateBagCell()
    if this.cellCount > 0 then
        for i = 1, this.cellCount do
            UIItemOperationUtils.InitCellInfo(i, this.CellIcon[i], this.CellLabel[i], this.CellBG[i], this.CellEndurance[i])
            if i <= UIItemOperationUtils.cellDatas.Count 
                and UIItemOperationUtils.cellDatas[i - 1].m_ItemCategry == 1 
                and UIItemOperationUtils.cellDatas[i - 1].m_ItemType == 2 then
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
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        else
            this.JudgeCellItemUseable(nil, nil, nil)
        end
        this.JudgeCellItemSplittable()
    end
end


function M.ResetBoxCell()--还是要，分开。比较明确
    if this.openType == 1 then
        this.boxCellDatas = UnityClassUtils.FurnitureItemMgr.Instance:GetItemsDataByFurnitureID(this.furnitureID)
    elseif (this.openType == 2) then --采集物内物品获取方式不一样
        this.boxCellDatas = UnityClassUtils.GatherMgr:GetGatherItems(this.openUUID)
    end
    
    if (this.boxCellDatas == nil) then
        return
    end
    if not this.IsBagCell 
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
            if i <= this.boxCellDatas.Count 
                and this.boxCellDatas[i - 1].m_ItemCategry == 1 
                and this.boxCellDatas[i - 1].m_ItemType == 2 then
                table.insert(this.boxCellItemCD, i, UIUtils.FindChildComponent(this.boxCellObj[i], "ItemCD", UISprite))
            else
                if nil ~= this.boxCellItemCD[i] then
                    this.boxCellItemCD[i].fillAmount = 0
                end
                this.boxCellItemCD[i] = nil
            end
        end
    end

    if this.openType == 1 then
        this.boxLoadValue = this.furnitureData.currentWeight
        this.boxMaxLoadValue = this.furnitureConfig.Weight
        this.boxSpareLoadValue = this.boxMaxLoadValue - this.boxLoadValue
        --this.BoxLoadLabel.text = string.format("%d/%d", this.boxLoadValue, this.boxMaxLoadValue)
    elseif this.openType == 2 then
        this.boxLoadValue = this.gatherData.currentWeight
        this.boxMaxLoadValue = this.gatherConfig.Weight
        this.boxSpareLoadValue = this.boxMaxLoadValue - this.boxLoadValue
        --this.BoxLoadLabel.text = string.format("%d/%d", this.boxLoadValue, this.boxMaxLoadValue)
    end

    if not this.IsBagCell and this.currentCellID ~= nil and this.currentCellID ~= -1 and this.currentCellID > this.boxCellDatas.Count and this.currentCellID <= #this.boxCellSelectOuter then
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

function M.RecoverBagCellPosition()
    this.cellSpringPanel.enabled = false
    this.cellPanel.transform.localPosition = UIItemOperationUtils.cellPanelBaseTransform
    this.cellPanel.clipOffset = UIItemOperationUtils.cellPanelBaseOffset
end

function M.RecoverBoxCellPosition()
    this.boxCellSpringPanel.enabled = false
    this.boxCellPanel.transform.localPosition = UIItemOperationUtils.boxCellPanelBaseTransform
    this.boxCellPanel.clipOffset = UIItemOperationUtils.boxCellPanelBaseOffset
end
--end Loading Cells

--Button sudatto
function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.BOX, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

-- 箱子被删掉时 若本页面是该箱子信息 且打开 则强行关闭
function M.OnCheckClose(msg)
    if this.obj.gameObject.activeSelf == false then
        return
    end

    if this.openType ~= 2 then
        return
    end

    local uuid = msg.Body
    if this.openUUID == uuid then
        this.OnCloseButtonClick()
    end
end

function M.OnUseButtonClick()
    if not this.currentCellUseable then
        return
    end
    local maxSize = 0
    if this.IsSelectBagCell then
        maxSize = UIItemOperationUtils.cellDatas.Count
    else
        maxSize = this.boxCellDatas.Count
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempDeleteData
    if this.IsSelectBagCell then
        tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    else
        tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBoxPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local currentCellCategry = tempDeleteData.m_ItemCategry
    local currentCellType = tempDeleteData.m_ItemType

    if (this.openType == 2 and this.IsSelectBagCell == false) then --走采集物使用逻辑
        --默认使用一个
        if this.gatherData:CanUseGatherBoxItems() then
            UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 3, this.GetGatherItem(tempDeleteData, 1))
        end
        --[[
        if currentCellCategry == 2 then
            PanelManager.Close(PanelId.BOX, nil)
            PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
        end
        ]]
        return
    end

    --老的使用逻辑
    local sourceID = this.IsSelectBagCell and 1 or this.furnitureID + 1
    if currentCellCategry == 1 and currentCellType == 2 then
        UIItemOperationUtils.UseSupplyItem(tempDeleteData.m_ItemID, this.PlayerHero.heroId, sourceID, 0)
    elseif currentCellCategry == 2 then
        UIItemOperationUtils.UseEquipmentItem(this.PlayerHero.heroId, tempDeleteData.m_ItemType, tempDeleteData.m_EquipUUID, sourceID, 0)
        if this.IsSelectBagCell then
            PanelManager.Close(PanelId.BOX, nil)
            PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
        end
    elseif currentCellCategry == 3 or currentCellCategry == 4 then     
        --还需要判断是否在家里，不过箱子只有家里有，所以偷懒
        PanelManager.Close(PanelId.BOX, nil)
        if UIItemOperationUtils.cellDatas.Count <= 0 then
            return
        end
        UIItemOperationUtils.UseFurnitureItem(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID)
    elseif currentCellCategry == 6 and this.IsSelectBagCell then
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

    if this.openType == 2 and this.IsSelectBagCell == false and not this.gatherData:CanUseGatherBoxItems() then
        return
    end

    local maxSize = 0
    if this.IsSelectBagCell then
        maxSize = UIItemOperationUtils.cellDatas.Count
    else
        maxSize = this.boxCellDatas.Count
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempCellData = nil
    local tempSplitNum
    if this.IsSelectBagCell then
        tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        tempSplitNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempCellData.m_ItemID, tempCellData.m_ItemCount, this.boxCellDatas, #this.boxCellObj)
    else
        tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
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
        EventConstants.MESSAGE_BOX_SPLIT,
        true
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, splitData)
end

function M.BoxSplitCallback(msg)
    if this.currentCellID ~= nil and this.currentCellID > 0 then

        local tempCellData = nil
        if this.IsSelectBagCell then
            if nil ~= UIItemOperationUtils.cellDatas and UIItemOperationUtils.cellDatas.Count > 0 then
                tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
            end
        else
            if nil ~= this.boxCellDatas and this.boxCellDatas.Count > 0 then
                tempCellData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
            end
        end
        if nil == tempCellData then
            return
        end
        local itemCount = msg.Body

        if (this.openType == 1) then
            if this.IsSelectBagCell then
                UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, 1, this.furnitureID + 1, 0)
            else
                UIItemOperationUtils.ItemMoveMessage(tempCellData, itemCount, this.furnitureID + 1, 1, 0)
            end
        elseif (this.openType == 2) then --拿 取物品

            local actionType = this.IsSelectBagCell and 2 or 1
            UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, actionType, this.GetGatherItem(tempCellData, itemCount))

        end
        
    end
end

function M.OnDestroyButtonClick()
    UnityClassUtils.LogUtils.Debug("destroy")
    if this.currentSelectCell == nil then
        return
    end

    if this.openType == 2 and this.IsSelectBagCell == false and not this.gatherData:CanUseGatherBoxItems() then
        return
    end

    local maxSize = 0
    if this.IsSelectBagCell then
        maxSize = UIItemOperationUtils.cellDatas.Count
    else
        maxSize = this.boxCellDatas.Count
    end

    if this.currentCellID > maxSize then
        return
    end

    local tempDeleteData 
    if this.IsSelectBagCell then
        tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    else
        tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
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
    if this.IsSelectBagCell then
        if (UIItemOperationUtils.cellDatas ~= nil 
            and UIItemOperationUtils.cellDatas.Count > 0) then
            tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        end
    else
        if (this.boxCellDatas ~= nil 
            and this.boxCellDatas.Count > 0) then
            tempDeleteData = this.boxCellDatas[this.GetCurrentBoxID() - 1]
        end
    end
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBoxPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    local itemCount = msg.Body
    --UnityClassUtils.LogUtils.Debug("DeleteItemCallback Body:"..itemCount)

    --删除逻辑 只有操作采集箱子才走新的,其他都走老的
    if (this.IsSelectBagCell == false and this.openType == 2) then
        UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 4, this.GetGatherItem(tempDeleteData, itemCount))
    else

        local itemSource = (this.IsSelectBagCell == true) and 1 or this.furnitureID + 1
        if UnityClassUtils.IsItemUseUUID(tempDeleteData) then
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
	this.TakeAllButtonTween:SetActive(false)
    if this.openType == 2 and not this.gatherData:CanUseGatherBoxItems() then
        return
    end

    --this.boxCellDatas --右边数据,已排序
    --UIItemOperationUtils.cellDatas --左边数据,背包

    local maxGridCount = math.floor(this.maxLoadValue / UnityClassUtils.GameConfig.StandardWeight)

    --先遍历背包数据看总格子占用+剩余可以放的东西信息
    local usedGrid = 0
    local leftGrid = 0
    local leftItemTable = {}
    for i=0,UIItemOperationUtils.cellDatas.Count-1 do
        local tempData = UIItemOperationUtils.cellDatas[i]
        if (UnityClassUtils.IsUseOneGrid(tempData)) then
            usedGrid = usedGrid + 1
        else
            local thisItemWeight = tempData.m_ItemCount * tempData.m_ItemLoad
            local usedGridNumFloat = thisItemWeight / UnityClassUtils.GameConfig.StandardWeight
            local usedGridNumInt = math.ceil(usedGridNumFloat)
            usedGrid = usedGrid + usedGridNumInt
            if (usedGridNumFloat < usedGridNumInt) then --还有空余的
                local leftCount = (UnityClassUtils.GameConfig.StandardWeight - thisItemWeight % UnityClassUtils.GameConfig.StandardWeight) / tempData.m_ItemLoad
                leftItemTable[tempData.m_ItemID] = leftCount
            end
        end
    end

    leftGrid = maxGridCount - usedGrid

    local pickItemTable = {}

    if (leftGrid >= 0) then --老版本那种超了格子上限的直接提示满了
        this.isDelayClose = true
        if (this.boxCellDatas.Count > 0) then
            for i=0, this.boxCellDatas.Count-1 do
                local tempDeleteData = this.boxCellDatas[i]
                if (UnityClassUtils.IsUseOneGrid(tempDeleteData)) then
                    if (leftGrid > 0) then
                        leftGrid = leftGrid - 1 --减少一格
                        local itemSpec = common.ItemSpec.New()
                        if (this.openType == 1) then
                            itemSpec.itemId = tempDeleteData.m_EquipUUID
                            itemSpec.itemCount = 1
                        elseif (this.openType == 2) then
                            itemSpec.itemId = tempDeleteData.m_ItemID
                            itemSpec.itemCount = this.GetGatherItemCountValue(tempDeleteData, 1)
                        end
                        table.insert(pickItemTable, itemSpec)
                    else
                        this.isDelayClose = false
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

                    if (boxThisItemCount > 0) then --还有剩余的
                        this.isDelayClose = false
                    end

                    if (canTakeCount > 0) then
                        local itemSpec = common.ItemSpec.New()
                        if (this.openType == 1) then
                            itemSpec.itemId = tempDeleteData.m_ItemID
                            itemSpec.itemCount = canTakeCount
                        elseif (this.openType == 2) then
                            itemSpec.itemId = tempDeleteData.m_ItemID
                            itemSpec.itemCount = this.GetGatherItemCountValue(tempDeleteData, canTakeCount)
                        end
                        table.insert(pickItemTable, itemSpec)
                    end

                end
            end
        end
    end

    if #pickItemTable > 0 then
        pickItemTable = UIItemOperationUtils.MergeCellItems(pickItemTable)
        if (this.openType == 1) then
            --UnityClassUtils.LogUtils.Debug("this.furnitureID + 1 : "..this.furnitureID + 1)
            UIItemOperationUtils.TakeAllMessage(pickItemTable, this.furnitureID + 1, 1, 0)
        elseif (this.openType == 2) then
            UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 1, pickItemTable)
            if this.isDelayClose then
                this.delayClostTime = 0
                CoroutineMgr.StartCoroutine(this.DelayClosePanel)
            end
        end
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
        end
    end
end

function M.DelayClosePanel()
    while this.delayClostTime < 0.5 do
        this.delayClostTime = this.delayClostTime + Time.deltaTime
        UnityClassUtils.yield(null)
    end
    if this.isDelayClose then
        this.OnCloseButtonClick()
    end
end

--一键放入 家具或者采集物箱子
function M.OnTransferallButtonClick()
    if this.loadValue <= 0 then
        --其实应该显示置灰的
        return
    end

    if this.openType == 2 and not this.gatherData:CanUseGatherBoxItems() then
        return
    end

    --this.boxCellDatas --右边数据,已排序
    --UIItemOperationUtils.cellDatas --左边数据,背包

    local maxGridCount = math.floor(this.boxMaxLoadValue / UnityClassUtils.GameConfig.StandardWeight)

    --先遍历背包数据看总格子占用+剩余可以放的东西信息
    local usedGrid = 0
    local leftGrid = 0
    local leftItemTable = {}
    for i=0,this.boxCellDatas.Count-1 do
        local tempData = this.boxCellDatas[i]
        if (UnityClassUtils.IsUseOneGrid(tempData)) then
            usedGrid = usedGrid + 1
        else
            local thisItemWeight = tempData.m_ItemCount * tempData.m_ItemLoad
            local usedGridNumFloat = thisItemWeight / UnityClassUtils.GameConfig.StandardWeight
            local usedGridNumInt = math.ceil(usedGridNumFloat)
            usedGrid = usedGrid + usedGridNumInt
            if (usedGridNumFloat < usedGridNumInt) then --还有空余的
                local leftCount = (UnityClassUtils.GameConfig.StandardWeight - thisItemWeight % UnityClassUtils.GameConfig.StandardWeight) / tempData.m_ItemLoad
                leftItemTable[tempData.m_ItemID] = leftCount
            end
        end
    end

    leftGrid = maxGridCount - usedGrid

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
        if (this.openType == 1) then
            UIItemOperationUtils.TakeAllMessage(pickItemTable, 1, this.furnitureID + 1, 0)
        elseif (this.openType == 2) then
            UnityClassUtils.GatherMgr:SendPickUpResourceReq(this.openUUID, 2, pickItemTable)
        end
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(2102, "")
        end
    end
end

---获取采集箱子传给服务器的count属性值
function M.GetGatherItemCountValue(tempDeleteData, itemCount)

    if nil == tempDeleteData then
        return itemCount
    else
        if UnityClassUtils.IsDurabilityItem(tempDeleteData) then
            --TODO:耐久度 dic这里取不到值.
            --UnityClassUtils.LogUtils.Debug("size:"..tempDeleteData.m_ItemValueMap.Count)
            local durability = tempDeleteData.m_ItemValueMap:get_Item(ZG3ItemValueType.EEndure)
            UnityClassUtils.LogUtils.Debug("耐久度:"..durability)
            return durability
        else
            return itemCount
        end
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
        PanelManager.Close(PanelId.BOX)
    end
end

function M.OnUpdateBoxCountDown()
    for k,v in pairs(this.CellDurabilityBlue) do
        if v.activeSelf then
            v:SetActive(false)
        end
    end
    
    if this.openType == 2 and nil ~= this.gatherData and not this.gatherData:CanUseGatherBoxItems() then
        local leftFreezeTimeRate = this.gatherData:GetLeftFreezeTimeRate()
        for k,v in pairs(this.boxCellDurabilityBlue) do
            if k > this.boxCellDatas.Count then
                if v.activeSelf then
                    v:SetActive(false)
                end
            else
                if not v.activeSelf then
                    v:SetActive(true)
                end
                local blueSprite = UIUtils.FindChildComponent(v, "", UISprite)
                blueSprite.fillAmount = leftFreezeTimeRate
            end
        end

        this.JudgeTakeAllAndTimeBtn(true)
    else
        for k,v in pairs(this.boxCellDurabilityBlue) do
            if v.activeSelf then
                v:SetActive(false)
            end
        end
        
        this.JudgeTakeAllAndTimeBtn(false)
    end
end

function M.JudgeTakeAllAndTimeBtn(isFreezing)
    if isFreezing then
        if this.TakeAllButtonGo.activeSelf then
            this.TakeAllButtonGo:SetActive(false)
        end

        if not this.TimeButtonGo.activeSelf then
           this.TimeButtonGo:SetActive(true) 
        end
        this.TimeButtonGoLabel.text = this.gatherData:GetLeftFreezeTimeStr()
    else
        if not this.TakeAllButtonGo.activeSelf then
            this.TakeAllButtonGo:SetActive(true)
        end

        if this.TimeButtonGo.activeSelf then
           this.TimeButtonGo:SetActive(false) 
        end
    end
end

--end Button sudatto
function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
end

function M.GetCurrentBoxID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, this.boxCellDatas)
end

function M.ClanCountDown(msg)
    if msg == nil or msg.Body == nil or msg.Body == "" then
        if this.ClanCountDownGo.activeSelf == true then
            this.ClanCountDownGo:SetActive(false)
        end
        return
    end
    
    if not WorldMapMgr:IsInClanRaid() then
        if this.ClanCountDownGo.activeSelf == true then
            this.ClanCountDownGo:SetActive(false)
        end
        return
    end

    if this.openType ~= 2 or this.gatherData == nil then
        if this.ClanCountDownGo.activeSelf == true then
            this.ClanCountDownGo:SetActive(false)
        end
        return
    end

    if this.gatherData.configId ~= UnityClassUtils.GatherConfig.MonsterCorpse
        and (this.gatherData.configId ~= UnityClassUtils.GatherConfig.Corpse or tostring(this.gatherData.uid) ~= tostring(UnityClassUtils.GameDataMgr.Instance.myId)) then
        if this.ClanCountDownGo.activeSelf == true then
            this.ClanCountDownGo:SetActive(false)
        end
        return
    end

    if this.ClanCountDownGo.activeSelf == false then
        this.ClanCountDownGo:SetActive(true)
    end
    this.ClanCountDownLabel.text = msg.Body
end

return UIBoxPanel