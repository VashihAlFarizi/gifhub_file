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
local PlayerItemMgr = ZG3.Game.PlayerItemManager
local GuiUtils = ZG3.Utils.GuiUtils
local ShopConfig = LTConfig.ShopConfig
local CommodityConfig = LTConfig.CommodityConfig
local ExchangeShopPanel = {
}

local M = ExchangeShopPanel
local this = ExchangeShopPanel
this.currentShopData = {}
this.currentShopConfig = {}
function M.Awake(go)

    this.obj = go
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLOSE_EXCHANGE_STORE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_EXCHANGE_SHOP_ITEM, this.OnItemCellClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_EXCHANGE_RESULT, this.OnExchangeResult)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_TIPS, this.OnSupplyIconClick)

    

    this.GoldLabel =  UIUtils.FindChildComponent(go, "interfacetop/ZGold/ZGoldBG/Label", UILabel)
    --ShopItem
    this.ShopItemPanel = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel", UIPanel)
    this.ShopItemScrollView = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel", UIScrollView)
    this.ShopItemGrid = UIUtils.FindChildComponent(go, "Package/PackageBG/PackagePanel/Grid", UIGrid)
    this.ShopItemTemplete = UIUtils.FindChildGo(go, "Multiplexing/GiftBG")

    --ContainsItem  剩下的即时获取，即时修改
    this.ContainsItemTemplete = UIUtils.FindChildGo(go, "Multiplexing/ItemBG")

    --this.ConsumeItemTemplete = UIUtils.FindChildGo(go, "Multiplexing/ItemBG")
    


    if this.ShopItemTemplete.activeSelf then
        this.ShopItemTemplete:SetActive(false)
    end
    if this.ContainsItemTemplete.activeSelf then
        this.ContainsItemTemplete:SetActive(false)
    end

    --itemsTable
    this.ItemsMainIcon = {}
    this.ItemsTitle = {}
    this.ItemsSellOut = {}
    this.ItemsHotTip = {}
    this.ItemsTitelBG = {}
    this.cellItemCount = 0
    this.OpenShopType = 0
end
function M.OnShow(msg)
    this.RefreshPlayerGold()
    if msg.Body == 1 then --商店入口
        this.OpenShopType=14500001
    elseif msg.Body== 2 then --npc入口
        this.OpenShopType =14500002
    elseif msg.Body== 3 then --公会入口
        this.OpenShopType =14500003
    end

    this.currentShopConfig = ShopConfig.GetConfig(this.OpenShopType)
    local tempIds = this.currentShopConfig.CommodityList
    
    for i = 1, #tempIds do
        local commodityItem = CommodityConfig.GetConfig(tempIds[i])
        if commodityItem ~= nil then
            this.currentShopData[i] = commodityItem
        end
    end
    table.sort(this.currentShopData,function (a,b)
        return a.Rank > b.Rank
    end)


    this.ItemsObj = {}
    this.CreateShopCell()
    if #this.ItemsObj > 0 then
        for i = 1, #this.ItemsObj do
            local commodityItem = this.currentShopData[i]
            this.InitShopCellInfo(this.ItemsObj[i],commodityItem)
        end
    end
end
--Button
function M.OnCloseButtonClick()
    if this.OpenShopType == 14500001 then
        PanelManager.Close(PanelId.EXCHANGE_SHOP_PANEL, nil)
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        PanelManager.CheckShow(PanelId.SHOP_MAIN, nil)        
    elseif this.OpenShopType == 14500002 or this.OpenShopType == 14500003 then
        PanelManager.Close(PanelId.EXCHANGE_SHOP_PANEL, nil)
        UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
    end
end

function M.CreateShopCell()
    if not this.ShopItemPanel.gameObject.activeSelf then
        this.ShopItemPanel.gameObject:SetActive(true)
    end
    this.tempTargetCellCount = #this.currentShopData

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
                --[[table.insert(this.ItemsObj, this.cellItemCount, obj)
                table.insert(this.ItemsMainIcon, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftImage", UISprite))
                table.insert(this.ItemsTitle, this.cellItemCount, UIUtils.FindChildComponent(obj, "GiftName", UILabel))
                table.insert(this.ItemsSellOut, this.cellItemCount, UIUtils.FindChildGo(obj, "SELLOUTImage"))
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
                table.insert(this.ItemsDescBG, this.cellItemCount, UIUtils.FindChildGo(obj, "GiftTextBG"))--]]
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

function M.InitShopCellInfo(go,commodityData)
    local tempCellData = commodityData
    local tempMainIcon = nil
    local tempContainsGrid = nil
    local tempDispMaxNum = nil
    local tempMainIconSpriteName = nil
    local tempItemCostType = commodityData.BuyType
    local tempP1 = UIUtils.FindChildGo(go, "GiftPriceBG/Price01")
    local tempMoney = UIUtils.FindChildComponent(go, "GiftPriceBG/Price01/Money",UISprite)
    local tempBoxDiscountObj = nil
    local tempBoxDiscountLabel = nil
   
    --初始化消耗品 todo 多个兑换 需要UI设计
    local tempCostLab = UIUtils.FindChildComponent(tempP1, "CostLabel", UILabel)
    --print(tempMoney.name)
    --print(commodityData)
    --print("消耗数量:"..commodityData.Num[1])
    tempCostLab.text = commodityData.Num[1]
    --print("消耗id:"..commodityData.Raw[1])
    UnityClassUtils.SetSprite(tempMoney, commodityData.Raw[1])

    --兑换标题
    local tempTittleLab = UIUtils.FindChildComponent(go,"GiftName",UILabel)
    tempTittleLab.text = UnityClassUtils.LanguageString.GetLang(commodityData.CommodityName)
    --兑换icon
    local tempShowIcon = UIUtils.FindChildComponent(go,"GiftImage",UISprite)
    --print(commodityData.CommodityIcon)
    tempShowIcon.spriteName = commodityData.CommodityIcon
    --hoticon
    local tempHotIcon = UIUtils.FindChildGo(go,"TittleBG/HotTittle")
    --print(commodityData.CommodityIcon)
    tempHotIcon:SetActive(commodityData.Best == 1)
    --兑换描述
    local tempTittleLab = UIUtils.FindChildComponent(go,"GiftTextBG/GiftTextLabel",UILabel)
    tempTittleLab.text = UnityClassUtils.LanguageString.GetLang(commodityData.CommodityDesc)

    --设置可以兑换的物品
    local exchangeTable = UIUtils.FindChildComponent(go, "GiftContent", UITable)

    for i = 1, #commodityData.CommodityId do
        local itemId = tonumber(commodityData.CommodityId[i])
        local tempRewardsObj = NGUITools.AddChild(exchangeTable.gameObject, this.ContainsItemTemplete)
        tempRewardsObj.name = string.format("Exchange_%d",itemId)
        tempRewardsObj.transform.localScale = Vector3.one
        tempRewardsObj.transform.localPosition = Vector3.zero
        tempRewardsObj.transform.localRotation = Quaternion.identity
        tempRewardsObj:SetActive(true)

        local tempItemIcon = UIUtils.FindChildComponent(tempRewardsObj, "Item", UISprite)
        local tempItemAboveIcon = UIUtils.FindChildComponent(tempRewardsObj, "Item/AboveItem", UISprite)
        local tempItemNum = UIUtils.FindChildComponent(tempRewardsObj, "Label", UILabel)
        local tempItemMoreObj = UIUtils.FindChildGo(tempRewardsObj, "More")
        local tempItemMoreNum = UIUtils.FindChildComponent(tempItemMoreObj, "NumberLabel", UILabel)

        tempItemAboveIcon.spriteName = ""
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(itemId)
        if tempItemConfig.Categry == 6 then
            UnityClassUtils.SetSprite(tempItemAboveIcon, tonumber(tempItemConfig.RelatedId))
        end
        UnityClassUtils.SetSprite(tempItemIcon, itemId)
        if i <= #commodityData.CommodityNum then
            tempItemNum.text = commodityData.CommodityNum[i]
        end
    end
end
function M.OnItemCellClick(msg)
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    local tempClickData = this.currentShopData[tempClickNum]
    --检查道具是否充足
    local isCanExchange = true

    for i = 1, #tempClickData.Raw do
        if i <= #tempClickData.Num then
            local itemNum = tempClickData.Num[i]
            local enough = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(tempClickData.Raw[i], itemNum)
            --计算需要的格子数量    
            if enough then
                isCanExchange = isCanExchange and enough
            else
                isCanExchange = false
                local item = UnityClassUtils.ItemConfig.GetConfig(tempClickData.Raw[i])
                local itemName = UnityClassUtils.LanguageString.GetLang(item.Name)
                local tipMsg = UnityClassUtils.LanguageString.GetLang("1000376",itemName)
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tipMsg)
                return 
            end
        end
    end
    --检查背包空间
    if isCanExchange then
        this.boxCellDatas = PlayerItemMgr.Instance.PackItems
        this.loadValue = UnityClassUtils.PlayerItemMgr.Instance.PlayerLoad
        this.maxLoadValue = UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight()
        --todo 需要根据道具类型判断不同的空间大小吗?
        local maxGridCount = math.floor(this.maxLoadValue / UnityClassUtils.GameConfig.StandardWeight)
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
                    --print(tempData.m_ItemID.."|"..leftCount)
                end
            end
        end
        leftGrid = maxGridCount - usedGrid
        --计算叠加
        local needUserGridCnt = 0
        for j = 1, #tempClickData.CommodityId do
            if j <= #tempClickData.CommodityNum then
                local itemNum = tempClickData.CommodityNum[j]
                local item = UnityClassUtils.ItemConfig.GetConfig(tempClickData.CommodityId[j])
                if item.Categry  == ItemCategryConstants.ItemCategry_2 or item.Categry  == ItemCategryConstants.ItemCategry_7 then
                    needUserGridCnt = needUserGridCnt + 1
                else
                    local thisItemWeight = itemNum * item.Weight
                    local usedGridNumFloat = thisItemWeight / UnityClassUtils.GameConfig.StandardWeight
                    local usedGridNumInt = math.ceil(usedGridNumFloat)
                    --print("需要格子:"..item.Id.."|"..usedGridNumFloat.."|"..usedGridNumInt)
                    if (usedGridNumFloat < usedGridNumInt) then --还有空余的
                        --占满格子需要剩余的大小
                        local leftCount = (UnityClassUtils.GameConfig.StandardWeight - thisItemWeight % UnityClassUtils.GameConfig.StandardWeight) / item.Weight
                        --还可以容纳的大小 
                        local leftItemCnt =  leftItemTable[item.Id] 
                        if leftItemCnt ~=nil then
                            if leftItemCnt>0 then
                                --print("需要大小:"..leftCount.."| 剩余大小"..leftItemCnt)
                                if leftItemCnt <= leftCount  then --30
                                    usedGridNumInt = usedGridNumInt-1 --和以前剩余的合并了 把向上取得整数减掉
                                    --print("可以叠加:"..item.Id)
                                end
                            end 
                        end                   
                    end
                    needUserGridCnt = needUserGridCnt + usedGridNumInt
                end
            end
        end
        if leftGrid >= needUserGridCnt then
            UnityClassUtils.ShopItemMgr.Instance:ExchangeShopItem(this.OpenShopType,tempClickData.Id)
        else
            local  msgContent = UnityClassUtils.LanguageString.GetLang("1001680");
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(msgContent)
        end 
    end
end
function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
    	GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
    end
end
function M.OnExchangeResult(msg)
    local item = CommodityConfig.GetConfig(tonumber(msg.Body))
    if item ~= nil then
        for i = 1,#item.CommodityId do
            local goodItem = UnityClassUtils.ItemConfig.GetConfig(item.CommodityId[i])
            local itemName  = UnityClassUtils.LanguageString.GetLang(goodItem.Name)
            local  msgContent = UnityClassUtils.LanguageString.GetLang("1001679", itemName);
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(msgContent)
        end
    end
end
function M.OnSupplyIconClick(msg)
    local tempClickSprite = msg.target:GetComponent(typeof(UISprite))
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    PanelManager.CheckShow(PanelId.TIPS, {tonumber(tempClickNum),msg.target.transform.position, tempClickSprite.width, tempClickSprite.height})
end


function M.RefreshPlayerGold()
    this.GoldLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end
function M.OnClose()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_EXCHANGE_STORE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_EXCHANGE_SHOP_ITEM, this.OnItemCellClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORLD_TAB_MONEY, this.OnShopMoneyButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_EXCHANGE_RESULT, this.OnExchangeResult)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_TIPS, this.OnSupplyIconClick)
end
return ExchangeShopPanel