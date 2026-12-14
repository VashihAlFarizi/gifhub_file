local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
--咱记得是，初始化的时候用UnityClassUtils里面，太慢了，所以在这里额外读取一下
local PlayerItemMgr = ZG3.Game.PlayerItemManager
local GuiMgr = ZG3.GUI.GuiMgr
local GuideController = ZG3.Controller.GuideController.Instance

local UIItemOperationUtils =
{
    BASE_ROW_NUM = 6,
    BASE_CELL_COL = 2,
    BASE_BAG_COL = 4, --箱子右边列数
    BASE_BAG_ROW = 3,

    DRAWING_ICON_SIZE = 110,
    COMMON_ICON_SIZE = 100,
}

local M = UIItemOperationUtils
local this = UIItemOperationUtils

function M.Init()
	--lua里面没有继承诶。只能每个里面都写了？
	--this.isStartTouch = false   --用于判定是否开始点击物品
	--this.isStartMove = false    --用于判断鼠标是否开始移动
	--this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
	this.commonJudgeTable = {false, false, false}

	--UIRoot
    this.UIRoot = UnityClassUtils.GameObject.Find("UIRoot"):GetComponent(typeof(UIRoot)).transform
    --print(this.UIRoot)
    this.UIRootScale = this.UIRoot.localScale.x
    --貌似+个开关就可以横竖屏都用了
    if GuiMgr.fitByHeight then
        this.UIRootWidth = this.UIRoot.gameObject:GetComponent(typeof(UIRoot)).manualWidth * GuiMgr.baseUISizeRate
    else
        this.UIRootWidth = this.UIRoot.gameObject:GetComponent(typeof(UIRoot)).manualWidth / GuiMgr.baseUISizeRate
    end
    this.UIRootHeight = this.UIRoot.gameObject:GetComponent(typeof(UIRoot)).manualHeight
    this.UIRootOffX = this.UIRoot.position.x / this.UIRootScale
    this.UIRootOffY = this.UIRoot.position.y / this.UIRootScale
    this.cellDatas  = PlayerItemMgr.Instance.PackItems --背包物品列表
    this.furnitureCellDatas = PlayerItemMgr.Instance.FurnitureItems
    this.buildingCellDatas = PlayerItemMgr.Instance.BuildingItems
    this.drawingCellDatas= PlayerItemMgr.Instance.DrawingItems
    
--constant
    this.cellBaseNum = 30

    this.cellPanelBaseTransform = Vector3.New(0, 25, 0)
    this.cellPanelBaseOffset = Vector2.New(0, 5.000002)

    this.boxCellPanelBaseTransform = Vector3.New(0, 12, 0)
    this.boxCellPanelBaseOffset = Vector2.New(0, 1.800056)

    --不能偷懒，还是要下去改代码的。。。讨厌
    this.dragOrMoveAngle = 0.6
    this.minDistance = 0.05
    this.dispTipTime = 0.5

    this.playerStateThresholdHUD = 20
    this.playerStateThreshold = 20
end
--[[
function M.UpdateJudge(commonJudgeTable, currentSelectCell, currentCellID, startPos, cellCount, cellBaseNum, dragItemIcon, cellIcon, cellLabel)
	this.commonJudgeTable[1] = commonJudgeTable[1]
	if commonJudgeTable[1] then
        if not commonJudgeTable[2] then
            if currentSelectCell == nil or currentCellID == nil then
                commonJudgeTable[2] = true
                commonJudgeTable[3] = false
            else
                if Vector3.Distance(startPos, this.GetTouchPosition()) > this.minDistance then
                    
                end
                if cellCount <= cellBaseNum / 2 then  --暂时，为了测试
                    commonJudgeTable[3] = false
                end
                if commonJudgeTable[3] then
                    --dragItemIcon.spriteName = CellIcon.spriteName
                end
            end
        end
        if commonJudgeTable[2] then
            if not commonJudgeTable[3] then

            else 
                if nil ~= currentSelectCell then
                    
                end
            end
        end
    end
end
]]
function M.JudgeDragOrMove(currentSelectCell, finger)
	this.commonJudgeTable[2] = true

    this.tempCurrentPos = this.GetTouchPosition(finger)
    local deltaX = this.tempCurrentPos.x - this.startPos.x
    local deltaY = this.tempCurrentPos.y - this.startPos.y
    this.tempAngle = deltaX / deltaY

    -- print("~~~~~~~~~~~~~~~~~this.tempCurrentPos : ")
    -- print(this.tempCurrentPos.x)
    -- print(this.tempCurrentPos.y)
    -- print(deltaX)
    -- print(deltaY)
    -- print(this.tempAngle)
    if deltaX == 0 then
        this.commonJudgeTable[3] = false  
   	else
    	if deltaY == 0 then
        	this.commonJudgeTable[3] = true 
    	else
    		if this.tempAngle < this.dragOrMoveAngle and this.tempAngle > -this.dragOrMoveAngle then
        		this.commonJudgeTable[3] = false 
    		else
        		this.commonJudgeTable[3] = true 
    		end
		end
	end
    if not currentSelectCell.gameObject.activeSelf then
        this.commonJudgeTable[3] = false
    end
    return this.commonJudgeTable[2], this.commonJudgeTable[3]
end

function M.UpdateCellDrag(dragItemIcon, cellIcon, cellLabel, finger)

    if (dragItemIcon == nil) then
        return
    end

	this.tempCurrentPos = this.GetTouchPosition(finger)
    --不是很懂，为什么postion会变动100
    dragItemIcon.transform.position = Vector3.New(this.tempCurrentPos.x - (this.UIRootWidth / 2 - this.UIRootOffX) * this.UIRootScale, 
    	this.tempCurrentPos.y - (this.UIRootHeight / 2 - this.UIRootOffY) * this.UIRootScale, 
        649.52 * this.UIRootScale)
    if not dragItemIcon.gameObject.activeSelf then
        dragItemIcon.gameObject:SetActive(true)
        if (cellIcon ~= nil) then
            cellIcon.gameObject:SetActive(false)
        end
        if (cellLabel ~= nil) then
            cellLabel.gameObject:SetActive(false)
        end
    end
end

function M.UpdatePanelMove(startPos, startPanelPos, startPanelOffest, cellPanel, finger)
	this.tempCurrentPos = this.GetTouchPosition(finger)
    local deltaY = (this.tempCurrentPos.y - startPos.y) / this.UIRootScale
    cellPanel.transform.localPosition = Vector3.New(startPanelPos.x, startPanelPos.y + deltaY, startPanelPos.z)
    cellPanel.clipOffset = Vector2.New(0, startPanelOffest.y - deltaY)
    cellPanel:GetComponent(typeof(UIScrollView)):RestrictWithinBounds(false, false, true)
end


function M.HandleTouchStart(gesture)
    this.commonJudgeTable[1] = true
    this.commonJudgeTable[2] = false
    this.startPos = this.GetTouchPosition()

    return this.commonJudgeTable, this.startPos
end

function M.HandleTouchUp(gesture, isDragOrMove, dragItemIcon, cellIcon, cellLabel)
	if isDragOrMove then
        if (dragItemIcon ~= nil) then
            dragItemIcon.gameObject:SetActive(false)
        end
        if (cellIcon ~= nil) then
            cellIcon.gameObject:SetActive(true)
        end
        if (cellLabel ~= nil) then
            cellLabel.gameObject:SetActive(true)
        end
    end
end

function M.IsPointerDownOnPanel(cellPanels, startPos)
    if #cellPanels > 0 then
        for i = 1, #cellPanels do
            local tempMinX = cellPanels[i].transform.position.x + ((this.UIRootWidth / 2 - cellPanels[i]:GetViewSize().x / 2 * GuiMgr.baseUISizeRate) - this.UIRootOffX) * this.UIRootScale
            local tempMinY = cellPanels[i].transform.position.y + (this.UIRootHeight / 2 - cellPanels[i]:GetViewSize().y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY + cellPanels[i].clipOffset.y) * this.UIRootScale
            local tempMaxX = cellPanels[i].transform.position.x + ((this.UIRootWidth / 2 + cellPanels[i]:GetViewSize().x / 2 * GuiMgr.baseUISizeRate) - this.UIRootOffX) * this.UIRootScale
            local tempMaxY = cellPanels[i].transform.position.y + (this.UIRootHeight / 2 + cellPanels[i]:GetViewSize().y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY + cellPanels[i].clipOffset.y) * this.UIRootScale
            --[[
            print(i)
            print(cellPanels[i]:GetViewSize().x)
            print(cellPanels[i]:GetViewSize().y)
            print(startPos.x)
            print(startPos.y)
            print(tempMinX)
            print(tempMinY)
            print(tempMaxX)
            print(tempMaxY)

            print(startPos.y >= tempMinY)
            print(startPos.y <= tempMaxY)
            --]]
            if this.IsPointerDownWithinPos({tempMinX, tempMinY, tempMaxX, tempMaxY}, startPos) then
                print("true")
                return true
            end
        end
    end
    return false
end

--暂时仅提供Horizontal Left的
function M.IsPointerDownOnGrids(cellContains, startPos)
    if #cellContains > 0 then
        for i = 1, #cellContains do
            local cellWidth = cellContains[i].cellWidth
            local cellHeight = cellContains[i].cellHeight
            local maxPerLine = cellContains[i].maxPerLine
            local childCount = cellContains[i].transform.childCount
            local gridWidth = maxPerLine * cellWidth
            if maxPerLine == 0 or childCount < maxPerLine then
                gridWidth = childCount * cellWidth
            end
            local gridHeight = cellHeight
            if maxPerLine ~= 0 then
                gridHeight = math.ceil(childCount / maxPerLine) * cellWidth
            end
            local tempMinX = cellContains[i].transform.position.x + (this.UIRootWidth / 2 - cellWidth / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            local tempMinY = cellContains[i].transform.position.y + (this.UIRootHeight / 2 - gridHeight / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
            local tempMaxX = cellContains[i].transform.position.x + (this.UIRootWidth / 2 + gridWidth * GuiMgr.baseUISizeRate + cellWidth / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            local tempMaxY = cellContains[i].transform.position.y + (this.UIRootHeight / 2 + gridHeight / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
            if this.IsPointerDownWithinPos({tempMinX, tempMinY, tempMaxX, tempMaxY}, startPos) then
                return true
            end
        end
    end
    return false
end

function M.IsPointerDownOnBoxColliders(boxColliders, startPos)
    if #boxColliders > 0 then
        for i = 1, #boxColliders do
            local tempMinX = boxColliders[i].transform.position.x + (this.UIRootWidth / 2 - boxColliders[i].size.x / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            local tempMinY = boxColliders[i].transform.position.y + (this.UIRootHeight / 2 - boxColliders[i].size.y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
            local tempMaxX = boxColliders[i].transform.position.x + (this.UIRootWidth / 2 + boxColliders[i].size.x / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            local tempMaxY = boxColliders[i].transform.position.y + (this.UIRootHeight / 2 + boxColliders[i].size.y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale

            if this.IsPointerDownWithinPos({tempMinX, tempMinY, tempMaxX, tempMaxY}, startPos) then
                return true
            end
        end
    end
    return false
end

function M.IsPointerDownWithinPos(corners, startPos)
    if #corners ~= 4 then
        return false
    end
    if startPos.x >= corners[1] and startPos.y >= corners[2] and startPos.x <= corners[3] and startPos.y <= corners[4] then
        return true
    end
    return false
end

function M.SetCurrentSelectCell(startPos, cellIcons)
    for i, value in ipairs(cellIcons) do
        this.tempParentSprite = value.transform.parent:GetComponent(typeof(UISprite))
        this.tempParentBoxcollider = value.transform.parent:GetComponent(typeof(UnityEngine.BoxCollider))
        --不是很懂，为什么postion.y会变动100
        if this.tempParentSprite ~= nil then
            this.tempMinX = this.tempParentSprite.transform.position.x + (this.UIRootWidth / 2 - this.tempParentSprite.width / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            this.tempMinY = this.tempParentSprite.transform.position.y + (this.UIRootHeight / 2 - this.tempParentSprite.height / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
            this.tempMaxX = this.tempParentSprite.transform.position.x + (this.UIRootWidth / 2 + this.tempParentSprite.width / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            this.tempMaxY = this.tempParentSprite.transform.position.y + (this.UIRootHeight / 2 + this.tempParentSprite.height / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
        elseif this.tempParentBoxcollider ~= nil then
            this.tempMinX = this.tempParentBoxcollider.transform.position.x + (this.UIRootWidth / 2 - this.tempParentBoxcollider.size.x / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            this.tempMinY = this.tempParentBoxcollider.transform.position.y + (this.UIRootHeight / 2 - this.tempParentBoxcollider.size.y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
            this.tempMaxX = this.tempParentBoxcollider.transform.position.x + (this.UIRootWidth / 2 + this.tempParentBoxcollider.size.x / 2 * GuiMgr.baseUISizeRate - this.UIRootOffX) * this.UIRootScale
            this.tempMaxY = this.tempParentBoxcollider.transform.position.y + (this.UIRootHeight / 2 + this.tempParentBoxcollider.size.y / 2 * GuiMgr.baseUISizeRate - this.UIRootOffY) * this.UIRootScale
        else
            this.tempMinX = 0
            this.tempMinY = 0
            this.tempMaxX = 0
            this.tempMaxY = 0
        end
        -- if i == 1 then
        --     if this.tempParentSprite ~= nil then
        --         print(startPos.x)
        --         print(this.tempParentSprite.transform.position.x)
        --         print(this.UIRootWidth / 2)
        --         print(this.tempParentSprite.width / 2)
        --         print(this.UIRootOffX)
        --         print((this.UIRootWidth / 2 - this.tempParentSprite.width / 2 - this.UIRootOffX) * this.UIRootScale)
        --         print(this.tempMinX)
        --     elseif this.tempParentBoxcollider ~= nil then
        --         print(startPos.x)
        --         print(this.tempParentBoxcollider.transform.position.x)
        --         print(this.UIRootWidth / 2)
        --         print(this.tempParentBoxcollider.size.x / 2)
        --         print(this.UIRootOffX)
        --         print((this.UIRootWidth / 2 - this.tempParentBoxcollider.size.x / 2 - this.UIRootOffX) * this.UIRootScale)
        --         print(this.tempMinX)
        --     end
        -- end
        -- if i == 1 then
        -- print(i.."~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
        --     if this.tempParentSprite ~= nil then
        --         print(this.tempParentSprite.gameObject.name)
        --         print(this.tempParentSprite.transform.position.x)
        --         print(this.tempParentSprite.transform.position.y)
        --     elseif this.tempParentBoxcollider ~= nil then
        --         print(this.tempParentBoxcollider.gameObject.name)
        --         print(this.tempParentBoxcollider.transform.position.x)
        --         print(this.tempParentBoxcollider.transform.position.y)
        -- 	end
        --     print(startPos.x)
        --     print(startPos.y)
        --     print(this.tempMinX)
        --     print(this.tempMinY)
        --     print(this.tempMaxX)
        --     print(this.tempMaxY)

        --     print(startPos.x >= this.tempMinX)
        --     print(startPos.y >= this.tempMinY)
        --     print(startPos.x <= this.tempMaxX)
        --     print(startPos.y <= this.tempMaxY)
        --     print("end~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
        -- end
        
        if startPos.x >= this.tempMinX and startPos.y >= this.tempMinY and startPos.x <= this.tempMaxX and startPos.y <= this.tempMaxY then
            this.currentSelectCell = value.transform
            this.currentSelectCellParent = value.transform.parent
            this.currentCellID = i
            return this.currentSelectCell, this.currentSelectCellParent, this.currentCellID, true
        end
    end
    return nil, nil, -1, true
end

function M.GetTouchPosition()
	return this.GetTouchPosition(nil)
end

function M.GetTouchPosition(finger)
    local ratio = LuaUIMgr.uiRoot.activeHeight / UnityClassUtils.Screen.height
    local pos = Vector3.New()
    if UnityClassUtils.LuaUtils.IsOnPhone() then
        if nil ~= finger then
            pos = UnityClassUtils.LuaUtils.GetTouchPosition(finger)
        else
            pos = UnityClassUtils.LuaUtils.GetFirstTouchPosition()
        end
    else
        pos = UnityClassUtils.Input.mousePosition
    end
    pos.x = pos.x*ratio * this.UIRootScale -- + 100 / 2*ratio * this.UIRootScale
    pos.y = pos.y*ratio * this.UIRootScale
    pos.z = 0
    return pos
end

function M.InitDragCellInfo(cellIcon, celldata)
    UnityClassUtils.SetSprite(cellIcon, celldata.m_ItemID)
    local cellAboveIcon = UIUtils.FindChildComponent(cellIcon.gameObject, "AboveIcon", UISprite)
    if nil ~= cellAboveIcon and celldata.m_ItemCategry == 6 then
        cellIcon.width = this.DRAWING_ICON_SIZE
        cellIcon.height = this.DRAWING_ICON_SIZE
        UnityClassUtils.SetSprite(cellAboveIcon, celldata.m_RelatedID)
        if not cellAboveIcon.gameObject.activeSelf then
            cellAboveIcon.gameObject:SetActive(true)
        end
    else
        cellIcon.width = this.COMMON_ICON_SIZE
        cellIcon.height = this.COMMON_ICON_SIZE
        if nil ~= cellAboveIcon and cellAboveIcon.gameObject.activeSelf then
            cellAboveIcon.gameObject:SetActive(false)
        end
    end
end

function M.InitGeneralCellInfo(cellID, cellIcon, cellLabel, cellBG, cellEndurance, celldatas,ligthAni,resourceid,fireid)
    local cellAboveIcon = UIUtils.FindChildComponent(cellIcon.gameObject, "PropAboveIcon", UISprite)
    if cellID <= celldatas.Count then
        --lua和c#的下标起始值分别为1和0啊！！！好讨厌
        UnityClassUtils.SetSprite(cellIcon, celldatas[cellID - 1].m_ItemID)
        cellLabel.text = celldatas[cellID - 1].m_ItemCount
        --cellBG.color = UnityClassUtils.ColorWhite

        if not cellIcon.gameObject.activeSelf then
            cellIcon.gameObject:SetActive(true)
        end

        if celldatas[cellID - 1].m_ItemCategry == 2 and celldatas[cellID - 1].m_ItemValueMap:get_Item(20) > 0 then
            if not cellEndurance.gameObject.activeSelf then
                cellEndurance.gameObject:SetActive(true)
            end
            local tempEquipData = UnityClassUtils.EquipConfig.GetConfig(celldatas[cellID - 1].m_RelatedID)
            cellEndurance.value = 1 - celldatas[cellID - 1].m_ItemValueMap:get_Item(20) / tempEquipData.Durable
        else
            if cellEndurance.gameObject.activeSelf then
                cellEndurance.gameObject:SetActive(false)
            end
        end
        if nil ~= cellAboveIcon and celldatas[cellID - 1].m_ItemCategry == 6 then
            UnityClassUtils.SetSprite(cellAboveIcon, celldatas[cellID - 1].m_RelatedID)
            if not cellAboveIcon.gameObject.activeSelf then
                cellAboveIcon.gameObject:SetActive(true)
            end
            cellIcon.width = this.DRAWING_ICON_SIZE
            cellIcon.height = this.DRAWING_ICON_SIZE
        else
            cellIcon.width = this.COMMON_ICON_SIZE
            cellIcon.height = this.COMMON_ICON_SIZE
            if nil ~= cellAboveIcon and cellAboveIcon.gameObject.activeSelf then
                cellAboveIcon.gameObject:SetActive(false)
            end
        end
    else
        --cellBG.color = UnityClassUtils.ColorBagEmpty

        cellLabel.text = ""

        if cellIcon.gameObject.activeSelf then
            cellIcon.gameObject:SetActive(false)
        end
        if cellEndurance.gameObject.activeSelf then
            cellEndurance.gameObject:SetActive(false)
        end
        if nil ~= cellAboveIcon and cellAboveIcon.gameObject.activeSelf then
            cellAboveIcon.gameObject:SetActive(false)
        end
    end
end

function M.RefreshCellBGColor(cellBG)
    if nil == cellBG then
        -- print("[UIItemOperationUtils] Error cellBG")
        return
    end
    local tempMaxLoad = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
    if nil == this.BASE_SINGLE_CELL_LOAD then
        this.BASE_SINGLE_CELL_LOAD = UnityClassUtils.GameConfig.StandardWeight
    end
    if nil == tempMaxLoad then
        tempMaxLoad = 240
    end
    local tempUseableNum = math.floor(tempMaxLoad / this.BASE_SINGLE_CELL_LOAD)
    for i = 1, #cellBG do
        if i <= tempUseableNum then
            cellBG[i].color = UnityClassUtils.ColorWhite
        else
            cellBG[i].color = UnityClassUtils.ColorBagEmpty
        end
    end
end

--这方法是干什么的啊。。。根本不记得
function M.IniteGeneralCellInfoWithTotaleCount(cellID, cellIcon, cellLabel, cellNeedItem, cellTaskGuideOuter,celldatas)
    -- print(cellID)
    -- print(celldatas.Count)
    if celldatas ==nil then
        print("cell datas 为空")
        return 
    end
    if cellID <= celldatas.Count then
        cellIcon.gameObject:SetActive(true)

        --lua和c#的下标起始值分别为1和0啊！！！好讨厌
        UnityClassUtils.SetSprite(cellIcon, celldatas[cellID - 1].m_ItemID)
        local show = GuideController:IsTaskRelatedItem(2,celldatas[cellID - 1].m_ItemID)
        cellTaskGuideOuter:SetActive(show)
        if(show) then
            local effect = cellTaskGuideOuter:GetComponent(typeof(UnityEngine.ParticleSystem))
            if(effect~=nil) then
                effect:Stop()
                effect:Play()
            end
        end

        local count = celldatas[cellID - 1].m_ItemTotalCount
        if count > 0 then
            cellLabel.text = count
        else
            cellLabel.text = ""
        end

        if celldatas[cellID - 1].m_ItemCategry == 4 and count <= 0 then
            cellNeedItem:SetActive(true)

            local itemCfg = UnityClassUtils.ItemConfig.GetConfig(celldatas[cellID - 1].m_ItemID)
            if itemCfg ~= nil then
                local bluePrintCfg = UnityClassUtils.BlueprintConfig.GetConfig(itemCfg.BluePrintId)
                if bluePrintCfg ~= nil then
                    local needItemId = bluePrintCfg.Raw
                    local needCount = bluePrintCfg.Num
                    for i = 1, 2 do
                        local needItemSpr = UIUtils.FindChildComponent(cellNeedItem, "Prop0" .. i, UISprite)
                        if #needItemId >= i and #needCount >= i then
                            needItemSpr.gameObject:SetActive(true)
                            UnityClassUtils.SetSprite(needItemSpr, needItemId[i])
                            local needItemCount = UIUtils.FindChildComponent(cellNeedItem, "Prop0" .. i .. "/Label", UILabel)
                            needItemCount.text = tostring(needCount[i])
                            local myNeedItemCount = PlayerItemMgr.Instance:GetItem(tonumber(needItemId[i]))
                            if myNeedItemCount == nil or myNeedItemCount.m_ItemTotalCount < tonumber(needCount[i]) then
                                needItemCount.color = UnityClassUtils.ColorRed
                            else
                                needItemCount.color = UnityClassUtils.ColorWhite
                            end
                        else
                            needItemSpr.gameObject:SetActive(false)
                        end
                    end
                    
                end
            end
        else
            cellNeedItem:SetActive(false)
        end
    else
        cellIcon.gameObject:SetActive(false)

        cellLabel.text = ""
    end
end

function M.InitCellInfo(cellID, cellIcon, cellLabel, cellBG, cellEndurance,ligthAni,resourceid,fireid)
    this.InitGeneralCellInfo(cellID, cellIcon, cellLabel, cellBG, cellEndurance, this.cellDatas,ligthAni,resourceid,fireid)
end

function M.InitBuildingCellInfo(cellID, cellIcon, cellLabel, cellNeedItem,cellTaskGuideOuter,celldatas)
    this.IniteGeneralCellInfoWithTotaleCount(cellID, cellIcon, cellLabel, cellNeedItem,cellTaskGuideOuter, celldatas)
end

function M.InitBoxCellInfo(cellID, cellIcon, cellLabel, cellBG, cellEndurance, boxCellDatas)
    this.InitGeneralCellInfo(cellID, cellIcon, cellLabel, cellBG, cellEndurance, boxCellDatas)
end


function M.UseSupplyItem(itemID, heroID, itemSource, optType)
    PlayerItemMgr.Instance:UseSupplyItem(itemID, heroID, itemSource, optType)
end

function M.UseEquipmentItem(heroID, pos, equitUUID, itemSource, optType)
    UnityClassUtils.HeroMgr.Instance:PutonEquipment(heroID, pos, equitUUID, itemSource, optType)
end

function M.UseFurnitureItem(itemID)
    --UnityClassUtils.BuildModeMgr.Instance:EnterFromBag(itemID)
    UnityClassUtils.BuildModeMgr.Instance:Enter(itemID)
end
function M.UseFurnitureItemByEuipUUID(itemID,euipUUID)
    --UnityClassUtils.BuildModeMgr.Instance:EnterFromBag(itemID)
    UnityClassUtils.BuildModeMgr.Instance:Enter(itemID,euipUUID)
end
function M.DeleteItem(itemID, itemCount, categryType, itemSource, optType)
--[[
    print(itemID)
    print(itemCount)
    print(categryType)
]]
    PlayerItemMgr.Instance:DeleteItem(itemID, itemCount, categryType, itemSource, optType)
end

--currentNum workbench上面有的
--hasNum    背包里面有的
--limitedNum    工作台上限
--isSameItem    是否是相同的物品 false 不同   true    相同
--此方法仅支持背包拖到工作台，因此不需要考虑负重
--Attention : 给服务器返回的是总数，但是调用的c#方法里面做过处理了，因此此处返回差值
function M.WorkbenchMoveNumCal(currentNum, hasNum, limitedNum, isSameItem)
    local tempTotleNum = 0
    if currentNum <= 0 or not isSameItem then
        if hasNum >= limitedNum then
            tempTotleNum = limitedNum
        else
            tempTotleNum = hasNum
        end
    else
        if hasNum + currentNum >= limitedNum then
            tempTotleNum = limitedNum - currentNum
        else
            tempTotleNum = hasNum
        end
    end
    return tempTotleNum
end

--此方法仅支持BoxPanel中两cellPanel之间的物品移动的数量计算
function M.BoxPanelMoveNumCal(moveItemID, moveNum, targetItemDatas, maxCellNum)
    local tempTotleNum = 0
    local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(moveItemID)
    if nil == tempItemConfig then
        -- print("[UIItemOperationUtils] no item config data with moveItemID : "..moveItemID)
        return tempTotleNum
    end
    if nil == targetItemDatas or maxCellNum - targetItemDatas.Count > moveNum / tempItemConfig.StackNum then
        return moveNum
    end
    for i = 1, targetItemDatas.Count do
        if targetItemDatas[i - 1].m_ItemID == moveItemID then
            tempTotleNum = tempTotleNum + tempItemConfig.StackNum - targetItemDatas[i - 1].m_ItemCount
        end
    end
    tempTotleNum = tempTotleNum + tempItemConfig.StackNum * (maxCellNum - targetItemDatas.Count)
    if tempTotleNum > moveNum  then
        tempTotleNum = moveNum
    end
    return tempTotleNum
end

--只有一个格子移动。问，为什么不能用上面的，因为不是table/List呀~(数据乱成狗，不统一)
function M.SingleCellMoveNumCal(moveItemID, moveNum, cellData)
    local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(moveItemID)
    if nil == tempItemConfig then
        -- print("[UIItemOperationUtils] no item config data with moveItemID : "..moveItemID)
        return 0
    end
    if petFoodData == nil then
        if moveNum <= tempItemConfig.StackNum then
            return moveNum
        else
            return tempItemConfig.StackNum
        end
    end
    if cellData.m_ItemID == moveItemID then
        if moveNum <= tempItemConfig.StackNum - cellData.m_ItemCount then
            return moveNum
        else
            return tempItemConfig.StackNum - cellData.m_ItemCount
        end
    end
    return 0
end

function M.TableReposition(table, currentDispOuter)
    if nil ~= currentDispOuter then
        currentDispOuter:SetActive(false)
    end
    table:Reposition()
        if nil ~= currentDispOuter then
        currentDispOuter:SetActive(true)
    end
end

function M.GetTargetBaseCellNum(itemNum)
    if itemNum > this.cellBaseNum then
        -- print("[UIItemOperationUtils]GetTargetBaseCellNum Error ItemNum > Max Num : "..itemNum)
        return itemNum
    else
        return this.cellBaseNum
    end
    --[[
    if itemNum <= this.cellBaseNum - this.BASE_ROW_NUM then
        return this.cellBaseNum
    else
        local targetNum = 0
        for i = this.cellBaseNum, itemNum + this.BASE_ROW_NUM - 1, this.BASE_ROW_NUM do
            targetNum = i + this.BASE_ROW_NUM
        end
        return targetNum
    end
    ]]
end

function M.GetTargetCellParent(itemNum, playerPanel, bagPanel)
    --print("GetTargetCellParent : "..itemNum)
    if itemNum <= UIItemOperationUtils.BASE_ROW_NUM * UIItemOperationUtils.BASE_CELL_COL then
        --print("this.cellParent : "..this.cellParent.gameObject.name)
        return playerPanel
    else
        --print("this.bagParent : "..this.bagParent.gameObject.name)
        return bagPanel
    end
end

function M.GetTargetBoxCellNum(itemNum)
    --一行4格,总格子数是列数的整数倍
    return math.ceil(itemNum / this.BASE_BAG_COL) * this.BASE_BAG_COL
end

--[[
sourceID && targetID
    1.背包
    -1.启用中的宠物背包
    -2.启用中的宠物食物
    other.建筑ID
]]
function M.ItemMoveMessage(data, itemCount, sourceID, targetID, optType)

    local pickItemTable = {}
    local itemSpec = common.ItemSpec.New()
    if UnityClassUtils.IsItemUseUUID(data) then
        itemSpec.itemId = data.m_EquipUUID
        itemSpec.itemCount = 1
    else
        itemSpec.itemId = data.m_ItemID
        itemSpec.itemCount = itemCount
    end
    table.insert(pickItemTable, itemSpec)

    UnityClassUtils.FurnitureItemMgr.Instance:ItemMoveMessage(pickItemTable, targetID, sourceID, optType)
end

function M.TakeAllMessage(data, sourceID, targetID, optType)
    --这边，只考虑，box/采集中takeAll的情况
    --顺便，takeAll的话需要在调用的时候把数据处理好
    UnityClassUtils.FurnitureItemMgr.Instance:ItemMoveMessage(data, targetID, sourceID, optType)
end

--CD
function M.RefreshItemCD(datas, cellSprite, timerName)
    local tempItemID = tonumber(UnityClassUtils.StrSplit(timerName, "_")[2])
    local tempTimer = UnityClassUtils.TimeManager.Instance:SearchTimerByName(timerName)
    local tempCDRate = 0
    if tempTimer.m_DeltaTime > 0 then
        tempCDRate = 1 - tempTimer.m_DeltaTime / tempTimer.m_StepTime
    end
    if tempItemID == 0 then
        for i = 1, datas.Count do
            if cellSprite[i] ~= nil and not PlayerItemMgr.Instance.ItemCDMap:ContainsKey(datas[i - 1].m_ItemID) then
                cellSprite[i].fillAmount = tempCDRate
            end
        end
    else
        for i = 1, datas.Count do
            if cellSprite[i] ~= nil and datas[i - 1].m_ItemID == tempItemID then
                cellSprite[i].fillAmount = tempCDRate
            end
        end
    end
end

function M.RefreshSingleCD(itemID, cellSprite, timerName)
    local tempItemID = tonumber(UnityClassUtils.StrSplit(timerName, "_")[2])
    local tempTimer = UnityClassUtils.TimeManager.Instance:SearchTimerByName(timerName)
    local tempCDRate = 0
    if tempTimer.m_DeltaTime > 0 then
        tempCDRate = 1 - tempTimer.m_DeltaTime / tempTimer.m_StepTime
    end
    if tempItemID == 0 then
        if not PlayerItemMgr.Instance.ItemCDMap:ContainsKey(itemID) then
            cellSprite.fillAmount = tempCDRate
        end
    else
        if itemID == tempItemID then
            cellSprite.fillAmount = tempCDRate
        end
    end
end

function M.MergeCellItems(itemTable)
    local tempCurrentCursor = 1
    local newItemTable = {}
    if #itemTable == 0 then
        return newItemTable
    end
    for i = 1, #itemTable do
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(itemTable[i].itemId)

        --第一个数据
        --和之前重复过的
        --装备 (tempItemConfig == nil or tempItemConfig.Categry == 2)
        if i == 1 or tempItemConfig == nil or tempItemConfig.Categry == 2 or tempItemConfig.Categry == 7 or itemTable[i].itemId ~= itemTable[i - 1].itemId then
            table.insert(newItemTable, tempCurrentCursor, itemTable[i])
            tempCurrentCursor = tempCurrentCursor + 1
        else
            newItemTable[tempCurrentCursor - 1].itemCount = newItemTable[tempCurrentCursor - 1].itemCount + itemTable[i].itemCount
        end
    end
    return newItemTable
end

return M