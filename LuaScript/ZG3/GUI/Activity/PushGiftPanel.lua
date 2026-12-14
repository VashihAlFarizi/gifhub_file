local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local BundleConsts = require("ZG3/Constants/BundleConstants")
--携程三连
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local yield = coroutine.yield
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized

local PushGiftPanel =
{
    REWARD_ITEM_COUNT = 5,
}

local M = PushGiftPanel
local this = PushGiftPanel

--Attention:新手礼包读客户端本地表
function M.Awake(go)
    this.obj = go
    this.timeCountDownLabel = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/TimeNumberLabel", UILabel)
    this.getBtn = UIUtils.FindChildGo(go, "GiftBG/BottonBG")
    this.haveGetBtn = UIUtils.FindChildGo(go, "GiftBG/BottonBG2")

    --Description
    this.TitleLabel = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/TitleLabel", UILabel)
    --this.DescNameLabel = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/MP5Label", UILabel)
    --this.DescDescLabel = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/GunLabel", UILabel)
    --this.DescParamLabel = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/AttackLabel", UILabel)
    --this.DescModelParent = UIUtils.FindChildGo(go, "Model")

    this.priceLabelUp = UIUtils.FindChildComponent(go, "GiftBG/LabelAll/GetLabel", UILabel)
    this.priceLabelDown = UIUtils.FindChildComponent(go, "GiftBG/BottonBG/CNLabel", UILabel)
    this.oldPriceLabel = UIUtils.FindChildComponent(go, "GiftBG/BottonBG/USLabel", UILabel)
    this.disCountLabel = UIUtils.FindChildComponent(go, "GiftBG/BottonBG/SaleIocn/DiscountLabel", UILabel)
    this.disCountLabel2 = UIUtils.FindChildComponent(go, "GiftBG/SaleIcon/90Label", UILabel)
    
    this.itemGoMap = {}
    this.itemIconMap = {}
    this.itemNameMap = {}
    this.itemCount = {}
    for i = 1, this.REWARD_ITEM_COUNT do
        this.itemGoMap[i] = UIUtils.FindChildGo(go, "GiftBG/Gift/" .. i)
        this.itemIconMap[i] = UIUtils.FindChildComponent(go, "GiftBG/Gift/" .. i .. "/Prop", UISprite)
        this.itemNameMap[i] = UIUtils.FindChildComponent(go, "GiftBG/Gift/" .. i .. "/Label", UILabel)
        this.itemCount[i] = UIUtils.FindChildComponent(go, "GiftBG/Gift/" .. i .. "/NumberLabel", UILabel)
    end

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PUSH_GIFT_PANEL_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PUSH_GIFT_PANEL_GET, this.OnGetButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PUSH_GIFT_STATE, this.RefreshCountDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PUSH_GIFT_ITEM_CLICK, this.OnRewardItemClick)
end

function M.OnShow(msg)
    --先初始化一下公有变量喽
    this.exchangeId = UnityClassUtils.PushGiftMgr.Instance.ExchangeId
    if this.exchangeId == nil or this.exchangeId == 0 then
        return
    end
    this.cfg = UnityClassUtils.ExchangeConfig.GetConfig(this.exchangeId)
    if this.cfg == nil then
        return
    end
    this.rewardsList = UnityClassUtils.StrSplit(this.cfg.Item, ";")

    this.RefreshCountDown(nil)
    this.InitDesc()
    this.InitDataUI()
    --this.InitDescModel()
    UnityClassUtils.AudioManager.Instance:PlayEffectAudio(this.cfg.EnterAudio)
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnClose()
    
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.PUSH_GIFT_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

function M.OnGetButtonClick(msg)
    if this.cfg == nil then
        return
    end
    UnityClassUtils.PayController.Instance:StartCallBuyGold(this.cfg.Productid, this.cfg.Id, "");
    UnityClassUtils.LogUtils.Debug(this.cfg.Productid .. this.cfg.Id)
end

function M.RefreshCountDown(msg)
    if UnityClassUtils.PushGiftMgr.Instance:CanShowGift() then
        if this.getBtn.activeSelf == false then
            this.getBtn:SetActive(true)
        end
        if this.haveGetBtn.activeSelf == true then
            this.haveGetBtn:SetActive(false)
        end
    else
        if this.getBtn.activeSelf == true then
            this.getBtn:SetActive(false)
        end
        if this.haveGetBtn.activeSelf == false then
            this.haveGetBtn:SetActive(true)
        end
    end
    if msg ~= nil and msg.Body ~= nil then
        this.timeCountDownLabel.text = msg.Body
    end
end

function M.InitDesc()
    if nil == this.rewardsList or #this.rewardsList <= 0 then
        this.TitleLabel.text = ""
        --this.DescNameLabel.text = ""
        --this.DescDescLabel.text = ""
        --this.DescParamLabel.text = ""
    else
        local reward = UnityClassUtils.StrSplit(this.rewardsList[1], ",")
        local itemCfg = UnityClassUtils.ItemConfig.GetConfig(tonumber(reward[1]))
        if itemCfg == nil then
            return
        end
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.cfg.Name)
        --this.DescNameLabel.text = UnityClassUtils.LanguageString.GetLang(this.cfg.ModelName)
        --if this.cfg ~= nil then
            --this.DescDescLabel.text = UnityClassUtils.LanguageString.GetLang(this.cfg.Description2)
        --end
        --this.DescParamLabel.text = UnityClassUtils.GetEquipAttributeString(tonumber(reward[1]))
        --this.DescModelParent
    end
end

function M.InitDataUI()
    if this.cfg == nil then
        return
    end

    local price = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.cfg.Price, this.cfg.Productid)
    local oldPrice = UnityClassUtils.PayController.Instance:GetPriceByProductId(this.cfg.Price, "")

    this.priceLabelUp.text = string.format(UnityClassUtils.LanguageString.GetLang(this.cfg.Description), price)
    this.priceLabelDown.text = price
    this.oldPriceLabel.text = oldPrice
    this.disCountLabel.text = this.cfg.SaleOff
    this.disCountLabel2.text = this.cfg.SaleOff

    this.isHaveGold = false
    if this.cfg.Golddoller > 0 then
        local firstItemCfg = UnityClassUtils.ItemConfig.GetConfig(10090003)
        if firstItemCfg ~= nil then
            UnityClassUtils.SetSprite(this.itemIconMap[1], 10090003)
            this.itemIconMap[1].spriteName = UnityClassUtils.ShopItemMgr.Instance:GetDiamondIconString(this.cfg.Golddoller)
            this.itemNameMap[1].text = UnityClassUtils.LanguageString.GetLang(firstItemCfg.Name)
            this.itemCount[1].text = tostring(this.cfg.Golddoller)
        end
        this.isHaveGold = true
    end

    --配的钻石不在这里，所以特殊处理一下
    for i = 1, this.REWARD_ITEM_COUNT do
        if not this.isHaveGold or i ~= 1 then
            local tempTargetIndex = i
            if this.isHaveGold then
                tempTargetIndex = i - 1
            end
            if #this.rewardsList >= tempTargetIndex then
                if not this.itemGoMap[i].activeSelf then
                    this.itemGoMap[i]:SetActive(true)
                end

                local reward = UnityClassUtils.StrSplit(this.rewardsList[tempTargetIndex], ",")
                local itemCfg = UnityClassUtils.ItemConfig.GetConfig(tonumber(reward[1]))
                if itemCfg ~= nil then
                    UnityClassUtils.SetSprite(this.itemIconMap[i], tonumber(reward[1]))
                    this.itemNameMap[i].text = UnityClassUtils.LanguageString.GetLang(itemCfg.Name)
                    if itemCfg.Categry == 2 then
                        this.itemCount[i].text = "1"
                    else
                        this.itemCount[i].text = tostring(reward[2])
                    end
                end
            else
                if this.itemGoMap[i].activeSelf then
                    this.itemGoMap[i]:SetActive(false)
                end
            end
        end
    end
end

--function M.InitDescModel()
--    if this.DescModelParent.transform.childCount > 0 then
--        for i = 1, this.DescModelParent.transform.childCount do
--            local tempChildObj = this.DescModelParent.transform:GetChild(i - 1).gameObject
--            if tempChildObj.name == "Point light" or tempChildObj.name == this.cfg.Image then
--                if not tempChildObj.activeSelf then
--                    tempChildObj:SetActive(true)
--                end
--            else
--                if tempChildObj.activeSelf then
--                    tempChildObj:SetActive(false)
--                end
--            end
--        end
--    end
--end

function M.OnRewardItemClick(msg)
    local index = tonumber(msg.target.name)
    if index == 1 and this.isHaveGold then
        return
    end
    if this.isHaveGold then
        index = index - 1
    end

    if this.rewardsList == nil or #this.rewardsList < index then
        return
    end
    local reward = UnityClassUtils.StrSplit(this.rewardsList[index], ",")
    PanelManager.CheckShow(PanelId.TIPS, {tonumber(reward[1]), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height})
end

return PushGiftPanel