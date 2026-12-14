local UIUtils = require("ZG3/Utils/UIUtils")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local yield = coroutine.yield
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local ServerErrorCode = ZG3.Constants.ServerErrorCode
local Language = ZG3.Language
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local PlayerItemMgr = ZG3.Game.PlayerItemManager
local ShareRewardMgr = ZG3.Manager.ShareRewardMgr.Instance

local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local BuildingListPanel =
{
    IsOnChat =false
}

local M = BuildingListPanel
local this = BuildingListPanel


function M.Awake(go)
    this.obj = go
    -- body
    this.cellParent = UIUtils.FindChildComponent(go, "bottomNode/ContainsBuildingList/Content", UIGrid)
    this.cellScrollView = UIUtils.FindChildComponent(go, "bottomNode/ContainsBuildingList", UIScrollView)
    this.closeButton = UIUtils.FindChildGo(go, "bottomNode/Btn_close")

    this.tabBuilding = UIUtils.FindChildGo(go, "bottomNode/tabs/tab1")
    this.tabBuildingUnselect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab1/Spr_unselect")
    this.tabBuildingSelect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab1/Spr_select")
    this.tabBuildingCanBuild = UIUtils.FindChildGo(go, "bottomNode/tabs/tab1/SprCanBuild")

    this.tabFurniture = UIUtils.FindChildGo(go, "bottomNode/tabs/tab2")
    this.tabFurnitureUnselect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab2/Spr_unselect")
    this.tabFurnitureSelect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab2/Spr_select")
    this.tabFurnitureCanBuild = UIUtils.FindChildGo(go, "bottomNode/tabs/tab2/SprCanBuild")

    this.tabDrawing = UIUtils.FindChildGo(go, "bottomNode/tabs/tab3")
    this.tabDrawingUnselect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab3/Spr_unselect")
    this.tabDrawingSelect = UIUtils.FindChildGo(go, "bottomNode/tabs/tab3/Spr_select")
    this.tabDrawingCanBuild = UIUtils.FindChildGo(go, "bottomNode/tabs/tab3/SprCanBuild")
    
    this.drawingNoviceBG = UIUtils.FindChildGo(go, "drawingDetail/NoviceBG")
    this.drawingNoviceBG.gameObject:SetActive(false)

    this.drawingTweenPosition = UIUtils.FindChildComponent(go, "drawingDetail/NoviceBG", TweenPosition)

    this.drawingCellsNode = UIUtils.FindChildGo(go, "drawingDetail/NoviceBG/CellsNode/Grid")
    this.drawingCellGrid = UIUtils.FindChildComponent(go, "drawingDetail/NoviceBG/CellsNode/Grid", UIGrid)
    this.drawingCellTemplate = UIUtils.FindChildGo(go, "drawingDetail/NoviceBG/CellTemplate")

    this.drawingTitleLabel = UIUtils.FindChildComponent(go, "drawingDetail/NoviceBG/titleLabel", UILabel)
    this.drawingNumberLabel = UIUtils.FindChildComponent(go, "drawingDetail/NoviceBG/NumberLabel", UILabel)
    

    this.drawingOpenSprGO = UIUtils.FindChildGo(go, "drawingDetail/NoviceBG/BlackBG/Open")
    this.drawingCloseSprGO = UIUtils.FindChildGo(go, "drawingDetail/NoviceBG/BlackBG/Close")
    this.isTweening = false

    this.bottomNode = UIUtils.FindChildGo(go, "bottomNode")
    this.photomode = UIUtils.FindChildGo(go, "photomode")
    this.photoBtn = UIUtils.FindChildGo(go, "bottomNode/Photo_Btn01")
    this.shareEffect1 = UIUtils.FindChildGo(go, "bottomNode/Photo_Btn01/Prb_Effect_Click01")
    this.shareEffect2 = UIUtils.FindChildGo(go, "bottomNode/Photo_Btn01/Prb_Effect_Click02")

    --1为建筑 2为家具
    this.curChoosedTab = 0

    this.cellHeight = 100
    this.bgHeight = 135

    -- local go = NGUITools.AddChild(this.uiTable.gameObject, this.itemTemplate)
    -- go:SetActive(true)
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_BUILDING_LIST_CLOSE_CLICK, this.OnCloseClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_BUILDING_LIST_ITEM_CLICK, this.OnBuildingClick)

    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_BUILDING_LIST_BUILDING_TAB, this.OnChooseBuildingTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_BUILDING_LIST_FURNITURE_TAB, this.OnChooseFurnitureTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_BUILDING_LIST_DRAWING_TAB, this.OnChooseDrawingTabClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DO_BUILD, this.OnUpdateSelect)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CANCEL_BUILD, this.OnUpdateSelect)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAKE_BUILD, this.OnUpdateSelect)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_OPEN, this.ToCaptureScreenMode)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_DO, this.DoCaptureScreen)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_CLOSE, this.ExitCaptureScreenMode)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ExitCaptureScreenMode)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffect)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBuildingListCell)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_FurnitureLogo_Update, this.FurnitureLogo_Update)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.FIRST_CREATE_FURNITURE,this.OnHandleFirstAddFuture)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_PRINT_LIST_OPEN_CLOSE, this.OnShowHideClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BLUE_PRINT_CONDITION_CHANGE,this.OnShowDrawingDetailResp)
    
    

    this.cellCount = 0
    this.CellObj = {}
    this.CellIcon = {}
    this.CellLabel = {}
    this.CellSelectOuter = {}
    this.CellNeedItem = {}
    this.CellTaskGuideOuter={}

    -- UnityClassUtils.LogUtils.Debug("++++++++++++++++++++++++++On_OverUIElement")
    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement + this.On_OverUIElement
    EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp + this.OnMouseUp

    this.cellScrollView.onDragStarted = this.onDragStarted
    this.cellScrollView.onDragFinished = this.onDragFinished
end

function M.Initialize()
    this.currentCellID = 0
end

function M.OnShow(msg)
    this.obj.transform.localScale = Vector3.New((UnityEngine.Screen.width / UIItemOperationUtils.UIRootWidth) / 
        (UnityEngine.Screen.height / UIItemOperationUtils.UIRootHeight), 1, 1)

    this.FurnitureLogo_Update()
	
    local isHasChange = false
    if msg ~= nil and msg.data then
        if BuildModeMgr.CurBuildMode == 1 then
            this.OnChooseDrawingTabClick()
            isHasChange = true
            this.SetSelectCell(msg.data)
        else
            local itemConfig = UnityClassUtils.ItemConfig.GetConfig(msg.data)
            if itemConfig ~= nil then
                if itemConfig.Categry == 3 then
                    this.OnChooseFurnitureTabClick()
                    isHasChange = true
                    this.SetSelectCell(msg.data)
                    return
                elseif itemConfig.Categry == 4 then
                    this.OnChooseBuildingTabClick()
                    isHasChange = true
                    this.SetSelectCell(msg.data)
                    return
                end
            end
        end
    end
    if not isHasChange then
		if BuildModeMgr.CurBuildMode == 1 then
			this.OnChooseDrawingTabClick()
		elseif BuildModeMgr.CurBuildMode == 2 then
			this.OnChooseBuildingTabClick()
		else 
			this.OnChooseDrawingTabClick()
		end
        
    end
    this.ShowShareClickEffect()
end

function M.OnDestroy()
    this.Reset()
    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement - this.On_OverUIElement
    EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp - this.OnMouseUp

    this.cellScrollView.onDragStarted = this.cellScrollView.onDragStarted - this.onDragStarted
    this.cellScrollView.onDragFinished = this.cellScrollView.onDragFinished - this.onDragFinished
end

--reset
function M.Reset()
    this.builded = false

    BuildModeMgr.fingerIndex = -1
    EasyTouch.instance.autoUpdatePickedUI = this.autoUpdatePickedUI
    EasyTouch.instance.allowUIDetection = this.allowUIDetection
end

function M.FurnitureLogo_Update()
    this.tabBuildingCanBuild.gameObject:SetActive(PlayerItemMgr.Instance:CanBuildingItem())
    this.tabFurnitureCanBuild.gameObject:SetActive(UIItemOperationUtils.furnitureCellDatas.Count > 0)
    this.tabDrawingCanBuild.gameObject:SetActive(UnityClassUtils.BuildingBlueprintMgr.Instance:IsCanDoBuildDrawing())
end

function M.ShowShareClickEffect()
    this.photoBtn:SetActive(false)
    this.photomode:SetActive(false)
    if ShareRewardMgr:CheckRewardTime() then
        if false == this.shareEffect1.activeSelf then
            this.shareEffect1:SetActive(true)
        end
        if false == this.shareEffect2.activeSelf then
            this.shareEffect2:SetActive(true)
        end
    else
        if this.shareEffect1.activeSelf then
            this.shareEffect1:SetActive(false)
        end
        if this.shareEffect2.activeSelf then
            this.shareEffect2:SetActive(false)
        end
    end
end

--checkcount
function M.CheckCount()
    if this.currentCellID == nil then
        return false
    end
    this.cellData = this.furnitureDatas[this.keyIndex[this.currentCellID] - 1]
    if this.cellData == nil then
        return false
    end
    local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.cellData.m_ItemID)
    if itemConfig.Categry == 3 then
        local furnitureConfig = UnityClassUtils.FurnitureConfig.GetConfig(itemConfig.RelatedId)
        if furnitureConfig == nil then
            return true
        end
        local maxNum = furnitureConfig.MaxNum
        if UnityClassUtils.FurnitureMgr.Instance:GetFurnitureCount(this.cellData.m_ItemID) >= maxNum then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.FURNITURE_NUM_LIMIT, maxNum)
            end
            return false
        else
            return true
        end
    elseif itemConfig.Categry == 4 then
        -- 栅栏共用一个数量上限
        if itemConfig.Type == 4 then
            local maxNum = UnityClassUtils.GameConfig.BarsMax
            if UnityClassUtils.BuildingManager.Instance:GetBuildingCountByType(itemConfig.Type) >= maxNum then
                if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                    UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.FURNITURE_NUM_LIMIT, maxNum)
                end
                return false
            else
                return true
            end
        else
            local buildingConfig = UnityClassUtils.BuildingConfig.GetConfig(itemConfig.RelatedId)
            local maxNum = buildingConfig.MaxNum
            if UnityClassUtils.BuildingManager.Instance:GetBuildingCount(this.cellData.m_ItemID) >= maxNum then
                if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                    UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(ServerErrorCode.FURNITURE_NUM_LIMIT, maxNum)
                end
                return false
            else
                return true
            end
        end
    end
        
    return true
end

function M.CheckLevel()
    if this.currentCellID == nil then
        return false
    end
    this.cellData = this.furnitureDatas[this.keyIndex[this.currentCellID] - 1]
    if this.cellData == nil then
        return false
    end

    local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.cellData.m_ItemID)
    if (itemConfig == nil) then
        return false
    end
    if (itemConfig.BluePrintId > 0) then
        local blueprintConfig = UnityClassUtils.BlueprintConfig.GetConfig(itemConfig.BluePrintId)
        if (blueprintConfig == nil) then
            return false
        end

        local userLv = UnityClassUtils.HeroMgr.Instance:GetMaxHeroLevel()
        if (blueprintConfig.UnlockType == 1 and userLv < blueprintConfig.UnlockNum) then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000174", blueprintConfig.UnlockNum))
            end
            return false
        end
    end
        
    return true
end

function M.OnMouseUp(gesture)
    -- if (gesture.pickedUIElement == this.closeButton or gesture.pickedUIElement == this.tabFurniture or gesture.pickedUIElement == this.tabBuilding) then
    --     return
    -- end
    if (gesture.pickedUIElement == nil) then
        return
    end
    -- UnityClassUtils.LogUtils.Debug(">>>>>>>>>>>>>>gesture.pickedUIElement name:"..gesture.pickedUIElement.name)
    if (string.find(gesture.pickedUIElement.name, "FurnitureBuildingCell") == nil) then
        --只可以拖拽cell
        return
    end
    local offsetCellY = this.bgHeight - this.cellHeight--两个UI高度的差值
    --屏蔽点击松手的情况
    if (gesture.position.y - gesture.startPosition.y) < offsetCellY and (gesture.position.y - gesture.startPosition.y) > 0 then 
        --回到原位置
        TweenPosition.Begin(gesture.pickedUIElement, 0.3, Vector3.New(gesture.pickedUIElement.transform.localPosition.x,0,0))
    end 

end
function M.On_OverUIElement(gesture)
    if (gesture.pickedUIElement == nil) then
        return
    end
    -- UnityClassUtils.LogUtils.Debug(">>>>>>>>>>>>>>gesture.pickedUIElement name:"..gesture.pickedUIElement.name)
    if (string.find(gesture.pickedUIElement.name, "FurnitureBuildingCell") == nil) then
        --只可以拖拽cell
        return
    end
    -- if (gesture.pickedUIElement == this.closeButton or gesture.pickedUIElement == this.tabFurniture or gesture.pickedUIElement == this.tabBuilding) then
    --     return
    -- end
    
    local startPosition = gesture.startPosition--拖拽开始位置
    local currentPt = gesture.position--拖拽实时位置

    local offsetY = currentPt.y - startPosition.y--记录鼠标Y值偏移量,下面设置这个值也是cell的偏移量
    if offsetY > 0 then --判断是向上拖拽,为了屏蔽向下拖拽效果
        gesture.pickedUIElement.transform.localPosition = Vector3.New(gesture.pickedUIElement.transform.localPosition.x,
            offsetY, 0)
    end    
    local offsetCellY = this.bgHeight - this.cellHeight--两个UI高度的差值

    if (offsetY > offsetCellY and not this.builded ) then
        --屏蔽拖动轴
        this.tempDSV.scrollView:Press(false)

        --拖拽开始,隐藏操作图标
        --PanelManager.Close(PanelId.BUILDING_MENU,nil)
        --MessageManager.SendMessage(EventConstants.MESSAGE_BUILDINGMENU_CHANGE, false);

        this.currentCellID = tonumber((UnityClassUtils.StrSplit(gesture.pickedUIElement.name, "_"))[2])

        -- if this.currentCellID == nil then
        --     return
        -- end
        -- local cellData = this.furnitureDatas[this.currentCellID - 1]
        -- if cellData == nil then
        --     return 
        -- end

        --回到原位置
        TweenPosition.Begin(gesture.pickedUIElement, 0.3, Vector3.New(gesture.pickedUIElement.transform.localPosition.x,0,0))
        if (this.CheckCount() and this.CheckLevel()) then

            this.builded = true
            -- this.cellScrollView.disableDragIfFits = true
            -- EasyTouch.instance.enabledNGuiMode = false

            -- EasyTouch.instance.autoUpdatePickedObject = true
            -- EasyTouch.instance.autoSelect = true

            --bak
            --新建前先保存之前的操作
            BuildModeMgr:CancelBuild()
            this.autoUpdatePickedUI = EasyTouch.instance.autoUpdatePickedUI
            this.allowUIDetection = EasyTouch.instance.allowUIDetection

            EasyTouch.instance.autoUpdatePickedUI = true
            EasyTouch.instance.allowUIDetection = true

            BuildModeMgr.fingerIndex = gesture.fingerIndex
            BuildModeMgr.EnterMoveFurniture = true

            --EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement - this.On_OverUIElement
            --UnityClassUtils.LogUtils.Debug("currentPtx="..currentPt.x.."currentPty="..currentPt.y)
            if this.curChoosedTab == 1 then
                BuildModeMgr:StartBuild(this.cellData.m_ItemID,this.cellData.m_EquipUUID, currentPt)
            else
                BuildModeMgr:StartBuild(this.cellData.m_ItemID, currentPt)
            end
            --暂时删除这个物品并刷新panel,真正删除是松手后（放到C# StartBuild方法里了）
--            PlayerItemMgr.Instance:RemoveItem(this.cellData.m_ItemID)
        end
    end

end

local function LoadingCellObj(params)
    local wait = ResourceMgr.LoadResource(params[1], typeof(UnityClassUtils.GameObject), false)

    UnityClassUtils.yield(wait)
    this.cellCount = this.cellCount + 1
    local obj = UnityClassUtils.GameObject.Instantiate(wait.Resource)
    obj.name = params[3]
    obj.transform:SetParent(params[2])
    obj.transform.localScale = Vector3.one
    obj.transform.localPosition = Vector3.zero
    obj:SetActive(true)
    

    this.tempDSV = obj:AddComponent(typeof(UIDragScrollView))
    this.tempDSV.scrollView = this.cellScrollView

    table.insert(this.CellObj, this.cellCount, obj)
    table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "Spr_icon", UISprite))
    table.insert(this.CellLabel, this.cellCount, UIUtils.FindChildComponent(obj, "Label", UILabel))
    table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "Spr_select"))
    table.insert(this.CellNeedItem, this.cellCount, UIUtils.FindChildGo(obj, "NeedNumberBG"))
    table.insert(this.CellTaskGuideOuter, this.cellCount, UIUtils.FindChildGo(obj, "Prb_Effect_Prompt03"))
    this.CellSelectOuter[this.cellCount]:SetActive(false)
    this.CellTaskGuideOuter[this.cellCount]:SetActive(false)
--为什么要写两遍呢，还不是因为协程顺序不靠谱
    UIItemOperationUtils.InitBuildingCellInfo(this.keyIndex[this.cellCount], this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellNeedItem[this.cellCount],this.CellTaskGuideOuter[this.cellCount], this.furnitureDatas)
    this.cellParent:Reposition()
    if this.currentCellID ~= nil and #this.CellSelectOuter == this.currentCellID then
        this.CellSelectOuter[this.currentCellID]:SetActive(true)
    end
end

function M.CreateBuildingCell()
    -- UnityClassUtils.LogUtils.Debug(this.furnitureDatas.Count)
    local targetCellCount = 0
    -- keyIndex[i]
    this.keyIndex = {}
    if this.curChoosedTab ==1 then
        --建造蓝图的数量 等于item数量
        for i = 1, this.furnitureDatas.Count do
            if i == 1 or this.furnitureDatas[i - 1].m_EquipUUID ~= this.furnitureDatas[i - 2].m_EquipUUID then
                targetCellCount = targetCellCount + 1
                table.insert(this.keyIndex, targetCellCount, i)
            end
        end
        targetCellCount = this.furnitureDatas.Count
    else
        for i = 1, this.furnitureDatas.Count do
            if i == 1 or this.furnitureDatas[i - 1].m_ItemID ~= this.furnitureDatas[i - 2].m_ItemID then
                targetCellCount = targetCellCount + 1
                table.insert(this.keyIndex, targetCellCount, i)
            end
        end
    end
    
    if targetCellCount >= this.cellCount + 1 then
        for i = this.cellCount + 1, targetCellCount do
            if #this.CellObj >= i then  --table中没有key值才可以这么用
                this.cellCount = this.cellCount + 1
                this.CellObj[i]:SetActive(true)
                this.cellParent:Reposition()
            else
                CoroutineMgr.StartCoroutine(LoadingCellObj, {"Res/Prefab/GUI/Building/BuildingCell.prefab", this.cellParent.transform, string.format("FurnitureBuildingCell_%d", i)})
            end
        end
    --minus
    else
        if targetCellCount + 1 <= this.cellCount then
            for i = targetCellCount + 1, this.cellCount do
                this.CellObj[i]:SetActive(false)
            end
            this.cellCount = targetCellCount
        end
    end
end

function M.ResetBuildingListCell()
    this.CreateBuildingCell()

    for i = 1, this.cellCount do
        UIItemOperationUtils.InitBuildingCellInfo(this.keyIndex[i], this.CellIcon[i], this.CellLabel[i], this.CellNeedItem[i],this.CellTaskGuideOuter[i],this.furnitureDatas)
        
    end
end

function M.OnCloseClick(msg)
    -- UnityClassUtils.LogUtils.Debug("-----panel OnCloseClick ")
    BuildModeMgr:Exit(true)
    if(this.IsOnChat) then
        PanelManager.CheckShow(PanelId.CHAT_ON_PANEL)
    end
end

function M.OnBuildingClick(msg)
    -- [string "ZG3/GUI/Building/BuildingListPanel"]:367: attempt to index field 'bubbleMsgPanel' (a nil value)
    if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
        local lackMaterialItemId = 0
        local curCellID = tonumber((UnityClassUtils.StrSplit(msg.target.name, "_"))[2])
        local curCellData = this.furnitureDatas[this.keyIndex[curCellID] - 1]
        if curCellData ~= nil then
            local itemConfig = UnityClassUtils.ItemConfig.GetConfig(curCellData.m_ItemID)
            if itemConfig ~= nil and itemConfig.Categry == 4 then
                lackMaterialItemId = PlayerItemMgr.Instance:GetBuildLackItemId(itemConfig.Id)
            end
        end
        if lackMaterialItemId > 0 then
            local lackItemCfg = UnityClassUtils.ItemConfig.GetConfig(lackMaterialItemId)
            local lackItemName = Language.LanguageString.GetLang(lackItemCfg.Name)
            local msgContent = string.format(Language.LanguageString.GetLang("1000390"), lackItemName)
            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        else
            local msgContent = Language.LanguageString.GetLang("1000302")
            UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        end
    end

 --    this.preCellID = this.currentCellID
    -- this.currentCellID = tonumber((UnityClassUtils.StrSplit(msg.target.name, "_"))[2])
    -- if this.currentCellID == nil then
    --  return
    -- end
    -- local cellData = this.furnitureDatas[this.currentCellID - 1]
    -- if cellData == nil then
    --  return 
    -- end
    -- UnityClassUtils.LogUtils.Debug(cellData.m_ItemID)
    -- BuildModeMgr:StartBuild(cellData.m_ItemID,nil)
    
 --    if (this.CellSelectOuter[this.preCellID] ~= nil) then
 --        this.CellSelectOuter[this.preCellID]:SetActive(false)
 --    end
    
 --    if (this.CellSelectOuter[this.currentCellID] ~= nil) then
 --        this.CellSelectOuter[this.currentCellID]:SetActive(true)
 --    end
    --点击上弹效果  
    CoroutineMgr.StartCoroutine(M.OnPlayTwwen,msg.target)
end
function M.OnPlayTwwen(target)
    -- 播放twwenpostion动画
    local speed = 0.3
    local targetPos = target.transform.localPosition
    local targetVec1 = Vector3.New(targetPos.x,50,0)
    local targetVec2 = Vector3.New(targetPos.x,0,0)
    local tweenBegin = TweenPosition.Begin(target, speed, targetVec1)
    yield(WaitableUtils.WaitTime(0.2))
    TweenPosition.Begin(target, speed, targetVec2)
end

function M.OnUpdateSelect(msg)
    -- UnityClassUtils.LogUtils.Debug("-----panel OnUpdateSelect ")
    local cellSelectOuter = this.CellSelectOuter[this.currentCellID]
    if (cellSelectOuter ~= nil) then
        cellSelectOuter:SetActive(false)
    end
    this.Reset()
end

function M.SetSelectCell(itemID)
    
    if BuildModeMgr.CurBuildMode == 3 then
        for i = 1, this.furnitureDatas.Count do
            if this.furnitureDatas[i - 1].m_EquipUUID == itemID then
                this.currentCellID = i
            end
        end
    else
        for i = 1, this.furnitureDatas.Count do
            if this.furnitureDatas[i - 1].m_ItemID == itemID then
                this.currentCellID = i
            end
        end
    end 
    if this.currentCellID == nil then
        UnityClassUtils.LogUtils.Debug("[BuildingListPanel] Error no data of "..itemID)
    end
end
function M.onDragStarted()
    this.startPos = this.cellScrollView.gameObject.transform.localPosition
end

function M.onDragFinished()
    --横向
    if (this.cellScrollView.shouldMoveHorizontally == false) then
        --UIScrollView.DragEffect.MomentumAndSpring 2
        if (this.cellScrollView.dragEffect == 2) then

            --往上拽的不需要处理.
            local endPos = this.cellScrollView.gameObject.transform.localPosition
            if (endPos.y - this.startPos.y > 0) then
                return
            end
            if ( this.startPos.x - endPos.x > 0) then
                return
            end

            --Spring back into place
            --先让立即恢复原来的逻辑位置，再开始走SpringPanel 回到顶部
            this.cellScrollView:RestrictWithinBounds(true, true, false)

            SpringPanel.Begin(this.cellScrollView.gameObject, this.startPos, 10)

        end
    end
end

function M.OnChooseBuildingTabClick()
    if this.curChoosedTab == 2 then
        return
    end

    this.curChoosedTab = 2
    BuildModeMgr.CurBuildMode = 2
    this.furnitureDatas = UIItemOperationUtils.buildingCellDatas
    this.ResetBuildingListCell()
    this.OnChangeTabId(2)
end

function M.OnChooseFurnitureTabClick()
    if this.curChoosedTab == 3 then
        return
    end

    this.curChoosedTab = 3
    BuildModeMgr.CurBuildMode = 3
    this.furnitureDatas = UIItemOperationUtils.furnitureCellDatas
    this.ResetBuildingListCell()
    this.OnChangeTabId(3)
end

function M.OnChooseDrawingTabClick()
    if this.curChoosedTab == 1 then
        return
    end
    this.curChoosedTab = 1
    BuildModeMgr.CurBuildMode = 1
    this.furnitureDatas = UIItemOperationUtils.drawingCellDatas
    this.ResetBuildingListCell()
    this.OnChangeTabId(1)
end

function M.OnChangeTabId(id)
    local select = id ==2
    this.tabBuildingUnselect.gameObject:SetActive(not select)
    this.tabBuildingSelect.gameObject:SetActive(select)

    select = id ==3
    this.tabFurnitureUnselect.gameObject:SetActive(not select)
    this.tabFurnitureSelect.gameObject:SetActive(select)

    select = id ==1
    this.tabDrawingUnselect.gameObject:SetActive(not select)
    this.tabDrawingSelect.gameObject:SetActive(select)
    this.OnShowDrawingDetail(false)
    
end

function M.OnShowDrawingDetailResp()
    this.OnShowDrawingDetail(true)
end

function M.OnShowDrawingDetail(isShowAnim)
    --if(this.curChoosedTab ~=3) then
        --this.drawingNoviceBG.gameObject:SetActive(false)
        --return
    --end
    --策划说 有地上有蓝图建筑就显示
    --顺便更新下小红点
    this.FurnitureLogo_Update() 
    local curDrawing = UnityClassUtils.BuildingBlueprintMgr.Instance:GetCurBuildBlueprint()
    if(curDrawing == nil) then
        this.drawingNoviceBG.gameObject:SetActive(false)
        return 
    end
    this.drawingNoviceBG.gameObject:SetActive(true)
    this.ShowDrawingStateDetail(curDrawing, isShowAnim)
end

function M.ToCaptureScreenMode(msg)
    BuildModeMgr.EnterShareMode = true
    if this.bottomNode.activeSelf then
        this.bottomNode:SetActive(false)
    end
    if false == this.photomode.activeSelf then
        this.photomode:SetActive(true)
    end
end

function M.DoCaptureScreen(msg)
    if this.photomode.activeSelf then
        this.photomode:SetActive(false)
    end
    PanelManager.CheckShow(PanelId.INSTAGRAM_PANEL, nil) 
end

function M.ExitCaptureScreenMode(msg)
    BuildModeMgr.EnterShareMode = false
    if false == this.bottomNode.activeSelf then
        this.bottomNode:SetActive(true)
    end
    if this.photomode.activeSelf then
        this.photomode:SetActive(false)
    end
end

function M.OnHandleFirstAddFuture(msg)
    local addBuildingBase = msg.Body
    if nil ~= addBuildingBase then
        local itemId =addBuildingBase:GetItemId()
        local itemCfg = UnityClassUtils.ItemConfig.GetConfig(itemId)
        if itemCfg ~= nil then
            if itemId == UnityClassUtils.GameConfig.UnlockChatFurniture then
                this.IsOnChat=true
            end
        end
    end
end

function M.ShowDrawingStateDetail(curDrawing, isShowAnim)
    local itemId = curDrawing:GetItemId()
    local itemCfg = UnityClassUtils.ItemConfig.GetConfig(itemId)
    this.drawingTitleLabel.text = UnityClassUtils.LanguageString.GetLang(itemCfg.Name)
    local childCount = this.drawingCellsNode.transform.childCount
    
    local lst = curDrawing:GetNeedConditionLst()
    --todo 计算当前的建设状态
    local totalOwnCnt =0
    local totalNeedCnt =0
    
    local size = lst.Count
    for i=0,size-1 do
        local CellGO = nil
        if (i <= childCount -1) then
            --之前有，直接复用
            CellGO = this.drawingCellsNode.transform:GetChild(i).gameObject
        else
            CellGO = NGUITools.AddChild(this.drawingCellsNode, this.drawingCellTemplate)
        end
        
        if (not CellGO.activeSelf) then
            CellGO:SetActive(true)
        end
        this.SetDrawingCellState(CellGO, lst[i].ItemId,lst[i].OwnCnt, lst[i].NeedCnt, isShowAnim)
        totalOwnCnt = totalOwnCnt + lst[i].OwnCnt
        totalNeedCnt = totalNeedCnt + lst[i].NeedCnt
    end

    if (size < childCount) then
        --需要把多余的隐藏
        for j=size,childCount-1 do
            local CellGO = this.drawingCellsNode.transform:GetChild(j).gameObject
            if (CellGO.activeSelf) then
                CellGO:SetActive(false)
            end
        end
    end
    this.drawingCellGrid:Reposition()

    --todo 总进度的显示
    if isShowAnim == true then
        local anim = UIUtils.FindChildComponent(this.drawingNumberLabel, "", TweenScale)
        local oldTotalOwnCnt = UnityClassUtils.StrSplit(this.drawingNumberLabel.text, "/")
        if anim ~= nil and oldTotalOwnCnt[1] ~= nil and tonumber(oldTotalOwnCnt[1]) ~= nil and totalOwnCnt > tonumber(oldTotalOwnCnt[1]) then
            anim:ResetToBeginning()
            anim:PlayForward()
        end
    end

    this.drawingNumberLabel.text = totalOwnCnt.."/"..totalNeedCnt
    if (totalOwnCnt >= totalNeedCnt) then
        this.drawingNumberLabel.color = Color.New(120/255, 243/255, 133/255)
    else
        this.drawingNumberLabel.color = Color.New(221/255, 82/255, 82/255)
    end
end

function M.SetDrawingCellState(go, itemId, owneNum, configNum, isShowAnim)
    
    local PropSpr = UIUtils.FindChildComponent(go, "Prop", UISprite)
    local PropLbl = UIUtils.FindChildComponent(go, "NumberLabel", UILabel)
    local NameLbl = UIUtils.FindChildComponent(go, "NameLabel", UILabel)

    local itemConfig = UnityClassUtils.ItemConfig.GetConfig(itemId)

    if isShowAnim == true then
        local anim = UIUtils.FindChildComponent(PropLbl, "", TweenScale)
        local oldOwneNum = UnityClassUtils.StrSplit(PropLbl.text, "/")
        if anim ~= nil and oldOwneNum[1] ~= nil and tonumber(oldOwneNum[1]) ~= nil and owneNum > tonumber(oldOwneNum[1]) then
            anim:ResetToBeginning()
            anim:PlayForward()
        end
    end

    UnityClassUtils.SetSprite(PropSpr, itemConfig.Id)
    PropLbl.text = owneNum.."/"..configNum
    NameLbl.text = UnityClassUtils.LanguageString.GetLang(itemConfig.Name)
    if (owneNum >= configNum) then
        PropLbl.color = Color.New(120/255, 243/255, 133/255)
    else
        PropLbl.color = Color.New(221/255, 82/255, 82/255)
    end

end

function M.OnSendMessage(go)
    --tween end callback
    -- UnityClassUtils.LogUtils.Debug("-----panel task OnSendMessage ")
    this.isTweening = false
    if (this.drawingCloseSprGO.activeSelf) then
        this.drawingCloseSprGO:SetActive(false)
        this.drawingOpenSprGO:SetActive(true)
    else
        this.drawingCloseSprGO:SetActive(true)
        this.drawingOpenSprGO:SetActive(false)
    end
end

function M.OnShowHideClick(msg)
    -- UnityClassUtils.LogUtils.Debug("-----panel OnShowHideClick ")
    if (this.isTweening or this.drawingTweenPosition == nil) then
        return
    end
    this.isTweening = true

    local playForward = this.drawingCloseSprGO.activeSelf  --true->close
    this.drawingTweenPosition:Play(playForward)
end

return BuildingListPanel