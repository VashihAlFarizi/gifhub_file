local EventConstants = require("ZG3/Constants/EventConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local BundleConsts = require("ZG3/Constants/BundleConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local GameObject = UnityEngine.GameObject
local LayerConstants = LTClient.Constants.LayerConstants
local JobConfig = LTConfig.JobConfig
local ActionConfig = LTConfig.ActionConfig
local EquipConfig = LTConfig.EquipConfig
local ItemConfig = LTConfig.ItemConfig
local SkillConfig = LTConfig.SkillConfig
local ModelDisplayConfig = LTConfig.ModelDisplayConfig
local GeneralModelConfig = LTConfig.GeneralModelConfig
local VehicleConfig = LTConfig.VehicleConfig
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local RenderTexture = UnityEngine.RenderTexture
local yield = coroutine.yield
local ShareRewardMgr = ZG3.Manager.ShareRewardMgr.Instance
local TimeUtils = ZG3.Utils.TimeUtils

local GuiUtils = ZG3.Utils.GuiUtils
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized

local UIShopOpenBoxPanel = {
    BOX_DISP_MOVE_SPEED = 300,

    DISP_MAX_CELL_NUM = 12,
    OPEN_ONE_NUM = 1,
    OPEN_TEN_NUM = 10,--这货必须是，偶数？不然会有问题，不过大概不会动了

    OPEN_PRE_ONE_AUDIO = "open_chest_one_pre",
    OPEN_PRE_TEN_AUDIO = "open_chest_ten_pre",
    OPEN_ONE_AUDIO = "open_chest_one",
    OPEN_TEN_AUDIO = "open_chest_ten",
    OPEN_BOX_DISP_AUDIO = "open_chest_loop",
    -----------------------------------角色模型相关
    WEAPON_SPINE_NAME = "wuqi",
    BAG_SPINE_NAME = "beibao",
    HERO_IDLE_WITHOUT_WEAPON_ACTION_ID  = 54310007,     --tushou_ui_idlebattle

    HERO_IDLE_WITH_VEHICLE_ACTION_ID  = 54310020,     --角色摩托车待机动作
    
    VEHICLE_IDLE_ACTION_ID = 54101133, --摩托车待机动作

    CROSS_FADE_TIME_DEFAULT_ATTACK_TO_IDLE = 0.3,
    CROSS_FADE_TIME_DEFAULT_IDLE_TO_ATTACK = 0.1,
    CROSS_FADE_TIME = 0.3,

    delayPlayHeroAniCoroutine = nil,    --延迟播放待机动画携程，需要中断
    playAttackTimes = 0,    --攻击动作还需要播放的次数

    heroWeaponModelObj = nil,
    heroWeaponModelTable = {},  --跟人物模型一起的武器模型，非装备栏的

    heroBagModelObj = nil,
    heroBagModelTable = {}, --同上

    allModelLoaded = false,
    --当前显示的装备itemId
    showedEquipItemIdTable = {},
    -----------------------------------角色模型相关end

    -- 是否有摩托车
    vehicleId = 0,
}

local M = UIShopOpenBoxPanel
local this = UIShopOpenBoxPanel

function M.Awake(go)
    this.obj = go

    this.renderTexture = nil
    this.Tex_Model = UIUtils.FindChildComponent(go, "heroModelTexture", UITexture)
    --主角
    this.heroModel = UIUtils.FindChildGo(go, "Main/HeroModel")

--Templete
    this.ItemTemplete = UIUtils.FindChildGo(go, "Templete/PropColumn")

--Common
    this.CommonObj = UIUtils.FindChildGo(go, "Common")
    this.InterfaceTopObj = UIUtils.FindChildGo(this.CommonObj, "interfacetop")
    this.ZGoldObj = UIUtils.FindChildGo(this.CommonObj, "ZGold")
    this.MoneyLabel = UIUtils.FindChildComponent(this.ZGoldObj, "ZGoldBG/Label", UILabel)
    this.CommonOpenBoxEffect = UIUtils.FindChildGo(this.CommonObj, "Prb_Effect_CarePackage")
    this.CommonWaitingBoxEffect = UIUtils.FindChildGo(this.CommonObj, "Prb_Effect_CarePackage02")
    this.CommonEffects = this.CommonOpenBoxEffect:GetComponentsInChildren(typeof(UnityEngine.ParticleSystem))
    this.CommonWaitingEffects = this.CommonWaitingBoxEffect:GetComponentsInChildren(typeof(UnityEngine.ParticleSystem))
    this.FrontMask = UIUtils.FindChildGo(this.CommonObj, "FrontMask")

    this.CountDownGo = UIUtils.FindChildGo(this.CommonObj, "ZGold/CountDown")
    this.CountDownLabel = UIUtils.FindChildComponent(this.CommonObj, "ZGold/CountDown/TimeNumberLabel", UILabel)
--Main
    this.MainObj = UIUtils.FindChildGo(go, "Main")
    this.MainBuyButton = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/BuyButtonBG", UISprite)
    this.MainBuyButtonLabel = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/BuyButtonBG/BuyLabel", UILabel)
    this.MainBuyBelowPriceLabel = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/BuyButtonBG/PriceLabel", UILabel)
    this.MainBuyDiamondPriceObj = UIUtils.FindChildGo(this.MainObj, "SurvivorsPackBG/BuyButtonBG/DiamondPurchase")
    this.MainBuyDiamondPriceLabel = UIUtils.FindChildComponent(this.MainBuyDiamondPriceObj, "PriceLabel", UILabel)
    this.MainBoxNameLabel = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/RedBG/NameLabel", UILabel)
    this.MainBoxIcon = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/BoxBG/PropIcon", UISprite)
    this.MainBoxDispLabel = UIUtils.FindChildComponent(this.MainObj, "SurvivorsPackBG/BoxLabelBG/Label", UILabel)
    this.MainBoxNumLabel = UIUtils.FindChildComponent(this.MainObj, "BoxHintBG/NumberLabel", UILabel)
    this.MainCellParent = UIUtils.FindChildGo(this.MainObj, "BoxItemDispContent")
    this.MainMask = UIUtils.FindChildGo(this.MainObj, "mask")

    this.MainBDGrid = UIUtils.FindChildComponent(this.MainObj, "BoxDispPanel/BoxDispGrid", UIGrid)
    this.MainBDIcons = {}
    this.MainBDAboveIcons = {}
    for i = 1, 5 do
        table.insert(this.MainBDIcons, i, 
            UIUtils.FindChildComponent(this.MainObj, string.format("BoxDispPanel/BoxDispGrid/BoxDispIcon_%s", tostring(i)), UISprite))
        table.insert(this.MainBDAboveIcons, i, 
            UIUtils.FindChildComponent(this.MainObj, string.format("BoxDispPanel/BoxDispGrid/BoxDispIcon_%s/AboveIcon", tostring(i)), UISprite))
    end
    this.MainBDFreeIcon = 5

    this.MainCellObj = {}
    this.MainCellBG = {}
    this.MainCellIcon = {}
    this.MainCellAboveIcon = {}
    this.MainCellNumLabel = {}
    this.MainCellLevelIcon = {}
    this.MainCellOuterSelect = {}

    --写死12个，不考虑超出
    for i = 1, this.DISP_MAX_CELL_NUM do
        if this.MainCellParent.transform.childCount < i then
            UnityClassUtils.LogUtils.Debug("")
            break
        end
        local tempObj = this.MainCellParent.transform:GetChild(i - 1).gameObject
        table.insert(this.MainCellObj, i, tempObj)
        table.insert(this.MainCellBG, i, tempObj:GetComponent(typeof(UISprite)))
        table.insert(this.MainCellIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon", UISprite))
        table.insert(this.MainCellAboveIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon/AboveIcon", UISprite))
        table.insert(this.MainCellNumLabel, i, UIUtils.FindChildComponent(tempObj, "NumberLabel", UILabel))
        table.insert(this.MainCellLevelIcon, i, UIUtils.FindChildComponent(tempObj, "PropLevel", UISprite))
        table.insert(this.MainCellOuterSelect, i, UIUtils.FindChildGo(tempObj, "PropSelectOuter"))
    end
    this.MainCellMoreObj = UIUtils.FindChildGo(this.MainObj, "BoxItemDispContent/PropColumn_12/More")
    this.MainCellMoreNumLabel = UIUtils.FindChildComponent(this.MainCellMoreObj, "NumberLabel", UILabel)

    --this.DispModel = 
    this.MainSelectWeaponNameLabel = UIUtils.FindChildComponent(this.MainObj, "ShowLabel/ShopArrow/WeaponNameLabel", UILabel)

    this.BoxModelParent = UIUtils.FindChildGo(this.MainObj, "BoxModel")
    --this.MainOpenBoxAnimator = UIUtils.FindChildComponent(this.MainObj, "BoxModel/Prb_CarePackage", UnityEngine.Animator)
--Buy
    this.BuyObj = UIUtils.FindChildGo(go, "Buy")
    this.BuyTitleLabel = UIUtils.FindChildComponent(this.BuyObj, "MessageBG/TopBG/TopLabel", UILabel)
    this.BuySubtitleLabel = UIUtils.FindChildComponent(this.BuyObj, "MessageBG/SelectLabel", UILabel)
    --策划说只有三种，那就只有三种喽
    this.BuyFirstObj = UIUtils.FindChildGo(this.BuyObj, "One")
    this.BuySecondObj = UIUtils.FindChildGo(this.BuyObj, "Five")
    this.BuyThirdObj = UIUtils.FindChildGo(this.BuyObj, "Ten")

    this.BuyIcon = {}
    this.BuyNum = {}
    this.BuyPrice = {}
    this.BuyOriginalPrice = {}
    this.BuyDiscount = {}
    this.ItemCostType = {}
--One
    this.OneObj = UIUtils.FindChildGo(go, "OneOpen")
    this.OneItemRareBG = UIUtils.FindChildComponent(this.OneObj, "RankBG", UISprite)
    this.OneItemRareLabel = UIUtils.FindChildComponent(this.OneObj, "RankBG/RankLabel", UILabel)
    this.OneItemIcon = UIUtils.FindChildComponent(this.OneObj, "Prop/Prop", UISprite)
    this.OneItemAboveIcon = UIUtils.FindChildComponent(this.OneObj, "Prop/Prop/AboveIcon", UISprite)
    this.OneItemGetLabel = UIUtils.FindChildComponent(this.OneObj, "PropLabel/GetLabel", UILabel)
    this.OneItemNameLabel = UIUtils.FindChildComponent(this.OneObj, "PropLabel/WeaponLabel", UILabel)
    this.OneShareBtnObj = UIUtils.FindChildGo(this.OneObj, "Share_Btn")
    this.OneShareEffect1 = UIUtils.FindChildGo(this.OneObj, "Share_Btn/Prb_Effect_Click")
    this.OneShareEffect2 = UIUtils.FindChildGo(this.OneObj, "Share_Btn/Prb_Effect_Click02")

    this.OneOpenBtnObj = UIUtils.FindChildGo(this.OneObj, "OpenButton")
    this.OneLeftBoxNumLabel = UIUtils.FindChildComponent(this.OneOpenBtnObj, "BoxHintBG/NumberLabel", UILabel)
--Ten
    this.TenObj = UIUtils.FindChildGo(go, "TenOpen")
    this.TenFirstGrid = UIUtils.FindChildComponent(this.TenObj, "Prop/Grid01", UIGrid)
    this.TenSecondGrid = UIUtils.FindChildComponent(this.TenObj, "Prop/Grid02", UIGrid)
    this.TenShareBtnObj = UIUtils.FindChildGo(this.TenObj, "Share_Btn")
    this.TenShareEffect1 = UIUtils.FindChildGo(this.TenObj, "Share_Btn/Prb_Effect_Click")
    this.TenShareEffect2 = UIUtils.FindChildGo(this.TenObj, "Share_Btn/Prb_Effect_Click02")

    this.TenOpenBtnObj = UIUtils.FindChildGo(this.TenObj, "OpenButton")
    this.TenLeftBoxNumLabel = UIUtils.FindChildComponent(this.TenOpenBtnObj, "BoxHintBG/NumberLabel", UILabel)

    this.TenCellObj = {}
    this.TenCellBG = {}
    this.TenCellIcon = {}
    this.TenCellAboveIcon = {}
    this.TenCellNumLabel = {}
    this.TenCellLevelIcon = {}

    for i = 1, this.OPEN_TEN_NUM do
        local tempParent = this.TenFirstGrid.gameObject
        local tempChildNum = i
        if i > this.OPEN_TEN_NUM / 2 then
            tempParent = this.TenSecondGrid.gameObject
            tempChildNum = tempChildNum - this.OPEN_TEN_NUM / 2
        end
        local tempObj = tempParent.transform:GetChild(tempChildNum - 1).gameObject
        table.insert(this.TenCellObj, i, tempObj)
        table.insert(this.TenCellBG, i, tempObj:GetComponent(typeof(UISprite)))
        table.insert(this.TenCellIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon", UISprite))
        table.insert(this.TenCellAboveIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon/AboveIcon", UISprite))
        table.insert(this.TenCellNumLabel, i, UIUtils.FindChildComponent(tempObj, "NumberLabel", UILabel))
        table.insert(this.TenCellLevelIcon, i, UIUtils.FindChildComponent(tempObj, "PropLevel", UISprite))
    end
end

function M.Initialize()

end

--msg.Body[1] == table{ExchangeID, ExchangeID, ExchangeID}
--msg.Body[2] == groupID.自己去找
--msg.Body[4] == currentPanelDisp 暂时不用，默认是1

--this.currentPanelDisp
--1.main 2.buy&&main 3.one 4.ten
function M.OnShow(msg)
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))

--Data
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshBoxBaseData)
--Common
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_ITEM_COUNT_DOWN, this.ShopItemCountDown)
--Main
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_BUY_PANEL, this.OnOpenBuyPanelButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_OPEN_ONE, this.OnOpenOneBoxButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_OPEN_TEN, this.OnOpenTenBoxButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_DISP_ITEM, this.OnDispItemButtonClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_START_ANIMATION, this.OnPlayAnimationClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_OB_START_ANIMATION, this.PlayOpenBoxAnimation)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_OB_FAILED_ANIMATION, this.FailedOpenBoxAnimation)
--Buy
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_CLOSE_BUY_PANEL, this.OnCloseBuyPanelButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_BUY_BOX, this.OnBuyBoxButtonClick)
--One
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_ONE_TIP, this.OnDispOneTipClick)
--Ten
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_OB_TEN_TIP, this.OnDispTenTipClick)
    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement + this.On_OverUIElement
--Share
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_OPEN, this.ToCaptureScreenMode)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ExitCaptureScreenMode)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffectOne)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffectTen)
--Prob
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_OPEN_PROB_PANEL, this.OpenProbShow)


    if not this.CommonObj.activeSelf then
        this.CommonObj:SetActive(true)
    end
    --偷懒不做空判断了呀
    this.baseDataConfig = {}
    for i = 1, #msg.Body[1] do
        local tempDataConfig = UnityClassUtils.ExchangeConfig.GetConfig(msg.Body[1][i])
        table.insert(this.baseDataConfig, i, tempDataConfig)

        -- local exchangeConfig = UnityClassUtils.ExchangeConfig.GetConfig(12520001)
        if (tempDataConfig.ModelDisplay > 0 and #this.showedEquipItemIdTable == 0) then
            local modelDisplayConfig = ModelDisplayConfig.GetConfig(tempDataConfig.ModelDisplay)
            for pos=1,6 do
                local posItemId = modelDisplayConfig["DefaultEquip"..pos]
                if (posItemId == nil) then
                    posItemId = 0
                end
                -- UnityClassUtils.LogUtils.Debug("modelDisplay pos:"..pos..", posItemId:"..posItemId)
                this.showedEquipItemIdTable[pos] = posItemId
            end
            -- 抽奖页面摩托车id
            this.vehicleId = modelDisplayConfig.Vehicle
        end
    end

    this.isBoxInsale = UnityClassUtils.ShopItemMgr.Instance:IsOnSale(this.baseDataConfig[1].Id)

    if this.isBoxInsale == true then    --如果是下架商品 不需要初始化价格界面信息
        --因为需要ExchangeConfig，所以在这里初始化
        for i = 1, 3 do
            local tempObj = nil
            local tempBtnString = "GiftPriceBG_"..i
            if i == 1 then
                tempObj = this.BuyFirstObj
            elseif i == 2 then
                tempObj = this.BuySecondObj
            else
                tempObj = this.BuyThirdObj
            end
            this.ItemCostType[i] = 2
            if this.baseDataConfig[1].Type == 4 then
                this.ItemCostType[i] = 1
                if (this.baseDataConfig[i].Price ~= nil) and (tonumber(this.baseDataConfig[i].Price) > 0) then
                    this.ItemCostType[i] = 3
                end
            else
                if (this.baseDataConfig[i].Price ~= nil) and (tonumber(this.baseDataConfig[i].Price) > 0) then
                    this.ItemCostType[i] = 4
                end
            end
            local tempP1 = UIUtils.FindChildGo(tempObj, tempBtnString.."/Price01")
            local tempP2 = UIUtils.FindChildGo(tempObj, tempBtnString.."/Price02")
            local tempP3 = UIUtils.FindChildGo(tempObj, tempBtnString.."/Price03")
            local tempP4 = UIUtils.FindChildGo(tempObj, tempBtnString.."/Price04")

            if tempP1.activeSelf ~= (this.ItemCostType[i] == 1) then
                tempP1:SetActive(this.ItemCostType[i] == 1)
            end
            if tempP2.activeSelf ~= (this.ItemCostType[i] == 2) then
                tempP2:SetActive(this.ItemCostType[i] == 2)
            end
            if tempP3.activeSelf ~= (this.ItemCostType[i] == 3) then
                tempP3:SetActive(this.ItemCostType[i] == 3)
            end
            if tempP4.activeSelf ~= (this.ItemCostType[i] == 4) then
                tempP4:SetActive(this.ItemCostType[i] == 4)
            end
            if this.ItemCostType[i] == 1 then
                table.insert(this.BuyPrice, i, UIUtils.FindChildComponent(tempP1, "CostLabel", UILabel))
            elseif this.ItemCostType[i] == 3 then
                table.insert(this.BuyPrice, i, UIUtils.FindChildComponent(tempP3, "CostLabel", UILabel))
                table.insert(this.BuyOriginalPrice, i, UIUtils.FindChildComponent(tempP3, "OriginalCostLabel", UILabel))
                table.insert(this.BuyDiscount, i, UIUtils.FindChildComponent(tempP3, "Sprite/Label", UILabel))
            elseif this.ItemCostType[i] == 2 then
                table.insert(this.BuyPrice, i, UIUtils.FindChildComponent(tempP2, "CostLabel", UILabel))
            elseif this.ItemCostType[i] == 4 then
                table.insert(this.BuyPrice, i, UIUtils.FindChildComponent(tempP4, "CostLabel", UILabel))
                table.insert(this.BuyOriginalPrice, i, UIUtils.FindChildComponent(tempP4, "OriginalCostLabel", UILabel))
                table.insert(this.BuyDiscount, i, UIUtils.FindChildComponent(tempP4, "Sprite/Label", UILabel))
            end
            table.insert(this.BuyIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon", UISprite))
            table.insert(this.BuyNum, i, UIUtils.FindChildComponent(tempObj, "Label", UILabel))
        end
    end

    this.boxItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber((UnityClassUtils.StrSplit(this.baseDataConfig[1].Item, ","))[1]))
    this.baseItemData = UnityClassUtils.StrSplit(this.baseDataConfig[1].ItemPreview, ";")
    this.baseItemConfig = {}
    for i = 1, #this.baseItemData do
        if this.baseItemData[i] ~= "" then
            local tempItemConfig = tonumber(UnityClassUtils.StrSplit(this.baseItemData[i], ",")[1])
            tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempItemConfig)
            table.insert(this.baseItemConfig, #this.baseItemConfig + 1, tempItemConfig)
        end
    end
    
    this.baseItemLevel = UnityClassUtils.StrSplit(this.baseDataConfig[1].Rare, ";")
    --抽奖概率
    this.propShowContent = this.baseDataConfig[1].ProbDescription
    --删除旧箱子，加载新箱子
    --
    this.RefreshBoxObj()
    --所以其实groupID比较重要喽？好像也可以从表里取，不过就这么写吧
    this.groupID = tonumber(msg.Body[2])
    this.RefreshBoxBaseData()
    this.OnGoldUpdate()
    this.InitMainPartion()
    this.LoadModel()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
    this.InitAnimationParam()
    this.RefreshCountDownGo(this.baseDataConfig[1].Id)

    if nil ~= msg.Body[3] then
        this.ReturnShopMainTabID = msg.Body[3]
    end
end

function M.Start()
    
end

function M.Update()
    --好丑
    if nil ~= this.IsPlayingBD and this.IsPlayingBD then
        local tempGridY = this.MainBDGrid.transform.localPosition.y
        if tempGridY > this.MainBDGrid.cellHeight * 2 then
            this.MainBDIcons[this.MainBDFreeIcon].gameObject:SetActive(true)
            this.RefreshBDIcon(this.MainBDIcons[this.MainBDFreeIcon], this.MainBDAboveIcons[this.MainBDFreeIcon])
            if this.MainBDSiblingIndex > 100000 and this.MainBDFreeIcon == 4 then
                this.MainBDSiblingIndex = 4
                for i = 1, 5 do
                    this.MainBDIcons[i].transform:SetSiblingIndex(i)
                end
            else
                this.MainBDSiblingIndex = this.MainBDSiblingIndex + 1
                this.MainBDIcons[this.MainBDFreeIcon].transform:SetSiblingIndex(this.MainBDSiblingIndex)
            end
            this.MainBDFreeIcon = this.MainBDFreeIcon + 1
            if this.MainBDFreeIcon > 5 then
                this.MainBDFreeIcon = this.MainBDFreeIcon - 5
            end
            this.MainBDIcons[this.MainBDFreeIcon].gameObject:SetActive(false)
            this.MainBDGrid:Reposition()
            tempGridY = tempGridY - this.MainBDGrid.cellHeight
        end
        this.MainBDGrid.transform.localPosition = Vector3.New(0, tempGridY + Time.deltaTime * this.BOX_DISP_MOVE_SPEED, 0)
    end
end

function M.OnClose()
    this.UnReigsterEvents()
    this.previousClickNum = nil

    this.vehicleId = 0
    --this panel will be closed
    this.OnCloseForReset()

    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.OnDestroy()
    
end

--Box Model
function M.RefreshBoxObj()
    if this.BoxModelParent.transform.childCount > 0 then
        -- for i = 1, this.BoxModelParent.transform.childCount do
        --     NGUITools.DestroyChildren(this.BoxModelParent.transform:GetChild(i - 1))
        -- end
        NGUITools.DestroyChildren(this.BoxModelParent.transform)
    end
    local tempBoxModelPath = BundleConsts.BOX_PREFAB_SUPPLY_PATH
    if this.baseDataConfig[1] ~= nil and this.baseDataConfig[1].LotteryBoxShow > 0 then
        if this.baseDataConfig[1].LotteryBoxShow == 1 then
            tempBoxModelPath = BundleConsts.BOX_PREFAB_WEAPON_PATH
        elseif this.baseDataConfig[1].LotteryBoxShow == 2 then
            tempBoxModelPath = BundleConsts.BOX_PREFAB_EQUIP_PATH
        end
    end
    CoroutineMgr.StartCoroutine(this.LoadBoxModel, tempBoxModelPath)
end

function M.LoadBoxModel(boxModelPath)
    local wait = ResourceMgr.LoadResource(boxModelPath, typeof(GameObject), true)
    yield(wait)
    if wait ~= nil then
        local obj = ResourceMgr.Instantiate(wait)
        this.MainOpenBoxAnimator = obj:GetComponent(typeof(UnityEngine.Animator))
        obj.transform:SetParent(this.BoxModelParent.transform)
    end
end

--Init
function M.InitBDInfo()
    this.MainBDGrid.transform.localPosition = Vector3.New(0, this.MainBDGrid.cellHeight, 0)
    this.MainBDFreeIcon = 5
    this.MainBDSiblingIndex = 4
    this.MainBDIconIndex = 1
    this.IsPlayingBD = false
    this.MainBDGrid.gameObject:SetActive(false)
    UnityClassUtils.AudioManager.Instance:StopEffectAudio(this.OPEN_BOX_DISP_AUDIO)
    for i = 1, 5 do
        this.MainBDIcons[i].gameObject:SetActive(i ~= 5)
        this.MainBDIcons[i].transform:SetSiblingIndex(i)
        if i ~= 5 then
            this.RefreshBDIcon(this.MainBDIcons[i], this.MainBDAboveIcons[i])
        end
    end
end

function M.InitMainPartion()
    this.currentPanelDisp = 1
    this.SetPartionActive()

    this.MainBoxNameLabel.text = UnityClassUtils.LanguageString.GetLang(this.baseDataConfig[1].Name)
    UnityClassUtils.SetSprite(this.MainBoxIcon, this.boxItemConfig.Id)
    this.MainBoxDispLabel.text = UnityClassUtils.LanguageString.GetLang(this.baseDataConfig[1].Explain)
    this.MainBoxNumLabel.text = this.playerBoxNum

    for i = 1, this.DISP_MAX_CELL_NUM do
        if i <= #this.baseItemData then
            --上一个if里面已经剔除了this.DISP_MAX_CELL_NUM > #this.baseItemData可能
            if i ~= this.DISP_MAX_CELL_NUM or #this.baseItemData == this.DISP_MAX_CELL_NUM then
                this.MainCellBG[i].color = UnityClassUtils.ColorWhite
                local tempItemID = UnityClassUtils.StrSplit(this.baseItemData[i], ",")
                local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(tempItemID[1]))
                UnityClassUtils.SetSprite(this.MainCellIcon[i], tempItemConfig.Id)
                if tempItemConfig.Categry == 6 then
                    UnityClassUtils.SetSprite(this.MainCellAboveIcon[i], tempItemConfig.RelatedId)
                else
                    this.MainCellAboveIcon[i].spriteName = ""
                end

                if tempItemConfig.Categry == 2 then
                    this.MainCellNumLabel[i].text = ""
                else
                    this.MainCellNumLabel[i].text = tempItemID[2]
                end
                this.MainCellLevelIcon[i].spriteName = this.GetLevelBG(this.baseItemLevel[i])
                if i == this.DISP_MAX_CELL_NUM then
                    if nil ~= this.MainCellMoreObj and this.MainCellMoreObj.activeSelf then
                        this.MainCellMoreObj:SetActive(false)
                    end
                    this.MainCellMoreNumLabel.text = ""
                end
            else
                this.MainCellBG[i].color = UnityClassUtils.ColorBagEmpty
                this.MainCellIcon[i].spriteName = ""
                this.MainCellNumLabel[i].text = ""
                this.MainCellLevelIcon[i].spriteName = ""
                if nil ~= this.MainCellMoreObj and not this.MainCellMoreObj.activeSelf then
                    this.MainCellMoreObj:SetActive(true)
                end
                this.MainCellMoreNumLabel.text = #this.baseItemData - this.DISP_MAX_CELL_NUM + 1
            end
        else
            this.MainCellBG[i].color = UnityClassUtils.ColorBagEmpty
            this.MainCellIcon[i].spriteName = ""
            this.MainCellNumLabel[i].text = ""
            this.MainCellLevelIcon[i].spriteName = ""
            if i == this.DISP_MAX_CELL_NUM then
                if nil ~= this.MainCellMoreObj and this.MainCellMoreObj.activeSelf then
                    this.MainCellMoreObj:SetActive(false)
                end
                this.MainCellMoreNumLabel.text = ""
            end
        end
        if this.MainCellOuterSelect[i].activeSelf then
            this.MainCellOuterSelect[i]:SetActive(false)
        end
    end

    --this.DispModel = 
    this.MainSelectWeaponNameLabel.text = ""

    --Animation
    if not this.CommonOpenBoxEffect.activeSelf then
        this.CommonOpenBoxEffect:SetActive(true)
    end
    if not this.CommonWaitingBoxEffect.activeSelf then
        this.CommonWaitingBoxEffect:SetActive(true)
    end
    UnityClassUtils.LogUtils.Debug(this.CommonEffects.Length)
    --明明有stop(bool withchild)，然而lua没有重写
    for i = 1, this.CommonEffects.Length do
        this.CommonEffects[i - 1]:Stop()
    end
    for i = 1, this.CommonWaitingEffects.Length do
        this.CommonWaitingEffects[i - 1]:Stop()
    end

    if this.MainBuyDiamondPriceObj.activeSelf ~= (this.baseDataConfig[1].Type == 4) then
        this.MainBuyDiamondPriceObj:SetActive(this.baseDataConfig[1].Type == 4)
    end
    if this.baseDataConfig[1].Type == 4 then
        this.MainBuyBelowPriceLabel.text = ""
        this.MainBuyDiamondPriceLabel.text = this.baseDataConfig[1].Dollar
    else
        this.MainBuyBelowPriceLabel.text = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.baseDataConfig[1].Price, this.baseDataConfig[1].Productid)
    end
    if this.isBoxInsale then
        this.MainBuyButton.spriteName = "Shop_Btn_Buy"
        this.MainBuyButton.gameObject:GetComponent(typeof(UnityEngine.BoxCollider)).enabled = true
        this.MainBuyButtonLabel.color = UnityClassUtils.ColorBlack
        this.MainBuyBelowPriceLabel.color = UnityClassUtils.ColorBlack
        this.MainBuyDiamondPriceLabel.color = UnityClassUtils.ColorBlack
    else
        this.MainBuyButton.spriteName = "Shop_Btn_Buy02"
        this.MainBuyButton.gameObject:GetComponent(typeof(UnityEngine.BoxCollider)).enabled = true
        this.MainBuyButtonLabel.color = UnityClassUtils.ColorWhite
        this.MainBuyBelowPriceLabel.color = UnityClassUtils.ColorWhite
        this.MainBuyDiamondPriceLabel.color = UnityClassUtils.ColorWhite
    end
end

function M.InitBuyPartion()
    this.currentPanelDisp = 2
    this.SetPartionActive()
    this.BuyTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.baseDataConfig[1].Name)
    for i = 1, 3 do
        local tempObj = nil
        if i == 1 then
            tempObj = this.BuyFirstObj
        elseif i == 2 then
            tempObj = this.BuySecondObj
        else
            tempObj = this.BuyThirdObj
        end

        UnityClassUtils.SetSprite(this.BuyIcon[i], this.boxItemConfig.Id)
        local tempBoxNum = UnityClassUtils.StrSplit(UnityClassUtils.StrSplit(this.baseDataConfig[i].Item, ";")[1], ",")[2]
        if this.ItemCostType[i] == 1 then--礼包
            this.BuyPrice[i].text = this.baseDataConfig[i].Dollar
        elseif this.ItemCostType[i] == 2 then--非礼包
            this.BuyPrice[i].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.baseDataConfig[i].Price, this.baseDataConfig[i].Productid)
        elseif this.ItemCostType[i] == 3 then--打折礼包
            this.BuyPrice[i].text = this.baseDataConfig[i].Dollar
            this.BuyOriginalPrice[i].text = this.baseDataConfig[i].Price
            this.BuyDiscount[i].text = this.baseDataConfig[i].SaleOff
        elseif this.ItemCostType[i] == 4 then--打折非礼包
            this.BuyPrice[i].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.baseDataConfig[i].Price, this.baseDataConfig[i].Productid)
            this.BuyOriginalPrice[i].text = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.baseDataConfig[i].Price, "")
            this.BuyDiscount[i].text = this.baseDataConfig[i].SaleOff
        end
        this.BuyNum[i].text = UnityClassUtils.LanguageString.GetLang("1000856").." "..tempBoxNum
    end
end

function M.ShowShareClickEffectOne()
    this.OneShareBtnObj:SetActive(false)
    if ShareRewardMgr:CheckRewardTime() then
        if false == this.OneShareEffect1.activeSelf then
            this.OneShareEffect1:SetActive(true)
        end
        if false == this.OneShareEffect2.activeSelf then
            this.OneShareEffect2:SetActive(true)
        end
    else
        if this.OneShareEffect1.activeSelf then
            this.OneShareEffect1:SetActive(false)
        end
        if this.OneShareEffect2.activeSelf then
            this.OneShareEffect2:SetActive(false)
        end
    end
end

function M.ShowShareClickEffectTen()
    this.TenShareBtnObj:SetActive(false)
    if ShareRewardMgr:CheckRewardTime() then
        if false == this.TenShareEffect1.activeSelf then
            this.TenShareEffect1:SetActive(true)
        end
        if false == this.TenShareEffect2.activeSelf then
            this.TenShareEffect2:SetActive(true)
        end
    else
        if this.TenShareEffect1.activeSelf then
            this.TenShareEffect1:SetActive(false)
        end
        if this.TenShareEffect2.activeSelf then
            this.TenShareEffect2:SetActive(false)
        end
    end
end

function M.InitOnePartion()
    if nil == this.newItemData then
        return
    end
    this.currentPanelDisp = 3
    this.SetPartionActive()

    this.OneItemRareBG.spriteName = this.GetLevelHugBG(this.newItemRare[1])
    this.OneItemRareLabel.text = this.GetLevelLabel(this.newItemRare[1])
    UnityClassUtils.SetSprite(this.OneItemIcon, this.newItemConfig[1].Id)
    local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.newItemConfig[1].Id)
    if nil ~= tempItemConfig and tempItemConfig.Categry == 6 then
        UnityClassUtils.SetSprite(this.OneItemAboveIcon, tempItemConfig.RelatedId)
    else
        this.OneItemAboveIcon.spriteName = ""
    end
    this.OneItemGetLabel.text = this.GetItemGetLabel(this.newItemConfig[1])
    this.OneItemNameLabel.text = UnityClassUtils.LanguageString.GetLang(this.newItemConfig[1].Name)
    this.oldItemData = this.newItemData
    --this.OneOpenBtnObj
    this.OneLeftBoxNumLabel.text = this.playerBoxNum
    this.newItemData = nil
    this.ShowShareClickEffectOne()
end

function M.InitTenPartion()
    if nil == this.newItemData then
        return
    end
    this.currentPanelDisp = 4
    this.SetPartionActive()

    for i = 1, this.OPEN_TEN_NUM do
        if i <= #this.newItemConfig then
            UnityClassUtils.SetSprite(this.TenCellIcon[i], this.newItemConfig[i].Id)
            if this.newItemConfig[i].Categry == 2 then
                this.TenCellNumLabel[i].text = ""
            else
                this.TenCellNumLabel[i].text = UnityClassUtils.StrSplit(this.newItemData[i], ",")[2]
            end
            local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.newItemConfig[i].Id)
            if nil ~= tempItemConfig and tempItemConfig.Categry == 6 then
                UnityClassUtils.SetSprite(this.TenCellAboveIcon[i], tempItemConfig.RelatedId)
            else
                this.TenCellAboveIcon[i].spriteName = ""
            end
            this.TenCellLevelIcon[i].spriteName = this.GetLevelBG(this.newItemRare[i])
        else --理论上不可能，就暂时不写喽。赶时间
            -- this.TenCellObj = {}
            -- this.TenCellBG = {}
            -- this.TenCellIcon = {}
            -- this.TenCellNumLabel = {}
            -- this.TenCellLevelIcon = {}
        end
    end
    this.TenLeftBoxNumLabel.text = this.playerBoxNum
    this.oldItemData = this.newItemData
    this.newItemData = nil
    this.ShowShareClickEffectTen()
end

function M.SetPartionActive()
    if not this.MainObj.activeSelf == (this.currentPanelDisp <= 2) then
        this.MainObj:SetActive(this.currentPanelDisp <= 2)
    end
    if not this.BuyObj.activeSelf == (this.currentPanelDisp == 2) then
        this.BuyObj:SetActive(this.currentPanelDisp == 2)
    end
    if not this.OneObj.activeSelf == (this.currentPanelDisp == 3) then
        this.OneObj:SetActive(this.currentPanelDisp == 3)
    end
    if not this.TenObj.activeSelf == (this.currentPanelDisp == 4) then
        this.TenObj:SetActive(this.currentPanelDisp == 4)
    end
end
--end

--Common
function M.OnCloseButtonClick()

    if (not this.allModelLoaded) then
        return
    end

    if this.currentPanelDisp == 1 then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, this.ReturnShopMainTabID)
        PanelManager.Close(PanelId.SHOP_OPEN_BOX)
    else
        this.InitMainPartion()
    end
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.SHOP_OPEN_BOX)
    end
end

function M.OnGoldUpdate(msg)
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end


--Main
function M.OnOpenBuyPanelButtonClick()
    if not this.isBoxInsale then
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
        end
        return
    end

    this.InitBuyPartion()
end

function M.OnOpenOneBoxButtonClick()
    if this.currentPanelDisp ~= 1 then
        this.InitMainPartion()
    end
    --要播动画
    if this.playerBoxNum >= this.OPEN_ONE_NUM then
        this.WaitForOpenBoxAnimation(false)
        UnityClassUtils.ShopItemMgr.Instance:OpenBoxMessage(this.boxItemConfig.Id, this.OPEN_ONE_NUM, this.playerBoxOrderID)
    else
        if not this.isBoxInsale then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
            end
            return
        end
        this.InitBuyPartion()
    end
end

function M.OnOpenTenBoxButtonClick()
    if this.currentPanelDisp ~= 1 then
        this.InitMainPartion()
    end
    if this.playerBoxNum >= this.OPEN_TEN_NUM then
        this.WaitForOpenBoxAnimation(true)
        UnityClassUtils.ShopItemMgr.Instance:OpenBoxMessage(this.boxItemConfig.Id, this.OPEN_TEN_NUM, this.playerBoxOrderID)
    else
        if not this.isBoxInsale then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
            end
            return
        end
        this.InitBuyPartion()
    end
end

function M.OnDispItemButtonClick(msg)
    --要改模型
    --msg.target.name
    this.currentClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    if #this.baseItemConfig < this.currentClickNum then
        return
    end
    if nil == this.previousClickNum or this.previousClickNum ~= this.currentClickNum then
        if this.previousClickNum ~= nil and this.previousClickNum <= #this.MainCellOuterSelect then
            this.MainCellOuterSelect[this.previousClickNum]:SetActive(false)
        end
        if this.currentClickNum <= #this.MainCellOuterSelect then
            this.MainCellOuterSelect[this.currentClickNum]:SetActive(true)
        end
    end

    if this.DISP_MAX_CELL_NUM < #this.baseItemData and this.currentClickNum == this.DISP_MAX_CELL_NUM then
        PanelManager.CheckShow(PanelId.SHOP_MORE, { 0, this.baseDataConfig[1].Id })
    else
        if this.baseItemConfig[this.currentClickNum].Categry ~= 2 or
            (nil ~= this.previousClickNum and this.previousClickNum == this.currentClickNum) then

            -- 策划需要每次点击都播放武器攻击
            if (this.baseItemConfig[this.currentClickNum].Categry == 2) then
                this.OnClickEquip(this.baseItemConfig[this.currentClickNum].Id)
            end

            local tempClickCell = msg.target:GetComponent(typeof(UISprite))
            if tempClickCell == nil then
                UnityClassUtils.LogUtils.Debug("")
                return
            end
            if nil ~= this.previousClickNum and this.previousClickNum == this.currentClickNum then
                PanelManager.CheckShow(PanelId.TIPS, {this.baseItemConfig[this.currentClickNum].Id,
                    tempClickCell.transform.position, tempClickCell.width, tempClickCell.height})
            end
        else
            this.OnClickEquip(this.baseItemConfig[this.currentClickNum].Id)
            this.MainSelectWeaponNameLabel.text = UnityClassUtils.LanguageString.GetLang(this.baseItemConfig[this.currentClickNum].Name)
        end
    end
    this.previousClickNum = this.currentClickNum
end

function M.InitAnimationParam()
    if this.FrontMask.activeSelf then
        this.FrontMask:SetActive(false)
    end
    if this.MainMask.activeSelf then
        this.MainMask:SetActive(false)
    end
    if this.MainBDGrid.gameObject.activeSelf then
        this.MainBDGrid.gameObject:SetActive(false)
    end
    this.InitBDInfo()
    this.isPlayAnimationButtonClicked = false
end

function M.WaitForOpenBoxAnimation(isMultiply)
    this.MainMask:SetActive(true)
    if not isMultiply then
        UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.OPEN_PRE_ONE_AUDIO)
    else
        UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.OPEN_PRE_TEN_AUDIO)
    end
    this.CoroutineAnimationWating = CoroutineMgr.StartCoroutine(this.AnimationWating)
end

function M.AnimationWating()
    if nil ~= this.MainOpenBoxAnimator then
        this.MainOpenBoxAnimator:SetBool("IsStand", false)
    end
    yield(WaitableUtils.WaitTime(0.3))
    this.IsPlayingBD = true
    this.MainBDGrid.gameObject:SetActive(true)
    UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.OPEN_BOX_DISP_AUDIO)
    for i = 1, this.CommonWaitingEffects.Length do
        this.CommonWaitingEffects[i - 1]:Play()
    end
end

function M.OnPlayAnimationClick()
    for i = 1, this.CommonWaitingEffects.Length do
        this.CommonWaitingEffects[i - 1]:Stop()
    end
    this.MainMask:SetActive(false)
    this.FrontMask:SetActive(true)
    this.isPlayAnimationButtonClicked = true
    if nil ~= this.newItemData then
        CoroutineMgr.StartCoroutine(this.AnimationPlaying)
    end
end

function M.FailedOpenBoxAnimation()
    if nil ~= this.CoroutineAnimationWating then
        CoroutineMgr.CancelCoroutine(this.CoroutineAnimationWating)
    end
    --需要一个多语言
    if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
        UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
    end
    if nil ~= this.MainOpenBoxAnimator then
        this.MainOpenBoxAnimator:SetBool("IsStand", true)
    end
    for i = 1, this.CommonWaitingEffects.Length do
        this.CommonWaitingEffects[i - 1]:Stop()
    end
    this.isPlayAnimationButtonClicked = false
    this.MainMask:SetActive(false)
    this.FrontMask:SetActive(false)
    this.InitBDInfo()
end

--msg.Body[1] string Items
function M.PlayOpenBoxAnimation(msg)
    this.newItemData = UnityClassUtils.StrSplit(msg.Body, ";")
    --需要处理下数据，方便之后的表现。暂时不考虑优化
    this.newItemConfig = {}
    this.newItemRare = {}
    for i = 1, #this.newItemData do
        local tempNewItemID = tonumber(UnityClassUtils.StrSplit(this.newItemData[i], ",")[1])
        local tempNewItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempNewItemID)
        local tempNewItemRare = "1"
        for j = 1, #this.baseItemData do
            --理论上，是可以这么用的，不过咱怂
            --if this.baseItemData[j] == this.newItemData[i] then
            if tonumber(UnityClassUtils.StrSplit(this.baseItemData[j], ",")[1]) == tempNewItemID then
                tempNewItemRare = this.baseItemLevel[j]
            end
        end
        table.insert(this.newItemConfig, i, tempNewItemConfig)
        table.insert(this.newItemRare, i, tempNewItemRare)
    end

    if this.isPlayAnimationButtonClicked then
        CoroutineMgr.StartCoroutine(this.AnimationPlaying)
    end
end

function M.AnimationPlaying()
    this.isPlayAnimationButtonClicked = false
    if nil ~= this.MainOpenBoxAnimator then
        this.MainOpenBoxAnimator:SetBool("IsOpen", true)
    end
    for i = 1, this.CommonEffects.Length do
        this.CommonEffects[i - 1]:Stop()
        this.CommonEffects[i - 1]:Play()
    end
    if #this.newItemData <= this.OPEN_ONE_NUM then
        UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.OPEN_ONE_AUDIO)
    else
        UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.OPEN_TEN_AUDIO)
    end
    yield(WaitableUtils.WaitTime(0.6))

    if #this.newItemData <= this.OPEN_ONE_NUM then
        this.InitOnePartion()
    else
        this.InitTenPartion()
    end
    if nil ~= this.MainOpenBoxAnimator then
        this.MainOpenBoxAnimator:SetBool("IsStand", true)
        this.MainOpenBoxAnimator:SetBool("IsOpen", false)
    end
    this.FrontMask:SetActive(false)
    this.InitBDInfo()
end

--Buy
function M.OnCloseBuyPanelButtonClick()
    this.InitMainPartion()
end

function M.OnBuyBoxButtonClick(msg)
    if not this.isBoxInsale then
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1000990"))
        end
        return
    end
    
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    local tempClickData = this.baseDataConfig[tempClickNum]

    if tempClickData.Type == 4 then
        if not UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(tempClickData.Dollar) then
            local tempData = 
            {
                "1001012", 
                10099998,
                "1001013", 
                "1001014",
                EventConstants.MESSAGE_CHAT_EJECT_WORLD_LACK_MONEY,
                nil,
                nil,
                nil,
            }
            this.InitMainPartion()
            PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
        else
            UnityClassUtils.ShopItemMgr.Instance:BuyItemByDiamond(tempClickData.Id)
        end
    else
        UnityClassUtils.PayController.Instance:StartCallBuyGold(tempClickData.Productid, tempClickData.Id, "");
    end
end
--One
function M.OnDispOneTipClick(msg)
    if nil == this.oldItemData or #this.oldItemData < 1 then
        return
    end
    local tempNewItemID = tonumber(UnityClassUtils.StrSplit(this.oldItemData[1], ",")[1])
    local tempClickCell = this.OneItemIcon
    PanelManager.CheckShow(PanelId.TIPS, {tempNewItemID,
        tempClickCell.transform.position, tempClickCell.width, tempClickCell.height})
end
--Ten
function M.OnDispTenTipClick(msg)
    local tempItemOrder = tonumber(UnityClassUtils.StrSplit(msg.target.name, '_')[2])
    if nil == this.oldItemData or #this.oldItemData < tempItemOrder then
        return
    end
    local tempNewItemID = tonumber(UnityClassUtils.StrSplit(this.oldItemData[tempItemOrder], ",")[1])
    local tempClickCell = this.TenCellIcon[tempItemOrder]
    PanelManager.CheckShow(PanelId.TIPS, {tempNewItemID,
            tempClickCell.transform.position, tempClickCell.width, tempClickCell.height})
end
--用上面的Open和Close就好了


--Utils
function M.UnReigsterEvents()
    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement - this.On_OverUIElement

--Data
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_REFRESH_SUPPLY, this.RefreshBoxBaseData)
--Common
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_ITEM_COUNT_DOWN, this.ShopItemCountDown)
--Main
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_BUY_PANEL, this.OnOpenBuyPanelButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_OPEN_ONE, this.OnOpenOneBoxButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_OPEN_TEN, this.OnOpenTenBoxButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_DISP_ITEM, this.OnDispItemButtonClick)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_START_ANIMATION, this.OnPlayAnimationClick)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_OB_START_ANIMATION, this.PlayOpenBoxAnimation)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_OB_FAILED_ANIMATION, this.FailedOpenBoxAnimation)
--Buy
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_CLOSE_BUY_PANEL, this.OnCloseBuyPanelButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_BUY_BOX, this.OnBuyBoxButtonClick)
--One
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_ONE_TIP, this.OnDispOneTipClick)
--Ten
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_OB_TEN_TIP, this.OnDispTenTipClick)
--Share
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_OPEN, this.ToCaptureScreenMode)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_SHARE_FINISH, this.ExitCaptureScreenMode)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffectOne)
    MessageManager.RemoveButtonMessageListener(EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffectTen)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_OPEN_PROB_PANEL,this.OpenProbShow)
end

function M.RefreshBDIcon(sprite, aboveSprite)
    UnityClassUtils.SetSprite(sprite, this.baseItemConfig[this.MainBDIconIndex].Id)
    if nil ~= aboveSprite then
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.baseItemConfig[this.MainBDIconIndex].Id)
        if nil ~= tempItemConfig and tempItemConfig.Categry == 6 then
            UnityClassUtils.SetSprite(aboveSprite, tempItemConfig.RelatedId)
        else
            aboveSprite.spriteName = ""
        end
    end
    this.MainBDIconIndex = this.MainBDIconIndex + 1
    if this.MainBDIconIndex > #this.baseItemConfig then
        this.MainBDIconIndex = this.MainBDIconIndex - #this.baseItemConfig
    end
end

function M.On_OverUIElement(gesture)

    if (this.heroModelObj == nil or UICamera.currentCamera == nil) then
        return
    end

    local currentPt = gesture.position
    --300/500
    --35里面模型的偏移

    local containerPos = this.heroModel.transform.position
    local modelPos = this.heroModelObj.transform.position
    local screenPoint = UICamera.currentCamera:WorldToScreenPoint(modelPos)
    local screenContainerPoint = UICamera.currentCamera:WorldToScreenPoint(containerPos)
    screenPoint.x = screenPoint.x - screenContainerPoint.x
    screenPoint.y = screenPoint.y - screenContainerPoint.y
    screenPoint.z = screenPoint.z - screenContainerPoint.z
    -- 第一个减去的值是，响应旋转区域宽度的一半，即下面的currentPt.x <= rectLeftPt + 400加的数值的一半
    -- 第二个减去的值，是因为用了第二个摄像机，所以角色在中间，但是renderTexture在左侧的偏差值
    local rectLeftPt = screenPoint.x - 1000-- - 200
    local rectBottomPt = screenPoint.y - 30
    if (currentPt.x >= rectLeftPt 
        and currentPt.x <= rectLeftPt + 2000 
        and currentPt.y >= rectBottomPt 
        and currentPt.y <= rectBottomPt + 2000) then

        local deltaPt = gesture.deltaPosition
        -- UnityClassUtils.LogUtils.Debug("deltaPt.x:"..deltaPt.x)

        local eulerAngles = this.heroModelObj.transform.eulerAngles
        eulerAngles.x = 0
        eulerAngles.y = eulerAngles.y - deltaPt.x / 2
        eulerAngles.z = 0
        --hero模型旋转
        this.heroModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(eulerAngles)

    end

end

function M.GetLevelBG(levelString)
    if levelString == "1" then
        return ""
    elseif levelString == "2" then
        return "Shop_Bg_Frame_Blue"
    elseif levelString == "3" then
        return "Shop_Bg_Frame_Purple"
    elseif levelString == "4" then
        return "Shop_Bg_Frame_Yellow"
    end
    return ""
end

function M.GetLevelLabel(levelString)
    if levelString == "1" then
        return ""
    elseif levelString == "2" then
        return UnityClassUtils.LanguageString.GetLang("1000970")
    elseif levelString == "3" then
        return UnityClassUtils.LanguageString.GetLang("1000971")
    elseif levelString == "4" then
        return UnityClassUtils.LanguageString.GetLang("1000972")
    end
    return ""
end

function M.GetLevelHugBG(levelString)
    if levelString == "1" then
        return ""
    elseif levelString == "2" then
        return "Shop_Bg_Rarity02"
    elseif levelString == "3" then
        return "Shop_Bg_Rarity03"
    elseif levelString == "4" then
        return "Shop_Bg_Rarity04"
    end
    return ""
end

function M.GetItemGetLabel(itemConfig)
    if itemConfig.Categry == 2 then
        if ItemConfig.Type == 6 then
            UnityClassUtils.LanguageString.GetLang("1000973")
        else
            UnityClassUtils.LanguageString.GetLang("1000974")
        end
    end
    return UnityClassUtils.LanguageString.GetLang("1000975")
end

function M.RefreshBoxBaseData()
    this.onsaleOpenBoxNum = UnityClassUtils.ShopItemMgr.Instance.m_HaveBoxNumMap
    if this.onsaleOpenBoxNum:ContainsKey(this.groupID) then
        local tempBoxData = this.onsaleOpenBoxNum:get_Item(this.groupID)
        this.playerBoxNum = tempBoxData.m_PackItem.m_ItemCount
        this.playerBoxOrderID = tempBoxData.m_OrderID
        if nil ~= this.MainBoxNumLabel then
            this.MainBoxNumLabel.text = this.playerBoxNum
        end
    else
        this.playerBoxNum = 0
        this.playerBoxOrderID = ""
    end
end
--end

function M.SetPlayerCamera()
   if not this.allModelLoaded then
       return
   end
   if nil == UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera then
       return
   end

   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform:SetParent(this.obj.transform, false)
   -- UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localPosition = Vector3.New(0, 56, -900)
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localPosition = Vector3.New(-4435, 60, -868)
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localEulerAngles = Vector3.New(6, 0, 0)
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localScale = Vector3.New(1,1,1)
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.fieldOfView = 67
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.nearClipPlane = 1
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.farClipPlane = 11.46
   if nil == this.renderTexture then  
       this.renderTexture = RenderTexture.GetTemporary(this.Tex_Model.width, this.Tex_Model.height, 16)
       this.renderTexture.antiAliasing = 4
   end
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.gameObject:SetActive(true)
   this.Tex_Model.mainTexture = this.renderTexture
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.targetTexture = this.renderTexture
end

function M.ResetPlayerCamera()
   if nil == UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera then
       return
   end
   UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform:SetParent(UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.ModelSlot.headUICamera, false);
   MessageManager.SendMessage(EventConstants.PLAYER_HEAD_VIEW_UPDATE);
end

function M.OnCloseForReset()
    this.ResetPlayerCamera()
    --save
    if (this.heroModelObj ~= nil
        and this.heroWeaponModelObj ~= nil
        and this.heroBagModelObj ~= nil) then

        LuaUIMgr.HERO_PANEL_MODEL_TABLE[1] = this.heroModelObj
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[2] = this.heroWeaponModelObj
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[3] = this.heroBagModelObj
        if (this.vehicleModelObj ~= nil) then
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[4] = this.vehicleModelObj
        end
        
        --hide atavar
        if (this.heroModelSlot ~= nil) then
            for pos=1,4 do
                local itemId = this.showedEquipItemIdTable[pos]
                local equipMeshName = this.GetEquipMeshNameById(itemId, pos)
                this.heroModelSlot:inactiveSkinnedMeshRenderer(equipMeshName)
            end
        end

        --模型存起来
        this.heroModelObj.transform.parent = nil
        this.heroModelObj:SetActive(false)
        UnityEngine.GameObject.DontDestroyOnLoad(this.heroModelObj.transform)

        this.heroWeaponModelObj.transform.parent = nil
        this.heroWeaponModelObj:SetActive(false)
        UnityEngine.GameObject.DontDestroyOnLoad(this.heroWeaponModelObj.transform)

        this.heroBagModelObj.transform.parent = nil
        this.heroBagModelObj:SetActive(false)
        UnityEngine.GameObject.DontDestroyOnLoad(this.heroBagModelObj.transform)

        if (this.vehicleModelObj ~= nil) then
            this.vehicleModelObj.transform.parent = nil
            this.vehicleModelObj:SetActive(false)
            UnityEngine.GameObject.DontDestroyOnLoad(this.vehicleModelObj.transform)
        end
    end
    
    this.heroModelObj = nil
    this.heroWeaponModelObj = nil
    this.heroBagModelObj = nil
    this.vehicleModelObj = nil

    this.showedEquipItemIdTable = {}
end

local function LoadHeroModel(modelID)

    local modelCfg = GeneralModelConfig.GetConfig(modelID)
    if modelCfg then
        local path = string.format(BundleConsts.CHARACTER_BUNDLE_PATH_FORMATTER, modelCfg.Model)
        local wait = ResourceMgr.LoadResource(path, typeof(GameObject), true)
        yield(wait)
        
        if (this.heroModelObj == nil) then

            NGUITools.DestroyChildren(this.heroModel.transform)

            local obj = ResourceMgr.Instantiate(wait)
            this.heroModelObj = obj

            this.heroModelObj.name = "heropanel_hero"

            local capsuleCollider = this.heroModelObj:GetComponent(typeof(UnityEngine.CapsuleCollider))
            UnityEngine.GameObject.Destroy(capsuleCollider)

            this.heroModelSlot = this.heroModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))
            if (this.heroModelSlot ~= nil) then
                this.heroModelSlot:UpdateReviewRenderList(ConfigIdConstants.Config_Current_HeroId)
            end

            --save
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[1] = this.heroModelObj
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[2] = this.heroWeaponModelObj
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[3] = this.heroBagModelObj
            if (this.vehicleModelObj ~= nil) then
                LuaUIMgr.HERO_PANEL_MODEL_TABLE[4] = this.vehicleModelObj
            end

            this.InitModelTable()

        end

    end
end

-- 摩托车
local function LoadVehicleModel(modelID)

    local modelCfg = GeneralModelConfig.GetConfig(modelID)
    if modelCfg then
        local path = string.format(BundleConsts.CHARACTER_BUNDLE_PATH_FORMATTER, modelCfg.Model)
        -- print(path)
        local wait = ResourceMgr.LoadResource(path, typeof(GameObject), false)
        yield(wait)
        
        if (this.vehicleModelObj == nil) then
            local obj = ResourceMgr.Instantiate(wait)
            this.vehicleModelObj = obj
            this.vehicleModelObj.name = "vehicleModelObj"
            local capsuleCollider = this.vehicleModelObj:GetComponent(typeof(UnityEngine.CapsuleCollider))
            UnityEngine.GameObject.Destroy(capsuleCollider)

            local vehicleModelSlot = this.vehicleModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))
            -- 关闭投影
            local rendererList = vehicleModelSlot.rendererList
            for i=1, rendererList.Count do
                local renderer = rendererList[i - 1]:GetComponent(typeof(UnityEngine.Renderer))
                if nil ~= renderer then
                    renderer.shadowCastingMode = 0 -- off
                    renderer.receiveShadows = false
                    renderer.lightProbeUsage = 0
                    renderer.reflectionProbeUsage = 0
                end
            end

        end

        --紧接着加载主角模型
        if (this.heroModelObj == nil) then
            local jobConfig = JobConfig.GetConfig(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId)
            if (jobConfig ~= nil) then
                CoroutineMgr.StartCoroutine(LoadHeroModel, jobConfig.ModelId)
            end

        else    --之前加载过了
            if (this.vehicleModelObj ~= nil) then
                LuaUIMgr.HERO_PANEL_MODEL_TABLE[4] = this.vehicleModelObj
            end
            this.InitModelTable()
        end

    end
end


local function LoadHeroWeaponModel(prefabUrl)

    local wait = ResourceMgr.LoadResource(prefabUrl, typeof(GameObject), true)
    yield(wait)

    if (this.heroWeaponModelObj == nil) then
        this.heroWeaponModelObj = GameObject.Instantiate(wait.Resource)
    end

    -- 如果有摩托车，先加载摩托车再加载角色
    if (this.vehicleId > 0 and this.vehicleModelObj == nil) then
        local vehicleConfig = VehicleConfig.GetConfig(this.vehicleId)
        if (vehicleConfig ~= nil) then
            CoroutineMgr.StartCoroutine(LoadVehicleModel, vehicleConfig.ModelId)
        end
    else
        --紧接着加载主角模型
        if (this.heroModelObj == nil) then
            local jobConfig = JobConfig.GetConfig(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId)
            if (jobConfig ~= nil) then
                CoroutineMgr.StartCoroutine(LoadHeroModel, jobConfig.ModelId)
            end
        end
    end

end

local function LoadHeroBagModel(prefabUrl)

    local wait = ResourceMgr.LoadResource(prefabUrl, typeof(GameObject), true)
    yield(wait)

    if (this.heroBagModelObj == nil) then
        this.heroBagModelObj = GameObject.Instantiate(wait.Resource)
    end

    if (this.heroWeaponModelObj == nil) then
        if LuaDataMgr.useBundle then
            CoroutineMgr.StartCoroutine(LoadHeroWeaponModel, BundleConsts.WEAPON_PREFAB_URL_BUNDLE)
        else
            CoroutineMgr.StartCoroutine(LoadHeroWeaponModel, BundleConsts.WEAPON_PREFAB_URL)
        end
    end

end

function M.LoadModel()

    --先加载武器模型,再加载主角的,因现在逻辑必须在设置主角rotation之前把武器绑定到主角右手
    local cacheModelNum = #LuaUIMgr.HERO_PANEL_MODEL_TABLE

    -- print("cacheModelNum:"..cacheModelNum)
    -- print("this.vehicleId:"..this.vehicleId)

    if (cacheModelNum == 0) then --new
        if LuaDataMgr.useBundle then
            CoroutineMgr.StartCoroutine(LoadHeroBagModel, BundleConsts.BAG_PREFAB_URL_BUNDLE)
        else
            CoroutineMgr.StartCoroutine(LoadHeroBagModel, BundleConsts.BAG_PREFAB_URL)
        end
    else
        this.heroModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[1]
        this.heroWeaponModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[2]
        this.heroBagModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[3]

        if (this.vehicleId > 0) then
            if (cacheModelNum == 3) then
                local vehicleConfig = VehicleConfig.GetConfig(this.vehicleId)
                if (vehicleConfig ~= nil) then
                    CoroutineMgr.StartCoroutine(LoadVehicleModel, vehicleConfig.ModelId)
                end
            elseif (cacheModelNum == 4) then
                this.vehicleModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[4]
                this.InitModelTable()
            end
        else
            this.InitModelTable()
        end
    end
end

function M.InitModelTable()

    if (this.heroModelObj == nil) then
        UnityClassUtils.LogUtils.Debug("InitModelTable but heroModelObj is nil")
        return
    end

    LuaUIMgr.HERO_PANEL_MODEL_TABLE = {}

    local jobConfig = JobConfig.GetConfig(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId)
    local modelCfg = GeneralModelConfig.GetConfig(jobConfig.ModelId)

    this.heroModelSlot = this.heroModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))

    -- 关闭投影
    local rendererList = this.heroModelSlot.rendererList
    for i=1, rendererList.Count do
        local renderer = rendererList[i - 1]:GetComponent(typeof(UnityEngine.Renderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end
    end

    this.heroAnimation = this.heroModelSlot.action

    ----------绑定模型到一起
    --先设置武器模型参数
    this.heroWeaponModelObj.transform:SetParent(this.heroModelSlot.handr, true)
    this.heroWeaponModelObj.transform.localPosition = Vector3.zero
    -- local rotation = Vector3.New(-6.34,4.61,-133.45)
    -- this.heroWeaponModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

    --weaponModelAngle table x y z
    local weaponModelAngle = modelCfg.WeaponModelAngle
    local Vector3Rotation = Vector3.New(weaponModelAngle.x,weaponModelAngle.y,weaponModelAngle.z)
    this.heroWeaponModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(Vector3Rotation)

    this.heroBagModelObj.transform:SetParent(this.heroModelSlot.back, true)
    this.heroBagModelObj.transform.localPosition = Vector3.zero
    local bagModelAngle = modelCfg.BagModelAngle
    Vector3Rotation = Vector3.New(bagModelAngle.x,bagModelAngle.y,bagModelAngle.z)
    this.heroBagModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(Vector3Rotation)
    ---62.001,90,0 BagModelAngle
    -- local rotation = Vector3.New(62.001,90,0)
    -- this.heroBagModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)



    if (this.vehicleId > 0 and this.vehicleModelObj ~= nil) then
        this.vehicleModelObj.transform:SetParent(this.heroModelObj.transform, true)
        this.vehicleModelObj.transform.localPosition = Vector3.zero
        this.vehicleModelObj.transform.localScale = Vector3.one
        this.vehicleModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(Vector3.zero)
        this.vehicleModelObj:SetActive(true)

        local vehicleModelSlot = this.vehicleModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))
        this.vehicleAnimation = vehicleModelSlot.action

        if (this.vehicleAnimation ~= nil) then
            local actionConfig = ActionConfig.GetConfig(this.VEHICLE_IDLE_ACTION_ID)
            if (actionConfig ~= nil) then
                this.vehicleAnimation.clip = this.vehicleAnimation:GetClip(actionConfig.AniName)
                this.vehicleAnimation.clip.wrapMode = actionConfig.WrapMode
                this.vehicleAnimation:Stop(actionConfig.AniName)
                this.vehicleAnimation:CrossFade(actionConfig.AniName, 0.1)
            end
        end
    end

    --主角模型设置 TODO
    this.heroModelObj.transform.parent = this.heroModel.transform
    NGUITools.SetChildLayer(this.heroModel.transform, LayerConstants.Player)
    this.heroModelObj.transform.localScale = Vector3.New(600,600,600)
    -- this.heroModelObj.transform.localPosition = Vector3.zero
    this.heroModelObj.transform.localPosition = Vector3.New(660, -110, 0)
    local defaultRotationY = 160
    if (this.vehicleId > 0) then
        defaultRotationY = -142
    end
    local rotation = Vector3.New(0,defaultRotationY,0)
    this.heroModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)
    this.heroModelObj:SetActive(true)

    --初始化显示

    --武器显示初始化
    if (not this.heroWeaponModelObj.activeSelf) then
        this.heroWeaponModelObj:SetActive(true)
    end
    local weaponSlotItemId = this.showedEquipItemIdTable[6]
    local weaponItemCfg = nil
    if (weaponSlotItemId > 0) then
        weaponItemCfg = ItemConfig.GetConfig(weaponSlotItemId)
    end
    --init heroWeaponModelTable
    local heroWeaponModelTransform = this.heroWeaponModelObj.transform
    for i=0,heroWeaponModelTransform.childCount-1 do
        local child = heroWeaponModelTransform:GetChild(i)
        this.heroWeaponModelTable[child.name] = child.gameObject
         -- 关闭投影
        local renderer = child:GetComponent(typeof(UnityEngine.Renderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end

        for i=0,child.childCount-1 do
            local childInner = child:GetChild(i)
            -- 关闭投影
            local rendererInner = childInner:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
            if nil ~= rendererInner then
                rendererInner.shadowCastingMode = 0 -- off
                rendererInner.receiveShadows = false
                rendererInner.lightProbeUsage = 0
                rendererInner.reflectionProbeUsage = 0
            end
        end

        if (this.WEAPON_SPINE_NAME == child.name) then
            if (not child.gameObject.activeSelf) then
                child.gameObject:SetActive(true)
            end
        else 
            local show = (weaponItemCfg ~= nil and child.name == weaponItemCfg.ModelName)
            if (child.gameObject.activeSelf ~= show) then
                child.gameObject:SetActive(show)
            end
        end
    end


    --背包init
    if (not this.heroBagModelObj.activeSelf) then
        this.heroBagModelObj:SetActive(true)
    end
    local bagSlotItemId = this.showedEquipItemIdTable[5]
    local bagItemCfg = nil
    if (bagSlotItemId > 0) then
        bagItemCfg = ItemConfig.GetConfig(bagSlotItemId)
    end
    --init heroBagModelTable
    local heroBagModelTransform = this.heroBagModelObj.transform
    for i=0,heroBagModelTransform.childCount-1 do
        local child = heroBagModelTransform:GetChild(i)
        this.heroBagModelTable[child.name] = child.gameObject
        -- 关闭投影
        local renderer = child:GetComponent(typeof(UnityEngine.Renderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end
        if (this.BAG_SPINE_NAME == child.name) then
            if (not child.gameObject.activeSelf) then
                child.gameObject:SetActive(true)
            end
        else 
            local show = (bagItemCfg ~= nil and child.name == bagItemCfg.ModelName)
            if (child.gameObject.activeSelf ~= show) then
                child.gameObject:SetActive(show)
            end
        end
    end

    --根据是否有武器显示武器模型及动画
    --init atavar show
    for pos=1,4 do
        local itemId = this.showedEquipItemIdTable[pos]
        local equipMeshName = this.GetEquipMeshNameById(itemId, pos)
        local equipModelMaterialStr = this.GetEquipMeshMaterialNameById(itemId)
        this.heroModelSlot:activeSkinnedMeshRenderer(equipMeshName, equipModelMaterialStr)
    end

    -- this.PlayHeroIdleAniWithItemId(weaponSlotItemId)
    -- 这个面板进去第一次也需要播放攻击动画
    if (this.vehicleId == 0 and weaponSlotItemId > 0) then
        this.OnClickEquip(weaponSlotItemId)
    else
        this.PlayHeroIdleAniWithItemId(weaponSlotItemId)
    end

    this.allModelLoaded = true

    CoroutineMgr.StartCoroutine(M.SetPlayerCameraCo)
end

function M.SetPlayerCameraCo()
    yield()
    yield()
    --等待uianchor更新
    this.SetPlayerCamera()
end

--获取衣服材质球
function M.GetEquipMeshMaterialNameById(equipSlotItemId)
    if (equipSlotItemId ~= nil and equipSlotItemId > 0) then
        local itemCfg = ItemConfig.GetConfig(equipSlotItemId)
        if (itemCfg == nil) then
            return ""
        end
        return itemCfg.ModelMaterial
    end
    return ""
end

--获取衣服avata，除武器背包
function M.GetEquipMeshNameById(equipSlotItemId, pos)
    if (equipSlotItemId ~= nil and equipSlotItemId > 0) then
        local itemCfg = ItemConfig.GetConfig(equipSlotItemId)
        if (itemCfg == nil) then
            return ""
        end
        return itemCfg.ModelName
    else
        local heroConfig = JobConfig.GetConfig(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId)
        if (heroConfig == nil) then
            return ""
        end
        local modelCfg = GeneralModelConfig.GetConfig(heroConfig.ModelId)
        if (modelCfg == nil) then
            return ""
        end

        --根据配表获取默认的
        if (pos == 1) then
            return modelCfg.DefaultHeadMesh
        elseif (pos == 2) then
            return modelCfg.DefaultBodyMesh
        elseif (pos == 3) then
            return modelCfg.DefaultLegMesh
        elseif (pos == 4) then
            return modelCfg.DefaultFootMesh
        end

        return ""

    end
end

function M.PlayHeroIdleAniWithItemId(itemId)

    local actionId = 0
    if (this.vehicleId > 0) then
        actionId = this.HERO_IDLE_WITH_VEHICLE_ACTION_ID
    else
        if (itemId == 0) then
            actionId = this.HERO_IDLE_WITHOUT_WEAPON_ACTION_ID
        else
            local itemConfig = ItemConfig.GetConfig(itemId)
            local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
            if (equipConfig == nil) then
                return
            end
            actionId = equipConfig.UIActionId
        end
    end

    local actionConfig = ActionConfig.GetConfig(actionId)
    if (actionConfig == nil) then
        return
    end
    this.PlayHeroAni(actionConfig.AniName, actionConfig.WrapMode)

end

function M.PlayHeroAni(aniName, wrapMode)
    if (this.heroAnimation == nil) then
        return 0
    end
    this.heroAnimation.clip = this.heroAnimation:GetClip(aniName)
    this.heroAnimation.clip.wrapMode = wrapMode
    -- this.heroAnimation:Play()

    this.heroAnimation:Stop(aniName)
    this.heroAnimation:CrossFade(aniName, this.CROSS_FADE_TIME)

    return this.heroAnimation.clip.length
end

--点击ui装备后调用
function M.OnClickEquip(itemId)

    if (itemId == nil or itemId <= 0) then
        return
    end

    local itemConfig = ItemConfig.GetConfig(itemId)
    if (itemConfig.Categry ~= ItemCategryConstants.ItemCategry_2) then
        return
    end

    local clickPos = itemConfig.Type    --直接使用,没有副手的干扰
    local currentShowEquipItemId = this.showedEquipItemIdTable[clickPos]
    if (clickPos ~= 6 and currentShowEquipItemId == itemId) then  -- 普通装备一样的不处理，武器除外
        return
    end
    --衣服等
    if (clickPos >= 1 and clickPos <= 4) then
        if (this.heroModelSlot ~= nil) then
            local oldEquipModelStr = this.GetEquipMeshNameById(currentShowEquipItemId, clickPos)
            local newEquipModelStr = this.GetEquipMeshNameById(itemId, clickPos)
            local newEquipModelMaterialStr = this.GetEquipMeshMaterialNameById(itemId)
            this.heroModelSlot:changeSkinnedMeshRenderer(newEquipModelStr, oldEquipModelStr, newEquipModelMaterialStr)
        end
        this.showedEquipItemIdTable[clickPos] = itemId
        return
    end

    if (clickPos == 5) then
        --背包显示控制
        if (this.heroBagModelObj ~= nil) then
            if (not this.heroBagModelObj.activeSelf) then
                this.heroBagModelObj:SetActive(true)
            end

            local show = false
            for key, value in pairs(this.heroBagModelTable) do
                show = (key == itemConfig.ModelName)
                if (value.activeSelf ~= show) then
                    value:SetActive(show)
                end
            end
        end
        this.showedEquipItemIdTable[clickPos] = itemId
        return
    end

    --骑摩托车不戴武器
    if (clickPos == 6 and this.vehicleId == 0) then
        --武器显示控制
        if (this.heroWeaponModelObj ~= nil) then
            if (not this.heroWeaponModelObj.activeSelf) then
                this.heroWeaponModelObj:SetActive(true)
            end
            
            local show = false
            for key, value in pairs(this.heroWeaponModelTable) do
                show = (key == itemConfig.ModelName)
                if (value.activeSelf ~= show) then
                    value:SetActive(show)
                end
            end
        end

        --play attack ani
        local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
        if (equipConfig ~= nil) then
            local skillConfig = SkillConfig.GetConfig(equipConfig.SkillId)
            if (skillConfig ~= nil) then
                local actionTypeArr = skillConfig.ActionId
                if (#actionTypeArr > 0) then
                    --equipConfig.UIAttackActionId table
                    -- local actionId = UnityClassUtils.GameDataMgr.Instance.myPlayerUnit:GetActionIdByActionType(actionTypeArr[1])
                    local actionId = equipConfig.UIAttackActionId[math.random(1, #equipConfig.UIAttackActionId)]
                    local actionConfig = ActionConfig.GetConfig(actionId)
                    if (actionConfig ~= nil) then
                        if (this.delayPlayHeroAniCoroutine ~= nil) then
                            this.playAttackTimes = 0
                            CoroutineMgr.CancelCoroutine(this.delayPlayHeroAniCoroutine)
                        end
                        this.CROSS_FADE_TIME = this.CROSS_FADE_TIME_DEFAULT_IDLE_TO_ATTACK
                        this.playAttackTimes = equipConfig.ShowActionTimes
                        this.PlayAttackAction(itemId, actionConfig)
                        -- UnityClassUtils.LogUtils.Debug(">>>>>>>aniTime:"..aniTime..", equipConfig.ShowActionTimes:"..equipConfig.ShowActionTimes)
                    end
                end
            end
        end
        
        this.showedEquipItemIdTable[clickPos] = itemId
        return
    end
end

local function DelayPlayHeroIdleAniWithItemId(delayTime, itemId, actionConfig)
    yield(WaitableUtils.WaitTime(delayTime))

    if (this.playAttackTimes > 0) then
        this.PlayAttackAction(itemId, actionConfig)
        return
    end

    this.PlayHeroIdleAniWithItemId(itemId)
    this.delayPlayHeroAniCoroutine = nil
end

function M.PlayAttackAction(itemId, actionConfig)

    if (this.heroAnimation == nil) then
        return
    end

    local itemConfig = ItemConfig.GetConfig(itemId)
    local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
    local skillConfig = SkillConfig.GetConfig(equipConfig.SkillId)
    local onceAniTime = skillConfig.ActionTime --配表一次的动作时间
    this.playAttackTimes = this.playAttackTimes - 1
    UnityClassUtils.AudioManager.Instance:PlayActionAudio(equipConfig.AttackAudios, "ui_attack_"..itemId, false)
    --攻击强制循环，现在可以播放多次

    --速度控制
    local animationClip = this.heroAnimation:GetClip(actionConfig.AniName)
    local speed = animationClip.length / onceAniTime
    this.heroAnimation:get_Item(actionConfig.AniName).speed = speed

    this.PlayHeroAni(actionConfig.AniName, actionConfig.WrapMode)

    this.CROSS_FADE_TIME = this.CROSS_FADE_TIME_DEFAULT_ATTACK_TO_IDLE
    if (onceAniTime * 0.3 <= this.CROSS_FADE_TIME) then
        this.CROSS_FADE_TIME = onceAniTime * 0.3
    end
    
    local thisDelayTime = onceAniTime
    if (this.playAttackTimes <= 0) then --最后一次
        thisDelayTime = onceAniTime - this.CROSS_FADE_TIME
    end
    -- thisDelayTime = math.max(0.01, thisDelayTime)

    this.delayPlayHeroAniCoroutine = CoroutineMgr.StartCoroutine(DelayPlayHeroIdleAniWithItemId, thisDelayTime, itemId, actionConfig)

end

function M.ToCaptureScreenMode(msg)
    if this.InterfaceTopObj.activeSelf then
        this.InterfaceTopObj:SetActive(false)
    end
    if this.ZGoldObj.activeSelf then
        this.ZGoldObj:SetActive(false)
    end
    if this.OneObj.activeSelf and this.OneOpenBtnObj.activeSelf then
        this.OneOpenBtnObj:SetActive(false)
    end
    if this.OneObj.activeSelf and this.OneShareBtnObj.activeSelf then
        this.OneShareBtnObj:SetActive(false)
    end
    if this.TenObj.activeSelf and this.TenOpenBtnObj.activeSelf then
        this.TenOpenBtnObj:SetActive(false)
    end
    if this.TenObj.activeSelf and this.TenShareBtnObj.activeSelf then
        this.TenShareBtnObj:SetActive(false)
    end
    PanelManager.CheckShow(PanelId.INSTAGRAM_PANEL, nil)
end

function M.ExitCaptureScreenMode(msg)
    if false == this.InterfaceTopObj.activeSelf then
        this.InterfaceTopObj:SetActive(true)
    end
    if false == this.ZGoldObj.activeSelf then
        this.ZGoldObj:SetActive(true)
    end
    if this.OneObj.activeSelf and false == this.OneOpenBtnObj.activeSelf then
        this.OneOpenBtnObj:SetActive(true)
    end
    if this.OneObj.activeSelf and false == this.OneShareBtnObj.activeSelf then
        this.OneShareBtnObj:SetActive(true)
    end
    if this.TenObj.activeSelf and false == this.TenOpenBtnObj.activeSelf then
        this.TenOpenBtnObj:SetActive(true)
    end
    if this.TenObj.activeSelf and false == this.TenShareBtnObj.activeSelf then
        this.TenShareBtnObj:SetActive(true)
    end
end

function M.OpenProbShow()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.SHOP_PROP_PANEL,this.propShowContent)
end

function M.ShopItemCountDown(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    if tonumber(msg.Body) ~= tonumber(this.baseDataConfig[1].Id) then
        return
    end

    local isTimedOnSale = this.RefreshCountDownGo(this.baseDataConfig[1].Id)
    if not isTimedOnSale then
        this.isBoxInsale = UnityClassUtils.ShopItemMgr.Instance:IsOnSale(this.baseDataConfig[1].Id)
    end
end 

function M.RefreshCountDownGo(exchangeId)
    if UnityClassUtils.ShopItemMgr.Instance:IsTimedBagOnSale(exchangeId) then
        if not this.CountDownGo.activeSelf then
            this.CountDownGo:SetActive(true)
        end
        this.CountDownLabel.text = TimeUtils.GetTimeSymbolDesc2(UnityClassUtils.ShopItemMgr.Instance:GetShopItemLeftTime(exchangeId))
        return true
    else
        if this.CountDownGo.activeSelf then
            this.CountDownGo:SetActive(false)
        end
        return false
    end
end

return UIShopOpenBoxPanel