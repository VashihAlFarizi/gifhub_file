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
local HeroMgr = ZG3.Manager.HeroMgr.Instance

local GuiUtils = ZG3.Utils.GuiUtils

local UIBagPanel = 
{
}
local M = UIBagPanel
local this = UIBagPanel


function M.Awake(go)
--Button
    this.obj = go
    --this.Returnbutton = UIUtils.FindChildComponent(go, "interfacetop/Returnbutton", UIButton)
    this.UseButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/UseButton", UISprite)
    this.UseButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/UseButton/UseLabel", UILabel)
    --this.SplitButton = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/SplitButton", UIButton)
    --this.DestroyButton = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/DeleteButton", UIButton)
    
    --宠物
    this.PetButtonObj = UIUtils.FindChildGo(go, "BagUiAll/PocketsPanel/PetPanel/PetBG")
    this.PetButtonAnimation = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PetPanel/PetBG", UnityEngine.Animator)
    this.PetButtonEffect = UIUtils.FindChildGo(go, "BagUiAll/PocketsPanel/PetPanel/Prb_Effect_Pet")

    -- 建造图纸
    this.DrawingButtonObj = UIUtils.FindChildGo(go, "BagUiAll/PocketsPanel/DrawingPanel/DrawingBG")
    -- 烹饪入口
    this.CookingButtonObj = UIUtils.FindChildGo(go, "BagUiAll/PocketsPanel/CookingPanel/CookingBG")
    

--RoleStatus
    this.HungryvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HungryBG/HungryvalueLabel", UILabel)
    this.ThirstyvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/ThirstyBG/ThirstyvalueLabel", UILabel)
    this.HpvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HpBG/HpvalueLabel", UILabel)

    this.Anim_hungry_Lab = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HungryBG/HungryvalueLabel", TweenScale)
    this.Anim_thirsty_Lab = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/ThirstyBG/ThirstyvalueLabel", TweenScale)
    EventDelegate.Add(this.Anim_hungry_Lab.onFinished, EventDelegate.Callback(function() 
        if this.PlayerHero.hunger < UIItemOperationUtils.playerStateThreshold then
            this.HungryvalueLabel.color = UnityClassUtils.ColorRed
        else
            this.HungryvalueLabel.color = UnityClassUtils.ColorWhite
        end
    end, M))
    EventDelegate.Add(this.Anim_thirsty_Lab.onFinished, EventDelegate.Callback(function() 
        if this.PlayerHero.thirst < UIItemOperationUtils.playerStateThreshold then
            this.ThirstyvalueLabel.color = UnityClassUtils.ColorRed
        else
            this.ThirstyvalueLabel.color = UnityClassUtils.ColorWhite
        end
    end, M))
--load
    --this.LoadLabel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightLabel1", UILabel)
    --this.LoadSlider = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightBG", UISlider)


--UseLabel
    this.UseLabel = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/UseButton/UseLabel", UILabel)
    this.MoneyLabel = UIUtils.FindChildComponent(go, "interfacetop/ZGoldBG/Label", UILabel)

--ItemDesc
    this.CurrentItemIcon = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/CurrentItemIcon", UISprite)
    this.CurrentAboveIcon = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/CurrentItemIcon/CurrentAboveIcon", UISprite)
    this.Itemname = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ItemPropertiesBG/ItemPropertiesLabel", UILabel)
    this.NumberLabel = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/NumberLabel", UILabel)
    this.ItemIntroduceLabel = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/ItemBG/ItemIntroduceLabel", UILabel)
    --this.ItemLoadLabel = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/ItemLoadBG/ItemWeightLabel", UILabel)
    this.ItemEnduceSlider = UIUtils.FindChildComponent(go, "BagUiAll/ItemPropertiesPanel/ObjectBG/ObjectDurableBG", UISlider)

--CellProperty
    this.cellTemplate = UIUtils.FindChildGo(go, "DragPanel/CellTemplate")
    this.dragItemIcon = UIUtils.FindChildComponent(go, "DragPanel/DragItemIcon", UISprite)
    this.dragAboveItemIcon = UIUtils.FindChildComponent(go, "DragPanel/DragItemIcon/AboveIcon", UISprite)
    this.cellParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player/Table", UIGrid)
    this.cellPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIPanel)
    this.cellScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIScrollView)
    this.cellSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", SpringPanel)

    this.bagParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player/Table", UIGrid)
    this.bagPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIPanel)
    this.bagScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIScrollView)
    this.bagSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", SpringPanel)

    this.tween = UIUtils.FindChildGo(go, "BagUiAll"):GetComponents(typeof(TweenRotation))

    this.cellCount = 0
    this.CellObj = {}
    this.CellBG = {}
    this.CellEndurance = {}
    this.CellIcon = {}
    this.CellLabel = {}
    this.CellSelectOuter = {}
    this.CellItemCD = {}

    if this.cellTemplate.activeSelf then
        this.cellTemplate:SetActive(false)
    end
    this.RefreshBtns()
end
function M.RefreshBtns()
    
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end
    local levelValue = hero.level
	if levelValue<UnityClassUtils.GameConfig.BagDrawingUnlockLevel then
         this.DrawingButtonObj:SetActive(false)
    else
        this.DrawingButtonObj:SetActive(true)
    end
   
	if levelValue<UnityClassUtils.GameConfig.BagCookUnlockLevel then
        this.CookingButtonObj:SetActive(false)
    else
        this.CookingButtonObj:SetActive(true)
    end

end

function M.Initialize()
end

function M.OnShow(msg)
    this.PlayerHero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)

    local tempFirstPetState = UnityEngine.PlayerPrefs.GetInt("PickupFirstPet", 0)
    if tempFirstPetState == 0 then
        this.PetButtonObj:SetActive(false)
        this.PetButtonEffect:SetActive(false)
    elseif tempFirstPetState == 1 then
        this.PetButtonObj:SetActive(true)
        this.PetButtonAnimation.enabled = true
        this.PetButtonEffect:SetActive(true)
        UnityClassUtils.PetMgr.Instance:ReminderFirstPet()
    elseif tempFirstPetState == 2 then
        this.PetButtonObj:SetActive(true)
        this.PetButtonAnimation.enabled = false
        this.PetButtonEffect:SetActive(false)
    end

    for i = 1, this.tween.Length do
        this.tween[i - 1]:ResetToBeginning()
        this.tween[i - 1]:Play(true)
    end




    if this.currentCellID ~= nil and this.currentCellID >= 0 then
        this.CellSelectOuter[this.currentCellID]:SetActive(false)
    end

    --策划说要进去选中第一个的喽
    if this.cellCount >= 1 and UIItemOperationUtils.cellDatas.Count >= 1 then
        this.currentCellID = 1
        this.currentSelectCell = this.CellIcon[1].transform
        this.currentSelectCellParent = this.currentSelectCell.parent
        this.CellSelectOuter[1]:SetActive(true)
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
    end

    this.featureCellID = -1

    this.UpdateRoleStatus(false)
    this.ResetBagCell()
    --为什么会有这一步啊？好神奇
    --this.RecoverBagCellPosition()
    this.OnGoldUpdate()
    --lua里面没有继承诶。只能每个里面都写了？
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, false}

    --this.EasyTouchStartListener = UnityClassUtils.LuaUtils.ListenTouchStart(this.HandleTouchStart)
    --this.EasyTouchUpListener = UnityClassUtils.LuaUtils.ListenTouchUp(this.HandleTouchUp)

    --不需要Unregister。自动清除所有，在destroy的时候
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BAG_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BAG_USE, this.OnUseButtonClick)
    --PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BAG_SPLIT, this.OnSplitButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BAG_DESTROY, this.OnDestroyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_OPENPANEL, this.OnPetButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DRAWING_OPENPANEL, this.OnClickDrawing)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_COOKING_OPENPANEL, this.OnClickCooking)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_EXP_CHANGE, this.RefreshBtns)
    


    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.OnUpdateRoleStatus)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)

    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true

    this.RefreshBtns()
end

function M.Start()
    
end

local function UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BAG_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BAG_USE, this.OnUseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_BAG_DESTROY, this.OnDestroyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_PET_OPENPANEL, this.OnPetButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_DRAWING_OPENPANEL, this.OnClickDrawing)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_COOKING_OPENPANEL, this.OnClickCooking)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_HERO_UPDATE_STATE, this.OnUpdateRoleStatus)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    MessageManager.RemoveMessageListener(EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_DOWN, this.HandleTouchStart)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_ITEM_UP, this.HandleTouchUp)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_EXP_CHANGE, this.RefreshBtns)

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
    --没有拖动真幸福
    -- if this.commonJudgeTable[1] and this.featureCellID <= UIItemOperationUtils.cellDatas.Count then
    --     --(this.isPointerOnPanel or this.featureCellID ~= nil or this.featureCellID ~= -1) then
    --     if not this.commonJudgeTable[2] then
    --         if this.deltaTime < UIItemOperationUtils.dispTipTime then 
    --             this.deltaTime = this.deltaTime + Time.deltaTime
    --             if this.deltaTime >= UIItemOperationUtils.dispTipTime then
    --                 if this.featureCellID <= UIItemOperationUtils.cellDatas.Count then
    --                     this.FeatureReplaceCurrentCell()
    --                     PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
    --                         this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
    --                 end
    --             end
    --         end

    --         if this.featureSelectCell == nil or this.featureCellID == nil then
    --             this.commonJudgeTable[1] = false
    --             --this.commonJudgeTable[2] = true
    --             --this.commonJudgeTable[3] = false
    --             return
    --         else
    --             if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
    --                 if this.deltaTime >= UIItemOperationUtils.dispTipTime then
    --                     this.deltaTime = 0
    --                     PanelManager.Close(PanelId.TIPS, nil)
    --                 end
    --                 this.commonJudgeTable[2] = UIItemOperationUtils.JudgeDragOrMove(this.featureSelectCell, this.finger)
    --                 this.commonJudgeTable[3] = true
    --             end
    --             if this.commonJudgeTable[3] and nil ~= UIItemOperationUtils.cellDatas 
    --                 and UIItemOperationUtils.cellDatas.Count > 0 then
    --                 if this.featureCellID <= UIItemOperationUtils.cellDatas.Count and this.featureSelectCell ~= this.currentSelectCell then
    --                     this.FeatureReplaceCurrentCell()
    --                 end
    --                 UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
    --                 local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    --                 this.dragItemIcon.spriteName = this.CellIcon[this.currentCellID].spriteName
    --                 if tempCellData.m_ItemCategry == 6 then
    --                     if not this.dragAboveItemIcon.gameObject.activeSelf then
    --                         this.dragAboveItemIcon.gameObject:SetActive(true)
    --                     end
    --                     UnityClassUtils.SetSprite(this.dragAboveItemIcon, tempCellData.m_RelatedID)
    --                     this.dragItemIcon.width = UIItemOperationUtils.DRAWING_ICON_SIZE
    --                     this.dragItemIcon.height = UIItemOperationUtils.DRAWING_ICON_SIZE
    --                 else
    --                     if this.dragAboveItemIcon.gameObject.activeSelf then
    --                         this.dragAboveItemIcon.gameObject:SetActive(false)
    --                     end
    --                     this.dragItemIcon.width = UIItemOperationUtils.COMMON_ICON_SIZE
    --                     this.dragItemIcon.height = UIItemOperationUtils.COMMON_ICON_SIZE
    --                 end
    --             end
    --         end
    --     end
    --     if this.commonJudgeTable[2] then
    --         --move
    --         if this.cellSpringPanel.enabled then
    --             this.cellSpringPanel.enabled = false
    --         end
    --         if not this.commonJudgeTable[3] then
    --             --不要面板拖动了
    --             --UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.cellPanel, this.finger)
    --             --this.cellScrollView:UpdateScrollbars(true)
    --         else --drag
    --             if nil ~= this.currentSelectCell then
    --                 --UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID], this.finger)
    --             end
    --         end
    --     end
    -- end
end

function M.OnClose()
    UnReigsterEvents()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.OnDestroy()
    -- if this.easyTouchStartListener then
    --     UnityClassUtils.LuaUtils.RemoveTouchStartListener(this.easyTouchStartListener)
    --     this.easyTouchStartListener = nil
    -- end
    -- if this.EasyTouchUpListener then
    --     UnityClassUtils.LuaUtils.RemoveTouchUpListener(this.EasyTouchUpListener)
    --     this.EasyTouchUpListener = nil
    -- end
end

function M.OnUpdateRoleStatus()
    this.UpdateRoleStatus(true)
end

function M.UpdateRoleStatus(isShowAnim)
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

    local hungryOffset = (tonumber)(this.PlayerHero.hunger) - (tonumber)(this.HungryvalueLabel.text)
    local thirstyOffset = (tonumber)(this.PlayerHero.thirst) - (tonumber)(this.ThirstyvalueLabel.text)
    this.HungryvalueLabel.text = this.PlayerHero.hunger
    this.ThirstyvalueLabel.text = this.PlayerHero.thirst
    if isShowAnim ~= nil and isShowAnim == true then
        if hungryOffset > 0 then
            if this.Anim_hungry_Lab ~= nil then
                this.HungryvalueLabel.color = UnityClassUtils.ColorGreen
                this.Anim_hungry_Lab:ResetToBeginning()
                this.Anim_hungry_Lab:PlayForward()
            end
        end
        if thirstyOffset > 0 then
            if this.Anim_thirsty_Lab ~= nil then
                this.ThirstyvalueLabel.color = UnityClassUtils.ColorGreen
                this.Anim_thirsty_Lab:ResetToBeginning()
                this.Anim_thirsty_Lab:PlayForward()
            end
        end
    end
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnHpUpdate(msg)
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnGoldUpdate(msg)
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.OnStartCD()
    if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
    end
end

function M.OnRefreshCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
end

function M.OnFinishCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
    if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
    end
end

function M.JudgeCellItemUseable(itemID, itemCategry, itemType)
    --物品
    --无单独cd的物品
    --无公共cd的物品
    --装备，没考虑大背包换小背包
    --建筑/可升级建筑，在家里的时候
    --图纸
    UnityClassUtils.LogUtils.Debug(itemID)
    UnityClassUtils.LogUtils.Debug(itemCategry)
    UnityClassUtils.LogUtils.Debug(itemType)
    if (itemCategry == 1 and itemType == 2 
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(itemID) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(itemID) == 0)
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(0) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(0) == 0))
        or (itemCategry == 2)
        or ((itemCategry == 3 or itemCategry == 4 or itemCategry == 7) and UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home) 
        or (itemCategry == 6)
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

function M.HandleTouchStart(gesture)
    if nil ~= this.finger then
        return
    end
    this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便

    this.commonJudgeTable,this.startPos = UIItemOperationUtils.HandleTouchStart(gesture)

    this.startPanelPos = this.cellPanel.transform.localPosition
    this.startPanelOffest = this.cellPanel.clipOffset

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.startPos)
    if this.isPointerOnPanel then
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1]  = 
            UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.CellIcon)
    end

    if this.featureCellID ~= nil and this.featureCellID > 0 and this.featureCellID <= UIItemOperationUtils.cellDatas.Count then
        this.finger = 0
    end
end

function M.HandleTouchUp(gesture)
    this.commonJudgeTable[1] = false;
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false;
    if this.finger == nil then
        return
    end

    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
        PanelManager.Close(PanelId.TIPS, nil)
    end

    if this.commonJudgeTable[3] then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drop")
    elseif not this.tempHasMoved then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
    end

    UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
        this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID])
    
    if this.tempHasMoved then
        
    else 
        if this.featureCellID <= UIItemOperationUtils.cellDatas.Count and this.featureSelectCell ~= this.currentSelectCell then
            this.FeatureReplaceCurrentCell()
        end
    end
    this.finger = nil
    this.commonJudgeTable[3] = false
end

function M.FeatureReplaceCurrentCell()
    if this.featureCellID < 0 then
        return 
    end
    if this.currentCellID ~= nil and this.currentCellID ~= -1 then
        this.CellSelectOuter[this.currentCellID]:SetActive(false)
    end

    this.currentCellID = this.featureCellID
    this.currentSelectCell = this.CellIcon[this.featureCellID].transform
    this.currentSelectCellParent = this.currentSelectCell.parent
    this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)

    this.CellSelectOuter[this.currentCellID]:SetActive(true)

    this.ResetDescInfo(this.currentCellID)
end

function M.CreateBagCell()
    this.tempTargetCellCount = UIItemOperationUtils.GetTargetBaseCellNum(UIItemOperationUtils.cellDatas.Count)
    if this.tempTargetCellCount >= this.cellCount + 1 then
        for i = this.cellCount + 1, this.tempTargetCellCount do
            --因为要+的是下一个Obj，所以是+1
            local tempCellParent = UIItemOperationUtils.GetTargetCellParent(#this.CellObj + 1, this.cellParent, this.bagParent)
            if #this.CellObj >= i then  --table中没有key值才可以这么用
                this.cellCount = this.cellCount + 1
                this.CellObj[i]:SetActive(true)
                UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount])
                if this.currentCellID ~= nil and this.currentCellID > 0 then
                    UIItemOperationUtils.TableReposition(tempCellParent, this.CellSelectOuter[this.currentCellID])
                else
                    UIItemOperationUtils.TableReposition(tempCellParent, nil)
                end
            else

                this.cellCount = this.cellCount + 1
                local obj = NGUITools.AddChild(tempCellParent.gameObject, this.cellTemplate)
                obj.name = string.format("Cell%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)

                table.insert(this.CellObj, this.cellCount, obj)
                table.insert(this.CellBG, this.cellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
                table.insert(this.CellEndurance, this.cellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
                table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
                table.insert(this.CellLabel, this.cellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
                table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
                this.CellSelectOuter[this.cellCount]:SetActive(false)

                UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount])
                tempCellParent:Reposition()
                if this.cellCount == 1 and UIItemOperationUtils.cellDatas.Count >= 1 then
                    --策划说要进去选中第一个的喽
                    this.currentCellID = 1
                    this.currentSelectCell = this.CellIcon[1].transform
                    this.currentSelectCellParent = obj.transform
                    this.CellSelectOuter[1]:SetActive(true)
                    this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
                        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
                end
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
    UIItemOperationUtils.RefreshCellBGColor(this.CellBG)
end

function M.ResetBagCell()
    if UIItemOperationUtils.cellDatas.Count > 0 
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
    local tempLoad = UIItemOperationUtils.cellDatas.Count
    local tempMaxLoad = math.floor(UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight() / UnityClassUtils.GameConfig.StandardWeight)
    -- this.LoadLabel.text = string.format("%d/%d", tempLoad, tempMaxLoad)
    -- this.LoadSlider.value = tempLoad / tempMaxLoad
    this.ResetDescInfo(this.currentCellID)
end

function M.RecoverBagCellPosition()
    this.cellSpringPanel.enabled = false
    this.cellPanel.transform.localPosition = UIItemOperationUtils.cellPanelBaseTransform
    this.cellPanel.clipOffset = UIItemOperationUtils.cellPanelBaseOffset
end
--end Loading Cells

function M.ResetDescInfo(cellID)
    if cellID == nil or cellID == -1 or cellID > UIItemOperationUtils.cellDatas.Count then
        this.CurrentItemIcon.spriteName = ""
        this.CurrentAboveIcon.spriteName = ""
        this.Itemname.text = ""
        this.NumberLabel.text = ""
        this.ItemIntroduceLabel.text = ""
        --this.ItemLoadLabel.text = ""
        --[[
        if this.ItemEnduceSlider.gameObject.activeSelf then
            this.ItemEnduceSlider.gameObject:SetActive(false)
        end
        ]]
        return
    end
    local tempCellData = UIItemOperationUtils.cellDatas[cellID - 1]

    UnityClassUtils.SetSprite(this.CurrentItemIcon, tempCellData.m_ItemID)
    if tempCellData.m_ItemCategry == 6 then
        UnityClassUtils.SetSprite(this.CurrentAboveIcon, tempCellData.m_RelatedID)
    else
        this.CurrentAboveIcon.spriteName = ""
    end
    this.Itemname.text = UnityClassUtils.LanguageString.GetLang(tempCellData.m_ItemName)
    this.NumberLabel.text = tempCellData.m_ItemCount
    this.ItemIntroduceLabel.text = UnityClassUtils.LanguageString.GetLang(tempCellData.m_ItemDesc)
    --this.ItemLoadLabel.text = tempCellData.m_ItemLoad * tempCellData.m_ItemCount
    --[[
    组件默认隐藏，不管了。当你不存在吧
    if not tempCellData.m_ItemValueMap:ContainsKey(20) then   --反正20是Enduce
        if this.ItemEnduceSlider.gameObject.activeSelf then
            this.ItemEnduceSlider.gameObject:SetActive(false)
        end
    else
        if not this.ItemEnduceSlider.gameObject.activeSelf then
            this.ItemEnduceSlider.gameObject:SetActive(true)
        end
        local tempEquipData = UnityClassUtils.EquipConfig.GetConfig(tempCellData.m_RelatedID)
        --就，不做空判断了啊
        this.ItemEnduceSlider.value = tempCellData.m_ItemValueMap:get_Item(20) / tempEquipData.Durable
    end
    ]]
end

--Button sudatto
function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.BAG, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

function M.OnUseButtonClick()
    if not this.currentCellUseable or UIItemOperationUtils.cellDatas.Count <= 0 then
        return
    end

    local tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end
    local currentCellCategry = tempDeleteData.m_ItemCategry
    local currentCellType = tempDeleteData.m_ItemType
    if currentCellCategry == 1 and currentCellType == 2 then
        UIItemOperationUtils.UseSupplyItem(tempDeleteData.m_ItemID, this.PlayerHero.heroId, 1, 0)
    elseif currentCellCategry == 2 then
        UIItemOperationUtils.UseEquipmentItem(this.PlayerHero.heroId, tempDeleteData.m_ItemType, tempDeleteData.m_EquipUUID, 1, 0)
        PanelManager.Close(PanelId.BAG, nil)
        PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
    elseif currentCellCategry == 3 or currentCellCategry == 4 then     
        --还需要判断是否在家里
        PanelManager.Close(PanelId.BAG, nil)
        UIItemOperationUtils.UseFurnitureItem(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID)
    elseif currentCellCategry == 6 then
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
    elseif currentCellCategry ==7 then
        --还需要判断是否在家里
        PanelManager.Close(PanelId.BAG, nil)
        local cell = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        UIItemOperationUtils.UseFurnitureItemByEuipUUID(cell.m_ItemID,cell.m_EquipUUID)
    end
end

function M.OnDestroyButtonClick()
    UnityClassUtils.LogUtils.Debug("destroy")
    if this.currentSelectCell == nil or nil == UIItemOperationUtils.cellDatas or UIItemOperationUtils.cellDatas.Count <= 0 then
        return
    end

    local deleteData = 
    {
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
        1,   --minNum
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount,     --maxNum
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount, --primaryNum
        EventConstants.MESSAGE_DELETE_ITEM,
        false
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, deleteData)
end

function M.DeleteItemCallback(msg)
    if nil == UIItemOperationUtils.cellDatas or UIItemOperationUtils.cellDatas.Count <= 0 then
        return
    end
    local tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end
    local tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    if UnityClassUtils.IsItemUseUUID(tempCellData) then
        if tempDeleteData.m_EquipUUID > 0 then
            UIItemOperationUtils.DeleteItem(tempDeleteData.m_EquipUUID, msg.Body, tempDeleteData.m_ItemCategry, 1, 0)
        end
    else
        UIItemOperationUtils.DeleteItem(tempDeleteData.m_ItemID, msg.Body, tempDeleteData.m_ItemCategry, 1, 0)
    end
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.BAG)
    end
end

function M.OnPetButtonClick()
    local tempOpenType = UnityClassUtils.PetMgr.Instance:OpenPetPanelStateCheck()
    if tempOpenType == 0 then
--        PanelManager.CheckShow(PanelId.PET_HOUSE, 1)
        PanelManager.CheckShow(PanelId.PET_EXPEDITION_PANEL)
        PanelManager.Close(PanelId.BAG)
    elseif tempOpenType == 1 then
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(10030012)
        local tempData = 
        {
            "1000266", 
            tempItemConfig.Id, 
            "1000849", 
            "1000161",
            EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE,
            UnityClassUtils.LanguageString.GetLang(tempItemConfig.Name),
            tempItemConfig.BluePrintId,
            EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE_CLOSE,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
    elseif tempOpenType == 2 then
        local tempPetHouseConfig = UnityClassUtils.ItemConfig.GetConfig(10030061)
        local tempParam = ""
        if nil ~= tempPetHouseConfig then
            tempParam = UnityClassUtils.LanguageString.GetLang(tempPetHouseConfig.Name)
        end
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000850", tempParam)
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
        end
    elseif tempOpenType == 3 then
--        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
--            local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1000851")
--            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)
--        end
        PanelManager.CheckShow(PanelId.PET_EXPEDITION_PANEL)
        PanelManager.Close(PanelId.BAG)
    elseif tempOpenType == 4 then
        PanelManager.CheckShow(PanelId.CHANGE_PET_NAME, {UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId})
        PanelManager.Close(PanelId.BAG)
    elseif tempOpenType == 5 then
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(10030061)
        local tempPetHouseConfig = UnityClassUtils.ItemConfig.GetConfig(10030012)
        local tempData = 
        {
            "1000266", 
            tempItemConfig.Id, 
            "1000850", 
            "1000161",
            EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE,
            UnityClassUtils.LanguageString.GetLang(tempItemConfig.Name),
            tempPetHouseConfig.BluePrintId,
            EventConstants.MESSAGE_CHAT_EJECT_CHECK_PET_HOUSE_CLOSE,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
    end
end

function M.OnClickDrawing()
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end
    local levelValue = hero.level
	if levelValue<UnityClassUtils.GameConfig.BagDrawingUnlockLevel then
		--提示多少级开启  等級不足的提示
 		local content = UnityClassUtils.LanguageString.GetLang("1001691",levelValue)
        UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
		return
    end
    
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.Close(PanelId.BAG)
    PanelManager.CheckShow(PanelId.BLUEPRINT, 4)
end

function M.OnClickCooking()
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end
    local levelValue = hero.level
	if levelValue<UnityClassUtils.GameConfig.BagCookUnlockLevel then
		--提示多少级开启  等級不足的提示
 		local content = UnityClassUtils.LanguageString.GetLang("1001691",levelValue)
        UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
		return
    end
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.Close(PanelId.BAG)
    local jumpId = UnityClassUtils.GameConfig.BagCookGotoId
    PanelManager.CheckShow(PanelId.BLUEPRINT, jumpId)
end

--end Button sudatto

function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
end

return UIBagPanel