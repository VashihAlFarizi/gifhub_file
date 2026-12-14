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


local TipsPanel = 
{
    MaxPetFeatureCount = 5,
}
local M = TipsPanel
local this = TipsPanel


function M.Awake(go)
    this.obj = go
    this.RootObj = UIUtils.FindChildGo(go, "TransformZ")
--Title
    this.ItemtipsLabel = UIUtils.FindChildComponent(this.RootObj, "ItemtipsBG/ItemtipsLabel", UILabel)
--Body
--Label
    this.TipsLabel = UIUtils.FindChildComponent(this.RootObj, "TipsLabel", UILabel)
    this.AttriLabel = UIUtils.FindChildComponent(this.RootObj, "AttriLabel", UILabel)
    this.FromLabel = UIUtils.FindChildComponent(this.RootObj, "FromLabel", UILabel)
--BG
    this.TipsExplainBGSprite = UIUtils.FindChildComponent(this.RootObj, "TipsExplainBG", UISprite)
    this.Get_Btn=UIUtils.FindChildComponent(this.RootObj, "Get_Btn", UISprite)
    this.Get_Btn.gameObject:SetActive(false)
--TipsPosOffset
    this.OffsetHeight = 36    --36是Tips上面Title的高度
    this.OffsetWidth = 262/2    --262是统一宽度

    this.BG_EXPAND_HEIGHT = 20 --背景比所有lable高加起来还高20

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TIPS_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ITEM_GET_FROM_SHOP, this.GotoShopOrElse)
end

function M.GotoShopOrElse()
    PanelManager.Close(PanelId.TIPS, nil)
    --if this.ItemData.LinkType~=nil and this.ItemData.LinkType~=0 and this.ItemData.LinkId~=nil and this.ItemData.LinkId~=0 then
    --end
    if this.ItemData.LinkType==1 then
        --普通商品
        if this.ItemData.LinkId~=nil and this.ItemData.LinkId~=0 then
            --PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
            PanelManager.CheckShow(PanelId.SHOP_MAIN, { this.ItemData.LinkType,this.ItemData.LinkId});
        end
    elseif this.ItemData.LinkType==2 then
        --抽奖界面
        local linkid=this.ItemData.LinkId
        if this.ItemData.LinkId~=nil and this.ItemData.LinkId~=0 then

            local onsaleOpenBoxData = UnityClassUtils.ShopItemMgr.Instance.m_OpenBoxInfoMap
            --local shopData = UnityClassUtils.ExchangeConfig.GetConfig(linkid)
            --local group=shopData.Group
            local hotdata = UnityClassUtils.ShopItemMgr.Instance.m_BestItemMap
            local sizeA=hotdata.Count
            local tempClickData=nil
            local tabIndex=0
            for i=0,sizeA-1 do
                if linkid==hotdata[i].id then
                    tempClickData=hotdata[i]
                    tabIndex=0
                    break
                end
            end
            if tempClickData~=nil then
            
            else
                local WeaponData=UnityClassUtils.ShopItemMgr.Instance.m_WeaponItemMap
                for w=0,WeaponData.Count-1 do
                    if linkid==WeaponData[w].id then
                        tempClickData=WeaponData[w]
                        tabIndex=1
                        break;
                    end
                end
                local EquipData=UnityClassUtils.ShopItemMgr.Instance.m_EquipItemMap
                for ei=0,EquipData.Count-1 do
                    if linkid==EquipData[ei].id then
                        tempClickData=EquipData[ei]
                        tabIndex=2
                        break;
                    end
                end
                local MoneyData=UnityClassUtils.ShopItemMgr.Instance.m_MoneyItemMap
                for ei=0,MoneyData.Count-1 do
                    if linkid==MoneyData[ei].id then
                        tempClickData=MoneyData[ei]
                        tabIndex=3
                        break;
                    end
                end
                local BuildingData=UnityClassUtils.ShopItemMgr.Instance.m_BuildingItemMap
                for ei=0,BuildingData.Count-1 do
                    if linkid==BuildingData[ei].id then
                        tempClickData=BuildingData[ei]
                        tabIndex=4
                        break;
                    end
                end
                local MotorData=UnityClassUtils.ShopItemMgr.Instance.m_MotorItemMap
                for ei=0,MotorData.Count-1 do
                    if linkid==MotorData[ei].id then
                        tempClickData=MotorData[ei]
                        tabIndex=5
                        break;
                    end
                end
            end
            if tempClickData~=nil then
                local tempBoxTable = {}
                if onsaleOpenBoxData:ContainsKey(tempClickData.group) then
                    for i = 1, onsaleOpenBoxData:get_Item(tempClickData.group).Count do
                        table.insert(tempBoxTable, i, onsaleOpenBoxData:get_Item(tempClickData.group)[i - 1])
                    end
                end
                if tempClickData.isLottery > 0 then
                    UnityClassUtils.ShopItemMgr.Instance:ClickCell(tempClickData.group)
                    PanelManager.CheckShow(PanelId.SHOP_OPEN_BOX, {tempBoxTable, tempClickData.group, tabIndex})
                else
                    --PanelManager.CheckShow(PanelId.SHOP_MORE, { 0, tempClickData.id })
                end
            end
            --PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
            --PanelManager.CheckShow(PanelId.SHOP_MAIN, {this.ItemData.LinkType,this.ItemData.LinkId});
        end
    end
end

function M.Initialize()

end

--msg.Data/Body == ItemID   10/15 modifyed for BluePrintPanel(修改部分注释掉了)
--msg.Data/Body[1] == PackItem。什么的才不是，明明只是个ID
--msg.Body[2] == cellPosition(和mousePosition不一样的！)
--msg.Body[3] == cellWidth
--msg.Body[4] == cellHeight
--msg.Body[5] == pet feature专用 true为显示当前宠物是否解锁提示
--msg.Body[6] == 无标题 内容的多语言id
function M.OnShow(msg)
    if nil == msg.Body or msg.Body[1]==nil then
        UnityClassUtils.LogUtils.Debug("[TipsPanel]OnShow : Error No ItemID of msg")
        PanelManager.Close(PanelId.TIPS, nil)
        return
    end

    -- tipType  1:宠物特性 2:正常item 3:仅内容有多语言（暂时无标题）
    local tipType = 0
    -- 1-5为宠物特性 其他仍为itemId
    if tonumber(msg.Body[1]) >= 1 and tonumber(msg.Body[1]) <= this.MaxPetFeatureCount then
        this.PetFeatureId = tonumber(msg.Body[1])
        tipType = 1
    else
        this.ItemData = UnityClassUtils.ItemConfig.GetConfig(msg.Body[1])
        if nil == this.ItemData then
            --UnityClassUtils.LogUtils.Debug("[TipsPanel]OnShow : Error No this.ItemData matches given ItemID : "..msg.Body[1])
            if msg.Body[6] == nil or msg.Body[6] == "" then
                PanelManager.Close(PanelId.TIPS, nil)
                return
            else
                this.LanguageId = msg.Body[6]
                tipType = 3
            end
        else
            tipType = 2
        end
    end

    local uiRoot = UnityClassUtils.GameObject.Find("UIRoot")
    if (uiRoot == nil) then
        PanelManager.Close(PanelId.TIPS, nil)
        return
    end

    local tempUIParent = UIUtils.FindChildGo(uiRoot, "Camera/FrontUI/AnchorCenter")
    if nil ~= tempUIParent then
        this.obj.transform:SetParent(tempUIParent.transform)
    end

    if tipType == 1 then
        this.TipsLabel.color = Color.New(134/255, 232/255, 249/255, 1)
        if msg.Body[5] ~= nil and msg.Body[5] == true then
            this.SetPetFeaturePanelDesp(true)
        else
            this.SetPetFeaturePanelDesp()
        end
        this.Get_Btn.gameObject:SetActive(false)
    elseif tipType == 2 then
        this.TipsLabel.color = Color.New(134/255, 232/255, 249/255, 1)
        this.SetPanelDesp()
    elseif tipType == 3 then
        this.TipsLabel.color = UnityClassUtils.ColorWhite
        this.SetLanguageIdDesp()
        this.Get_Btn.gameObject:SetActive(false)
    end

    this.SetPanelPos(msg)
end

function M.Start()

end

function M.Update()

end

function M.OnDestroy()

end

function M.SetLanguageIdDesp()
    if this.LanguageId == nil or this.LanguageId == "" then
        return
    end

    this.ItemtipsLabel.text = ""
    this.TipsLabel.text = UnityClassUtils.LanguageString.GetLang(this.LanguageId)
    local bgHeight = this.BG_EXPAND_HEIGHT + this.TipsLabel.height
    this.AttriLabel.gameObject:SetActive(false)
    this.AttriLabel.text = ""
    this.FromLabel.text = ""
    bgHeight = bgHeight + this.FromLabel.height
    this.TipsExplainBGSprite.height = bgHeight
end

function M.SetPetFeaturePanelDesp(isShowLock)
    if isShowLock ~= nil and isShowLock == true then
        local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(UnityClassUtils.GameDataMgr.Instance.myProfile.mainPetId)
        if enemyCfg == nil then
            return
        end
        local unlockedFeatureList = UnityClassUtils.PetTaskMgr.Instance:GetPetFeaturesByCfgId(enemyCfg.Id, true)
        local featureName = UnityClassUtils.GameConfig.PetTraitName[this.PetFeatureId]
        if unlockedFeatureList:Contains(this.PetFeatureId) then
            this.ItemtipsLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(featureName), "")
        else
            this.ItemtipsLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(featureName), UnityClassUtils.LanguageString.GetLang("1001567"))
        end
    else
        local featureName = UnityClassUtils.GameConfig.PetTraitName[this.PetFeatureId]
        this.ItemtipsLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(featureName), "")
    end
    local featureDes = UnityClassUtils.GameConfig.PetTraitDesc[this.PetFeatureId]
    this.TipsLabel.text = UnityClassUtils.LanguageString.GetLang(tostring(featureDes))
    local bgHeight = this.BG_EXPAND_HEIGHT + this.TipsLabel.height
    this.AttriLabel.gameObject:SetActive(false)
    this.AttriLabel.text = ""
    this.FromLabel.text = ""
    bgHeight = bgHeight + this.FromLabel.height
    this.TipsExplainBGSprite.height = bgHeight
end

function M.SetPanelDesp()
--不知道lua的string是怎么玩的，反正咱就随意的，用了诶
    this.ItemtipsLabel.text = UnityClassUtils.LanguageString.GetLang(this.ItemData.Name)
    local descSentence = UnityClassUtils.LanguageString.GetLang(this.ItemData.Desc)
    this.TipsLabel.text = descSentence
    local bgHeight = this.BG_EXPAND_HEIGHT + this.TipsLabel.height
    this.AttriLabel.gameObject:SetActive(false)
    if this.ItemData.Categry == 2 then
        local attriStr = UnityClassUtils.GetEquipAttributeString(this.ItemData.Id)

        if nil == attriStr or (string.len(attriStr) > 0) then

            this.AttriLabel.gameObject:SetActive(true)

            attriStr = string.gsub(attriStr, "\n", "", 1)   --去掉第一个换行
            this.AttriLabel.text = attriStr

            local atrPos = this.AttriLabel.transform.localPosition
            --向下
            atrPos.y = this.TipsLabel.transform.localPosition.y - this.TipsLabel.height
            this.AttriLabel.transform.localPosition = atrPos

            bgHeight = bgHeight + this.AttriLabel.height
        end
    else
        this.AttriLabel.text = ""
    end
    local fromSentence = ""
    if this.ItemData.ItemFrom ~= "0" then
        fromSentence = UnityClassUtils.LanguageString.GetLang(this.ItemData.ItemFrom)
        local atrPos = this.FromLabel.transform.localPosition
        atrPos.y = this.TipsLabel.transform.localPosition.y - this.TipsLabel.height - this.AttriLabel.height
        this.FromLabel.transform.localPosition = atrPos
    end
    this.FromLabel.text = fromSentence
    --还要判断其他界面是不是显示
    local retHome=ZG3.Manager.PanelManager.Instance.IsPanelOpened(PanelId.SHOP_MAIN)
    local retopenBox=ZG3.Manager.PanelManager.Instance.IsPanelOpened(PanelId.SHOP_OPEN_BOX)
    if this.ItemData.LinkType~=nil and this.ItemData.LinkType~=0 and this.ItemData.LinkId~=nil and this.ItemData.LinkId~=0 and retHome==false and retopenBox==false then
        this.Get_Btn.gameObject:SetActive(true)
        local atrPosBtn = this.Get_Btn.transform.localPosition
        local btnH=this.TipsLabel.transform.localPosition.y - this.TipsLabel.height
        if this.ItemData.Categry == 2 then
            local attriStr = UnityClassUtils.GetEquipAttributeString(this.ItemData.Id)
            if nil == attriStr or (string.len(attriStr) > 0) then
                btnH=btnH-this.AttriLabel.height
            end
        end
        --if this.ItemData.ItemFrom ~= "0" then
            btnH=btnH-this.FromLabel.height
        --end
        atrPosBtn.y= btnH-7
        this.Get_Btn.transform.localPosition=atrPosBtn
        bgHeight=bgHeight+this.Get_Btn.height
    else
        this.Get_Btn.gameObject:SetActive(false)
    end
    bgHeight = bgHeight + this.FromLabel.height
    this.TipsExplainBGSprite.height = bgHeight
end

function M.SetPanelPos(msg)
    --这里开始处理位置问题(是得等tipsPanel大小确定以后再处理)


    --1 左下角 2 左上角 3 右下角 4 右上角   最大面积应该是2啊，是2，不是1
    local tempTipsAnchor = 1
    local tempDispPosition = Vector3.New(0, 0, 0)

    if nil == msg.Body[2] or nil == msg.Body[3] or nil == msg.Body[4] then
        UnityClassUtils.LogUtils.Debug("[TipsPanel]OnShow : Error No Position of msg")
        this.obj.transform.localPosition = tempDispPosition
        return
    end

    -- UnityClassUtils.LogUtils.Debug("msg.Body[2].x:"..msg.Body[2].x)
    -- UnityClassUtils.LogUtils.Debug("msg.Body[2].y:"..msg.Body[2].y)  --parent pos?
    -- UnityClassUtils.LogUtils.Debug("msg.Body[3]:"..msg.Body[3])  --宽
    -- UnityClassUtils.LogUtils.Debug("msg.Body[4]:"..msg.Body[4])  --高

    local targetPositionX = msg.Body[2].x / UIItemOperationUtils.UIRootScale - UIItemOperationUtils.UIRootOffX
    local targetPositionY = msg.Body[2].y / UIItemOperationUtils.UIRootScale - UIItemOperationUtils.UIRootOffY

    if UnityClassUtils.Input.mousePosition.x <= 
        UIItemOperationUtils.UIRootWidth / 2 + this.OffsetWidth + 20 then
        if UnityClassUtils.Input.mousePosition.y <= 
            UIItemOperationUtils.UIRootHeight / 2 - this.TipsExplainBGSprite.height then-- + this.OffsetHeight then
            tempTipsAnchor = 1
        else
            tempTipsAnchor = 2
        end
    else
        if UnityClassUtils.Input.mousePosition.y <= 
            UIItemOperationUtils.UIRootHeight / 2 - this.TipsExplainBGSprite.height then-- + this.OffsetHeight then
            tempTipsAnchor = 3
        else
            tempTipsAnchor = 4
        end
    end
--[[
    UnityClassUtils.LogUtils.Debug(tempTipsAnchor)

    UnityClassUtils.LogUtils.Debug(targetPositionX)
    UnityClassUtils.LogUtils.Debug(targetPositionY)
    UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.x)
    UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.y)

    UnityClassUtils.LogUtils.Debug(UIItemOperationUtils.UIRootWidth  / 2)
    UnityClassUtils.LogUtils.Debug(UIItemOperationUtils.UIRootHeight  / 2)

    UnityClassUtils.LogUtils.Debug(this.OffsetWidth + 20)
    UnityClassUtils.LogUtils.Debug(this.TipsExplainBGSprite.height)
    UnityClassUtils.LogUtils.Debug(this.OffsetHeight)

    UnityClassUtils.LogUtils.Debug(tempTipsAnchor)
    UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.y <= UIItemOperationUtils.UIRootHeight / 2 - this.TipsExplainBGSprite.height)
    UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.y)
    UnityClassUtils.LogUtils.Debug(UIItemOperationUtils.UIRootHeight / 2 - this.TipsExplainBGSprite.height)
]]

--y应该反向挪格子的高
    if tempTipsAnchor == 1 then
        tempDispPosition.x = targetPositionX + msg.Body[3] / 2 + this.OffsetWidth
        tempDispPosition.y = targetPositionY - msg.Body[4] / 2 + (this.OffsetHeight + this.TipsExplainBGSprite.height) / 2
    elseif tempTipsAnchor == 2 then
        tempDispPosition.x = targetPositionX + msg.Body[3] / 2 + this.OffsetWidth
        tempDispPosition.y = targetPositionY + msg.Body[4] / 2 - (this.OffsetHeight + this.TipsExplainBGSprite.height) / 2
    elseif tempTipsAnchor == 3 then
        tempDispPosition.x = targetPositionX - msg.Body[3] / 2 - this.OffsetWidth
        tempDispPosition.y = targetPositionY - msg.Body[4] / 2 + (this.OffsetHeight + this.TipsExplainBGSprite.height) / 2
    elseif tempTipsAnchor == 4 then
        tempDispPosition.x = targetPositionX - msg.Body[3] / 2 - this.OffsetWidth
        tempDispPosition.y = targetPositionY + msg.Body[4] / 2 - (this.OffsetHeight + this.TipsExplainBGSprite.height) / 2
    end

    --爆屏验证,主要是y
    if (tempDispPosition.y - this.TipsExplainBGSprite.height - this.OffsetHeight/2 <= - UIItemOperationUtils.UIRootHeight / 2) then --下边爆了
        tempDispPosition.y = this.TipsExplainBGSprite.height + this.OffsetHeight/2 - UIItemOperationUtils.UIRootHeight / 2
    elseif (tempDispPosition.y + this.OffsetHeight/2 > UIItemOperationUtils.UIRootHeight / 2) then
        tempDispPosition.y = UIItemOperationUtils.UIRootHeight / 2 - this.OffsetHeight/2
    end

    -- tempDispPosition.y = targetPositionY

--[[
    --UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.x)
    UnityClassUtils.LogUtils.Debug(UnityClassUtils.Input.mousePosition.y)

    UnityClassUtils.LogUtils.Debug(tempTipsAnchor)

    --UnityClassUtils.LogUtils.Debug(targetPositionX)
    UnityClassUtils.LogUtils.Debug(targetPositionY)
    --UnityClassUtils.LogUtils.Debug(msg.Body[3])
    UnityClassUtils.LogUtils.Debug(msg.Body[4])
    --UnityClassUtils.LogUtils.Debug(this.OffsetWidth)
    UnityClassUtils.LogUtils.Debug(this.OffsetHeight)

    --UnityClassUtils.LogUtils.Debug(tempDispPosition.x)
    UnityClassUtils.LogUtils.Debug(tempDispPosition.y)
--]]
    tempDispPosition = tempDispPosition * 0.6973155
    this.obj.transform.localPosition = tempDispPosition
end

function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.TIPS, nil)
end

return TipsPanel