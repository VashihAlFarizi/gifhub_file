local EventConstants = require("ZG3/Constants/EventConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local yield = coroutine.yield
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local TimeUtils = ZG3.Utils.TimeUtils

local GuiUtils = ZG3.Utils.GuiUtils


local UIShopMainPanel = {
    DoClickTab = -1,     --当前已显示的tab
    SHOP_ITEM_MAX_CONTAINERS = 8,
    SHOP_NEW_ITEM_MAX_CONTAINERS = 4,

    SHOP_DIAMOND_DOUBLE_POS =  Vector3.New(0, 38, 0),
    SHOP_DIAMOND_COMMON_POS =  Vector3.New(0, 17, 0),
}

local M = UIShopMainPanel
local this = UIShopMainPanel

function M.Awake(go)
    this.obj = go

--Tab 
    this.RootObj = UIUtils.FindChildGo(go, "LabelPage")
    this.BestLabel = UIUtils.FindChildComponent(this.RootObj, "BestButton/BestLabel", UILabel)
    this.WeaponLabel = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/WeaponLabel", UILabel)
    this.EquipLabel = UIUtils.FindChildComponent(this.RootObj, "EquipButton/EquipLabel", UILabel)
    this.MoneyLabel = UIUtils.FindChildComponent(this.RootObj, "MoneyButton/MoneyLabel", UILabel)
    this.BuildingLabel = UIUtils.FindChildComponent(this.RootObj, "BuildingButton/BuildingLabel", UILabel)
    this.MotorLabel = UIUtils.FindChildComponent(this.RootObj, "MotorButton/MotorLabel", UILabel)

    this.BestIcon = UIUtils.FindChildComponent(this.RootObj, "BestButton/BestButtonIcon", UISprite)
    this.WeaponIcon = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/WeapontButtonIcon", UISprite)
    this.EquipIcon = UIUtils.FindChildComponent(this.RootObj, "EquipButton/EquipButtonIcon", UISprite)
    this.MoneyIcon = UIUtils.FindChildComponent(this.RootObj, "MoneyButton/MoneyButtonIcon", UISprite)
    this.BuildingIcon = UIUtils.FindChildComponent(this.RootObj, "BuildingButton/BuildingButtonIcon", UISprite)
    this.MotorIcon = UIUtils.FindChildComponent(this.RootObj, "MotorButton/MotorButtonIcon", UISprite)

    this.BestSelected = UIUtils.FindChildComponent(this.RootObj, "BestButton/buttonhigh", UISprite)
    this.WeaponSelected = UIUtils.FindChildComponent(this.RootObj, "WeaponButton/buttonhigh", UISprite)
    this.EquipSelected = UIUtils.FindChildComponent(this.RootObj, "EquipButton/buttonhigh", UISprite)
    this.MoneySelected = UIUtils.FindChildComponent(this.RootObj, "MoneyButton/buttonhigh", UISprite)
    this.BuildingSelected = UIUtils.FindChildComponent(this.RootObj, "BuildingButton/buttonhigh", UISprite)
    this.MotorSelected = UIUtils.FindChildComponent(this.RootObj, "MotorButton/buttonhigh", UISprite)

--DispObjs
    this.GoldLabel =  UIUtils.FindChildComponent(go, "ZGold/ZGoldBG/Label", UILabel)

    this.SupplyHintObj = UIUtils.FindChildGo(go, "BoxBtn/Sprite")
    this.SupplyHintLabel = UIUtils.FindChildComponent(go, "BoxBtn/Sprite/Label", UILabel)

    --ShopItem
    this.ShopItemPanel = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel", UIPanel)
    this.ShopItemScrollView = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel", UIScrollView)
    this.ShopItemGrid = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel/Grid", UIGrid)
    this.ShopItemTemplete = UIUtils.FindChildGo(go, "Multiplexing/GiftBG")
    this.ShopItemScrollBar = UIUtils.FindChildComponent(go, "Package/PackageBG/LineBG", UIScrollBar)

    --Diamond
    this.ShopDiamondPanel = UIUtils.FindChildComponent(go, "Package/PackageBG/DiamondPanel", UIPanel)
    this.ShopDiamondScrollView = UIUtils.FindChildComponent(go, "Package/PackageBG/DiamondPanel", UIScrollView)
    this.ShopDiamondGrid = UIUtils.FindChildComponent(go, "Package/PackageBG/DiamondPanel/Grid", UIGrid)
    this.ShopDiamondTemplete = UIUtils.FindChildGo(go, "Multiplexing/DiamondBG")
    this.ShopDiamondTabDoubleSign = UIUtils.FindChildGo(this.RootObj, "MoneyButton/2value")
    --monthly
    this.ShopMonthlyPanel = UIUtils.FindChildGo(go, "Package/PackageBG/DiamondPanel/MonthlyCard")
    this.ShopMonthlyDes = UIUtils.FindChildComponent(go, "Package/PackageBG/DiamondPanel/MonthlyCard/MonthlyCardBG/MonthLabel/Label", UILabel)
    this.ShopMonthlyPriceLbl = UIUtils.FindChildComponent(go, "Package/PackageBG/DiamondPanel/MonthlyCard/MonthlyCardBG/GiftPriceBG/Price02/CostLabel", UILabel)

    --ContainsItem  剩下的即时获取，即时修改
    this.ContainsItemTemplete = UIUtils.FindChildGo(go, "Multiplexing/ItemBG")

    --Supply
    this.SupplyObj = UIUtils.FindChildGo(go, "InBoxPanel")
    this.SupplyItemPanel = UIUtils.FindChildComponent(go, "InBoxPanel/InBoxBG/PackagePanel", UIPanel)
    this.SupplyItemScrollView = UIUtils.FindChildComponent(go, "InBoxPanel/InBoxBG/PackagePanel", UIScrollView)
    this.SupplyItemGrid = UIUtils.FindChildComponent(go, "InBoxPanel/InBoxBG/PackagePanel/Grid", UIGrid)
    this.SupplyTemplete = UIUtils.FindChildGo(go, "InBoxPanel/InBoxBG/ShopInBox")

--    this.NoviceGift = go.transform:Find("BottonBG/NoviceGiftBG")
--    this.NoviceGiftLabel = go.transform:Find("BottonBG/NoviceGiftBG/CountDownLabel"):GetComponent(typeof(UILabel))

--itemsTable
    this.ItemsObj = {}
    this.ItemsMainIcon = {}
    this.ItemsTitle = {}
    this.ItemsSellOut = {}
    this.ItemsHotTip = {}
    this.ItemsTitelBG = {}
    this.ItemCountDown = {}
    this.ItemCountDownLabel = {}

--key:exchangeId
    this.ItemSellOutIdKey = {}
    this.ItemCountDownIdKey = {}
    this.ItemCountDownLabelIdKey = {}

--插点东西
    this.ItemsConfirmIcon = {}
    this.ItemsBG = {}
    this.ItemIsNewIcon = {}

    this.ItemsDesc = {}
    this.ItemCostType = {}
    this.ItemsCostLabel = {}
    this.ItemsOriginalCostLabel = {}
    this.ItemsDiscountPercentLabel = {}
    this.ItemsContainsGrid = {}
    this.ItemsCellsCount = {}
    this.ItemsCellsObj = {}
--为大图差点东西
    this.ItemsNewContainsGrid = {}
    this.ItemsNewMainIcon = {}
    this.ItemsDescBG = {}

--diamondTable
    this.DiamondsObj = {}
    this.DiamondsMainIcon = {}
    this.DiamondsTitle = {}
    this.DiamondsNumIcon = {}
    --this.DiamondsHotTip = {}
    this.DiamondsDoubleTip = {}
    this.DiamondsTitelBG = {}
    this.DiamondsCostLabel = {}
    this.DIamondsDoubleDescObj = {}
    this.DIamondsDoubleDescLabel = {}

--uspplysTable
    this.SupplysObj = {}
    this.SupplysIcon = {}
    this.SupplysAboveIcon = {}
    this.SupplysCount = {}
    this.SupplysName = {}
    this.SupplysTime = {}

--data
    this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_BestItemMap
    this.currentSupplyData = UnityClassUtils.ShopItemMgr.Instance.m_ShopSupplyList
    this.onsaleOpenBoxData = UnityClassUtils.ShopItemMgr.Instance.m_OpenBoxInfoMap
    this.monthlyItemData = UnityClassUtils.ShopItemMgr.Instance.m_MonthlyItem

    this.cellItemCount = 0
    this.cellDiamondCount = 0
    this.supplyCellCount = 0

    if this.ShopItemTemplete.activeSelf then
        this.ShopItemTemplete:SetActive(false)
    end
    if this.ShopDiamondTemplete.activeSelf then
        this.ShopDiamondTemplete:SetActive(false)
    end
    if this.ContainsItemTemplete.activeSelf then
        this.ContainsItemTemplete:SetActive(false)
    end
    if this.SupplyTemplete.activeSelf then
        this.SupplyTemplete:SetActive(false)
    end

    this.ShopItemScrollView.onDragStarted = this.OnShopDragStarted
    this.ShopItemScrollView.onDragFinished = this.OnShopDragFinished

    this.SupplyItemScrollView.onDragStarted = this.OnSupplyDragStarted
    this.SupplyItemScrollView.onDragFinished = this.OnSupplyDragFinished
end

function M.UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_SHOP_MAIN, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_BEST, this.OnBestTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_WEAPON, this.OnWeaponTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_EQUIP, this.OnEquipTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnMoneyTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_BUILDING, this.OnBuildingTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MOTOR, this.OnMotorTabClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_BUY_ITEM, this.OnItemCellClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OPEN_SUPPLY, this.OnOpenSupplyClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_CLOSE_SUPPLY, this.OnCloseSupplyClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_TAKE_SUPPLY, this.OnTakeSupplyClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_TIPS, this.OnSupplyIconClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_BUY_MONTHLY, this.OnMonthlyBuyClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_EXCHANGE_STORE_CLICK, this.OnShowExchangeStore)


    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_REFRESH_SHOP_CELL, this.RefreshShopCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshSupplyCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_REFRESH_DISP, this.RefreshShopDisp)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.RefreshPlayerGold)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_ITEM_COUNT_DOWN, this.ShopItemCountDown)


--    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_NEWER_GIFT_STATE, this.RefreshNewerCountDown)
--    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_PANEL_NEWER_CLICK, this.OnNewerClick)
end

function M.Initialize()

end

--msg.Body true 打开储藏物品页面喽
--1 OnBestTabClick
--2 weapon
--3 equip
--4 Money

function M.OnShow(msg)
    UnityClassUtils.ShopMain = this
    this.OnStartClickTab = 0
    this.indicator=nil
    if type(msg.Body)=="table" then
        local linktype=msg.Body[1]
        local linkid=msg.Body[2]
        if linktype==1 then
            local shopData = UnityClassUtils.ExchangeConfig.GetConfig(linkid)
            local hotdata = UnityClassUtils.ShopItemMgr.Instance.m_BestItemMap

            local isInBest=false
            local sizeA=hotdata.Count
            for i=0,sizeA-1 do

                if linkid==hotdata[i].id then
                    isInBest=true

                end
            end
            if isInBest==true then
                this.OnStartClickTab=0
            else
                local WeaponData=UnityClassUtils.ShopItemMgr.Instance.m_WeaponItemMap
                for w=0,WeaponData.Count-1 do
                    if linkid==WeaponData[w].id then
                        this.OnStartClickTab=1
                        break;
                    end
                end
                local EquipData=UnityClassUtils.ShopItemMgr.Instance.m_EquipItemMap
                for ei=0,EquipData.Count-1 do
                    if linkid==EquipData[ei].id then
                        this.OnStartClickTab=2
                        break;
                    end
                end
                local MoneyData=UnityClassUtils.ShopItemMgr.Instance.m_MoneyItemMap
                for ei=0,MoneyData.Count-1 do
                    if linkid==MoneyData[ei].id then
                        this.OnStartClickTab=3
                        break;
                    end
                end
                local BuildingData=UnityClassUtils.ShopItemMgr.Instance.m_BuildingItemMap
                for ei=0,BuildingData.Count-1 do
                    if linkid==BuildingData[ei].id then
                        this.OnStartClickTab=4
                        break;
                    end
                end
                local MotorData=UnityClassUtils.ShopItemMgr.Instance.m_MotorItemMap
                for ei=0,MotorData.Count-1 do
                    if linkid==MotorData[ei].id then
                        this.OnStartClickTab=5
                        break;
                    end
                end
            end
            this.indicator=linkid
            this.OnClickTab(this.OnStartClickTab)
            this.RefreshPlayerGold()
            this.RefreshShopDisp()
            CoroutineMgr.StartCoroutine(this.ScrollIt, nil)
        end
    else
        if type(msg.Body) == "number" then
            this.OnStartClickTab = msg.Body
        end
        this.OnClickTab(this.OnStartClickTab)
        this.RefreshPlayerGold()
        this.RefreshShopDisp()
        if type(msg.Body) == "boolean" and msg.Body ~= nil then
            if msg.Body then
                this.OnOpenSupplyClick()
            end
        end
    end
   
    if this.SupplyObj.activeSelf then
        this.RefreshSupplyCell()
    end

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLOSE_SHOP_MAIN, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_BEST, this.OnBestTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_WEAPON, this.OnWeaponTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_EQUIP, this.OnEquipTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnMoneyTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_BUILDING, this.OnBuildingTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MOTOR, this.OnMotorTabClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_BUY_ITEM, this.OnItemCellClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OPEN_SUPPLY, this.OnOpenSupplyClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_CLOSE_SUPPLY, this.OnCloseSupplyClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_TAKE_SUPPLY, this.OnTakeSupplyClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_TIPS, this.OnSupplyIconClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_BUY_MONTHLY, this.OnMonthlyBuyClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_EXCHANGE_STORE_CLICK, this.OnShowExchangeStore)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SHOP_CELL, this.RefreshShopCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshSupplyCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_DISP, this.RefreshShopDisp)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.RefreshPlayerGold)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_ITEM_COUNT_DOWN, this.ShopItemCountDown)


--    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_NEWER_GIFT_STATE, this.RefreshNewerCountDown)
--    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_PANEL_NEWER_CLICK, this.OnNewerClick)
--    this.RefreshNewerCountDown(nil)
end

function M.ScrollIt()
    yield(WaitableUtils.WaitTime(0.2))
      --在这里调整位置
      if this.indicator~=nil then
        for i=0,this.currentShopData.Count-1 do
            if this.currentShopData[i].id==this.indicator then
                --local w=this.ItemsObj[i+1]:GetComponent(typeof(UIWidget)).width
                local w=this.ShopItemGrid.cellWidth
                local containerWidth=this.ShopItemPanel.width
                local ItemCount=this.currentShopData.Count
                local currentItemPos=i*w
--                local offset=0-currentItemPos
                local minPos=containerWidth-ItemCount*w
                if  minPos<0 then
                    local rateValue = currentItemPos / (ItemCount*w - containerWidth)
                    rateValue = rateValue > 1 and 1 or rateValue
                    this.ShopItemScrollBar.value = rateValue
--                    if offset<=minPos then
--                        offset=minPos
--                    end
--                    local atrPosBtn = this.ShopItemPanel.transform.localPosition
--                    atrPosBtn.x=offset
--                    this.ShopItemPanel.transform.localPosition=atrPosBtn
--                    this.ShopItemPanel.clipOffset = Vector2.New(-offset, this.ShopItemPanel.clipOffset.y)
                else    --该区域能全部显示不需要移动
                    this.ShopItemScrollBar.value = 0
--                    offset=0
--                    local atrPosBtn = this.ShopItemPanel.transform.localPosition
--                    atrPosBtn.x=offset
--                    this.ShopItemPanel.transform.localPosition=atrPosBtn
--                    this.ShopItemPanel.clipOffset = Vector2.New(-offset, this.ShopItemPanel.clipOffset.y)
                end
                break
            end
        end
    end
    this.indicator=nil
end



function M.OnClickTab(tabID)

    -- 再次点击当前tab不再刷新
    if (this.DoClickTab == tabID) then
        return
    end
    this.DoClickTab = tabID

    this.RefreshTabDisp(this.DoClickTab)
    if tabID == 0 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_BestItemMap
        this.RefreshShopCell()
    elseif tabID == 1 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_WeaponItemMap
        this.RefreshShopCell()
    elseif tabID == 2 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_EquipItemMap
        this.RefreshShopCell()
    elseif tabID == 3 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_MoneyItemMap
        this.RefreshShopCell(false)
    elseif tabID == 4 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_BuildingItemMap
        this.RefreshShopCell()
    elseif tabID == 5 then
        this.currentShopData = UnityClassUtils.ShopItemMgr.Instance.m_MotorItemMap
        this.RefreshShopCell()
    end

    this.RefreshCellParentPos()
end

function M.Start()
    -- this.OnClickTab(this.OnStartClickTab)
    -- this.RefreshShopCell()
    -- this.RefreshCellParentPos()

    -- this.RefreshPlayerGold()
    -- this.RefreshShopDisp()
               
end

function M.Update()

end

function M.OnClose()
    this.DoClickTab = -1
    this.UnReigsterEvents()
end

function M.OnDestroy()
    this.ShopItemScrollView.onDragStarted = this.ShopItemScrollView.onDragStarted - this.OnShopDragStarted
    this.ShopItemScrollView.onDragFinished = this.ShopItemScrollView.onDragFinished - this.OnShopDragFinished

    this.SupplyItemScrollView.onDragStarted = this.SupplyItemScrollView.onDragStarted - this.OnSupplyDragStarted
    this.SupplyItemScrollView.onDragFinished = this.SupplyItemScrollView.onDragFinished - this.OnSupplyDragFinished
end

--Desc
function M.RefreshTabDisp(toggleID)

    this.BestLabel.color = UnityClassUtils.ColorGray
    this.WeaponLabel.color = UnityClassUtils.ColorGray
    this.EquipLabel.color = UnityClassUtils.ColorGray
    this.MoneyLabel.color = UnityClassUtils.ColorGray
    this.BuildingLabel.color = UnityClassUtils.ColorGray
    this.MotorLabel.color = UnityClassUtils.ColorGray
    --this.BestIcon.spriteName = "Blueprints_Icon_All02"
    --this.WeaponIcon.spriteName = "Blueprints_Icon_Weapon02"
    --this.EquipIcon.spriteName = "Blueprints_Icon_Equip02"
    --this.MoneyIcon.spriteName = "Blueprints_Icon_Build02"

    this.BestSelected.color = UnityClassUtils.ColorTransparency
    this.WeaponSelected.color = UnityClassUtils.ColorTransparency
    this.EquipSelected.color = UnityClassUtils.ColorTransparency
    this.MoneySelected.color = UnityClassUtils.ColorTransparency
    this.BuildingSelected.color = UnityClassUtils.ColorTransparency
    this.MotorSelected.color = UnityClassUtils.ColorTransparency
    if toggleID == 0 then
        --this.AllIcon.spriteName = "Blueprints_Icon_All01"
        this.BestLabel.color = UnityClassUtils.ColorWhite
        this.BestSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 5 then
        this.MotorLabel.color =  UnityClassUtils.ColorWhite
        this.MotorSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 4 then
        this.BuildingLabel.color =  UnityClassUtils.ColorWhite
        this.BuildingSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 3 then 
        --this.BuildIcon.spriteName = "Blueprints_Icon_Build01"
        this.MoneyLabel.color =  UnityClassUtils.ColorWhite
        this.MoneySelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 2 then 
        --this.EquipIcon.spriteName = "Blueprints_Icon_Equip01"
        this.EquipLabel.color =  UnityClassUtils.ColorWhite
        this.EquipSelected.color = UnityClassUtils.ColorWhite
    elseif toggleID == 1 then 
        --this.WeaponIcon.spriteName = "Blueprints_Icon_Weapon01"
        this.WeaponLabel.color =  UnityClassUtils.ColorWhite
        this.WeaponSelected.color = UnityClassUtils.ColorWhite
    end

end

function M.RefreshPlayerGold()
    this.GoldLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.RefreshShopDisp()
    this.targetSupplyCellCount = this.currentSupplyData.Count
    if this.targetSupplyCellCount <= 0 then
        if this.SupplyHintObj.activeSelf then
            this.SupplyHintObj:SetActive(false)
        end
    else
        if not this.SupplyHintObj.activeSelf then
            this.SupplyHintObj:SetActive(true)
        end
        this.SupplyHintLabel.text = this.targetSupplyCellCount
    end
end

--drag
function M.OnShopDragStarted()
    this.startPos = this.ShopItemScrollView.gameObject.transform.localPosition;
end

function M.OnShopDragFinished()
    --纵向
    if (this.ShopItemScrollView.shouldMoveHorizontally == false) then
        --UIScrollView.DragEffect.MomentumAndSpring 2
        if (this.ShopItemScrollView.dragEffect == 2) then
            --往上拽的不需要处理.
            local endPos = this.ShopItemScrollView.gameObject.transform.localPosition
            if (endPos.x - this.startPos.x < 0) then
                return
            end
            --Spring back into place
            --先让立即恢复原来的逻辑位置，再开始走SpringPanel 回到顶部
            this.ShopItemScrollView:RestrictWithinBounds(true, true, false)
            SpringPanel.Begin(this.ShopItemScrollView.gameObject, this.startPos, 10)
        end
    end
end
function M.OnSupplyDragStarted()
    this.startPos = this.SupplyItemScrollView.gameObject.transform.localPosition;
end

function M.OnSupplyDragFinished()
    --纵向
    if (this.SupplyItemScrollView.shouldMoveVertically == false) then
        --UIScrollView.DragEffect.MomentumAndSpring 2
        if (this.SupplyItemScrollView.dragEffect == 2) then
            --往上拽的不需要处理.
            local endPos = this.SupplyItemScrollView.gameObject.transform.localPosition
            if (endPos.y - this.startPos.y > 0) then
                return
            end
            --Spring back into place
            --先让立即恢复原来的逻辑位置，再开始走SpringPanel 回到顶部
            this.SupplyItemScrollView:RestrictWithinBounds(true, false, true)
            SpringPanel.Begin(this.SupplyItemScrollView.gameObject, this.startPos, 10)
        end
    end
end

--end


--Item
function M.RefreshShopCell(isItem)
    if nil ~= isItem and (not isItem or (isItem.Body ~= nil and not isItem.Body)) then
        this.CreateDiamondCell()
        if this.cellDiamondCount > 0 then
            for i = 1, this.cellDiamondCount do
                this.InitDiamondCellInfo(i)
            end
        end
    else
        this.CreateShopCell()
        this.ItemSellOutIdKey = {}
        this.ItemCountDownIdKey = {}
        this.ItemCountDownLabelIdKey = {}
        if this.cellItemCount > 0 then
            for i = 1, this.cellItemCount do
                this.InitShopCellInfo(i)
            end
        end
    end
    this.RefreshDiamondDoubleSign()
    this.RefreshDiamondGridMonthlyPos()
end

function M.RefreshDiamondDoubleSign()
    local isShowSign = UnityClassUtils.ShopItemMgr.Instance:IsShowDoubleTab()
    if this.ShopDiamondTabDoubleSign.activeSelf ~= isShowSign then
        this.ShopDiamondTabDoubleSign:SetActive(isShowSign)
    end
end

function M.CreateShopCell()
    if not this.ShopItemPanel.gameObject.activeSelf then
        this.ShopItemPanel.gameObject:SetActive(true)
    end
    if this.ShopDiamondPanel.gameObject.activeSelf then
        this.ShopDiamondPanel.gameObject:SetActive(false)
    end
    this.tempTargetCellCount = this.currentShopData.Count
    
    if this.tempTargetCellCount >= this.cellItemCount + 1 then
        for i = this.cellItemCount + 1, this.tempTargetCellCount do
            if #this.ItemsObj >= i then  --table中没有key值才可以这么用
                this.cellItemCount = this.cellItemCount + 1
                this.ItemsObj[this.cellItemCount]:SetActive(true)
            else
                this.cellItemCount = this.cellItemCount + 1
                local obj = NGUITools.AddChild(this.ShopItemGrid.gameObject, this.ShopItemTemplete)
                obj.name = string.format("Cell_%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)
                table.insert(this.ItemsObj, this.cellItemCount, obj)
                table.insert(this.ItemsMainIcon, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftImage", UISprite))
                table.insert(this.ItemsTitle, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftName", UILabel))
                table.insert(this.ItemsSellOut, this.cellItemCount, UIUtils.FindChildGo(obj, "SELLOUTImage"))
                table.insert(this.ItemCountDown, this.cellItemCount, UIUtils.FindChildGo(obj, "CountDown"))
                table.insert(this.ItemCountDownLabel, this.cellItemCount, UIUtils.FindChildComponent(obj, "CountDown/TimeNumberLabel", UILabel))
                table.insert(this.ItemsHotTip, this.cellItemCount, UIUtils.FindChildGo(obj, "TittleBG/HotTittle"))
                table.insert(this.ItemsTitelBG, this.cellItemCount, UIUtils.FindChildComponent(obj, "TittleBG/RedTittle", UISprite))
                table.insert(this.ItemsConfirmIcon, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftPriceBG", UISprite))
                table.insert(this.ItemsBG, this.cellItemCount, obj:GetComponent(typeof(UISprite)))
                table.insert(this.ItemIsNewIcon, this.cellItemCount, UIUtils.FindChildGo(obj, "GiftPriceBG/NewIcon"))
                table.insert(this.ItemsContainsGrid, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftContent", UITable))
                table.insert(this.ItemsCellsCount, this.cellItemCount, 0)
                table.insert(this.ItemsCellsObj, this.cellItemCount, {})
                table.insert(this.ItemsNewContainsGrid, this.cellItemCount, UIUtils.FindChildComponent(obj, "NewGiftContent", UITable))
                table.insert(this.ItemsNewMainIcon, this.cellItemCount, UIUtils.FindChildComponent(obj, "NewGiftImage", UISprite))
                table.insert(this.ItemsDescBG, this.cellItemCount, UIUtils.FindChildGo(obj, "GiftTextBG"))
            end
            --3买的物品是钻石。需要显示不同的DispLabel
            local commonDescObj = UIUtils.FindChildGo(this.ItemsObj[this.cellItemCount], "GiftTextBG")
            local dimmonDescObj = UIUtils.FindChildGo(this.ItemsObj[this.cellItemCount], "DiamondsTextBG")

            if this.currentShopData[this.cellItemCount - 1].goodsType == 3 then
                if commonDescObj.activeSelf then
                    commonDescObj:SetActive(false)
                end
                if not dimmonDescObj.activeSelf then
                    dimmonDescObj:SetActive(true)
                end
                if this.ItemsDesc[this.cellItemCount] == nil then
                    table.insert(this.ItemsDesc, this.cellItemCount, UIUtils.FindChildComponent(dimmonDescObj, "GiftTextLabel", UILabel))
                else
                    this.ItemsDesc[this.cellItemCount] = UIUtils.FindChildComponent(dimmonDescObj, "GiftTextLabel", UILabel)
                end
            else
                if not commonDescObj.activeSelf then
                    commonDescObj:SetActive(true)
                end
                if dimmonDescObj.activeSelf then
                    dimmonDescObj:SetActive(false)
                end
                if this.ItemsDesc[this.cellItemCount] == nil then
                    table.insert(this.ItemsDesc, this.cellItemCount, UIUtils.FindChildComponent(commonDescObj, "GiftTextLabel", UILabel))
                else
                    this.ItemsDesc[this.cellItemCount] = UIUtils.FindChildComponent(commonDescObj, "GiftTextLabel", UILabel)
                end
            end
        end
    --minus
    else
        if this.tempTargetCellCount + 1 <= this.cellItemCount then
            for i = this.tempTargetCellCount + 1, this.cellItemCount do
                if this.ItemsObj[i].activeSelf then
                    this.ItemsObj[i]:SetActive(false)
                end
            end
            this.cellItemCount = this.tempTargetCellCount
        end
    end

    this.ShopItemGrid:Reposition()
end

function M.InitShopCellInfo(cellID)
    local tempCellData = this.currentShopData[cellID - 1]
    local tempMainIcon = nil
    local tempContainsGrid = nil
    local tempDispMaxNum = nil
    local tempMainIconSpriteName = nil

    --每次刷新都要改的喽。咱有什么办法
    --1.钻石，不打折 2.钱，不打折    3.钻石，打折    4.钱，打折
    --暂时没有钻石
    local tempItemCostType = 2
    if this.currentShopData[cellID - 1].type == 4 then
        tempItemCostType = 1
        if this.currentShopData[cellID - 1].isLottery <= 0 and this.currentShopData[cellID - 1].originalPrice ~= nil and this.currentShopData[cellID - 1].originalPrice ~= "" then
            tempItemCostType = 3
        end
    else
        if this.currentShopData[cellID - 1].isLottery <= 0 and this.currentShopData[cellID - 1].originalPrice ~= nil and this.currentShopData[cellID - 1].originalPrice ~= "" then
            tempItemCostType = 4
        end
    end

    this.ItemCostType[cellID] = tempItemCostType
    local tempP1 = UIUtils.FindChildGo(this.ItemsObj[cellID], "GiftPriceBG/Price01")
    local tempP2 = UIUtils.FindChildGo(this.ItemsObj[cellID], "GiftPriceBG/Price02")
    local tempP3 = UIUtils.FindChildGo(this.ItemsObj[cellID], "GiftPriceBG/Price03")
    local tempP4 = UIUtils.FindChildGo(this.ItemsObj[cellID], "GiftPriceBG/Price04")
    local tempBoxDiscountObj = nil
    local tempBoxDiscountLabel = nil
    if tempP1.activeSelf ~= (tempItemCostType == 1) then
        tempP1:SetActive(tempItemCostType == 1)
    end
    if tempP2.activeSelf ~= (tempItemCostType == 2) then
        tempP2:SetActive(tempItemCostType == 2)
    end
    if tempP3.activeSelf ~= (tempItemCostType == 3) then
        tempP3:SetActive(tempItemCostType == 3)
    end
    if tempP4.activeSelf ~= (tempItemCostType == 4) then
        tempP4:SetActive(tempItemCostType == 4)
    end
    if tempItemCostType == 1 then
        this.ItemsCostLabel[cellID] = UIUtils.FindChildComponent(tempP1, "CostLabel", UILabel)
        tempBoxDiscountObj = UIUtils.FindChildGo(tempP1, "Sprite")
        tempBoxDiscountLabel = UIUtils.FindChildComponent(tempP1, "Sprite/Label", UILabel)
    elseif tempItemCostType == 3 then
        this.ItemsCostLabel[cellID] = UIUtils.FindChildComponent(tempP3, "CostLabel", UILabel)
        this.ItemsOriginalCostLabel[cellID] = UIUtils.FindChildComponent(tempP3, "OriginalCostLabel", UILabel)
        this.ItemsDiscountPercentLabel[cellID] = UIUtils.FindChildComponent(tempP3, "Sprite/Label", UILabel)
    elseif tempItemCostType == 2 then
        this.ItemsCostLabel[cellID] = UIUtils.FindChildComponent(tempP2, "CostLabel", UILabel)
        tempBoxDiscountObj = UIUtils.FindChildGo(tempP2, "Sprite")
        tempBoxDiscountLabel = UIUtils.FindChildComponent(tempP2, "Sprite/Label", UILabel)
    elseif tempItemCostType == 4 then
        this.ItemsCostLabel[cellID] = UIUtils.FindChildComponent(tempP4, "CostLabel", UILabel)
        this.ItemsOriginalCostLabel[cellID] = UIUtils.FindChildComponent(tempP4, "OriginalCostLabel", UILabel)
        this.ItemsDiscountPercentLabel[cellID] = UIUtils.FindChildComponent(tempP4, "Sprite/Label", UILabel)
    end
    if nil ~= tempBoxDiscountObj and tempBoxDiscountObj.activeSelf then
        tempBoxDiscountObj:SetActive(false)
    end
    --end

    if tempCellData.iconType == 1 then
        this.ItemsContainsGrid[cellID].gameObject:SetActive(true)
        this.ItemsMainIcon[cellID].gameObject:SetActive(true)
        this.ItemsNewContainsGrid[cellID].gameObject:SetActive(false)
        this.ItemsNewMainIcon[cellID].gameObject:SetActive(false)
        this.ItemsDescBG[cellID]:SetActive(true)
        tempMainIcon = this.ItemsMainIcon[cellID]
        tempContainsGrid = this.ItemsContainsGrid[cellID]
        tempDispMaxNum = this.SHOP_ITEM_MAX_CONTAINERS
        tempMainIconSpriteName = tempCellData.art
    elseif tempCellData.iconType == 2 then
        this.ItemsContainsGrid[cellID].gameObject:SetActive(false)
        this.ItemsMainIcon[cellID].gameObject:SetActive(false)
        this.ItemsNewContainsGrid[cellID].gameObject:SetActive(true)
        this.ItemsNewMainIcon[cellID].gameObject:SetActive(true)
        this.ItemsDescBG[cellID]:SetActive(false)
        tempMainIcon = this.ItemsNewMainIcon[cellID]
        tempContainsGrid = this.ItemsNewContainsGrid[cellID]
        tempDispMaxNum = this.SHOP_NEW_ITEM_MAX_CONTAINERS
        tempMainIconSpriteName = tempCellData.bigImage
    else
        
    end
    if nil ~= tempMainIcon and nil ~= tempMainIconSpriteName then
        tempMainIcon.spriteName = tempMainIconSpriteName
    else
        
    end
    this.ItemsTitle[cellID].text = UnityClassUtils.LanguageString.GetLang(tempCellData.name)
    if not UnityClassUtils.ShopItemMgr.Instance:IsOnSale(tempCellData.id) then
        if not this.ItemsSellOut[cellID].activeSelf then
            this.ItemsSellOut[cellID]:SetActive(true)
        end
    else
        if this.ItemsSellOut[cellID].activeSelf then
            this.ItemsSellOut[cellID]:SetActive(false)
        end
    end
    this.ItemSellOutIdKey[tempCellData.id] = this.ItemsSellOut[cellID]
    if UnityClassUtils.ShopItemMgr.Instance:IsTimedBagOnSale(tempCellData.id) then
        if not this.ItemCountDown[cellID].activeSelf then
            this.ItemCountDown[cellID]:SetActive(true)
        end
        this.ItemCountDownLabel[cellID].text = TimeUtils.GetTimeSymbolDesc2(UnityClassUtils.ShopItemMgr.Instance:GetShopItemLeftTime(tempCellData.id))
    else
        if this.ItemCountDown[cellID].activeSelf then
            this.ItemCountDown[cellID]:SetActive(false)
        end
    end
    this.ItemCountDownIdKey[tempCellData.id] = this.ItemCountDown[cellID]
    this.ItemCountDownLabelIdKey[tempCellData.id] = this.ItemCountDownLabel[cellID]
    if tempCellData.best == 1 then
        if not this.ItemsHotTip[cellID].activeSelf then
            this.ItemsHotTip[cellID]:SetActive(true)
        end
    else
        if this.ItemsHotTip[cellID].activeSelf then
            this.ItemsHotTip[cellID]:SetActive(false)
        end
    end

    this.SetGoodsNameBG(this.ItemsTitelBG[cellID], tempCellData.goodsNameBg)

    if tempCellData.isLottery > 0 then
        this.ItemsConfirmIcon[cellID].spriteName = "Blueprints_Btn_Hecheng"
    else
        this.ItemsConfirmIcon[cellID].spriteName = "Shop_Btn_Buy"
    end
    if tempCellData.isLottery > 0 then
        if tempCellData.isLottery == 2 then
            this.ItemsBG[cellID].spriteName = "Shop_Bg_Box_Equip"
        elseif tempCellData.isLottery == 3 then
            this.ItemsBG[cellID].spriteName = "Shop_Bg_Box_Good"
        elseif tempCellData.isLottery == 1 then
            this.ItemsBG[cellID].spriteName = "Shop_Bg_Box_Weapon"
        else
            this.ItemsBG[cellID].spriteName = "Shop_Bg_Goods"
        end
        --tempCellData.originalPrice ~= nil == true我就日了狗了
        if nil ~= tempCellData.saleOff and tempCellData.saleOff ~= ""
            and (this.ItemCostType[cellID] == 1 or this.ItemCostType[cellID] == 2) then
            if nil ~= tempBoxDiscountObj then
                tempBoxDiscountObj:SetActive(true)
            end
            if nil ~= tempBoxDiscountLabel then
                if not tempBoxDiscountLabel.gameObject.activeSelf then
                    tempBoxDiscountLabel.gameObject:SetActive(true)
                end
                tempBoxDiscountLabel.text = tempCellData.saleOff
            end
        end
    else
        this.ItemsBG[cellID].spriteName = "Shop_Bg_Goods"
    end
    if tempCellData.isLottery > 0 and UnityClassUtils.ShopItemMgr.Instance:IsShowCellNew(tempCellData.group) then
        if not this.ItemIsNewIcon[cellID].activeSelf then
            this.ItemIsNewIcon[cellID]:SetActive(true)
        end
    else
        if this.ItemIsNewIcon[cellID].activeSelf then
            this.ItemIsNewIcon[cellID]:SetActive(false)
        end
    end

    this.ItemsDesc[cellID].text = UnityClassUtils.LanguageString.GetLang(tempCellData.desc)
    if tempCellData.isLottery == nil or tempCellData.isLottery <= 0 then
        this.ItemsCostLabel[cellID].color = UnityClassUtils.ColorBlack
        if this.ItemCostType[cellID] == 1 then
            this.ItemsCostLabel[cellID].text = tempCellData.price
        elseif this.ItemCostType[cellID] == 3 then
            this.ItemsCostLabel[cellID].text = tempCellData.price
            this.ItemsOriginalCostLabel[cellID].text = tempCellData.originalPrice
            this.ItemsDiscountPercentLabel[cellID].text = tempCellData.saleOff
        elseif this.ItemCostType[cellID] == 2 then
            this.ItemsCostLabel[cellID].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(tempCellData.originalPrice, tempCellData.productId)
        elseif this.ItemCostType[cellID] == 4 then
            this.ItemsCostLabel[cellID].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(tempCellData.originalPrice, tempCellData.productId)
            this.ItemsOriginalCostLabel[cellID].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(tempCellData.originalPrice, "")
            this.ItemsDiscountPercentLabel[cellID].text = tempCellData.saleOff
        end
    else
        this.ItemsCostLabel[cellID].color = UnityClassUtils.ColorWhite
        this.ItemsCostLabel[cellID].text = UnityClassUtils.LanguageString.GetLang("1000857")
    end
    local tempRewardsList = UnityClassUtils.StrSplit(tempCellData.item, ";")
    if tempCellData.isLottery ~= nil and tempCellData.isLottery > 0 then
        local tempExchangeConfig = UnityClassUtils.ExchangeConfig.GetConfig(tempCellData.id)
        if nil == tempExchangeConfig then
            return
        end
        tempRewardsList = UnityClassUtils.StrSplit(tempExchangeConfig.ItemPreview, ";")
    end
    local tempRewardsNum = #tempRewardsList
    --有钻石的要多一格
    if tempCellData.type == 3 and tempCellData.gold > 0 then
        tempRewardsNum = tempRewardsNum + 1
    end

    if nil ~= tempContainsGrid then
        this.ItemsCellsCount[cellID] = 
            this.CreateCellRewards(tempRewardsNum, tempContainsGrid, this.ItemsCellsCount[cellID], this.ItemsCellsObj[cellID], tempDispMaxNum)
        this.RefreshCellRewards(tempRewardsList, this.ItemsCellsObj[cellID], tempCellData.type == 3 and tempCellData.gold or -1, tempDispMaxNum)
    else
        
    end
end

function M.CreateDiamondCell()

    if this.ShopItemPanel.gameObject.activeSelf then
        this.ShopItemPanel.gameObject:SetActive(false)
    end
    if not this.ShopDiamondPanel.gameObject.activeSelf then
        this.ShopDiamondPanel.gameObject:SetActive(true)
    end
    this.tempTargetCellCount = this.currentShopData.Count
    if this.tempTargetCellCount >= this.cellDiamondCount + 1 then
        for i = this.cellDiamondCount + 1, this.tempTargetCellCount do
            if #this.DiamondsObj >= i then  --table中没有key值才可以这么用
                this.cellDiamondCount = this.cellDiamondCount + 1
                this.ItemsObj[this.cellDiamondCount]:SetActive(true)

            else
                this.cellDiamondCount = this.cellDiamondCount + 1
                local obj = NGUITools.AddChild(this.ShopDiamondGrid.gameObject, this.ShopDiamondTemplete)
                obj.name = string.format("Diamond_%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)
                table.insert(this.DiamondsObj, this.cellDiamondCount, obj)
                table.insert(this.DiamondsMainIcon, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "GiftImage", UISprite))
                table.insert(this.DiamondsTitle, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "GiftName", UILabel))
                table.insert(this.DiamondsNumIcon, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "TittleBG/RedTittle/Sprite", UISprite))
                --table.insert(this.DiamondsHotTip, this.cellDiamondCount, UIUtils.FindChildGo(obj, "TittleBG/HotTittle"))
                table.insert(this.DiamondsDoubleTip, this.cellDiamondCount, UIUtils.FindChildGo(obj, "TittleBG/HotTittle"))
                table.insert(this.DiamondsTitelBG, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "TittleBG/RedTittle", UISprite))
                table.insert(this.DiamondsCostLabel, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "GiftPriceBG/Price01/CostLabel", UILabel))
                table.insert(this.DIamondsDoubleDescObj, this.cellDiamondCount, UIUtils.FindChildGo(obj, "GiftIntroduce"))
                table.insert(this.DIamondsDoubleDescLabel, this.cellDiamondCount, UIUtils.FindChildComponent(obj, "GiftIntroduce/Label", UILabel))
            end
        end
    --minus
    else
        if this.tempTargetCellCount + 1 <= this.cellDiamondCount then
            for i = this.tempTargetCellCount + 1, this.cellDiamondCount do
                if this.DiamondsObj[i].activeSelf then
                    this.DiamondsObj[i]:SetActive(false)
                end
            end
            this.cellDiamondCount = this.tempTargetCellCount
        end
    end
    this.ShopDiamondGrid:Reposition()
end

function M.InitDiamondCellInfo(cellID)
    local tempCellData = this.currentShopData[cellID - 1]
    this.DiamondsMainIcon[cellID].spriteName = tempCellData.art
    this.DiamondsTitle[cellID].text = UnityClassUtils.LanguageString.GetLang(tempCellData.name)
    this.SetDiamondsNumIcon(this.DiamondsNumIcon[cellID], tempCellData.id)

    if not UnityClassUtils.ShopItemMgr.Instance:IsInDoubleDiamondList(tempCellData.id) then
        this.DiamondsMainIcon[cellID].transform.localPosition = this.SHOP_DIAMOND_DOUBLE_POS
        if not this.DiamondsDoubleTip[cellID].activeSelf then
            this.DiamondsDoubleTip[cellID]:SetActive(true)
        end
        if not this.DIamondsDoubleDescObj[cellID].activeSelf then
            this.DIamondsDoubleDescObj[cellID]:SetActive(true)
        end
        this.DIamondsDoubleDescLabel[cellID].text = UnityClassUtils.LanguageString.GetLang("1001368", tempCellData.giveawayNum)
    else
        this.DiamondsMainIcon[cellID].transform.localPosition = this.SHOP_DIAMOND_COMMON_POS
        if this.DiamondsDoubleTip[cellID].activeSelf then
            this.DiamondsDoubleTip[cellID]:SetActive(false)
        end
        if this.DIamondsDoubleDescObj[cellID].activeSelf then
            this.DIamondsDoubleDescObj[cellID]:SetActive(false)
        end
    end
    this.SetGoodsNameBG(this.DiamondsTitelBG[cellID], tempCellData.goodsNameBg)
    this.DiamondsCostLabel[cellID].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(tempCellData.originalPrice, tempCellData.productId)
end

function M.RefreshDiamondGridMonthlyPos()
    if this.monthlyItemData ~= nil then
        this.ShopMonthlyPriceLbl.text = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.monthlyItemData.originalPrice, this.monthlyItemData.productId)
    end
    
    if UnityClassUtils.ShopItemMgr.Instance.m_MonthlyLeftDayCount > 0 then
        this.ShopDiamondGrid.transform.localPosition = Vector3.New(591, 0, 0)
        this.ShopMonthlyPanel.transform.localPosition = Vector3.New(1567, 0, 0)
        this.ShopMonthlyDes.text = UnityClassUtils.LanguageString.GetLang("1001673", tostring(UnityClassUtils.ShopItemMgr.Instance.m_MonthlyLeftDayCount))
    else
        this.ShopDiamondGrid.transform.localPosition = Vector3.New(923, 0, 0)
        this.ShopMonthlyPanel.transform.localPosition = Vector3.New(592, 0, 0)
        if this.monthlyItemData ~= nil then
            local eCfg = UnityClassUtils.ExchangeConfig.GetConfig(this.monthlyItemData.id)
            if eCfg ~= nil and eCfg.Item ~= nil then
                local tempItemArr = UnityClassUtils.StrSplit(eCfg.Item, ";")
                if #tempItemArr >= 1 then
                    local tempItem = UnityClassUtils.StrSplit(tempItemArr[1], ",")
                    if #tempItem >= 2 then
                        local dayRewardCount = tostring(tempItem[2])
                        this.ShopMonthlyDes.text = UnityClassUtils.LanguageString.GetLang("1001674", tostring(eCfg.Golddoller), tostring(eCfg.MonthlyTime), dayRewardCount)
                    end
                end
            end
        end
    end
end

function M.SetGoodsNameBG(targetSprite, BGID)
    if nil == targetSprite or type(BGID) ~= "number" then
        return
    end
    if BGID == 1 then
        targetSprite.spriteName = "Shop_Bg_Tittle_Red"
    elseif BGID == 2 then
        targetSprite.spriteName = "Shop_Bg_Tittle_Black"
    elseif BGID == 3 then
        targetSprite.spriteName = "Shop_Bg_Tittle_Orange"
    elseif BGID == 4 then
        targetSprite.spriteName = "Shop_Bg_Tittle_Purple"
    elseif BGID == 5 then
        targetSprite.spriteName = "Shop_Bg_Tittle_Purple02"
    else
        targetSprite.spriteName = "Shop_Bg_Tittle_Red"
    end
end

function M.SetDiamondsNumIcon(targetSprite, exchangeID)
    if nil == targetSprite or type(exchangeID) ~= "number" then
        return
    end
    if exchangeID == 12500001 then
        targetSprite.spriteName = "shop_Diamond_700"
    elseif exchangeID == 12500002 then
        targetSprite.spriteName = "shop_Diamond_1600"
    elseif exchangeID == 12500003 then
        targetSprite.spriteName = "shop_Diamond_3400"
    elseif exchangeID == 12500004 then
        targetSprite.spriteName = "shop_Diamond_9000"
    elseif exchangeID == 12500005 then
        targetSprite.spriteName = "shop_Diamond_21000"
    elseif exchangeID == 12500006 then
        targetSprite.spriteName = "shop_Diamond_135"
    else
        targetSprite.spriteName = "shop_Diamond_700"
    end
    if exchangeID == 12500007 then
        targetSprite.spriteName = "shop_Diamond_700"
    elseif exchangeID == 12500008 then
        targetSprite.spriteName = "shop_Diamond_1600"
    elseif exchangeID == 12500009 then
        targetSprite.spriteName = "shop_Diamond_3400"
    elseif exchangeID == 12500010 then
        targetSprite.spriteName = "shop_Diamond_9000"
    elseif exchangeID == 12500011 then
        targetSprite.spriteName = "shop_Diamond_21000"
    elseif exchangeID == 12500012 then
        targetSprite.spriteName = "shop_Diamond_135"
    else
        targetSprite.spriteName = "shop_Diamond_700"
    end
end

--返回rewardsCount，用于更新
function M.CreateCellRewards(targetCount, rewardsParent, rewardsCount, rewardsTable, maxCount)
    if targetCount > maxCount then
        targetCount = maxCount
    end
    if targetCount >= rewardsCount + 1 then
        for i = rewardsCount + 1, targetCount do
            if #rewardsTable >= i then  --table中没有key值才可以这么用
                rewardsCount = rewardsCount + 1
                rewardsTable[i]:SetActive(true)
            else
                rewardsCount = rewardsCount + 1
                local obj = NGUITools.AddChild(rewardsParent.gameObject, this.ContainsItemTemplete)
                obj.name = string.format("Rewards_%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)

                table.insert(rewardsTable, rewardsCount, obj)
            end
        end
    --minus
    else
        if targetCount + 1 <= rewardsCount then
            for i = targetCount + 1, rewardsCount do
                if rewardsTable[i].activeSelf then
                    rewardsTable[i]:SetActive(false)
                end
            end
            rewardsCount = targetCount
        end
    end
    for i = 1, #rewardsTable do
        rewardsTable[i].transform:SetParent(rewardsParent.transform)
    end
    rewardsParent:Reposition()
    return rewardsCount
end

function M.RefreshCellRewards(rewardsData, rewardsTable, rewardsGold, maxCount)
    for i = 1, (#rewardsTable >= maxCount and maxCount or #rewardsTable) do
        local tempDataList
        if i <= #rewardsData then
            tempDataList = UnityClassUtils.StrSplit(rewardsData[i], ",")
        else
            tempDataList = {10010022, rewardsGold}
        end
            
        local tempRewardsObj = rewardsTable[i]

        if #tempDataList == 2 then
            local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(tempDataList[1]))
            if nil == tempItemConfig then
                UnityClassUtils.LogUtils.Debug("[UIShopMainPanel] Error Rewards ItemID : "..tempDataList[1])
                if tempRewardsObj.activeSelf then
                    tempRewardsObj:SetActive(false)
                end
                return
            end
            local tempItemIcon = UIUtils.FindChildComponent(tempRewardsObj, "Item", UISprite)
            local tempItemAboveIcon = UIUtils.FindChildComponent(tempRewardsObj, "Item/AboveItem", UISprite)
            local tempItemNum = UIUtils.FindChildComponent(tempRewardsObj, "Label", UILabel)
            local tempItemMoreObj = UIUtils.FindChildGo(tempRewardsObj, "More")
            local tempItemMoreNum = UIUtils.FindChildComponent(tempItemMoreObj, "NumberLabel", UILabel)
            --必须大于
            if #rewardsData > maxCount and i == maxCount then
                tempItemIcon.spriteName = ""
                tempItemAboveIcon.spriteName = ""
                tempItemNum.text = ""
                if not tempItemMoreObj.activeSelf then
                    tempItemMoreObj:SetActive(true)
                end
                tempItemMoreNum.text = #rewardsData - maxCount + 1
            else
                UnityClassUtils.SetSprite(tempItemIcon, tonumber(tempDataList[1]))
                tempItemAboveIcon.spriteName = ""
                if tempItemConfig.Categry == 6 then
                    UnityClassUtils.SetSprite(tempItemAboveIcon, tonumber(tempItemConfig.RelatedId))
                end
                if tempItemConfig.Categry ~= 2 then
                    tempItemNum.text = tempDataList[2]
                else
                    tempItemNum.text = 1
                end
                if tempItemMoreObj.activeSelf then
                    tempItemMoreObj:SetActive(false)
                end
            end
        else
            UnityClassUtils.LogUtils.Debug("[UIShopMainPanel] Error RewardsData : "..rewardsData[i])
        end
    end
end


--Supply
function M.RefreshSupplyCell()
    this.CreateSupplyCell()
    if this.supplyCellCount > 0 then
        for i = 1, this.supplyCellCount do
            this.InitSupplyCellInfo(i)
        end
    end
end

function M.CreateSupplyCell()
    this.targetSupplyCellCount = this.currentSupplyData.Count
    if this.targetSupplyCellCount >= this.supplyCellCount + 1 then
        for i = this.supplyCellCount + 1, this.targetSupplyCellCount do
            if #this.SupplysObj >= i then  --table中没有key值才可以这么用
                this.supplyCellCount = this.supplyCellCount + 1
                this.SupplysObj[i]:SetActive(true)
            else
                this.supplyCellCount = this.supplyCellCount + 1
                local obj = NGUITools.AddChild(this.SupplyItemGrid.gameObject, this.SupplyTemplete)
                obj.name = string.format("Supply_%d", i)
                obj.transform.localScale = Vector3.one
                obj.transform.localPosition = Vector3.zero
                obj.transform.localRotation = Quaternion.identity
                obj:SetActive(true)

                table.insert(this.SupplysObj, this.supplyCellCount, obj)
                table.insert(this.SupplysIcon, this.supplyCellCount, UIUtils.FindChildComponent(obj, "ItemBG/Item", UISprite))
                table.insert(this.SupplysAboveIcon, this.supplyCellCount, UIUtils.FindChildComponent(obj, "ItemBG/Item/AboveItem", UISprite))
                table.insert(this.SupplysCount, this.supplyCellCount, UIUtils.FindChildComponent(obj, "ItemBG/Label", UILabel))
                table.insert(this.SupplysName, this.supplyCellCount, UIUtils.FindChildComponent(obj, "NameLabel", UILabel))
                --这个暂时隐藏不用
                table.insert(this.SupplysTime, this.supplyCellCount, UIUtils.FindChildComponent(obj, "ShopTime/Label", UILabel))
            end
        end
    --minus
    else
        if this.targetSupplyCellCount + 1 <= this.supplyCellCount then
            for i = this.targetSupplyCellCount + 1, this.supplyCellCount do
                if this.SupplysObj[i].activeSelf then
                    this.SupplysObj[i]:SetActive(false)
                end
            end
            this.supplyCellCount = this.targetSupplyCellCount
        end
    end
    this.ResetSupplyPanelPos()
    this.SupplyItemGrid:Reposition()
end

function M.ResetSupplyPanelPos()
    local tempSupplySpring = this.SupplyItemPanel.gameObject:GetComponent(typeof(SpringPanel))
    if nil == tempSupplySpring then
        return
    end
    local tempPanelY = this.SupplyItemPanel.transform.localPosition.y
    local tempChangeY = tempSupplySpring.target.y - this.SupplyItemGrid.cellHeight + 3--不然最后1个会有问题
    if tempSupplySpring.target.y > this.SupplyItemGrid.cellHeight and tempPanelY >= tempChangeY then
        tempSupplySpring.enabled = false
        this.SupplyItemPanel.transform.localPosition = 
            Vector3.New(this.SupplyItemPanel.transform.localPosition.x, tempChangeY, this.SupplyItemPanel.transform.localPosition.z)
        this.SupplyItemPanel.clipOffset = Vector2.New(this.SupplyItemPanel.clipOffset.x, -tempChangeY)
        tempSupplySpring.target = Vector3.New(tempSupplySpring.target.x, tempChangeY, tempSupplySpring.target.z)
    end
end

function M.InitSupplyCellInfo(cellID)
    local tempCellData = this.currentSupplyData[cellID - 1].m_PackItem
    UnityClassUtils.SetSprite(this.SupplysIcon[cellID], tempCellData.m_ItemID)
    this.SupplysAboveIcon[cellID].spriteName = ""
    if tempCellData.m_ItemCategry == 6 then
        UnityClassUtils.SetSprite(this.SupplysAboveIcon[cellID], tempCellData.m_RelatedID)
    end
    this.SupplysCount[cellID].text = tempCellData.m_ItemCount
    this.SupplysName[cellID].text = UnityClassUtils.LanguageString.GetLang(tempCellData.m_ItemName)
    --this.SupplysTime = {}
end

function M.RefreshCellParentPos(isItem)
    if nil == isItem or isItem then
        if nil == this.ShopItemSpringPanel then
            this.ShopItemSpringPanel = UIUtils.FindChildComponent(this.obj, "Package/PackageBG/PackagePanel", SpringPanel)
        end
        if nil ~= this.ShopItemSpringPanel then
            this.ShopItemSpringPanel.enabled = false
        end
        this.ShopItemScrollView:ResetPosition()
--        if UnityClassUtils.GuiMgr.Instance.fitByHeight then
--            this.ShopItemPanel.transform.localPosition = Vector3.New(18, 0, 0)
--        else
--            this.ShopItemPanel.transform.localPosition = Vector3.New(-326.6192, 0, 0)
--        end
--        this.ShopItemPanel.clipOffset = Vector2.New(0, 0)
    else
        if nil == this.ShopDiamondSpringPanel then
            this.ShopDiamondSpringPanel = UIUtils.FindChildComponent(this.obj, "Package/PackageBG/PackagePanel", SpringPanel)
        end
        if nil ~= this.ShopDiamondSpringPanel then
            this.ShopDiamondSpringPanel.enabled = false
        end
        this.ShopDiamondScrollView:ResetPosition()
--        this.ShopDiamondPanel.transform.localPosition = Vector3.New(18, 0, 0)
--        this.ShopDiamondPanel.clipOffset = Vector2.New(0, 0)
    end
end

--Button
function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.SHOP_MAIN, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
end

function M.OnBestTabClick()
    this.OnClickTab(0)
end

function M.OnWeaponTabClick()
    this.OnClickTab(1)
end

function M.OnEquipTabClick()
    this.OnClickTab(2)
end

function M.OnMoneyTabClick()
    this.OnClickTab(3)
end

function M.OnBuildingTabClick()
    this.OnClickTab(4)
end

function M.OnMotorTabClick()
    this.OnClickTab(5)
end
function M.OnShowExchangeStore()
    PanelManager.CheckShow(PanelId.EXCHANGE_SHOP_PANEL,1)
end

function M.OnMonthlyBuyClick(msg)
    if this.monthlyItemData ~= nil then
        UnityClassUtils.PayController.Instance:StartCallBuyGold(this.monthlyItemData.productId, this.monthlyItemData.id, "");
    end
end

function M.OnItemCellClick(msg)
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    local tempClickData = this.currentShopData[tempClickNum - 1]
    if tempClickData.isLottery <= 0 then
        if UnityClassUtils.ShopItemMgr.Instance:IsOnSale(tempClickData.id) then
            if tempClickData.type == 4 then
                if not UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(tempClickData.price) then
                    local tempData = 
                    {
                        "1001012", 
                        10099998,
                        "1001013", 
                        "1001014",
                        EventConstants.MESSAGE_CHAT_EJECT_SHOP_LACK_MONEY,
                        nil,
                        nil,
                        nil,
                    }
                    PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
                else
                    UnityClassUtils.ShopItemMgr.Instance:BuyItemByDiamond(tempClickData.id)
                end
            else
                UnityClassUtils.PayController.Instance:StartCallBuyGold(tempClickData.productId, tempClickData.id, "");
            end
        else
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
            end
        end
    else
        local tempBoxTable = {}
        if this.onsaleOpenBoxData:ContainsKey(tempClickData.group) then
            for i = 1, this.onsaleOpenBoxData:get_Item(tempClickData.group).Count do
                table.insert(tempBoxTable, i, this.onsaleOpenBoxData:get_Item(tempClickData.group)[i - 1])
            end
        end
        UnityClassUtils.ShopItemMgr.Instance:ClickCell(tempClickData.group)
        PanelManager.CheckShow(PanelId.SHOP_OPEN_BOX, {tempBoxTable, tempClickData.group, this.DoClickTab})
    end
end

function M.OnOpenSupplyClick()
    if not this.SupplyObj.activeSelf then
        this.SupplyObj:SetActive(true)
    end
    this.RefreshSupplyCell()
end

function M.OnCloseSupplyClick()
    if this.SupplyObj.activeSelf then
        this.SupplyObj:SetActive(false)
    end
end

function M.OnTakeSupplyClick(msg)
    if this.currentSupplyData.Count <= 0 then
        return
    end
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    local tempTakeData = this.currentSupplyData[tempClickNum - 1].m_PackItem
    
    if tempTakeData.m_ItemCategry == 5 then
        local tempClickData = UnityClassUtils.ExchangeConfig.GetConfig(tempTakeData.m_RelatedID)
        if nil == tempClickData then
            return
        end
        local tempBoxTable = {}
        if this.onsaleOpenBoxData:ContainsKey(tempClickData.Group) then
            for i = 1, this.onsaleOpenBoxData:get_Item(tempClickData.Group).Count do
                table.insert(tempBoxTable, i, this.onsaleOpenBoxData:get_Item(tempClickData.Group)[i - 1])
            end
        else
            tempBoxTable = {tempTakeData.m_RelatedID}
        end
        UnityClassUtils.ShopItemMgr.Instance:ClickCell(tempClickData.Group)
        PanelManager.CheckShow(PanelId.SHOP_OPEN_BOX, {tempBoxTable, tempClickData.Group, this.DoClickTab})
    elseif tempTakeData.m_ItemCategry == 1 and tempTakeData.m_ItemType == 3 then
        UnityClassUtils.ShopItemMgr.Instance:TakeSupplyMessage(this.currentSupplyData[tempClickNum - 1])
    else
        local weightEnough = UnityClassUtils.PlayerItemMgr.Instance:CheckWeight(tempTakeData.m_ItemID..","..tempTakeData.m_ItemCount)
        if (not weightEnough) then
            if nil ~= UnityClassUtils.GuiMgr.bubbleMsgPanel then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:AddBillBoardMsg(1002, "")
            end
        else
            UnityClassUtils.ShopItemMgr.Instance:TakeSupplyMessage(this.currentSupplyData[tempClickNum - 1])
        end
    end
end

function M.OnSupplyIconClick(msg)
    local tempClickSprite = msg.target:GetComponent(typeof(UISprite))
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    --写死写死，谁敢改干谁，谁爱改就把代码一起改了
    local tempItemNum = tonumber(UnityClassUtils.StrSplit(msg.target.transform.parent.parent.name, "_")[2])
    local tempCurrentData = this.currentShopData[tempItemNum - 1]
    local tempCellItemsData = tempCurrentData.item
    --两个if
    --1.是不是开包
    --2.是不是最后一个More
    if tempCurrentData.isLottery > 0 then
        tempCellItemsData = tempCurrentData.itemPreview
    end
    local tempID = UnityClassUtils.StrSplit(tempCellItemsData, ";")
    local tempMaxCount = this.SHOP_ITEM_MAX_CONTAINERS
    if tempCurrentData.iconType == 2 then
        tempMaxCount = this.SHOP_NEW_ITEM_MAX_CONTAINERS
    end
    if #tempID > tempMaxCount and tempClickNum == tempMaxCount then
        local tempClickData = this.currentShopData[tempItemNum - 1]
        local tempBoxTable = {}
        if this.onsaleOpenBoxData:ContainsKey(tempClickData.group) then
            for i = 1, this.onsaleOpenBoxData:get_Item(tempClickData.group).Count do
                table.insert(tempBoxTable, i, this.onsaleOpenBoxData:get_Item(tempClickData.group)[i - 1])
            end
        end
        if tempCurrentData.isLottery > 0 then
            UnityClassUtils.ShopItemMgr.Instance:ClickCell(tempClickData.group)
            PanelManager.CheckShow(PanelId.SHOP_OPEN_BOX, {tempBoxTable, tempClickData.group, this.DoClickTab})
        else
            PanelManager.CheckShow(PanelId.SHOP_MORE, { 0, tempClickData.id })
        end
    else
        tempID = UnityClassUtils.StrSplit(tempID[tempClickNum], ",")[1]
        PanelManager.CheckShow(PanelId.TIPS, {tonumber(tempID), 
            msg.target.transform.position, tempClickSprite.width, tempClickSprite.height})
    end
end

--function M.RefreshNewerCountDown(msg)
--    if UnityClassUtils.NewerGiftMgr.Instance:CanShowGift() then
--        if this.NoviceGift.gameObject.activeSelf == false then
--            this.NoviceGift.gameObject:SetActive(true)
--        end
--        if msg ~= nil and msg.Body ~= nil then
--            this.NoviceGiftLabel.text = msg.Body
--        end
--    else
--        if this.NoviceGift.gameObject.activeSelf == true then
--            this.NoviceGift.gameObject:SetActive(false)
--        end
--    end
--end

--function M.OnNewerClick(msg)
--    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT);
--    PanelManager.CheckShow(PanelId.NOVICE_GIFT_PANEL, null);
--end

function M.ShopItemCountDown(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    local exchangeId = msg.Body

    if this.ItemSellOutIdKey[exchangeId] == nil or this.ItemCountDownIdKey[exchangeId] == nil or this.ItemCountDownLabelIdKey[exchangeId] == nil then
        return
    end

    if UnityClassUtils.ShopItemMgr.Instance:IsTimedBagOnSale(exchangeId) then
        if this.ItemSellOutIdKey[exchangeId].activeSelf then
            this.ItemSellOutIdKey[exchangeId]:SetActive(false)
        end
        if not this.ItemCountDownIdKey[exchangeId].activeSelf then
            this.ItemCountDownIdKey[exchangeId]:SetActive(true)
        end
        this.ItemCountDownLabelIdKey[exchangeId].text = TimeUtils.GetTimeSymbolDesc2(UnityClassUtils.ShopItemMgr.Instance:GetShopItemLeftTime(exchangeId))
    else
        if not this.ItemSellOutIdKey[exchangeId].activeSelf then
            this.ItemSellOutIdKey[exchangeId]:SetActive(true)
        end
        if this.ItemCountDownIdKey[exchangeId].activeSelf then
            this.ItemCountDownIdKey[exchangeId]:SetActive(false)
        end
    end
end

return UIShopMainPanel