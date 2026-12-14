local EventConstants = require("ZG3/Constants/EventConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local GuideController = ZG3.Controller.GuideController.Instance
local GuiUtils = ZG3.Utils.GuiUtils


local BluePrintPanel = {
    BASS_BLUEPRINT_CELL_HEIGHT = 175,
    POINT_LEARN_DISP_ICON_SIZE = 180,
    DRAWING_LEARN_DISP_ICON_SIZE = 140,
    --this.BASE_CELL_COL == 5 == math.ceil(grid.height / cell.hight) + 1
    --this.BASE_CELL_ROW == 5 == 一行5个
    --所以好像行列用反了，就将就一下吧
    BASE_CELL_ROW = 5,
    BASE_CELL_COL = 5,
    PRIMAL_CELLPANEL_POS = Vector3.New(-125, 17, 0),
    PRIMAL_CELLPANEL_OFFSET = Vector2.New(0, 0),
    PRIMAL_CELLGRID_POS = Vector3.New(-282.8, 174.6, 0),
    BASE_PLAYER_DISP_CELL_NUM = 8,
    DOUBLE_CLICK_LIMIT_TIME = 0.3,
}

local M = BluePrintPanel
local this = BluePrintPanel

function M.Awake(go)
    this.obj = go

    this.RootObj = go.transform:Find("RrightBuildColumn").gameObject
    this.SkillPointLabel = UIUtils.FindChildComponent(this.RootObj, "SkillPointBG/SkillPointLabel", UILabel)
    this.MoneyLabel = UIUtils.FindChildComponent(go, "RrightBuildColumn/ZGold/ZGoldBG/Label", UILabel)

    this.AllLabel = UIUtils.FindChildComponent(this.RootObj, "AllButton/AllLabel", UILabel)
    this.BuildLabel = UIUtils.FindChildComponent(this.RootObj, "T_BuildButton/BuildLabel", UILabel)
    this.EquipLabel = UIUtils.FindChildComponent(this.RootObj, "EquipmentButton/EquipmentLabel", UILabel)
    this.WeaponLabel = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/WeaponLabel", UILabel)
    this.DrawingLabel = UIUtils.FindChildComponent(this.RootObj, "DrawingButton/BuildLabel", UILabel)
    
    this.AllIcon = UIUtils.FindChildComponent(this.RootObj, "AllButton/AllButtonIcon", UISprite)
    this.BuildIcon = UIUtils.FindChildComponent(this.RootObj, "T_BuildButton/BuildButtonIcon", UISprite)
    this.EquipIcon = UIUtils.FindChildComponent(this.RootObj, "EquipmentButton/EquipmentButtonIcon", UISprite)
    this.WeaponIcon = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/WeaponButtonIcon", UISprite)
    this.DrawingIcon = UIUtils.FindChildComponent(this.RootObj, "DrawingButton/BuildButtonIcon", UISprite)

    this.AllSelected = UIUtils.FindChildComponent(this.RootObj, "AllButton/buttonhigh", UISprite)
    this.BuildSelected = UIUtils.FindChildComponent(this.RootObj, "T_BuildButton/buttonhigh", UISprite)
    this.EquipSelected = UIUtils.FindChildComponent(this.RootObj, "EquipmentButton/buttonhigh", UISprite)
    this.WeaponSelected = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/buttonhigh", UISprite)
    this.DrawingSelected = UIUtils.FindChildComponent(this.RootObj, "DrawingButton/buttonhigh", UISprite)


    this.AllHint = UIUtils.FindChildGo(this.RootObj, "AllButton/hint")
    this.BuildHint = UIUtils.FindChildGo(this.RootObj, "T_BuildButton/hint")
    this.EquipHint = UIUtils.FindChildGo(this.RootObj, "EquipmentButton/hint")
    this.WeaponHint = UIUtils.FindChildGo(this.RootObj, "WeaponButton/hint")
    this.DrawingHint = UIUtils.FindChildGo(this.RootObj, "DrawingButton/hint")

    this.DrawingButton = UIUtils.FindChildGo(this.RootObj, "DrawingButton")
    
--desc
    this.GeneralIconObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/blueprints_bg_Screen/BlueprintProp/GeneralBlueprint")
    this.Prop = UIUtils.FindChildComponent(this.GeneralIconObj, "Prop", UISprite)  --工作台下面的建造图片
    this.DrawingBg = UIUtils.FindChildComponent(this.GeneralIconObj, "LittleBlueFigureBG", UnityEngine.Transform)
    
    this.SixPiecesIconObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/blueprints_bg_Screen/BlueprintProp/SixBlueprint")
    this.SixPiecesPropIcon = UIUtils.FindChildComponent(this.SixPiecesIconObj, "Prop", UISprite)
    this.SixPiecesTable = {}
    for i = 1, 6 do
        table.insert(this.SixPiecesTable, i, UIUtils.FindChildComponent(this.SixPiecesIconObj, string.format("Drawing_%s", i), UISprite))
    end

    this.ItemNameLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/blueprints_bg_Screen/PropsnameLabel", UILabel)
    this.CaptionLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/CaptionBG/CaptionLabel", UILabel)  --工作台右侧的文字说明

    this.ConfirmBtnSprite = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn", UISprite)
    this.ConfirmBtnEvent = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn", UnityClassUtils.ButtonEvent)
    this.ConfirmBtnObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn")
	this.ButtonLight= UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/ButtonLight")
    this.ConfirmBtnCraftObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/BuildLabel")
    this.ConfirmBtnLearnObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn")
--point
    this.ConfirmBtnPointObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn/PointLearn")
    this.ConfirmBtnPointLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn/PointLearn/LearnNumberLabel", UILabel)
--drawing
    this.ConfirmBtnDrawingObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn/DrawingLearn")
    this.ConfirmBtnDrawingIcon = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn/DrawingLearn/LittleBlueFigureBG/Prop", UISprite)
    this.ConfirmBtnDrawingProgressLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/T_CraftBtn/learn/DrawingLearn/Progress", UILabel)
    
    this.ConfirmBtnCannotLearnObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/CannotLearn")
    this.ConfirmBtnCannotLearnLevelLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/CannotLearn/LevelLabel", UILabel)

    this.ItemMakingBar = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/blueprints_bg_Screen/MakeLoadingBg", UIProgressBar)
    this.MakingLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/blueprints_bg_Screen/MakingLabel", UILabel)

    this.FurnitureMaxLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/CaptionBG/MAXLabel", UILabel)
    this.FurnitureNumberLabel = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/CaptionBG/NumberLabel", UILabel)

--blueprint items    
    this.CellTemplate = UIUtils.FindChildGo(go, "Template/BlueprintCell") 
    this.cellPanel = UIUtils.FindChildComponent(this.RootObj, "BluePrintsPanel", UIPanel)
    this.CellGrid = UIUtils.FindChildComponent(this.RootObj, "BluePrintsPanel/Content", UIGrid)--cell Grid
    this.CellGridObj = UIUtils.FindChildGo(this.RootObj, "BluePrintsPanel/Content")--cell Grid
    this.CellScrollView = UIUtils.FindChildComponent(this.RootObj, "BluePrintsPanel", UIScrollView)
    this.CellScrollBar = UIUtils.FindChildComponent(this.RootObj, "BlueLineBG", UIScrollBar)
    --hin重要
    this.BlueCellIndex = 0
    --还是写死吧，原因，用update()里的print看一下就是了
    --前三帧很神奇
    -- this.PRIMAL_CELLPANEL_POS = this.cellPanel.transform.localPosition
    -- this.PRIMAL_CELLPANEL_OFFSET =  this.cellPanel.clipOffset
    -- this.PRIMAL_CELLGRID_POS = this.CellGrid.transform.localPosition
    -- print(tostring(this.PRIMAL_CELLPANEL_POS))
    -- print(tostring(this.PRIMAL_CELLPANEL_OFFSET))
    -- print(tostring(this.PRIMAL_CELLGRID_POS))--这个值是对的，其他两个都变了

    this.cellCount = 0
    this.maxLevel = 0

    this.currentSelectID = -1
    this.preSelectID = -1
    this.targetCellPanelPositionY = 0

    this.CellObj = {}
    this.CellBG = {}
    this.CellIcon = {}
    this.CellAboveIcon = {}
    this.CellName = {}
    this.CellLockSign = {}
    this.CellLevelLabel = {}
    this.CellDrawingLabel = {}
    this.CellHint = {}
    this.CellSelectOuter = {}
    this.CellTaskGuideOuter ={}
--material items
    this.materialCellTemplate = UIUtils.FindChildGo(go, "Template/MaterialCell")
    this.materialCellGrid = UIUtils.FindChildComponent(go, "LeftSyntheticTree/ConstructionPanel/SyntheticMaterialGrid", UIGrid)
    this.materialCellGridObj = UIUtils.FindChildGo(go, "LeftSyntheticTree/ConstructionPanel/SyntheticMaterialGrid")

    this.materialCellCount = 0

    this.materialCellObj = {}
    this.materialCellBG = {}
    this.materialCellIcon = {}
    this.materialNumberObj = {}
    this.materialNumberLabel = {}

--learn panel
    this.learnPanelObj = UIUtils.FindChildGo(go, "BluePrintLearnPanel")
    this.learnPanelMaskSpr = UIUtils.FindChildComponent(this.learnPanelObj, "Mask", UISprite)
    this.learnPanelTopLabel = UIUtils.FindChildComponent(this.learnPanelObj, "SuccessBG/TopBG/TopLabel", UILabel) 
    this.learnPanelNameLabel = UIUtils.FindChildComponent(this.learnPanelObj, "SuccessBG/BluePrintIcon/NameLabel", UILabel) 
    this.learnPanelLabel = UIUtils.FindChildComponent(this.learnPanelObj, "SuccessBG/BluePrintIcon/Label", UILabel) 
    this.learnPanelPropSpr = UIUtils.FindChildComponent(this.learnPanelObj, "SuccessBG/BluePrintIcon/Prop", UISprite) 
	this.learnPanelText=this.learnPanelObj.transform:Find("SuccessBG/OkButtonBG/OkLabel"):GetComponent(typeof(UILabel))

--还要+拖拽，需要很多麻烦的东西
--pieces items
    this.SixPiecesTemplate = UIUtils.FindChildGo(go, "Template/PropBG")
    this.SixPiecesDetailObj = UIUtils.FindChildGo(go, "DrawingSynthesisPanel")
    this.SixPiecesMaskSpr = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "Mask", UISprite)
    this.SixPiecesDetailTitleLabel = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "PuzzleBG/Tittle/Label", UILabel) 
    this.SixPiecesDetailProgressLabel = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "PuzzleBG/Motor/Button/Progress", UILabel) 
    this.SixPiecesDetailIcon = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "PuzzleBG/Motor/Building", UISprite) 
    this.SixPiecesDetailTable = {}
    for i = 1, 6 do
        table.insert(this.SixPiecesDetailTable, i, UIUtils.FindChildComponent(this.SixPiecesDetailObj, string.format("PuzzleBG/Motor/Drawing/Drawing_%s", i), UISprite))
    end
    this.SixPiecesDetailPanel = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "PuzzleBG/Bag/PocketBG/Player", UIPanel)
    this.SixPiecesDetailGrid = UIUtils.FindChildComponent(this.SixPiecesDetailObj, "PuzzleBG/Bag/PocketBG/Player/Table", UIGrid)
    this.SixPiecesDetailCellObj = {}
    this.SixPiecesDetailCellBG = {}
    this.SixPiecesDetailCellBPBG = {}
    this.SixPiecesDetailCellIcon = {}
    this.SixPiecesDetailCellNum = {}
    this.SixPiecesDetailCellSelectOuter = {}
    --这货是数据，在大蓝图里面点击就需要刷新
    this.SixPiecesDetailCellFull = {false, false, false, false, false, false} 
    this.detailCellCount = 0  
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, true}
    this.doubleClickTime = 0
    this.dragItemIcon = UIUtils.FindChildComponent(go, "DragPanel/DragItemIcon", UISprite)
end

function M.Initialize()
    if this.CellTemplate.activeSelf then
        this.CellTemplate:SetActive(false)
    end
    if this.materialCellTemplate.activeSelf then
        this.materialCellTemplate:SetActive(false)
    end
    if this.SixPiecesTemplate.activeSelf then
        this.SixPiecesTemplate:SetActive(false)
    end
    if this.SixPiecesDetailObj.activeSelf then
        this.SixPiecesDetailObj:SetActive(false)
    end
    if this.learnPanelObj.activeSelf then
        this.learnPanelObj:SetActive(false)
    end

    this.cellBaseNum = 15
    
    this.UnlockedColor = Color.New(1, 1, 1, 1)
    this.IconLockedColor = Color.New(1, 1, 1, 120 / 255)
    this.backgroundLockedColor = Color.New(1, 1, 1, 0)

    this.materialCellBaseNum = 8

    this.BluePrintData = UnityClassUtils.HeroMgr.Instance.BluePrintList
    this.BPBuildingList = UnityClassUtils.HeroMgr.Instance.BPBuildingList
    this.BPEquipList = UnityClassUtils.HeroMgr.Instance.BPEquipList
    this.BPWeaponList = UnityClassUtils.HeroMgr.Instance.BPWeaponList
    this.BPDrawingList = UnityClassUtils.HeroMgr.Instance.BPDrawingList

    this.cellPanelBaseCenterY = this.cellPanel.baseClipRegion.y
    this.cellPanelBaseSizeY = this.cellPanel.baseClipRegion.w

    this.currentCellDatas = this.BluePrintData
    this.isFirstClickDown = true
    this.isProductItem = false

    this.BPDrawingMap = UnityClassUtils.HeroMgr.Instance.BPDrawingMap
end

--msg.Body[1] BluePrintConfigID
--msg.Body[2] IsOpenDrawingPiecesPanel
function M.OnShow(msg)
    this.currentCellDatas = this.BluePrintData
    --this.RefreshBluePrintPanel()
    this.SkillPointLabel.text = UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint
    this.RefreshRightButtonHint()
    this.maxLevel = UnityClassUtils.HeroMgr.Instance:GetMaxHeroLevel()

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_CLOSE, this.OnBlueBackClick)--返回事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_RESET, this.OnBlueResetClick)--重置事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_EXECUTE, this.OnBlueleftBuildClick)--建造事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_ALL, this.OnBlueRightAllClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_RIGHTBUILD, this.OnBlueRightBuildClick)--右侧建造事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_WEAPOND, this.OnBlueRightWeapondClick)--右侧武器事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_EQUIP, this.OnBlueRightEquipClick)--右侧装备事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_DRAWINGBUILD, this.OnBlueRightDrawingClick)--右侧装备事件
    
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_CELL_CLICK, this.OnBlueCellClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_MATERIAL_CLICK, this.OnMaterialCellClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_CELL_POINTER_DOWN, this.OnBlueCellPointerDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_CELL_POINTER_UP, this.OnBlueCellPointerUp)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MATERIAL_CELL_POINTER_DOWN, this.OnMaterialCellPointerDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_OPERATION_CALLBACK, this.RefreshBluePrintPanel)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_PRINT_LEARNED_CLOSE, this.OnBluePrintLearnedClose)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_DETAIL_CLOSE, this.OnDetailCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_DETAIL_POINT_DOWN, this.OnDetailCellPointerDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_DETAIL_POINT_UP, this.OnDetailCellPointerUp)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_DETAIL_CRAFT, this.OnDetailCraftButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BLUE_DETAIL_REFRESH, this.OnRefreshDetailInfo)

    this.MakingLabel.gameObject:SetActive(false)
    this.ItemMakingBar.value = 0
    this.IsPanelClosed = false
    this.OnGoldUpdate()
    if this.currentSelectID ~= nil and this.currentSelectID > 0 and this.currentSelectID <= #this.CellSelectOuter then
        if this.CellSelectOuter[this.GetCorrespondingSelectID(this.currentSelectID)].activeSelf then
            this.CellSelectOuter[this.GetCorrespondingSelectID(this.currentSelectID)]:SetActive(false)
        end
    end
    this.openJumpTarget = nil
    this.IsOpenDrawingPiecesPanel = false
    this.openTabId = nil

    if msg.Body ~= nil then
        local tempConfigID = 0
        if type(msg.Body) == "number" then
            tempConfigID = msg.Body
            if tempConfigID <=4 then
                this.openTabId = tempConfigID
            end
        elseif type(msg.Body) == "table" then
            tempConfigID = msg.Body[1]
            if #msg.Body >= 2 and type(msg.Body[2]) == "boolean" then
                this.IsOpenDrawingPiecesPanel = msg.Body[2]
            end
        end
        if this.openTabId ==nil then
            local tempBlueprintConfig = UnityClassUtils.BlueprintConfig.GetConfig(tempConfigID)
            if nil == tempBlueprintConfig then
                UnityClassUtils.LogUtils.Debug("[BluePrintPanel] Error msg.Body[1] in OnShow : "..tempConfigID)
                return
            end
            this.openJumpTarget = tempBlueprintConfig.Id
        else
            --跳转页签
            if this.openTabId ==0 then
                this.OnBlueRightAllClick(true)
            elseif this.openTabId ==1 then
                this.OnBlueRightBuildClick()
            elseif this.openTabId ==2 then
                this.OnBlueRightEquipClick()
            elseif this.openTabId ==3 then
                this.OnBlueRightWeapondClick()
            elseif this.openTabId ==4 then
                this.OnBlueRightDrawingClick()
            end
        end
    else
        this.openJumpTarget = nil
    end
    if this.openTabId == nil then
        this.OInitBlueCellParam()
        --this.OInitBlueCellObj()
        this.OnBlueRightAllClick(true)
    end
   
end

function M.Start()
    --if this.BPDrawingList.Count == 0 then
        --this.DrawingButton:SetActive(false)
    --end
end

function M.Update()
    -- print("1111111111112222222222222222222")
    -- print("111"..tostring(this.cellPanel.transform.localPosition))
    -- print("222"..tostring(this.cellPanel.clipOffset))
    --optimize
    if nil ~= this.oCurrentBasePos then
        if this.BlueCellIndex > 0 and this.cellPanel.transform.localPosition.y <= this.oCurrentBasePos - 1 then
            this.OMoveBlueCellInfo(false)
        elseif nil ~= this.currentCellDatas and this.BlueCellIndex + this.BASE_CELL_COL < (this.currentCellDatas.Count - 1) / this.BASE_CELL_ROW
            and this.cellPanel.transform.localPosition.y >= this.oCurrentBasePos + this.BASS_BLUEPRINT_CELL_HEIGHT + 1 then
            this.OMoveBlueCellInfo(true)
        end
    end
    this.ORefreshBlueScrollBarValue()
    -- 咱也忘记，为什么要这么写了，因为前三帧位置有问题？？？
    --resetParentPosition
    -- if -- this.isChangeTab and false
    --     and this.cellPanel.transform.localPosition.y ~= this.targetCellPanelPositionY then
    --     local tempVector = this.cellPanel.transform.localPosition
    --     this.cellPanel.transform.localPosition = Vector3.New(tempVector.x, this.targetCellPanelPositionY, tempVector.z)
    --     tempVector = this.cellPanel.clipOffset
    --     this.cellPanel.clipOffset = Vector2.New(tempVector.x, -this.targetCellPanelPositionY)
    -- end
    
    --end
--拖拽
    if this.SixPiecesDetailObj.activeSelf then
        if nil ~= this.featureDetailCellID and this.featureDetailCellID <= #this.currentDetailBagData then
            if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
                this.doubleClickTime = this.doubleClickTime + Time.deltaTime
            else
                if this.isClickShowTips then
                    this.isClickShowTips = false
                    if this.IsBagCell 
                        and nil ~= this.currentDetailBagData 
                        and #this.currentDetailBagData > 0 
                        and nil ~= this.currentDetailSelectCell 
                        and this.currentDetailCellID ~= nil
                        and #this.SixPiecesDetailCellIcon >= this.currentDetailCellID
                        and this.currentDetailBagData[this.currentCellID] ~= nil then
                        PanelManager.CheckShow(PanelId.TIPS, {this.currentDetailBagData[this.currentCellID][1] ,
                            this.currentDetailSelectCell.parent.position, this.SixPiecesDetailCellIcon[this.currentCellID].width, this.SixPiecesDetailCellIcon[this.currentCellID].height})
                    end
                end
            end

            if this.commonJudgeTable[1] and (this.isPointerOnPanel or this.featureDetailCellID ~= nil or this.featureDetailCellID ~= -1) then
                if not this.commonJudgeTable[2] then
                    if this.featureDetailSelectCell == nil or this.featureDetailCellID == nil then
                        this.commonJudgeTable[2] = true
                        this.commonJudgeTable[3] = false
                    else
                        if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
                            this.commonJudgeTable[2], this.commonJudgeTable[3] = UIItemOperationUtils.JudgeDragOrMove(this.featureDetailSelectCell, this.finger)
                        end
                        if not this.IsBagCell then
                            
                        else
                            if this.commonJudgeTable[3] then
                                UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
                                if this.featureDetailSelectCell ~= this.currentDetailSelectCell then
                                    this.FeatureReplaceCurrentCell()
                                end
                                UnityClassUtils.SetSprite(this.dragItemIcon, this.currentDetailBagData[this.currentDetailCellID][1])
                            end
                        end
                    end
                end
                if this.commonJudgeTable[2] then
                    -- if this.cellSpringPanel.enabled then
                    --     this.cellSpringPanel.enabled = false
                    -- end
                    --move 
                    if not this.commonJudgeTable[3] then
                        if this.isPointerOnPanel and #this.SixPiecesDetailCellObj > this.BASE_PLAYER_DISP_CELL_NUM then
                            UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.SixPiecesDetailPanel, this.finger)
                            --this.cellScrollView:UpdateScrollbars(true)
                        end
                    else --drag
                        if nil ~= this.currentDetailSelectCell then
                            if this.IsBagCell then
                                UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.SixPiecesDetailCellIcon[this.currentDetailSelectCell], this.SixPiecesDetailCellNum[this.currentDetailSelectCell], nil)
                            end
                        end
                    end
                end
            end
        end
    end
end

function M.OnClose()
    this.UnReigsterEvents()
end

function M.OnDestroy()

end

function M.UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_CLOSE, this.OnBlueBackClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_RESET, this.OnBlueResetClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_EXECUTE, this.OnBlueleftBuildClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_ALL, this.OnBlueRightAllClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_RIGHTBUILD, this.OnBlueRightBuildClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_WEAPOND, this.OnBlueRightWeapondClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_DRAWINGBUILD, this.OnBlueRightDrawingClick)
    
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_EQUIP, this.OnBlueRightEquipClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_CELL_CLICK, this.OnBlueCellClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_CELL_POINTER_DOWN, this.OnBlueCellPointerDown)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_CELL_POINTER_UP, this.OnBlueCellPointerUp)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_MATERIAL_CELL_POINTER_DOWN, this.OnMaterialCellPointerDown)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_PRINT_LEARNED_CLOSE, this.OnBluePrintLearnedClose)

    MessageManager.RemoveMessageListener(EventConstants.BC_MESSAGE_BLUE_OPERATION_CALLBACK, this.RefreshBluePrintPanel)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_DETAIL_CLOSE, this.OnDetailCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_DETAIL_POINT_DOWN, this.OnDetailCellPointerDown)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_DETAIL_POINT_UP, this.OnDetailCellPointerUp)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BLUE_DETAIL_CRAFT, this.OnDetailCraftButtonClick)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_BLUE_DETAIL_REFRESH, this.OnRefreshDetailInfo)
end

function M.OnBluePrintLearnedClose()
    if this.learnPanelObj.activeSelf then
        this.learnPanelObj:SetActive(false)
		--这里播放动画
		if this.CanCraftItem then
			this.ButtonLight:SetActive(true)
		end
    end
end

  --返回事件 隐藏当前页面
function M.OnBlueBackClick()
    --this.CancelConstantCoroutine(false)
    this.IsPanelClosed = true
    PanelManager.Close(PanelId.BLUEPRINT,nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

function M.OnBlueResetClick()
    PanelManager.CheckShow(PanelId.RESET_POINT)
end

function M.OnBlueleftBuildClick()
    if this.currentSelectID == nil or this.currentSelectID <= 0 then
        return
    end
    local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID)

    if this.currentCellDatas[this.GetCurrentCellID() - 1].m_IsUnocaked then
        --建造
        local isMaterialEnough = true
        local isGetNewCell = false
        local lackMaterialName = ""
        for i = 1, #tempBluePrintData.Raw do
            local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.Raw[i])
            local haveCount = 0
            local tempItemInfo = UnityClassUtils.PlayerItemMgr.Instance:GetItem(tempItemData.Id)
            if tempItemInfo ~= nil then
                haveCount = tempItemInfo.m_ItemTotalCount
            end
            local needCount = tempBluePrintData.Num[i]
            if haveCount < needCount then
                isMaterialEnough = false
                lackMaterialName = UnityClassUtils.LanguageString.GetLang(tempItemData.Name)
            else
                --防止材料分放在多个格子里
                local tempDeltaNum = haveCount - needCount
                if math.ceil(haveCount / tempItemData.StackNum) - math.ceil(tempDeltaNum / tempItemData.StackNum) > 0 then
                    isGetNewCell = true
                end
            end
        end
        if isMaterialEnough and not this.isProductItem then
            --加个负重判断的喽
            --因为装备栏为空的话可以直接穿装备，所以可以不需要管负重
            local tempProductData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)
            local hero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)

            if nil == tempProductData then 
                if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                    UnityClassUtils.LogUtils.Debug("[BluePrintPanel] error tempBluePrintData.ProductId : "..tempBluePrintData.ProductId)
                    UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1701, "")
                end
                return 
            end

            local needCheck = false
            if (tempProductData.Categry ~= ItemCategryConstants.ItemCategry_2) then
                needCheck = true
            else
                local equipPos = tempProductData.Type
                if (equipPos >= 1 and equipPos <= 5) then
                    needCheck = (hero["equipSlot"..equipPos] > 0)
                elseif (equipPos == 6) then --武器 主副武器都不空才检测
                    needCheck = (hero["equipSlot6"] > 0 and hero["equipSlot7"] > 0)
                end

            end
            --jinpeng:来不及了，蓝图的负重相关验证走服务器
            -- if needCheck then
                
            --     local canMake = UnityClassUtils.PlayerItemMgr.Instance:CheckWeight(tempBluePrintData.ProductId..","..tempBluePrintData.ProductNum)
            --     if (not canMake) then
            --         UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_inventory_full")
            --         UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
            --         return
            --     end
            -- end
            local canMake = true
            if isGetNewCell then
                canMake = true
            elseif needCheck then
                canMake = UnityClassUtils.PlayerItemMgr.Instance:CheckWeight(tempBluePrintData.ProductId..","..tempBluePrintData.ProductNum)
            end
            if not canMake then
                if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                    local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000171")
                    UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
                end
                return
            end

            this.isProductItem = true
            if this.StartBuildingCoroutine ~= nil then
                CoroutineMgr.CancelCoroutine(this.StartBuildingCoroutine)
            end
            --this.StartBuildItem({this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID, tempBluePrintData.Time})
            CoroutineMgr.StartCoroutine(this.StartBuildItem, {this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID, tempBluePrintData.Time})
        elseif not isMaterialEnough then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000376", lackMaterialName)
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
            end
        elseif this.isProductItem then
            --策划说不要反馈
            --UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg("You are Producting Other Item")
        end
    else
        --解锁
        if tempBluePrintData.LearnType == 1 then
            if UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint < tempBluePrintData.Points then
                UnityClassUtils.LogUtils.Debug("[BluePrintPanel] lack of blurPrintPoint")
                return
                else if this.maxLevel < tempBluePrintData.UnlockNum then
                    UnityClassUtils.LogUtils.Debug("[BluePrintPanel] level is lower then target Num")
                    return
                end
            end
        elseif tempBluePrintData.LearnType == 2 then
            local drawingInfo = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ';')
            drawingInfo = UnityClassUtils.StrSplit(drawingInfo[1], ',')
            local tempBool = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tonumber(drawingInfo[1]), tonumber(drawingInfo[2]))
            --在c#里面写个方法吧。以备以后复用
            if not tempBool then
                local tempDrawingConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(drawingInfo[1]))
                if UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil and nil ~= tempDrawingConfig then
                    local tempDrawingName = UnityClassUtils.LanguageString.GetLang(tempDrawingConfig.Name)
                    local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1001134", tempDrawingName)
                    UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
                end
                UnityClassUtils.LogUtils.Debug("[BluePrintPanel] lack of blurPrint Drawing with info : "..tempBluePrintData.DrawingId)
                return
            end
        elseif tempBluePrintData.LearnType == 3 then
            this.InitSixPiecesDetailPanel()
            return
        end
        UnityClassUtils.HeroMgr.Instance:SendBluePrintMessage(this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID, 1)
        this.ShowBluePrintLearnedPanel()
    end
end

function M.ShowBluePrintLearnedPanel()
    if false == this.learnPanelObj.activeSelf then
        this.learnPanelObj:SetActive(true)
    end
    local itemId = this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID
    local itemBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(itemId)
    local itemData = UnityClassUtils.ItemConfig.GetConfig(itemBluePrintData.ProductId)

    local name = UnityClassUtils.LanguageString.GetLang(itemData.Name)
    this.learnPanelNameLabel.text = name
    UnityClassUtils.SetSprite(this.learnPanelPropSpr, itemBluePrintData.ProductId)
    this.learnPanelLabel.text = UnityClassUtils.LanguageString.GetLang("1001578", name)
    this.learnPanelTopLabel.text = UnityClassUtils.LanguageString.GetLang("1001577")
	this.RefreshDescInfo()
	if this.CanCraftItem then
		this.learnPanelText.text=UnityClassUtils.LanguageString.GetLang("1001789")
	else
		this.learnPanelText.text=UnityClassUtils.LanguageString.GetLang("1000161")
	end
end

function M.StartBuildItem(params)
    CoroutineMgr.CancelCoroutine(this.CompleteBuildItem)
    this.MakingLabel.text = UnityClassUtils.LanguageString.GetLang("1000165")
    this.MakingLabel.gameObject:SetActive(true)
    this.ItemMakingBar.value = 0
    local tempStepTime = 1 / params[2]
    while this.ItemMakingBar.value < 0.99 do
        this.ItemMakingBar.value = this.ItemMakingBar.value + Time.deltaTime * tempStepTime
        UnityClassUtils.yield(null)
    end
    UnityClassUtils.HeroMgr.Instance:SendBluePrintMessage(params[1], 2)
    this.MakingLabel.text = UnityClassUtils.LanguageString.GetLang("1000192")
    UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_craft_success")
    this.StartBuildingCoroutine = CoroutineMgr.StartCoroutine(this.CompleteBuildItem)
    this.isProductItem = false
end

function M.CompleteBuildItem()
    local tempDeltaTime = 0
    while tempDeltaTime <= 1 do
        tempDeltaTime = tempDeltaTime + Time.deltaTime
        UnityClassUtils.yield(null)
    end
    if not this.IsPanelClosed then
        this.MakingLabel.gameObject:SetActive(false)
    end
    this.ItemMakingBar.value = 0
end

local function SetToggleLabelColor(toggleID)
    this.AllLabel.color = UnityClassUtils.ColorGray
    this.BuildLabel.color =  UnityClassUtils.ColorGray
    this.EquipLabel.color =  UnityClassUtils.ColorGray
    this.WeaponLabel.color =  UnityClassUtils.ColorGray
    this.DrawingLabel.color = UnityClassUtils.ColorGray

    this.AllIcon.spriteName = "Blueprints_Icon_All02"
    this.BuildIcon.spriteName = "Blueprints_Icon_Build02"
    this.EquipIcon.spriteName = "Blueprints_Icon_Equip02"
    this.WeaponIcon.spriteName = "Blueprints_Icon_Weapon02"
    this.DrawingIcon.spriteName = "Blueprints_Icon_Drawing02"

    this.AllSelected.color = UnityClassUtils.ColorTransparency
    this.BuildSelected.color = UnityClassUtils.ColorTransparency
    this.EquipSelected.color = UnityClassUtils.ColorTransparency
    this.WeaponSelected.color = UnityClassUtils.ColorTransparency
    this.DrawingSelected.color = UnityClassUtils.ColorTransparency

    if toggleID == 0 then
        this.AllIcon.spriteName = "Blueprints_Icon_All01"
        this.AllLabel.color = UnityClassUtils.ColorWhite
        this.AllSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 1 then 
        this.BuildIcon.spriteName = "Blueprints_Icon_Build01"
        this.BuildLabel.color =  UnityClassUtils.ColorWhite
        this.BuildSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 2 then 
        this.EquipIcon.spriteName = "Blueprints_Icon_Equip01"
        this.EquipLabel.color =  UnityClassUtils.ColorWhite
        this.EquipSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 3 then 
        this.WeaponIcon.spriteName = "Blueprints_Icon_Weapon01"
        this.WeaponLabel.color =  UnityClassUtils.ColorWhite
        this.WeaponSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 4  then
        this.DrawingIcon.spriteName = "Blueprints_Icon_Drawing01"
        this.DrawingLabel.color =  UnityClassUtils.ColorWhite
        this.DrawingSelected.color = UnityClassUtils.ColorWhite
    end
end

function M.OnBlueRightAllClick(isOnShow)
    --this.CancelConstantCoroutine(isOnShow)
    this.OInitBlueCellParam()
    
    -- this.isChangeTab = true
    SetToggleLabelColor(0)

    this.currentCellDatas = this.BluePrintData
    if nil ~= this.openJumpTarget then
        for i = 1, this.currentCellDatas.Count do 
            if this.currentCellDatas[i - 1].m_ItemID == this.openJumpTarget then
                this.BlueCellIndex = math.floor((i - 1) / this.BASE_CELL_ROW) - 1
                if this.BlueCellIndex < 0 then
                    this.BlueCellIndex = 0
                elseif this.BlueCellIndex > math.floor((this.currentCellDatas.Count - 1) / this.BASE_CELL_ROW) - 4 then
                    this.BlueCellIndex = math.floor((this.currentCellDatas.Count - 1) / this.BASE_CELL_ROW) - 4
                end
                this.openJumpTarget = i
                break
            end
        end
    end
    --this.ResetBlueCellObj()
    this.OInitBlueCellObj()
    this.CellScrollView:DisableSpring()
    if nil == this.openJumpTarget then
        this.SelectFirstCell()
    else
        this.OSelectTargetCell(this.openJumpTarget)
        this.openJumpTarget = nil
        if this.IsOpenDrawingPiecesPanel then
            local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
            if not tempCellData.m_IsUnocaked then
                this.IsOpenDrawingPiecesPanel = false
                this.InitSixPiecesDetailPanel()
            end
        end
    end
end

function M.OnBlueRightBuildClick()
    --this.CancelConstantCoroutine()

    -- this.isChangeTab = true
    SetToggleLabelColor(1)

    this.currentCellDatas = this.BPBuildingList
    --this.ResetBlueCellObj()
    this.OInitBlueCellParam()
    this.OInitBlueCellObj()
    this.CellScrollView:DisableSpring()
    this.SelectFirstCell()
end

function M.OnBlueRightEquipClick()
    --this.CancelConstantCoroutine()

    -- this.isChangeTab = true
    SetToggleLabelColor(2)

    this.currentCellDatas = this.BPEquipList
    --this.ResetBlueCellObj()
    this.OInitBlueCellParam()
    this.OInitBlueCellObj()
    this.CellScrollView:DisableSpring()
    this.SelectFirstCell()
end

function M.OnBlueRightWeapondClick()
    --this.CancelConstantCoroutine()

    -- this.isChangeTab = true
    SetToggleLabelColor(3)

    this.currentCellDatas = this.BPWeaponList
    --this.ResetBlueCellObj()
    this.OInitBlueCellParam()
    this.OInitBlueCellObj()
    this.CellScrollView:DisableSpring()
    this.SelectFirstCell()
end
function M.OnBlueRightDrawingClick()
    --this.CancelConstantCoroutine()
    -- print("OnBlueRightDrawingClick")
    -- this.isChangeTab = true
    SetToggleLabelColor(4)

    this.currentCellDatas = this.BPDrawingList
    
    -- print(this.currentCellDatas.Count)
    --this.ResetBlueCellObj()
    this.OInitBlueCellParam()
    this.OInitBlueCellObj()
    this.CellScrollView:DisableSpring()
    this.SelectFirstCell()
end
-- function M.CancelConstantCoroutine(isOnShow)
--     if this.ConstantLoad ~= nil then
--         CoroutineMgr.CancelCoroutine(this.ConstantLoad)
--     end
--     if not isOnShow then
--         this.openJumpTarget = nil
--     end
-- end

function M.SelectFirstCell()
    if this.currentCellDatas ==nil then
        return 
    end
    if this.currentCellDatas.Count==0 then
        return 
    end
    for i = 1, #this.CellSelectOuter do
        if this.CellSelectOuter[i].activeSelf then
            this.CellSelectOuter[i]:SetActive(false)
        end
    end
    this.preSelectID = -1
    this.currentSelectID = 1
    this.targetCellPanelPositionY = -66
    this.RefreshDescInfo()
end

function M.SelectTargetCell(targetCellID)
    if this.currentSelectID <= 0 then
        this.preSelectID = -1
    else
        this.preSelectID = this.currentSelectID
    end
    this.currentSelectID = targetCellID
    --又是强行改个Position
    local tempTargetPositionY = -this.CellObj[this.GetCorrespondingSelectID(this.currentSelectID)].transform.localPosition.y - this.BASS_BLUEPRINT_CELL_HEIGHT / 2
    if tempTargetPositionY < -75 then
        tempTargetPositionY = -75
    end
    --行号写死先，偷个懒
    --别问咱74怎么来的。因为一个面板放下的不是整数个Cell(有半行的这种)
    local tempMaxPositionY = -this.CellObj[this.cellCount].transform.localPosition.y - (4 - 1) * this.BASS_BLUEPRINT_CELL_HEIGHT + 74
    if tempTargetPositionY > tempMaxPositionY then
        this.targetCellPanelPositionY = tempMaxPositionY
    else
        this.targetCellPanelPositionY = tempTargetPositionY
    end
    -- this.isChangeTab = true
    if this.cellPanel.transform.localPosition.y ~= this.targetCellPanelPositionY then
        local tempVector = this.cellPanel.transform.localPosition
        this.cellPanel.transform.localPosition = Vector3.New(tempVector.x, this.targetCellPanelPositionY, tempVector.z)
        tempVector = this.cellPanel.clipOffset
        this.cellPanel.clipOffset = Vector2.New(tempVector.x, -this.targetCellPanelPositionY)
    end
    this.RefreshDescInfo()
end

--optimize
function M.OInitBlueCellParam()
    this.BlueCellIndex = 0
    this.cellPanel.transform.localPosition = this.PRIMAL_CELLPANEL_POS
    this.cellPanel.clipOffset = this.PRIMAL_CELLPANEL_OFFSET
    this.CellGrid.transform.localPosition = this.PRIMAL_CELLGRID_POS
    this.oCurrentBasePos = this.PRIMAL_CELLPANEL_POS.y
    this.CellScrollView.isLoopScrollView = true
    this.CellScrollView.loopScrollViewOff = Vector3.New(0, 0, 0)
end

function M.OInitBlueCellObj()
    if #this.CellObj < this.BASE_CELL_ROW * this.BASE_CELL_COL then
        this.OCreateBlueCellObj()
    end
    this.ORefreshBlueCellInfo()
    this.CellGrid:Reposition()
    this.OInitBlueScrollBar()
end

function M.OInitBlueScrollBar()
    if nil == this.currentCellDatas then
        if this.CellScrollBar.gameObject.activeSelf then
            this.CellScrollBar.gameObject:SetActive(false)
        end
    else
        if not this.CellScrollBar.gameObject.activeSelf then
            this.CellScrollBar.gameObject:SetActive(true)
        end
        local tempSBHeight = (math.ceil((this.currentCellDatas.Count - 1) / this.BASE_CELL_COL) * this.BASS_BLUEPRINT_CELL_HEIGHT)
        if tempSBHeight - this.cellPanel:GetViewSize().y <= 0 then
            if this.CellScrollBar.gameObject.activeSelf then
                this.CellScrollBar.gameObject:SetActive(false)
            end
            return
        end
        this.CellScrollBar.barSize = this.cellPanel:GetViewSize().y / tempSBHeight
        this.ORefreshBlueScrollBarValue()
    end
end

function M.ORefreshBlueScrollBarValue()
    if nil == this.currentCellDatas or nil == this.BlueCellIndex or nil == this.CellScrollBar or not this.CellScrollBar.gameObject.activeSelf then
        return
    end
    local tempSBHeight = (math.ceil((this.currentCellDatas.Count - 1) / this.BASE_CELL_COL) * this.BASS_BLUEPRINT_CELL_HEIGHT)
    local tempSBPos = this.BlueCellIndex * this.BASS_BLUEPRINT_CELL_HEIGHT + this.cellPanel.transform.localPosition.y - this.oCurrentBasePos
    this.CellScrollBar.value = tempSBPos / (tempSBHeight - this.cellPanel:GetViewSize().y)
end

function M.OCreateBlueCellObj()
    if #this.CellObj < this.BASE_CELL_ROW * this.BASE_CELL_COL then
        for i = #this.CellObj + 1, this.BASE_CELL_ROW * this.BASE_CELL_COL do
            local obj = NGUITools.AddChild(this.CellGridObj, this.CellTemplate)
            obj:SetActive(true)
            table.insert(this.CellObj, i, obj)
            table.insert(this.CellBG, i, UIUtils.FindChildComponent(obj, "BlueprintCellBG", UISprite))
            table.insert(this.CellName, i, UIUtils.FindChildComponent(obj, "NameLabel", UILabel))
            table.insert(this.CellIcon, i, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
            table.insert(this.CellAboveIcon, i, UIUtils.FindChildComponent(obj, "PropIcon/AboveIcon", UISprite))
            table.insert(this.CellLockSign, i, UIUtils.FindChildGo(obj, "lock"))
            table.insert(this.CellLevelLabel, i, UIUtils.FindChildComponent(obj, "lock/LevelLabel", UILabel))
            table.insert(this.CellDrawingLabel, i, UIUtils.FindChildComponent(obj, "lock/DrawinglLabel", UILabel))
            table.insert(this.CellHint, i, UIUtils.FindChildGo(obj, "lock/hint"))
            table.insert(this.CellSelectOuter, i, UIUtils.FindChildGo(obj, "SelectBox"))
            table.insert(this.CellTaskGuideOuter, i, UIUtils.FindChildGo(obj, "Prb_Effect_Prompt02"))
        end
    end
end

function M.ORefreshBlueCellInfo()
    for i = 1, #this.CellObj do
        local tempTargetPos = i + this.BlueCellIndex * this.BASE_CELL_ROW - math.floor((i + this.BlueCellIndex * this.BASE_CELL_ROW - 1) / (this.BASE_CELL_ROW * this.BASE_CELL_COL)) * (this.BASE_CELL_ROW * this.BASE_CELL_COL)
        this.ORefreshBlueSingleCellInfo(tempTargetPos, i - 1 + this.BlueCellIndex * this.BASE_CELL_ROW)
        this.CellObj[tempTargetPos].transform:SetSiblingIndex(i - 1)
    end
end


--true == moveNext, false == movePrevious
function M.OMoveBlueCellInfo(moveDictionary)
    --index == 行/列 pos == 具体位置(的前一位)
    --需要一个参数，来表示第几行。这里用的是最上面的行数/列
    --这个值从0开始算吧~
    --this.BlueCellIndex = 0
    --需要另一个参数来表示要改变的，prefabs嘛？不需要吧
    if nil == moveDictionary then
        return 
    end
    --this.BASE_CELL_COL == 5 == math.ceil(grid.height / cell.hight) + 1
    --this.BASE_CELL_ROW == 5 == 一行5个
    --准备数据
    local tempTargetIndex = this.BlueCellIndex + this.BASE_CELL_COL
    local tempRemoveDataIndex = this.BlueCellIndex
    if not moveDictionary then
        tempTargetIndex = this.BlueCellIndex - 1
        tempRemoveDataIndex = (this.BlueCellIndex + this.BASE_CELL_COL - 1)
    end
    local tempModifyDataPos = tempTargetIndex * this.BASE_CELL_ROW
    local tempModifyObjPos = (tempRemoveDataIndex - math.floor(tempRemoveDataIndex / this.BASE_CELL_COL) * this.BASE_CELL_COL) * this.BASE_CELL_ROW
    --修改Cell
    for i = 1, this.BASE_CELL_ROW do
        --data越界的判断丢到方法里面去了
        this.ORefreshBlueSingleCellInfo(tempModifyObjPos + i, tempModifyDataPos + i - 1)
        if moveDictionary then
            this.CellObj[tempModifyObjPos + i].transform:SetSiblingIndex(#this.CellObj)
        elseif not moveDictionary then
            this.CellObj[tempModifyObjPos + i].transform:SetSiblingIndex(i - 1)
        end
    end
    --修改数据
    local tempLocalPos = this.cellPanel.transform.localPosition
    if moveDictionary then
        this.BlueCellIndex = this.BlueCellIndex + 1
        this.cellPanel.transform.localPosition = Vector3.New(tempLocalPos.x, tempLocalPos.y - this.BASS_BLUEPRINT_CELL_HEIGHT, tempLocalPos.z)
        this.cellPanel.clipOffset = Vector2.New(this.cellPanel.clipOffset.x, this.cellPanel.clipOffset.y + this.BASS_BLUEPRINT_CELL_HEIGHT)
        this.CellScrollView.loopScrollViewOff.y = this.CellScrollView.loopScrollViewOff.y + this.BASS_BLUEPRINT_CELL_HEIGHT
    elseif not moveDictionary then
        this.BlueCellIndex = this.BlueCellIndex - 1
        this.cellPanel.transform.localPosition = Vector3.New(tempLocalPos.x, tempLocalPos.y + this.BASS_BLUEPRINT_CELL_HEIGHT, tempLocalPos.z)
        this.cellPanel.clipOffset = Vector2.New(this.cellPanel.clipOffset.x, this.cellPanel.clipOffset.y - this.BASS_BLUEPRINT_CELL_HEIGHT)
        this.CellScrollView.loopScrollViewOff.y = this.CellScrollView.loopScrollViewOff.y - this.BASS_BLUEPRINT_CELL_HEIGHT
    end
    this.CellGrid:Reposition()
    local tempCellSpring =  this.cellPanel.gameObject:GetComponent(typeof(SpringPanel))
    if nil ~= tempCellSpring then
        tempCellSpring.enabled = false
    end
end

function M.ORefreshBlueSingleCellInfo(cellPos, dataPos)
    -- print("################")
    -- print(cellPos)
    -- print(dataPos)
    if dataPos >= this.currentCellDatas.Count then
        if this.CellObj[cellPos].activeSelf then
            this.CellObj[cellPos]:SetActive(false)
        end
        return
    end
    if not this.CellObj[cellPos].activeSelf then
        this.CellObj[cellPos]:SetActive(true)
    end
    local tempCellData = this.currentCellDatas[dataPos]
    local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
    local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)

    this.CellObj[cellPos].name = string.format("T_BluePrintList_%d", dataPos + 1)
    UnityClassUtils.SetSprite(this.CellIcon[cellPos], tempBluePrintData.ProductId)
    this.CellName[cellPos].text = UnityClassUtils.LanguageString.GetLang(tempItemData.Name)
    this.CellLockSign[cellPos]:SetActive(not tempCellData.m_IsUnocaked)
    local show =GuideController:IsTaskRelatedItem(1,tempBluePrintData.ProductId)
    this.CellTaskGuideOuter[cellPos]:SetActive(show)
    if(show) then
        local effect = this.CellTaskGuideOuter[cellPos]:GetComponent(typeof(UnityEngine.ParticleSystem))
        if(effect~=nil) then
            effect:Stop()
            effect:Play()
        end
    end
    if not tempCellData.m_IsUnocaked then
        this.CellIcon[cellPos].color = this.IconLockedColor
        this.CellBG[cellPos].color = this.backgroundLockedColor
        this.CellName[cellPos].color = this.IconLockedColor
        --if tempBluePrintData.UnlockType ~= 0 then
            this.CellLevelLabel[cellPos].text = "Lv."..tempBluePrintData.UnlockNum
            if tempBluePrintData.UnlockNum > this.maxLevel then
                this.CellLevelLabel[cellPos].color = UnityClassUtils.ColorRed
            else
                this.CellLevelLabel[cellPos].color = UnityClassUtils.ColorWhite
            end
        --else
            --this.CellLevelLabel[cellPos].text = ""
        --end
        if tempBluePrintData.LearnType == 1 then
            this.CellHint[cellPos]:SetActive(UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint >= tempBluePrintData.Points 
                and this.maxLevel >= tempBluePrintData.UnlockNum and tempBluePrintData.UnlockType ~= 0)
            if this.CellDrawingLabel[cellPos].gameObject.activeSelf then
                this.CellDrawingLabel[cellPos].gameObject:SetActive(false)
            end
        elseif tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3 then
            local drawingInfo = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ';')
            this.CellLevelLabel[cellPos].text = ""
            if not this.CellDrawingLabel[cellPos].gameObject.activeSelf then
                this.CellDrawingLabel[cellPos].gameObject:SetActive(true)
            end
            if tempBluePrintData.LearnType == 2 then
                drawingInfo = UnityClassUtils.StrSplit(drawingInfo[1], ',')
                local tempDrawingEnough = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tonumber(drawingInfo[1]), tonumber(drawingInfo[2]))
                local tempLocalizationID = tempDrawingEnough and "1001137" or "1001136"
                this.CellDrawingLabel[cellPos].color = tempDrawingEnough and UnityClassUtils.ColorGreen_BluePrintPanel or UnityClassUtils.ColorRed
                this.CellDrawingLabel[cellPos].text = UnityClassUtils.LanguageString.GetLang(tempLocalizationID)
                this.CellHint[cellPos]:SetActive(tempDrawingEnough)
            elseif tempBluePrintData.LearnType == 3 then
                --策划新加的需求喽，所以不考虑效率和代码优美程度喽，不然咱要疯掉的
                --顺便，少考虑一些表错误的判断(偷懒没办法)
                --变量名有一些也是抄下面的，就这样了，不要在意细节
                local tempDrawingHaveNum = 0
                local tempDrawingInNum = 0
                if this.BPDrawingMap:ContainsKey(tempBluePrintData.Id) then
                    local tempDetailHaveData = this.BPDrawingMap:get_Item(tempCellData.m_ItemID)
                    for i = 1, #drawingInfo do
                        local tempIsIn = false
                        local tempDrawingInfo = UnityClassUtils.StrSplit(drawingInfo[i], ',')
                        if nil ~= tempDetailHaveData then
                            for j = 1, tempDetailHaveData.Count do
                                if tempDetailHaveData[j - 1].itemId == tonumber(tempDrawingInfo[1])
                                    and tempDetailHaveData[j - 1].itemCount >= tonumber(tempDrawingInfo[2]) then
                                    tempDrawingInNum = tempDrawingInNum + 1
                                    tempIsIn = true
                                end
                            end
                        end
                        if not tempIsIn then
                            if UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tonumber(tempDrawingInfo[1]), 1) then
                                tempDrawingHaveNum = tempDrawingHaveNum + 1
                            end
                        end
                    end
                end
                this.CellDrawingLabel[cellPos].color = UnityClassUtils.ColorWhite
                --1.先判断是否塞♂满了
                --2.没满，就看看有没有能sei的
                --3.没有能sei的，就看看已经塞♀进了几个了
                --4.全没有，活该BE
                if tempDrawingInNum == #drawingInfo then
                    --TE
                    this.CellDrawingLabel[cellPos].text = "[5BF06EFF]"..#drawingInfo.."[-]/[5BF06EFF]"..#drawingInfo.."[-]"
                    this.CellHint[cellPos]:SetActive(true)
                elseif tempDrawingHaveNum > 0 then
                    --GE
                    this.CellDrawingLabel[cellPos].color = UnityClassUtils.ColorGreen_BluePrintPanel
                    this.CellDrawingLabel[cellPos].text = UnityClassUtils.LanguageString.GetLang("1001507")
                    this.CellHint[cellPos]:SetActive(true)
                elseif tempDrawingInNum > 0 then
                    --BE_1
                    this.CellDrawingLabel[cellPos].text = "[DD5252FF]"..tempDrawingInNum.."[-]/"..#drawingInfo
                    this.CellHint[cellPos]:SetActive(false)
                else
                    --BE_2
                    this.CellDrawingLabel[cellPos].color = UnityClassUtils.ColorRed
                    this.CellDrawingLabel[cellPos].text = UnityClassUtils.LanguageString.GetLang("1001506")
                    this.CellHint[cellPos]:SetActive(false)
                end
                --5BF06EFF ForgiveColor
                --"[DD5252FF]"..finialDrawingNum.."[-]/" Red
            end
        end
    else
        this.CellBG[cellPos].color = this.UnlockedColor
        this.CellIcon[cellPos].color = this.UnlockedColor
        this.CellName[cellPos].color = this.UnlockedColor
    end
    if this.currentSelectID ~= dataPos + 1 then
        this.CellSelectOuter[cellPos]:SetActive(false)
    else
        this.CellSelectOuter[cellPos]:SetActive(true)
    end

    if tempBluePrintData.LearnType == 1 then
        if this.CellAboveIcon[cellPos].gameObject.activeSelf then
            this.CellAboveIcon[cellPos].gameObject:SetActive(false)
        end
    elseif tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3 then
        if not this.CellAboveIcon[cellPos].gameObject.activeSelf then
            this.CellAboveIcon[cellPos].gameObject:SetActive(true)
        end
        this.CellAboveIcon[cellPos].color = this.CellIcon[cellPos].color
        UnityClassUtils.SetSprite(this.CellAboveIcon[cellPos], tempBluePrintData.ProductId)
        UnityClassUtils.SetSprite(this.CellIcon[cellPos], 10050001)
    end
end

function M.OSelectTargetCell(targetCellID)
    if this.currentSelectID <= 0 then
        this.preSelectID = -1
    else
        this.preSelectID = this.currentSelectID
    end
    this.currentSelectID = targetCellID
    --又是强行改个Position
    local tempTargetPositionY = this.CellObj[this.GetCorrespondingSelectID(this.currentSelectID)].transform.localPosition.y - this.BASS_BLUEPRINT_CELL_HEIGHT / 2
    if tempTargetPositionY < this.PRIMAL_CELLPANEL_POS.y then
        tempTargetPositionY = this.PRIMAL_CELLPANEL_POS.y
    end
    --行号写死先，偷个懒
    --别问咱74怎么来的。因为一个面板放下的不是整数个Cell(有半行的这种)
    local tempMaxPositionY = this.oCurrentBasePos + this.BASS_BLUEPRINT_CELL_HEIGHT * 2 + 74
    if tempTargetPositionY > tempMaxPositionY then
        this.targetCellPanelPositionY = tempMaxPositionY
    else
        this.targetCellPanelPositionY = tempTargetPositionY
    end
    -- ---- this.isChangeTab = true
    if this.cellPanel.transform.localPosition.y ~= this.targetCellPanelPositionY then
        local tempVector = this.cellPanel.transform.localPosition
        this.cellPanel.transform.localPosition = Vector3.New(tempVector.x, this.targetCellPanelPositionY, tempVector.z)
        tempVector = this.cellPanel.clipOffset
        this.cellPanel.clipOffset = Vector2.New(tempVector.x, -this.targetCellPanelPositionY)
    end
    -- print(this.GetCorrespondingSelectID(this.currentSelectID))
    -- print(tempTargetPositionY)
    -- print(tempMaxPositionY)
    this.RefreshDescInfo()
end


function M.InitSixPiecesDetailPanel()
    if not this.SixPiecesDetailObj.activeSelf then
        this.SixPiecesDetailObj:SetActive(true)
    end
    this.OnRefreshDetailInfo()
end

function M.OnDetailCloseButtonClick()
    if this.SixPiecesDetailObj.activeSelf then
        this.SixPiecesDetailObj:SetActive(false)
    end
    this.RefreshDescInfo()
end
function M.OnDetailCellPointerDown(msg)
    this.currentDetailIndex = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    if nil ~= this.finger then
        return
    end
    --this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便
    --假装工作台没有选中框
    this.startPanelPos = this.SixPiecesDetailPanel.transform.localPosition 
    this.startPanelOffest = this.SixPiecesDetailPanel.clipOffset

    this.commonJudgeTable, this.startPos = UIItemOperationUtils.HandleTouchStart(nil)

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.SixPiecesDetailPanel}, this.startPos)
    if this.isPointerOnPanel then
        this.featureDetailSelectCell, this.featureDetailSelectCellParent, this.featureDetailCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.SixPiecesDetailCellIcon)
        this.IsBagCell = true
    else
        this.IsBagCell = false
    end

    if this.featureDetailSelectCell ~= nil then
        this.finger = 0
    end
end

function M.OnDetailCellPointerUp()
    this.commonJudgeTable[1] = false
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false
    --this.PlayerItemScrollView.enabled = false
    if this.finger == nil then
        return
    end
    this.upPos = UIItemOperationUtils.GetTouchPosition(this.finger)
    if this.IsBagCell then
        --这么看来，咱为了功能写的通用方法，也很蠢？还好，吧。其他地方通用，这个地方特殊
        this.pointerUpCell, this.pointerUpCellParent, this.pointerUpCellID, this.isStartTouch 
            = UIItemOperationUtils.SetCurrentSelectCell(this.upPos, {UIUtils.FindChildGo(this.SixPiecesDetailIcon.gameObject, "Consistent")})
        if this.commonJudgeTable[3] then
            if nil ~= this.pointerUpCell then
                this.MoveDrawing()
            end
        UIItemOperationUtils.HandleTouchUp(nil, this.commonJudgeTable[3], this.dragItemIcon, 
            this.SixPiecesDetailCellIcon[this.currentCellID], this.SixPiecesDetailCellIcon[this.currentCellID])
        end
    else
        
    end

    if this.commonJudgeTable[3] then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drop")
    elseif not this.tempHasMoved then
        if this.IsBagCell and this.featureDetailCellID <= UIItemOperationUtils.cellDatas.Count then
            UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
        end
    end

    if this.IsBagCell then
        if this.tempHasMoved then
        else 
            if this.featureDetailSelectCell ~= this.currentDetailSelectCell then
                this.isClickShowTips = false
                this.FeatureReplaceCurrentCell()
            elseif this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
                this.isClickShowTips = false
                this.doubleClickTime = 0
                if UIItemOperationUtils.cellDatas.Count >= this.currentDetailCellID then
                    this.MoveDrawing()
                end
            else
                this.isClickShowTips = true
            end
            this.doubleClickTime = 0
        end
    end
    this.finger = nil
    this.commonJudgeTable[3] = false;
end

--好，就决定不支持拓展了！
function M.MoveDrawing()
    if nil == this.currentDetailCellID or nil == this.currentDetailBagData 
        or this.currentDetailCellID > #this.currentDetailBagData then
        return
    end
    --先偷个懒，传一个过去
    UnityClassUtils.HeroMgr.Instance:BluePrintMoveDrawing(this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
        this.currentDetailBagData[this.currentDetailCellID][1], 1)
    this.movedDrawing = true
end

function M.FeatureReplaceCurrentCell()
    if this.featureDetailCellID < 0 then
        return 
    end
    if this.IsBagCell then
        if this.featureDetailCellID > #this.currentDetailBagData then
            return
        end
    end
    if this.currentDetailCellID ~= nil and this.currentDetailCellID ~= -1 then
        if #this.SixPiecesDetailCellSelectOuter >= this.currentDetailCellID and this.SixPiecesDetailCellSelectOuter[this.currentDetailCellID].activeSelf then
            this.SixPiecesDetailCellSelectOuter[this.currentDetailCellID]:SetActive(false)
        end
    end

    if this.IsBagCell then
        this.currentDetailCellID = this.featureDetailCellID

        this.currentDetailSelectCell = this.SixPiecesDetailCellIcon[this.featureDetailCellID].transform
        --this.JudgeCellItemSplittable()
        this.currentDetailSelectCellParent = this.currentDetailSelectCell.parent.parent
        this.SixPiecesDetailCellSelectOuter[this.currentDetailCellID]:SetActive(true)
    else
    end
end


function M.OnDetailCraftButtonClick()
    for i = 1, #this.SixPiecesDetailCellFull do
        if not this.SixPiecesDetailCellFull[i] then
            UnityClassUtils.LogUtils.Debug("")
            return
        end
    end
    UnityClassUtils.HeroMgr.Instance:SendBluePrintMessage(this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID, 1)
    if this.SixPiecesDetailObj.activeSelf then
        this.SixPiecesDetailObj:SetActive(false)
    end
    this.ShowBluePrintLearnedPanel()
end

function M.OnRefreshDetailInfo()
    if nil ~= this.movedDrawing and this.movedDrawing then
        this.movedDrawing = false
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drawing_piece")
    end

    this.InitFullInfo()
    --策划开心就好，效率什么的，咱管不了
    this.ORefreshBlueCellInfo()

    local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
    local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
    local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)
    this.SixPiecesDetailTitleLabel.text = UnityClassUtils.LanguageString.GetLang(tempItemData.Name)
    for i = 1, #this.SixPiecesDetailTable do
        if this.SixPiecesDetailCellFull[i] then
            this.SixPiecesDetailTable[i].color = UnityClassUtils.ColorWhite
        else
            this.SixPiecesDetailTable[i].color = UnityClassUtils.ColorBlack_BluePrintPanel
        end
    end
    UnityClassUtils.SetSprite(this.SixPiecesDetailIcon, tempBluePrintData.ProductId)
    if tempCellData.m_IsUnocaked then
        this.SixPiecesDetailIcon.color = UnityClassUtils.ColorWhite
    else
        this.SixPiecesDetailIcon.color = UnityClassUtils.ColorBlack_BluePrintPanel
    end
    --需要简单+一个obj的资源池
    this.RefreshDetailCellInfo()
end

-- 通用的
-- this.SixPiecesDetailCellFull
-- this.currentDetailBagData
-- this.SixPiecesDetailNeedDatas
function M.InitDetailInfo()
    this.currentDetailBagData = {}
    if nil ~= this.SixPiecesDetailNeedDatas and #this.SixPiecesDetailNeedDatas > 0 then
        for i = 1, UIItemOperationUtils.cellDatas.Count do
            for j = 1, #this.SixPiecesDetailNeedDatas do
                if j <= #this.SixPiecesDetailCellFull and not this.SixPiecesDetailCellFull[j] and UIItemOperationUtils.cellDatas[i - 1].m_ItemID == this.SixPiecesDetailNeedDatas[j][1] then
                    table.insert(this.currentDetailBagData, {UIItemOperationUtils.cellDatas[i - 1].m_ItemID, UIItemOperationUtils.cellDatas[i - 1].m_ItemCount})
                    break
                end
            end
        end
    end
end

function M.InitFullInfo()
    this.GetDetailBagData()
    if nil == this.SixPiecesDetailNeedDatas or #this.SixPiecesDetailNeedDatas <= 0 then
        this.SixPiecesDetailCellFull = {false, false, false, false, false, false}
        return
    end
    this.SixPiecesDetailCellFull = {}
    --有些地方是和SixPiecesTable比较的，表填对的话就没问题
    for i = 1, #this.SixPiecesDetailNeedDatas do
        table.insert(this.SixPiecesDetailCellFull, i, false)
    end
    
    local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
    if this.BPDrawingMap:ContainsKey(tempCellData.m_ItemID) and nil ~= this.SixPiecesDetailNeedDatas and #this.SixPiecesDetailNeedDatas > 0 then
        local tempDetailHaveData = this.BPDrawingMap:get_Item(tempCellData.m_ItemID)
        if nil == tempDetailHaveData then
            return
        end
        for i = 1, #this.SixPiecesDetailNeedDatas do
            for j = 1, tempDetailHaveData.Count do
                if tempDetailHaveData[j - 1].itemId == this.SixPiecesDetailNeedDatas[i][1] 
                    and tempDetailHaveData[j - 1].itemCount >= this.SixPiecesDetailNeedDatas[i][2] then
                    this.SixPiecesDetailCellFull[i] = true
                    break
                end
            end
        end
    end

    local finialDrawingNum = 0
    for i = 1, #this.SixPiecesDetailCellFull do
        if this.SixPiecesDetailCellFull[i] then
            finialDrawingNum = finialDrawingNum + 1
        end
    end
    if finialDrawingNum < #this.SixPiecesDetailCellFull then
        this.SixPiecesDetailProgressLabel.text = "[DD5252FF]"..finialDrawingNum.."[-]/"..#this.SixPiecesDetailCellFull
        local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
        local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
        local drawingInfo = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ';')
        drawingInfo = UnityClassUtils.StrSplit(drawingInfo[1], ',')
        local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tonumber(drawingInfo[1]))
        if nil == tempItemData or tempItemData.Categry ~= 6 or tempItemData.Type ~= 7 then
            this.ConfirmBtnDrawingProgressLabel.text = "[DD5252FF]"..finialDrawingNum.."[-]/"..#this.SixPiecesDetailCellFull
        else
            this.ConfirmBtnDrawingProgressLabel.text = ""
        end
    else
        this.SixPiecesDetailProgressLabel.text = ""
        this.ConfirmBtnDrawingProgressLabel.text = ""
    end
end

function M.CreateDetailCell()
    this.InitDetailInfo()
    local targetCellNum = this.BASE_PLAYER_DISP_CELL_NUM
    if this.BASE_PLAYER_DISP_CELL_NUM < #this.currentDetailBagData then
        targetCellNum = math.ceil(#this.currentDetailBagData / 2) * 2
    end

    if targetCellNum >= this.detailCellCount + 1 then
        for i = this.detailCellCount + 1, targetCellNum do

            --因为要+的是下一个Obj，所以是+1
            if #this.SixPiecesDetailCellObj >= i then  --table中没有key值才可以这么用
                this.detailCellCount = this.detailCellCount + 1
                this.SixPiecesDetailCellObj[i]:SetActive(true)
            else
                this.detailCellCount = this.detailCellCount + 1
                local obj = NGUITools.AddChild(this.SixPiecesDetailGrid.gameObject, this.SixPiecesTemplate)
                obj.name = string.format("DetailCell_%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)

                table.insert(this.SixPiecesDetailCellObj, this.detailCellCount, obj)
                table.insert(this.SixPiecesDetailCellBG, this.detailCellCount, obj:GetComponent(typeof(UISprite)))
                table.insert(this.SixPiecesDetailCellBPBG, this.detailCellCount, UIUtils.FindChildComponent(obj, "BlueprintsBG", UISprite))
                table.insert(this.SixPiecesDetailCellIcon, this.detailCellCount, UIUtils.FindChildComponent(obj, "BlueprintsBG/motor", UISprite))
                table.insert(this.SixPiecesDetailCellNum, this.detailCellCount, UIUtils.FindChildComponent(obj, "Label", UILabel))
                table.insert(this.SixPiecesDetailCellSelectOuter, this.detailCellCount, UIUtils.FindChildGo(obj, "SelectOuter"))
                this.SixPiecesDetailCellSelectOuter[this.detailCellCount]:SetActive(false)

                this.SixPiecesDetailCellBG[this.detailCellCount].color = UnityClassUtils.ColorBagEmpty
            end
        end
    --minus
    else
        if targetCellNum + 1 <= this.detailCellCount then
            for i = #this.currentDetailBagData + 1, this.detailCellCount do
                this.SixPiecesDetailCellObj[i]:SetActive(false)
                this.SixPiecesDetailCellBG[i].color = UnityClassUtils.ColorBagEmpty
            end
            this.detailCellCount = #this.currentDetailBagData
        end
    end
end

function M.InitDetailCellInfo(cellIndex)
    if #this.SixPiecesDetailCellObj < cellIndex then
        return
    end
    if #this.currentDetailBagData < cellIndex then
        this.SixPiecesDetailCellBG[cellIndex].color = UnityClassUtils.ColorBagEmpty
        this.SixPiecesDetailCellBPBG[cellIndex].spriteName = ""
        this.SixPiecesDetailCellIcon[cellIndex].spriteName = ""
        this.SixPiecesDetailCellNum[cellIndex].text = ""
    else
        local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.currentDetailBagData[cellIndex][1])
        this.SixPiecesDetailCellBG[cellIndex].color = UnityClassUtils.ColorWhite
        UnityClassUtils.SetSprite(this.SixPiecesDetailCellBPBG[cellIndex], itemConfig.Id)
        UnityClassUtils.SetSprite(this.SixPiecesDetailCellIcon[cellIndex], itemConfig.RelatedId)
        this.SixPiecesDetailCellNum[cellIndex].text = this.currentDetailBagData[cellIndex][2]
    end
    if this.SixPiecesDetailCellSelectOuter[cellIndex].activeSelf then
        this.SixPiecesDetailCellSelectOuter[cellIndex]:SetActive(false)
    end
end

function M.RefreshDetailCellInfo()
    this.GetDetailBagData()
    this.CreateDetailCell()
    if this.detailCellCount > 0 then
        for i = 1, this.detailCellCount do
            this.InitDetailCellInfo(i)
        end
    else

    end
    this.SixPiecesDetailGrid:Reposition()
end

function M.GetDetailBagData()
    this.SixPiecesDetailNeedDatas = {}
    local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
    local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
    local tempDetailNeedDatas = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ";")
    for i = 1, #tempDetailNeedDatas do
        local tempDetailSingleData = UnityClassUtils.StrSplit(tempDetailNeedDatas[i], ",")
        if #tempDetailSingleData ~= 2 then
            UnityClassUtils.LogUtils.Debug("")
        else
            table.insert(this.SixPiecesDetailNeedDatas, i, {tonumber(tempDetailSingleData[1]), tonumber(tempDetailSingleData[2])})
        end
    end
end

-- function M.ResetBlueCellObj()
--     local targetNum = this.currentCellDatas.Count
--     if targetNum - (#this.CellObj + 1) > 20 then
--         targetNum = #this.CellObj + 21
--     end
--     if targetNum >= this.cellCount + 1 then
--         for i = this.cellCount + 1, targetNum do
--             if #this.CellObj >= i then  --table中没有key值才可以这么用
--                 this.cellCount = this.cellCount + 1
--                 this.CellObj[i]:SetActive(true)
--                 this.CellGrid:Reposition()
--             else
--                 this.cellCount = this.cellCount + 1
--                 local obj = NGUITools.AddChild(this.CellGridObj, this.CellTemplate)
--                 obj:SetActive(true)
--                 obj.name = string.format("T_BluePrintList_%d", i)
--                 table.insert(this.CellObj, this.cellCount, obj)
--                 table.insert(this.CellBG, this.cellCount, UIUtils.FindChildComponent(obj, "BlueprintCellBG", UISprite))
--                 table.insert(this.CellName, this.cellCount, UIUtils.FindChildComponent(obj, "NameLabel", UILabel))
--                 table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
--                 table.insert(this.CellLockSign, this.cellCount, UIUtils.FindChildGo(obj, "lock"))
--                 table.insert(this.CellLevelLabel, this.cellCount, UIUtils.FindChildComponent(obj, "lock/LevelLabel", UILabel))
--                 table.insert(this.CellDrawingLabel, this.cellCount, UIUtils.FindChildComponent(obj, "lock/DrawinglLabel", UILabel))
--                 table.insert(this.CellHint, this.cellCount, UIUtils.FindChildGo(obj, "lock/hint"))
--                 table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "SelectBox"))
--             end
--         end
--     else
--         if targetNum + 1 <= this.cellCount then
--             for i = targetNum + 1, this.cellCount do
--                 this.CellObj[i]:SetActive(false)
--             end
--             this.cellCount = targetNum
--         end
--     end
--     this.CellGrid:Reposition()
--     this.RefreshCellParentClipRegion(targetNum)
--     this.ORefreshBlueCellInfo()
--     this.RefreshRightButtonHint()
--     this.CellScrollView:ResetPosition()
--     this.ConstantLoadCoroutine = CoroutineMgr.StartCoroutine(this.ConstantLoad)
-- end

-- function M.ConstantLoad()
--     local targetNum = this.currentCellDatas.Count
--     while targetNum >= this.cellCount + 1 do
--         if #this.CellObj >= this.cellCount + 1 then  --table中没有key值才可以这么用
--             this.cellCount = this.cellCount + 1
--             this.CellObj[this.cellCount]:SetActive(true)
--             this.CellGrid:Reposition()
--         else
--             this.cellCount = this.cellCount + 1
--             local obj = NGUITools.AddChild(this.CellGridObj, this.CellTemplate)
--             obj:SetActive(true)
--             obj.name = string.format("T_BluePrintList_%d", this.cellCount)
--             table.insert(this.CellObj, this.cellCount, obj)
--             table.insert(this.CellBG, this.cellCount, UIUtils.FindChildComponent(obj, "BlueprintCellBG", UISprite))
--             table.insert(this.CellName, this.cellCount, UIUtils.FindChildComponent(obj, "NameLabel", UILabel))
--             table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
--             table.insert(this.CellLockSign, this.cellCount, UIUtils.FindChildGo(obj, "lock"))
--             table.insert(this.CellLevelLabel, this.cellCount, UIUtils.FindChildComponent(obj, "lock/LevelLabel", UILabel))
--             table.insert(this.CellDrawingLabel, this.cellCount, UIUtils.FindChildComponent(obj, "lock/DrawinglLabel", UILabel))
--             table.insert(this.CellHint, this.cellCount, UIUtils.FindChildGo(obj, "lock/hint"))
--             table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "SelectBox"))
--         end
--         this.CellGrid:Reposition()
--         UnityClassUtils.yield(nil)
--     end
--     this.ORefreshBlueCellInfo()
--     this.CellScrollView:ResetPosition()

--     if nil ~= this.openJumpTarget then
--         for i = 1, this.currentCellDatas.Count do 
--             if this.currentCellDatas[i - 1].m_ItemID == this.openJumpTarget then
--                 this.SelectTargetCell(i)
--                 --this.openJumpTarget = nil
--                 break
--             end
--         end
--     end
-- end

function M.ResetMaterialCellObj(targetNum)
    if targetNum < this.materialCellBaseNum then
        targetNum = this.materialCellBaseNum
    end

    if targetNum >= this.materialCellCount + 1 then
        for i = this.materialCellCount + 1, targetNum do
            if #this.materialCellObj >= i then  --table中没有key值才可以这么用
                this.materialCellCount = this.materialCellCount + 1
                this.materialCellObj[i]:SetActive(true)
                this.materialCellGrid:Reposition()
            else
                this.materialCellCount = this.materialCellCount + 1
                local obj = NGUITools.AddChild(this.materialCellGridObj, this.materialCellTemplate)
                obj:SetActive(true)
                obj.name = string.format("MaterialCell_%d", i)
                table.insert(this.materialCellObj, this.materialCellCount, obj)
                table.insert(this.materialCellBG, this.materialCellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.materialCellIcon, this.materialCellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.materialNumberObj, this.materialCellCount, UIUtils.FindChildGo(obj, "NumberBG"))
                table.insert(this.materialNumberLabel, this.materialCellCount, UIUtils.FindChildComponent(obj, "NumberBG/LabelNeed", UILabel))
            end
        end
    else
        if targetNum + 1 <= this.materialCellCount then
            for i = targetNum + 1, this.materialCellCount do
                this.materialCellObj[i]:SetActive(false)
            end
            this.materialCellCount = targetNum
        end
    end
    this.materialCellGrid:Reposition()
end

function M.RefreshMaterialCellInfo(bpData)
    local targetNum = #bpData.Raw
    if this.materialCellCount < targetNum then
        this.ResetMaterialCellObj(targetNum)
    end
    this.CanCraftItem = true
    this.CanGetEmptyCell = false
    for i = 1, targetNum do
        --先，不考虑效率问题，的吧?
        this.materialCellIcon[i].gameObject:SetActive(true)
        this.materialNumberObj[i]:SetActive(true)
        this.materialCellBG[i].color =  UnityClassUtils.ColorWhite

        local tempItemData = UnityClassUtils.ItemConfig.GetConfig(bpData.Raw[i])
        local haveCount = 0
        local tempItemInfo = UnityClassUtils.PlayerItemMgr.Instance:GetItem(tempItemData.Id)
        if tempItemInfo ~= nil then
            haveCount = tempItemInfo.m_ItemTotalCount
        end
        local needCount = bpData.Num[i]

        UnityClassUtils.SetSprite(this.materialCellIcon[i], bpData.Raw[i])
        local tempColorCode = ""
        if haveCount >= needCount then
            if haveCount == needCount then
                this.CanGetEmptyCell = true
            end
            tempColorCode = "[ffffff]"
        else
            this.CanCraftItem = false
            tempColorCode = "[D35252]"
        end
        this.materialNumberLabel[i].text =  tempColorCode..haveCount.."[ffffff]".."/"..needCount
    end
    if targetNum < this.materialCellBaseNum then
        for i = targetNum + 1, this.materialCellBaseNum do
            this.materialCellIcon[i].gameObject:SetActive(false)
            this.materialNumberObj[i]:SetActive(false)
            this.materialCellBG[i].color =  UnityClassUtils.ColorBagEmpty
        end
    end
end

function M.RefreshCellParentClipRegion(targetNum)
    local tempAdditionSizeY = 0
    if targetNum > this.cellBaseNum then
        targetNum = this.cellBaseNum
        tempAdditionSizeY = 40
    end
    UnityClassUtils.LogUtils.Debug(targetNum)
    local tempCellHeight = this.CellGrid.cellHeight
    local tempBaseRowNum = this.CellGrid.maxPerLine
    local targetColumn = 0

    targetColumn = math.ceil(targetNum / tempBaseRowNum)

    local cellPanelTargetSizeY = targetColumn * tempCellHeight + tempAdditionSizeY--他们不要整数，居然
    local deltaY = this.cellPanelBaseSizeY - cellPanelTargetSizeY
    local cellPanelTargetCenterY = this.cellPanelBaseCenterY + deltaY / 2

    local tempV4 = this.cellPanel.baseClipRegion
    --[[
    UnityClassUtils.LogUtils.Debug("----------------------")
    UnityClassUtils.LogUtils.Debug(tempV4.x)
    UnityClassUtils.LogUtils.Debug(cellPanelTargetCenterY)
    UnityClassUtils.LogUtils.Debug(tempV4.z)
    UnityClassUtils.LogUtils.Debug(cellPanelTargetSizeY)
    ]]
    if targetColumn == 4 then 
        this.cellPanel.baseClipRegion = Vector4.New(tempV4.x, cellPanelTargetCenterY, tempV4.z, cellPanelTargetSizeY)
    else
        this.cellPanel.baseClipRegion = Vector4.New(tempV4.x, cellPanelTargetCenterY, tempV4.z, cellPanelTargetSizeY)
    end
end

--选择的数据自己在前面设置好啊，这个方法不管的
-- function M.RefreshBlueCellInfo()

--     --jinpeng: 修复快速切换tab引起的数量不一致错误
--     if (this.cellCount > this.currentCellDatas.Count) then
--         UnityClassUtils.LogUtils.Debug(">>>>>>>>>>>>>>this.cellCount:"..this.cellCount..", this.currentCellDatas.Count:"..this.currentCellDatas.Count)
--         return
--     end
--     for i = 1, this.cellCount do
--         local tempCellData = this.currentCellDatas[i - 1]
--         local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
--         local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)

--         UnityClassUtils.SetSprite(this.CellIcon[i], tempBluePrintData.ProductId)
--         this.CellName[i].text = UnityClassUtils.LanguageString.GetLang(tempItemData.Name)
--         this.CellLockSign[i]:SetActive(not tempCellData.m_IsUnocaked)
--         if not tempCellData.m_IsUnocaked then
--             this.CellIcon[i].color = this.IconLockedColor
--             this.CellBG[i].color = this.backgroundLockedColor
--             this.CellName[i].color = this.IconLockedColor
--             --if tempBluePrintData.UnlockType ~= 0 then
--                 this.CellLevelLabel[i].text = "Lv."..tempBluePrintData.UnlockNum
--                 if tempBluePrintData.UnlockNum > this.maxLevel then
--                     this.CellLevelLabel[i].color = UnityClassUtils.ColorRed
--                 else
--                     this.CellLevelLabel[i].color = UnityClassUtils.ColorWhite
--                 end
--             --else
--                 --this.CellLevelLabel[i].text = ""
--             --end
--             if tempBluePrintData.LearnType == 1 then
--                 this.CellHint[i]:SetActive(UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint >= tempBluePrintData.Points 
--                     and this.maxLevel >= tempBluePrintData.UnlockNum and tempBluePrintData.UnlockType ~= 0)
--                 if this.CellDrawingLabel[i].gameObject.activeSelf then
--                     this.CellDrawingLabel[i].gameObject:SetActive(false)
--                 end
--             elseif tempBluePrintData.LearnType == 2 then
--                 local drawingInfo = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ';')
--                 drawingInfo = UnityClassUtils.StrSplit(drawingInfo[1], ',')
--                 local tempDrawingEnough = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tonumber(drawingInfo[1]), tonumber(drawingInfo[2]))
--                 local tempLocalizationID = tempDrawingEnough and "1001137" or "1001136"
--                 if not this.CellDrawingLabel[i].gameObject.activeSelf then
--                     this.CellDrawingLabel[i].gameObject:SetActive(true)
--                 end
--                 this.CellDrawingLabel[i].color = tempDrawingEnough and UnityClassUtils.ColorGreen_BluePrintPanel or UnityClassUtils.ColorRed
--                 this.CellDrawingLabel[i].text = UnityClassUtils.LanguageString.GetLang(tempLocalizationID)
--                 this.CellLevelLabel[i].text = ""
--                 this.CellHint[i]:SetActive(tempDrawingEnough)
--             end
--         else
--             this.CellBG[i].color = this.UnlockedColor
--             this.CellIcon[i].color = this.UnlockedColor
--             this.CellName[i].color = this.UnlockedColor
--         end
--         if this.currentSelectID ~= i then
--             this.CellSelectOuter[i]:SetActive(false)
--         end
--     end
-- end

function M.RefreshRightButtonHint()
    if this.HideShowRightButtonHint(this.BluePrintData) then
        if not this.AllHint.activeSelf then
            this.AllHint:SetActive(true)
        end
    elseif this.AllHint.activeSelf then
        this.AllHint:SetActive(false)
    end 

    if this.HideShowRightButtonHint(this.BPBuildingList) then
        if not this.BuildHint.activeSelf then
            this.BuildHint:SetActive(true)
        end
    elseif this.BuildHint.activeSelf then
        this.BuildHint:SetActive(false)
    end 

    if this.HideShowRightButtonHint(this.BPEquipList) then
        if not this.EquipHint.activeSelf then
            this.EquipHint:SetActive(true)
        end
    elseif this.EquipHint.activeSelf then
        this.EquipHint:SetActive(false)
    end 

    if this.HideShowRightButtonHint(this.BPWeaponList) then
        if not this.WeaponHint.activeSelf then
            this.WeaponHint:SetActive(true)
        end
    elseif this.WeaponHint.activeSelf then
        this.WeaponHint:SetActive(false)
    end 

    if this.HideShowRightButtonHint(this.BPDrawingList) then
        if not this.DrawingHint.activeSelf then
            this.DrawingHint:SetActive(true)
        end
    elseif this.DrawingHint.activeSelf then
        this.DrawingHint:SetActive(false)
    end 
end

--true == show(there are some items can be learned) false = hide
function M.HideShowRightButtonHint(data)
    if data == nil then
        return false
    end
    if data.Count ==0 then
        return false 
    end
    this.maxLevel = UnityClassUtils.HeroMgr.Instance:GetMaxHeroLevel()
    for i = 1, data.Count do
        local tempCellData = data[i - 1]
        local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
        local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)

        if not tempCellData.m_IsUnocaked and tempBluePrintData.UnlockType ~= 0 then
            if UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint >= tempBluePrintData.Points 
                and this.maxLevel >= tempBluePrintData.UnlockNum and tempBluePrintData.UnlockNum <= this.maxLevel then
                return true
            end
        end
    end
    return false
end

function M.RefreshDescInfo()
    --新+了一个多蓝图合成，不想重新整理逻辑了，所以在最后统一修改表现
	this.ButtonLight:SetActive(false)
    if this.preSelectID ~= nil and this.preSelectID > 0 then
        --可以做个判断省，不过偷个懒
        --print(this.GetCorrespondingSelectID(this.preSelectID))
        this.CellSelectOuter[this.GetCorrespondingSelectID(this.preSelectID)]:SetActive(false)
    end
    if this.currentSelectID ~= nil and this.currentSelectID > 0 then
        this.CellSelectOuter[this.GetCorrespondingSelectID(this.currentSelectID)]:SetActive(true)
        local tempCellData = this.currentCellDatas[this.GetCurrentCellID() - 1]
        local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(tempCellData.m_ItemID)
        local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)
        local isTaskItem = GuideController:IsTaskRelatedItem(1,tempBluePrintData.ProductId)
        
        UnityClassUtils.SetSprite(this.Prop, tempBluePrintData.ProductId)
        this.ItemNameLabel.text = UnityClassUtils.LanguageString.GetLang(tempItemData.Name)
        this.CaptionLabel.text = UnityClassUtils.LanguageString.GetLang(tempItemData.Desc)
        this.ResetMaterialCellObj(#tempBluePrintData.Raw)
        this.RefreshMaterialCellInfo(tempBluePrintData)
        --默认参数，有区别下面再改
        this.DrawingBg.localScale = Vector3.New(0, 0, 0)
        this.Prop.width = this.POINT_LEARN_DISP_ICON_SIZE
        this.Prop.height = this.POINT_LEARN_DISP_ICON_SIZE
        this.Prop.color = UnityClassUtils.ColorWhite

        if tempBluePrintData.UnlockType == 0 then
            this.ConfirmBtnObj:SetActive(false)
            this.ConfirmBtnCraftObj:SetActive(false)
            this.ConfirmBtnLearnObj:SetActive(false)
            this.ConfirmBtnCannotLearnObj:SetActive(true)
            this.ConfirmBtnCannotLearnLevelLabel.text = UnityClassUtils.LanguageString.GetLang("1000367")
            this.ConfirmBtnCannotLearnLevelLabel.color = UnityClassUtils.ColorWhite
        else
            if tempCellData.m_IsUnocaked then 
                this.ConfirmBtnObj:SetActive(true)
                this.ConfirmBtnCraftObj:SetActive(true)
                this.ConfirmBtnLearnObj:SetActive(false)
                this.ConfirmBtnCannotLearnObj:SetActive(false)
            --音效问题喽
                local materialWeight = 0
                for i = 1, #tempBluePrintData.Raw do
                    local tempItemData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.Raw[i])
                    local needCount = tempBluePrintData.Num[i]
                    materialWeight = materialWeight + needCount * tempItemData.Weight
                end
                local tempProductData = UnityClassUtils.ItemConfig.GetConfig(tempBluePrintData.ProductId)
                local loadValue = UnityClassUtils.PlayerItemMgr.Instance.PlayerLoad

                --TODO:...
                local maxLoadValue = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
                if this.CanCraftItem then
                    this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng"
                else
                    this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng_Hui"
                end
                --jinpeng:来不及了，蓝图的负重相关验证走服务器
                --if this.CanCraftItem and tempProductData.Weight * tempBluePrintData.ProductNum - materialWeight <= maxLoadValue - loadValue then
                if this.CanCraftItem and (this.CanGetEmptyCell or UnityClassUtils.PlayerItemMgr.Instance:CheckWeight(tempBluePrintData.ProductId..",1")) then
                    this.ConfirmBtnEvent.clickSoundName = "craft_success"
                else
                    this.ConfirmBtnEvent.clickSoundName = "main_click"
                end
            elseif tempBluePrintData.UnlockNum <= this.maxLevel then
                if this.ConfirmBtnPointObj.activeSelf ~= (tempBluePrintData.LearnType == 1) then
                    this.ConfirmBtnPointObj:SetActive(tempBluePrintData.LearnType == 1)
                end
                if this.ConfirmBtnDrawingObj.activeSelf ~= (tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3) then
                    this.ConfirmBtnDrawingObj:SetActive(tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3)
                end

                if tempBluePrintData.LearnType == 1 then
                    this.ConfirmBtnPointLabel.text = tempBluePrintData.Points
                    if tempBluePrintData.Points <= UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint then
                        this.ConfirmBtnEvent.clickSoundName = "blueprint_study"
                        this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng"
                        this.ConfirmBtnPointLabel.color = UnityClassUtils.ColorWhite
                    else
                        this.ConfirmBtnEvent.clickSoundName = "main_click"
                        this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng_Hui"
                        this.ConfirmBtnPointLabel.color = UnityClassUtils.ColorRed
                    end
                elseif tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3 then
                    this.Prop.color = UnityClassUtils.ColorBPPLockedBlack
                    this.DrawingBg.localScale = Vector3.New(1, 1, 1)
                    this.Prop.width = this.DRAWING_LEARN_DISP_ICON_SIZE
                    this.Prop.height = this.DRAWING_LEARN_DISP_ICON_SIZE
                    UnityClassUtils.SetSprite(this.ConfirmBtnDrawingIcon, tempBluePrintData.ProductId)
                    this.ConfirmBtnDrawingProgressLabel.text = ""
                    local drawingInfo = UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ';')
                    drawingInfo = UnityClassUtils.StrSplit(drawingInfo[1], ',')
                    if UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tonumber(drawingInfo[1]), tonumber(drawingInfo[2])) then
                        this.ConfirmBtnEvent.clickSoundName = "blueprint_study"
                        this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng"
                    else
                        this.ConfirmBtnEvent.clickSoundName = "main_click"
                        this.ConfirmBtnSprite.spriteName = "Blueprints_Btn_Hecheng_Hui"
                    end
                end
                this.ConfirmBtnObj:SetActive(true)
                this.ConfirmBtnCraftObj:SetActive(false)
                this.ConfirmBtnLearnObj:SetActive(true)
                this.ConfirmBtnCannotLearnObj:SetActive(false)
                if(isTaskItem) then
                    this.ButtonLight:SetActive(true)
                end
            else
                this.ConfirmBtnObj:SetActive(false)
                this.ConfirmBtnCraftObj:SetActive(false)
                this.ConfirmBtnLearnObj:SetActive(false)
                this.ConfirmBtnCannotLearnObj:SetActive(true)
                this.ConfirmBtnCannotLearnLevelLabel.text = UnityClassUtils.LanguageString.GetLang("1000174", tempBluePrintData.UnlockNum)
                this.ConfirmBtnCannotLearnLevelLabel.color = UnityClassUtils.ColorRed
            end
        end

--drawing pieces Disp
        if tempBluePrintData.LearnType == 1 or tempBluePrintData.LearnType == 2 then
            if not this.GeneralIconObj.activeSelf then
                this.GeneralIconObj:SetActive(true)
            end
            if this.SixPiecesIconObj.activeSelf then
                this.SixPiecesIconObj:SetActive(false)
            end
        elseif tempBluePrintData.LearnType == 3 then
            if this.GeneralIconObj.activeSelf then
                this.GeneralIconObj:SetActive(false)
            end
            if not this.SixPiecesIconObj.activeSelf then
                this.SixPiecesIconObj:SetActive(true)
            end
            UnityClassUtils.SetSprite(this.SixPiecesPropIcon, tempBluePrintData.ProductId)

            if tempCellData.m_IsUnocaked then
                this.SixPiecesPropIcon.color = UnityClassUtils.ColorWhite
                for i = 1, #this.SixPiecesTable do
                    this.SixPiecesTable[i].color = UnityClassUtils.ColorWhite
                end
            else
                this.SixPiecesPropIcon.color = UnityClassUtils.ColorBPPLockedBlack
                this.InitFullInfo()
                for i = 1, #this.SixPiecesTable do
                    if this.SixPiecesDetailCellFull[i] then
                        this.SixPiecesTable[i].color = UnityClassUtils.ColorWhite
                    else
                        this.SixPiecesTable[i].color = UnityClassUtils.ColorBlack_BluePrintPanel
                    end
                end
            end
        end
--furniture 上限
        local tempFurnitureData = UnityClassUtils.FurnitureConfig.GetConfig(tempItemData.RelatedId)
        if nil == tempFurnitureData then
            if this.FurnitureMaxLabel.gameObject.activeSelf then
                this.FurnitureMaxLabel.gameObject:SetActive(false)
            end
            this.FurnitureNumberLabel.text = ""
            UnityClassUtils.LogUtils.Debug("[BluePrintPanel] warning tempFurnitureData : "..tempItemData.RelatedId)
            return
        end
        --furniture
        if tempItemData.Categry == 3 and nil ~= tempFurnitureData.MaxNum and tempFurnitureData.MaxNum < 999 then
            if not this.FurnitureMaxLabel.gameObject.activeSelf then
                this.FurnitureMaxLabel.gameObject:SetActive(true)
            end
            if not this.FurnitureNumberLabel.gameObject.activeSelf then
                this.FurnitureNumberLabel.gameObject:SetActive(true)
            end
            this.FurnitureNumberLabel.text = tempFurnitureData.MaxNum
        else
            if this.FurnitureMaxLabel.gameObject.activeSelf then
                this.FurnitureMaxLabel.gameObject:SetActive(false)
            end
            this.FurnitureNumberLabel.text = ""
        end
    end
end

function M.RefreshBluePrintPanel()
    this.SkillPointLabel.text = UnityClassUtils.GameDataMgr.myProfile.bluePrintPoint
    this.ORefreshBlueCellInfo()
    this.RefreshDescInfo()
    this.RefreshRightButtonHint()
end

function M.OnBlueCellClick(msg)
    --不想多改了，就多一个没用的参数好了
    if this.currentSelectID == this.tipSelectID then
        local tempTipSelectID = UnityClassUtils.GetMaxCount(this.tipSelectID, this.currentCellDatas)
        local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(this.currentCellDatas[tempTipSelectID - 1].m_ItemID)
        local tempItemTipID = tempBluePrintData.ProductId
        --忘记自己为什么当初这么写了，反正现在是没用的
        -- if tempBluePrintData.LearnType == 2 or tempBluePrintData.LearnType == 3 then
        --     tempItemTipID = tonumber(UnityClassUtils.StrSplit(tempBluePrintData.DrawingId, ',')[1])
        -- end
        PanelManager.CheckShow(PanelId.TIPS, {tempItemTipID,
            this.CellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].transform.parent.position, 
            this.CellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].width, this.CellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].height})
    else
        this.preSelectID = this.currentSelectID
        this.currentSelectID = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[3])
        this.RefreshDescInfo()
    end
    --end
end

function M.OnMaterialCellClick(msg)
    if (this.tipSelectID == nil or this.materialCellIcon[this.GetCorrespondingSelectID(this.tipSelectID)] == nil) then
        return
    end
    local tempBluePrintData = UnityClassUtils.BlueprintConfig.GetConfig(this.currentCellDatas[this.GetCurrentCellID() - 1].m_ItemID)
    PanelManager.CheckShow(PanelId.TIPS, {tempBluePrintData.Raw[this.GetCorrespondingSelectID(this.tipSelectID)], 
        this.materialCellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].transform.parent.position, 
        this.materialCellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].width, this.materialCellIcon[this.GetCorrespondingSelectID(this.tipSelectID)].height})
    
end

function M.OnBlueCellPointerDown(msg)
    -- this.isChangeTab = false
    this.cellPanelBasePositionY = this.cellPanel.transform.localPosition.y

    this.pointerDownMsg = msg
    --this.deltaTime = 0
    this.IsOnBlueCell = true
    this.tipSelectID = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[3])
end

function M.OnBlueCellPointerUp()
    --[[
    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
        PanelManager.Close(PanelId.TIPS, nil)
    end
    ]]
end

function M.OnMaterialCellPointerDown(msg)
    this.cellPanelBasePositionY = this.cellPanel.transform.localPosition.y
    this.pointerDownMsg = msg
    --this.deltaTime = 0
    this.IsOnBlueCell = false
    this.tipSelectID = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
end

function M.OnPlayTwwen(gameObject,fromx,fromy,tox,toy)
    -- 播放twwenpostion动画
    tp = gameObject:AddComponent(typeof(TweenPosition))
    tp.from = Vector3.New(fromx, fromy, 0)
    tp.to = Vector3.New(tox, toy, 0)
    tp:PlayForward()
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.BLUEPRINT)
    end
end

function M.OnGoldUpdate(msg)
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentSelectID, this.currentCellDatas)
end

function M.GetCorrespondingSelectID(targetNum)
    if nil == targetNum then
        return 1
    end
    if nil == this.BlueCellIndex then
        return targetNum
    end
    return targetNum - math.floor((targetNum - 1) / (this.BASE_CELL_COL * this.BASE_CELL_ROW)) * this.BASE_CELL_COL * this.BASE_CELL_ROW
end

return BluePrintPanel