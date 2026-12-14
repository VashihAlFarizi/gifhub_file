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

local SpecialBlueprintPanel = 
{
    FIRST_OBJ_NUM = 6,
    SECOND_OBJ_NUM = 8,
    THIRD_OBJ_NUM = 10,
    FORTH_OBJ_NUM = 12,
    DOUBLE_CLICK_LIMIT_TIME = 0.3,
    doubleClickTime = 0.3,
    BASE_PLAYER_DISP_CELL_NUM = 8,
}
local M = SpecialBlueprintPanel
local this = SpecialBlueprintPanel

function M.Awake(go)
--Button
    this.obj = go
    this.UpdateButtonSprite = UIUtils.FindChildComponent(go, "BuildButton", UISprite)
    this.UpdateButtonLabel = UIUtils.FindChildComponent(go, "BuildButton/BuildLabel", UILabel)

--Title
    this.FurnitureIcon = UIUtils.FindChildComponent(go, "TitleText/IconRadio", UISprite)
    this.FurnitureLabel = UIUtils.FindChildComponent(go, "TitleText/RadioStantionLabel", UILabel)
    --差点起名叫"我也不知道什么用Label"了，忍住，少吐槽！
    this.BlueprintsLabel = UIUtils.FindChildComponent(go, "TitleText/BlueprintsLabel", UILabel)
    --this.MaterialLabel = UIUtils.FindChildComponent(go, "TitleText/MateralBG/MaterialLabel", UILabel)

--center    
    -- this.BlueprintPropGray = UIUtils.FindChildComponent(go, "BlueprintPropGray", UISprite)
    this.BlueprintPropLight = UIUtils.FindChildComponent(go, "BlueprintBG", UISprite)
    
--Item
    this.CellObjTable = {}
    this.CellItemIconTable = {}
    -- this.CellAddIconTable = {}
    this.CellNeedLabelTable = {}
    this.CellHaveLabelTable = {}
    this.CellUpdateData = {}    --解析存一下喽，在OnShow里面
    this.IsCellFull = {false, false, false, false, false, false, false, false, false, false, false, false}
    
    this.CellDispParent = nil
    this.SixCellObj = UIUtils.FindChildGo(go, "FourStates/Six")
    this.EightCellObj = UIUtils.FindChildGo(go, "FourStates/Eight")
    this.TenCellObj = UIUtils.FindChildGo(go, "FourStates/Ten")
    this.TwelveCellObj = UIUtils.FindChildGo(go, "FourStates/Twelve")

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SBP_CLOSE, this.OnButtonBackClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SBP_UPDATE, this.OnButtonUpdateClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SBP_ADD, this.OnCellButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SBP_SPLIT, this.OnSplitButtonClick)
    
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SBP_ADD_CALLBACK, this.OnAddCallback)
    --可以的呀咱，居然预先想好了背包可能公用的消息
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_BOX_RESET_CELL, this.ResetCellNumHandle)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)

--left Item disp
    this.cellCount = 0
    this.CellUpdatePlayerData = {}
    this.PlayerItemObjTemplete = UIUtils.FindChildGo(go, "DragPanel/CellTemplate")
    this.dragItemIcon = UIUtils.FindChildComponent(go, "DragPanel/DragItemIcon", UISprite)
    this.PlayerItemPanel = UIUtils.FindChildComponent(go, "Bag/PocketBG/Player", UIPanel)
    this.PlayerItemScrollView = UIUtils.FindChildComponent(go, "Bag/PocketBG/Player", UIScrollView)
    this.cellSpringPanel = UIUtils.FindChildComponent(go, "Bag/PocketBG/Player", SpringPanel)
    this.PlayerItemGrid = UIUtils.FindChildComponent(go, "Bag/PocketBG/Player/Table", UIGrid)
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, true}

    this.PlayerCellObj = {}
    this.PlayerCellBG = {}
    this.PlayerCellIcon = {}
    this.PlayerCellNum = {}
    this.PlayerCellSelectOuter = {}
end

function M.Initialize()

end

function M.OnShow(msg)
    if msg.Body == nil then
        UnityClassUtils.LogUtils.Debug("[SpecialBlueprintPanel] None or Error msg data")
        this.OnButtonBackClick()
        return
    end
    this.furnitureID = msg.Body
    this.furnitureData = UnityClassUtils.FurnitureMgr.Instance:GetUserFurnitureByID(this.furnitureID)
    this.itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.furnitureData.itemId)
    this.furnitureConfig = UnityClassUtils.FurnitureConfig.GetConfig(this.itemConfig.RelatedId)
    this.CellDatas = UnityClassUtils.FurnitureItemMgr.Instance:GetItemsDataByFurnitureID(this.furnitureID)
    this.isUpdateButtonUseable = false

    this.FurnitureLabel.text = UnityClassUtils.LanguageString.GetLang(this.itemConfig.Name)
    this.BlueprintsLabel.text = UnityClassUtils.LanguageString.GetLang(this.furnitureConfig.Desc)

    this.UpdateButtonLabel.text = UnityClassUtils.LanguageString.GetLang(this.furnitureConfig.ButtonText)
    this.FurnitureIcon.spriteName = this.furnitureConfig.UIIcon
    -- this.BlueprintPropGray.spriteName = this.furnitureConfig.RepairIcon
    this.BlueprintPropLight.spriteName = this.furnitureConfig.RepairIcon


--Data
    this.ParseCellUpdateData()

    if #this.CellUpdateData <= this.FIRST_OBJ_NUM then
        this.CellTargetNum = this.FIRST_OBJ_NUM
        this.CellTargetObj = this.SixCellObj
    elseif #this.CellUpdateData <= this.SECOND_OBJ_NUM then
        this.CellTargetNum = this.SECOND_OBJ_NUM
        this.CellTargetObj = this.EightCellObj
    elseif #this.CellUpdateData <= this.THIRD_OBJ_NUM then
        this.CellTargetNum = this.THIRD_OBJ_NUM
        this.CellTargetObj = this.TenCellObj
    else
        this.CellTargetNum = this.FORTH_OBJ_NUM
        this.CellTargetObj = this.TwelveCellObj
    end

--Obj
    if not this.SixCellObj.activeSelf == (this.CellTargetNum == this.FIRST_OBJ_NUM) then
        this.SixCellObj:SetActive(this.CellTargetNum == this.FIRST_OBJ_NUM)
    end
    if not this.EightCellObj.activeSelf == (this.CellTargetNum == this.SECOND_OBJ_NUM) then
        this.EightCellObj:SetActive(this.CellTargetNum == this.SECOND_OBJ_NUM)
    end
    if not this.TenCellObj.activeSelf == (this.CellTargetNum == this.THIRD_OBJ_NUM) then
        this.TenCellObj:SetActive(this.CellTargetNum == this.THIRD_OBJ_NUM)
    end
    if not this.TwelveCellObj.activeSelf == (this.CellTargetNum == this.FORTH_OBJ_NUM) then
        this.TwelveCellObj:SetActive(this.CellTargetNum == this.FORTH_OBJ_NUM)
    end

    for i = 1, this.CellTargetNum do
        local tempCell = UIUtils.FindChildGo(this.CellTargetObj, "BlueprintCell_"..i)
        table.insert(this.CellObjTable, i, tempCell)
        table.insert(this.CellItemIconTable, i, UIUtils.FindChildComponent(tempCell, "BlueprintCellBG/NeedProp", UISprite))
        --table.insert(this.CellAddIconTable, i, UIUtils.FindChildGo(tempCell, "BlueprintCellBG/PropAdd"))
        table.insert(this.CellNeedLabelTable, i, UIUtils.FindChildComponent(tempCell, "BlueprintCellBG/NumberBG/NeedLabel", UILabel))
        table.insert(this.CellHaveLabelTable, i, UIUtils.FindChildComponent(tempCell, "BlueprintCellBG/NumberBG/HaveLabel", UILabel))
    end
    this.ResetCellIcon()
    this.ResetPlayerItem()
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end


function M.Update()
    if nil ~= this.featureCellID and this.featureCellID <= #this.CellUpdatePlayerData then
        if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
            this.doubleClickTime = this.doubleClickTime + Time.deltaTime
        else
            if this.isClickShowTips then
                this.isClickShowTips = false
                if this.IsBagCell 
                    and nil ~= this.CellUpdatePlayerData 
                    and #this.CellUpdatePlayerData > 0 
                    and nil ~= this.currentSelectCell 
                    and this.currentCellID ~= nil
                    and #this.PlayerCellIcon >= this.currentCellID
                    and this.CellUpdatePlayerData[this.currentCellID] ~= nil then
                    PanelManager.CheckShow(PanelId.TIPS, {this.CellUpdatePlayerData[this.currentCellID][1] ,
                        this.currentSelectCell.parent.position, this.PlayerCellIcon[this.currentCellID].width, this.PlayerCellIcon[this.currentCellID].height})
                end
            end
        end

        if this.commonJudgeTable[1] and (this.isPointerOnPanel or this.featureCellID ~= nil or this.featureCellID ~= -1) then
            if not this.commonJudgeTable[2] then
                if this.featureSelectCell == nil or this.featureCellID == nil then
                    this.commonJudgeTable[2] = true
                    this.commonJudgeTable[3] = false
                else
                    if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
                        this.commonJudgeTable[2], this.commonJudgeTable[3] = UIItemOperationUtils.JudgeDragOrMove(this.featureSelectCell, this.finger)
                    end

                    if not this.IsBagCell then
                        
                    else
                        if this.commonJudgeTable[3] then
                            UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
                            if this.featureSelectCell ~= this.currentSelectCell then
                                this.FeatureReplaceCurrentCell()
                            end
                            UnityClassUtils.SetSprite(this.dragItemIcon, this.CellUpdatePlayerData[this.currentCellID][1])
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
                    if this.isPointerOnPanel and #this.PlayerCellObj > this.BASE_PLAYER_DISP_CELL_NUM then
                        UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.PlayerItemPanel, this.finger)
                        --this.cellScrollView:UpdateScrollbars(true)
                    end
                else --drag
                    if nil ~= this.currentSelectCell then
                        if this.IsBagCell then
                            UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.PlayerCellIcon[this.currentCellID], this.PlayerCellNum[this.currentCellID], nil)
                        end
                    end
                end
            end
        end
    end
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.HandleTouchStart()
    if nil ~= this.finger then
        return
    end
    --this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便
    --假装工作台没有选中框
    this.startPanelPos = this.PlayerItemPanel.transform.localPosition 
    this.startPanelOffest = this.PlayerItemPanel.clipOffset

    this.commonJudgeTable, this.startPos = UIItemOperationUtils.HandleTouchStart(nil)

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.PlayerItemPanel}, this.startPos)
    if this.isPointerOnPanel then
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.PlayerCellIcon)
        this.IsBagCell = true
    else
        this.IsBagCell = false
    end

    if this.featureSelectCell ~= nil then
        this.finger = 0
    end
end

function M.HandleTouchUp()
    this.commonJudgeTable[1] = false
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false
    this.PlayerItemScrollView.enabled = false
    if this.finger == nil then
        return
    end
    this.upPos = UIItemOperationUtils.GetTouchPosition(this.finger)
    if this.IsBagCell then
        -- UnityClassUtils.LogUtils.Debug("HandleTouchUp~~~~~~~~~~~~~"..#this.CellItemIconTable)

        this.pointerUpCell, this.pointerUpCellParent, this.pointerUpCellID, this.isStartTouch 
            = UIItemOperationUtils.SetCurrentSelectCell(this.upPos, this.CellItemIconTable)
        -- UnityClassUtils.LogUtils.Debug(this.pointerUpCell)
        -- UnityClassUtils.LogUtils.Debug(this.pointerUpCellID)
        -- UnityClassUtils.LogUtils.Debug(this.isStartTouch)
        -- UnityClassUtils.LogUtils.Debug(this.commonJudgeTable[3])
        if this.commonJudgeTable[3] then
            if nil ~= this.pointerUpCell then     --这里还需要对应的条件,id之类的
                this.MoveBoxToSBPP(this.pointerUpCellID)
            end
        UIItemOperationUtils.HandleTouchUp(nil, this.commonJudgeTable[3], this.dragItemIcon, 
            this.PlayerCellIcon[this.currentCellID], this.PlayerCellNum[this.currentCellID])
        end
    else
        
    end

    if this.commonJudgeTable[3] then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drop")
    elseif not this.tempHasMoved then
        if this.IsBagCell and this.featureCellID <= UIItemOperationUtils.cellDatas.Count then
            UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
        end
    end

    if this.IsBagCell then
        if this.tempHasMoved then

        else 
            if this.featureSelectCell ~= this.currentSelectCell then
                this.isClickShowTips = false
                this.FeatureReplaceCurrentCell()
            elseif this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
                this.isClickShowTips = false
                this.doubleClickTime = 0
                if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
                    this.DoubleClickMove()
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

function M.MoveBoxToSBPP(targetCellID, targetCellNum)
    if #this.CellUpdatePlayerData < this.currentCellID then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    if #this.CellUpdateData < targetCellID then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdatePlayerData[this.currentCellID][1])
    if tempItemConfig.Categry == 2 then
        if this.CellUpdatePlayerData[this.currentCellID][1] == this.CellUpdateData[targetCellID][1] then
            this.AddItemToSBPP(this.CellUpdatePlayerData[this.currentCellID][2], 1)
        end
    else
        local tempMoveNum = this.CellUpdatePlayerData[this.currentCellID][2]
        if nil ~= targetCellNum then
            tempMoveNum = targetCellNum
        end
        if this.CellUpdatePlayerData[this.currentCellID][1] == this.CellUpdateData[targetCellID][1] then
            local tempAddNum = this.CalculateAddNum(tempMoveNum, targetCellID)
            this.AddItemToSBPP(this.CellUpdatePlayerData[this.currentCellID][1], tempAddNum)
        end
    end
end

function M.DoubleClickMove()
    if #this.CellUpdatePlayerData < this.currentCellID then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    for i = 1, #this.CellUpdateData do
        if this.CellUpdatePlayerData[this.currentCellID][1] == this.CellUpdateData[i][1] then
            local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdatePlayerData[this.currentCellID][1])
            if tempItemConfig.Categry == 2 then
                this.AddItemToSBPP(this.CellUpdatePlayerData[this.currentCellID][2], 1)
            else
                local tempAddNum = this.CalculateAddNum(this.CellUpdatePlayerData[this.currentCellID][2], i)
                this.AddItemToSBPP(this.CellUpdatePlayerData[this.currentCellID][1], tempAddNum)
            end
            break
        end
    end
end

function M.AddItemToSBPP(itemID, itemCount)
    if itemCount <= 0 then
        return
    end
    local pickItemTable = {}
    local itemSpec = common.ItemSpec.New()
    itemSpec.itemId = itemID
    itemSpec.itemCount = itemCount
    table.insert(pickItemTable, itemSpec)
    UnityClassUtils.FurnitureItemMgr.Instance:ItemMoveMessage(pickItemTable, this.furnitureID + 1, 1, 0)
end

function M.CalculateAddNum(haveNum, targetItemID)
    if #this.CellNeedLabelTable < targetItemID or #this.CellHaveLabelTable < targetItemID then
        UnityClassUtils.LogUtils.Debug("")
        return 0
    end
    -- print(this.CellUpdateData[targetItemID][2])
    -- print(this.CellHaveLabelTable[targetItemID].text)
    local tempDeltaNeedNum = this.CellUpdateData[targetItemID][2] - tonumber(this.CellHaveLabelTable[targetItemID].text)
    if tempDeltaNeedNum >= haveNum then
        return haveNum
    else
        return tempDeltaNeedNum
    end
end

function M.FeatureReplaceCurrentCell()
    if this.featureCellID < 0 then
        return 
    end
    if this.IsBagCell then
        if this.featureCellID > #this.CellUpdatePlayerData then
            return
        end
    end
    if this.currentCellID ~= nil and this.currentCellID ~= -1 then
        if #this.PlayerCellSelectOuter >= this.currentCellID and this.PlayerCellSelectOuter[this.currentCellID].activeSelf then
            this.PlayerCellSelectOuter[this.currentCellID]:SetActive(false)
        end
    end

    if this.IsBagCell then
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.PlayerCellIcon[this.featureCellID].transform
        --this.JudgeCellItemSplittable()

        this.currentSelectCellParent = this.currentSelectCell.parent

        this.PlayerCellSelectOuter[this.currentCellID]:SetActive(true)
    else
    end
end

function M.JudgeParseCellData()
    if nil == this.CellUpdateData then
        this.ParseCellUpdateData()
    end
    if #this.CellUpdateData ~= this.CellTargetNum then
        UnityClassUtils.LogUtils.Debug("[SpeicalBlueprintPanel] this.CellUpdateData num is incorrect : "..#this.CellUpdateData)
        this.OnButtonBackClick()
        return false
    end
    return true
end

function M.ParseCellUpdateData()
    this.CellUpdateData = {}
    local tempCellUpdateStrs = UnityClassUtils.StrSplit(this.furnitureConfig.UpgradeStuff, ";")
    for i = 1, #tempCellUpdateStrs do
        local strsTable = UnityClassUtils.StrSplit(tempCellUpdateStrs[i], ",")
        if #strsTable < 2 then
            UnityClassUtils.LogUtils.Debug("")
            if strsTable[1] == nil then
                strsTable[1] = "-1"
            end
            if strsTable[2] == nil then
                strsTable[2] = "1"
            end
        end
        local numsTable = {tonumber(strsTable[1]), tonumber(strsTable[2])}
        table.insert(this.CellUpdateData, i, numsTable)
    end
end

--this.CellObjTable, this.CellItemIconTable, this.CellNeedLabelTable
function M.ResetCellIcon()
    if not this.JudgeParseCellData() then
        return
    end
    for i = 1, #this.CellUpdateData do
        local tempCellItemData = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdateData[i][1])
        if nil == tempCellItemData then
            if this.CellObjTable[i].activeSelf then
                this.CellObjTable[i]:SetActive(false)
            end
        else
            if not this.CellObjTable[i].activeSelf then
                this.CellObjTable[i]:SetActive(true)
            end
            UnityClassUtils.SetSprite(this.CellItemIconTable[i], this.CellUpdateData[i][1])
            this.CellNeedLabelTable[i].text = "/"..this.CellUpdateData[i][2]
        end
    end
    this.ResetCellNum()
end

function M.ResetPlayerItem()
    --之前调用过ResetCellNum了
    this.CreatePlayerCell()
    if this.cellCount > 0 then
        for i = 1, this.cellCount do
            this.InitCellInfo(i)
        end
    end
end

function M.CreatePlayerCell()
    --之前调用过ResetCellNum了
    this.RefreshPlayerData()
    local targetCellNum = this.BASE_PLAYER_DISP_CELL_NUM
    if this.BASE_PLAYER_DISP_CELL_NUM < #this.CellUpdatePlayerData then
        targetCellNum = math.ceil(#this.CellUpdatePlayerData / 2) * 2
    end

    -- UnityClassUtils.LogUtils.Debug("targetCellNum : "..targetCellNum)
    -- UnityClassUtils.LogUtils.Debug("this.cellCount : "..this.cellCount)
    if targetCellNum >= this.cellCount + 1 then
        for i = this.cellCount + 1, targetCellNum do
            --因为要+的是下一个Obj，所以是+1
            if #this.PlayerCellObj >= i then  --table中没有key值才可以这么用
                this.cellCount = this.cellCount + 1
                this.PlayerCellObj[i]:SetActive(true)
                this.PlayerItemGrid:Reposition()
            else
                this.cellCount = this.cellCount + 1
                local obj = NGUITools.AddChild(this.PlayerItemGrid.gameObject, this.PlayerItemObjTemplete)
                obj.name = string.format("Cell%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)

                table.insert(this.PlayerCellObj, this.cellCount, obj)
                table.insert(this.PlayerCellBG, this.cellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                --table.insert(this.CellEndurance, this.cellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.PlayerCellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.PlayerCellNum, this.cellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.PlayerCellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                this.PlayerCellSelectOuter[this.cellCount]:SetActive(false)

                this.PlayerCellBG[this.cellCount].color = UnityClassUtils.ColorBagEmpty
                this.PlayerItemGrid:Reposition()
            end
        end
    --minus
    else
        if targetCellNum + 1 <= this.cellCount then
            for i = #this.CellUpdatePlayerData + 1, this.cellCount do
                this.PlayerCellObj[i]:SetActive(false)
                this.PlayerCellBG[i].color = UnityClassUtils.ColorBagEmpty
            end
            this.cellCount = #this.CellUpdatePlayerData
        end
    end
end

function M.RefreshPlayerData()
    --之前调用过ResetCellNum了
    this.CellUpdatePlayerData = {}
    for i = 1, UIItemOperationUtils.cellDatas.Count do
        --分堆
        --if i == 1 or UIItemOperationUtils.cellDatas[i - 1].m_ItemID ~= UIItemOperationUtils.cellDatas[i - 2].m_ItemID then
        for j = 1 , #this.CellUpdateData do
            if j <= #this.IsCellFull and not this.IsCellFull[j] and this.CellUpdateData[j][1] == UIItemOperationUtils.cellDatas[i - 1].m_ItemID then
                local numsTable = nil
                if UIItemOperationUtils.cellDatas[i - 1].m_ItemCategry == 2 then
                    numsTable = {UIItemOperationUtils.cellDatas[i - 1].m_ItemID, UIItemOperationUtils.cellDatas[i - 1].m_EquipUUID}
                else
                    numsTable = {UIItemOperationUtils.cellDatas[i - 1].m_ItemID, UIItemOperationUtils.cellDatas[i - 1].m_ItemCount}
                end
                table.insert(this.CellUpdatePlayerData, numsTable)
                break
            end
        end
        --end
    end

end

function M.InitCellInfo(cellID)
    if #this.CellUpdatePlayerData < cellID then
        this.PlayerCellBG[cellID].color = UnityClassUtils.ColorBagEmpty
        this.PlayerCellIcon[cellID].spriteName = ""
        this.PlayerCellNum[cellID].text = ""
        if this.PlayerCellSelectOuter[cellID].activeSelf then
            this.PlayerCellSelectOuter[cellID]:SetActive(false)
        end
        return
    end
    local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdatePlayerData[cellID][1])
    if nil == itemConfig then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    this.PlayerCellBG[cellID].color = UnityClassUtils.ColorWhite
    UnityClassUtils.SetSprite(this.PlayerCellIcon[cellID], this.CellUpdatePlayerData[cellID][1])
    if itemConfig.Categry == 2 then
        this.PlayerCellNum[cellID].text = 1
    else
        this.PlayerCellNum[cellID].text = this.CellUpdatePlayerData[cellID][2]
    end
end

function M.ResetCellNumHandle()
    this.CellDatas = UnityClassUtils.FurnitureItemMgr.Instance:GetItemsDataByFurnitureID(this.furnitureID)
    this.ResetCellNum()
    this.ResetPlayerItem()
end

--this.CellHaveLabelTable, this.CellAddIconTable, this.CellItemIconTable
function M.ResetCellNum()
    if not this.JudgeParseCellData() then
        return
    end
    local tempNeedTotleNum = 0
    local tempHaveTotleNum = 0

    for i = 1, #this.CellUpdateData do
        --有数据再填的喽，没数据直接跳过。之前，把isCellFull标记改一下
        if this.CellUpdateData[i][1] > 0 then
            local tempHaveNum = 0
            for j = 1, this.CellDatas.Count do
                if this.CellUpdateData[i][1] == this.CellDatas[j - 1].m_ItemID then
                    tempHaveNum = this.CellDatas[j - 1].m_ItemCount
                    break
                end
            end
            if tempHaveNum > this.CellUpdateData[i][2] then
                UnityClassUtils.LogUtils.Debug("[SpecialBlueprintPanel] Error : GetMore item num than needed : "..this.CellUpdateData[i][1])
                tempHaveNum = this.CellUpdateData[i][2]
            elseif tempHaveNum < 0 then
                UnityClassUtils.LogUtils.Debug("[SpecialBlueprintPanel] Error : GetLess item num than 0 : "..this.CellUpdateData[i][1])
                tempHaveNum = 0
            end

            local anim = UIUtils.FindChildComponent(this.CellHaveLabelTable[i].transform.parent, "", TweenScale)
            local oldTempHaveNum = tonumber(this.CellHaveLabelTable[i].text)
            if anim ~= nil and oldTempHaveNum ~= nil and tempHaveNum > oldTempHaveNum then
                anim:ResetToBeginning()
                anim:PlayForward()
            end

            this.CellHaveLabelTable[i].text = tempHaveNum
            if tempHaveNum == this.CellUpdateData[i][2] then
                this.CellHaveLabelTable[i].color = UnityClassUtils.ColorWhite
                -- if this.CellAddIconTable[i].activeSelf then
                --     this.CellAddIconTable[i]:SetActive(false)
                -- end
                this.CellItemIconTable[i].color = UnityClassUtils.ColorWhite
                this.IsCellFull[i] = true
            else
                this.CellHaveLabelTable[i].color = UnityClassUtils.ColorRed
                -- if not this.CellAddIconTable[i].activeSelf then
                --     this.CellAddIconTable[i]:SetActive(true)
                -- end
                this.CellItemIconTable[i].color = UnityClassUtils.ColorTranslucence
            end
            tempNeedTotleNum = tempNeedTotleNum + this.CellUpdateData[i][2]
            tempHaveTotleNum = tempHaveTotleNum + tempHaveNum
        else
            this.IsCellFull[i] = true
        end
    end
--    this.BlueprintPropLight.fillAmount = tempHaveTotleNum / tempNeedTotleNum
    this.JudgeUpdateUseable()
end

function M.JudgeUpdateUseable()
    if not this.JudgeParseCellData() then
        return
    end
    this.isUpdateButtonUseable = true
    for i = 1, this.CellTargetNum do
        if not this.IsCellFull[i] then
            this.isUpdateButtonUseable = false
            break
        end
    end
    if this.isUpdateButtonUseable then
        this.UpdateButtonSprite.spriteName = "Blueprints_Btn_Hecheng"
        this.UpdateButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.UpdateButtonSprite.spriteName = "Blueprints_Btn_Hecheng_Hui"
        this.UpdateButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.OnButtonUpdateClick()
    if not this.isUpdateButtonUseable then
        return
    end

    UnityClassUtils.FurnitureMgr.Instance:UpgradeFurniture(this.furnitureID)
    this.OnButtonBackClick()
end

function M.OnButtonBackClick()
    PanelManager.Close(PanelId.FURNITURE_UPDATE_OVERVIEW, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

--于是有了个Split，可以用OnCellButtonClick的代码改改
function M.OnSplitButtonClick()
    -- attempt to compare number with nil
    if (this.currentCellID == nil) then
        return
    end
    if #this.CellUpdatePlayerData < this.currentCellID then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    if not this.JudgeParseCellData() then
        return
    end

    local tempTargetCellID = 0
    for i = 1, #this.CellUpdateData do
        if this.CellUpdateData[i][1] == this.CellUpdatePlayerData[this.currentCellID][1] then
            tempTargetCellID = i
            break
        end
    end
    if this.IsCellFull[tempTargetCellID] then
        return
    end

    local tempItemBagNum = this.CellUpdatePlayerData[this.currentCellID][2]
    local tempItemFurnitureNum = 0
    for i = 1, UIItemOperationUtils.cellDatas.Count do
        if UIItemOperationUtils.cellDatas[i - 1].m_ItemID == this.CellUpdateData[tempTargetCellID][1] then
            tempItemBagNum = UIItemOperationUtils.cellDatas[i - 1].m_ItemTotalCount
            break
        end
    end
    for i = 1, this.CellDatas.Count do
        if this.CellDatas[i - 1].m_ItemID == this.CellUpdateData[tempTargetCellID][1] then
            tempItemFurnitureNum = this.CellDatas[i - 1].m_ItemCount
        end
    end

    local tempCellItemData = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdatePlayerData[this.currentCellID][1])
    local tempAddData = 
    {
        tempCellItemData.Id,   --图标Name
        0,  --初始丢进去的值
        tempItemBagNum,     --最大丢进去的值/背包中有的值
        tempItemFurnitureNum,   --现有需要的值
        this.CellUpdateData[tempTargetCellID][2],     --最大需要的值/表
        EventConstants.MESSAGE_SBP_ADD_CALLBACK,
    }
    PanelManager.CheckShow(PanelId.FURNITURE_UPDATE_ADD, tempAddData)
end
--点击改拖拽，先注释了，留代码
function M.OnCellButtonClick(msg)
    this.CurrentCellID = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    if this.CellUpdateData[this.CurrentCellID][1] < 0 then
        UnityClassUtils.LogUtils.Debug("")
        return
    end
    PanelManager.CheckShow(PanelId.TIPS, {this.CellUpdateData[this.CurrentCellID][1] ,
        this.CellObjTable[this.CurrentCellID].transform.position, this.CellItemIconTable[this.CurrentCellID].width, this.CellItemIconTable[this.CurrentCellID].height})

    -- if not this.JudgeParseCellData() then
    --     return
    -- end

    -- this.CurrentCellID = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])

    -- if this.CellUpdateData[this.CurrentCellID][1] < 0 then
    --     UnityClassUtils.LogUtils.Debug("")
    --     return
    -- end
    -- if this.IsCellFull[this.CurrentCellID] then
    --     return
    -- end

    -- local tempItemBagNum = 0
    -- local tempItemFurnitureNum = 0
    -- for i = 1, UIItemOperationUtils.cellDatas.Count do
    --     if UIItemOperationUtils.cellDatas[i - 1].m_ItemID == this.CellUpdateData[this.CurrentCellID][1] then
    --         tempItemBagNum = UIItemOperationUtils.cellDatas[i - 1].m_ItemTotalCount
    --         break
    --     end
    -- end

    -- --也许会用到
    -- if tempItemBagNum == 0 then

    -- end

    -- local tempCellItemData = UnityClassUtils.ItemConfig.GetConfig(this.CellUpdateData[this.CurrentCellID][1])
    -- for i = 1, this.CellDatas.Count do
    --     if this.CellDatas[i - 1].m_ItemID == this.CellUpdateData[this.CurrentCellID][1] then
    --         tempItemFurnitureNum = this.CellDatas[i - 1].m_ItemCount
    --     end
    -- end
    -- local tempAddData = 
    -- {
    --     tempCellItemData.Id,   --图标Name
    --     0,  --初始丢进去的值
    --     tempItemBagNum,     --最大丢进去的值/背包中有的值
    --     tempItemFurnitureNum,   --现有需要的值
    --     this.CellUpdateData[this.CurrentCellID][2],     --最大需要的值/表
    --     EventConstants.MESSAGE_SBP_ADD_CALLBACK,
    -- }
    -- PanelManager.CheckShow(PanelId.FURNITURE_UPDATE_ADD, tempAddData)
end

function M.OnAddCallback(msg)
    local pickItemTable = {}
    local itemSpec = common.ItemSpec.New()
    if nil == this.CellUpdatePlayerData or #this.CellUpdatePlayerData < this.currentCellID then
        return
    end
    itemSpec.itemId = this.CellUpdatePlayerData[this.currentCellID][1]
    itemSpec.itemCount = msg.Body
    table.insert(pickItemTable, itemSpec)

    UnityClassUtils.FurnitureItemMgr.Instance:ItemMoveMessage(pickItemTable, this.furnitureID + 1, 1, 0)
end

return SpecialBlueprintPanel