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

local GuiUtils = ZG3.Utils.GuiUtils


local UIShopMorePanel = {
}

local M = UIShopMorePanel
local this = UIShopMorePanel

function M.Awake(go)
    this.obj = go

    this.RootObj = UIUtils.FindChildGo(go, "WeaponBG")
    this.CellTemplete = UIUtils.FindChildGo(this.RootObj, "Template/PropBG")

    this.TitleLabel = UIUtils.FindChildComponent(this.RootObj, "TopBG/TopLabel", UILabel)

    this.CellParent = UIUtils.FindChildComponent(this.RootObj, "Player/Table", UIGrid)

    this.CellTable = {}
    this.CellIconTable = {}
    this.CellAboveIconTable = {}
    this.CellRareTable = {}
    this.CellNumLabelTable = {}
end

function M.UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_MORE_CLOSE, this.CloseMore)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_SHOP_MORE_TIPS, this.ShowTips)
end

function M.Initialize()
    if this.CellTemplete ~= nil and this.CellTemplete.activeSelf then
        this.CellTemplete:SetActive(false)
    end
end

--msg.Body == exchangeID
function M.OnShow(msg)
    if nil == msg.Body then
        -- print("msg.Body is nil")
        return
    end

    local panelType = msg.Body[1]   --0是之前商店过来的 1是宠物挂机过来的
    if panelType == 0 then
        this.currentExchangeID = msg.Body[2]
        this.currentCellData = UnityClassUtils.ExchangeConfig.GetConfig(this.currentExchangeID)
        if nil == this.currentCellData then
            return
        end
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.currentCellData.Name)
        this.currentDispData = nil
        this.currentRareData = nil
        if this.currentCellData.IsLottery > 0 then
            this.currentDispData = UnityClassUtils.StrSplit(this.currentCellData.ItemPreview, ";")
            this.currentRareData = UnityClassUtils.StrSplit(this.currentCellData.Rare, ";")
        else
            this.currentDispData = UnityClassUtils.StrSplit(this.currentCellData.Item, ";")
        end
        this.InitCell()
    elseif panelType == 1 then
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(msg.Body[2])
        this.currentDispData = nil
        this.currentRareData = nil
        this.currentDispData = UnityClassUtils.StrSplit(msg.Body[3], ";")
        this.InitCell()
    end

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_MORE_CLOSE, this.CloseMore)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_MORE_TIPS, this.ShowTips)
end

function M.Start()
end

function M.Update()
end

function M.OnClose()
    this.UnReigsterEvents()
end

function M.OnDestroy()
end

function M.InitCell()
    if nil == this.currentDispData then
        return
    end
    this.CreateCell()

    if nil == this.CellTable or #this.CellTable <= 0 then
        return
    end

    for i = 1, #this.CellTable do
        local nilData = false
        if i > #this.currentDispData then
            nilData = true
        else
            local tempCellDatas = UnityClassUtils.StrSplit(this.currentDispData[i], ",")
            if nil == tempCellDatas or #tempCellDatas ~= 2 then
                nilData = true
                break
            end

            local tempCellItemData = UnityClassUtils.ItemConfig.GetConfig(tempCellDatas[1])
            if nil == tempCellItemData then
                nilData = true
                break
            end
            UnityClassUtils.SetSprite(this.CellIconTable[i], tempCellItemData.Id)
            if tempCellItemData.Categry == 6 then
                UnityClassUtils.SetSprite(this.CellAboveIconTable[i], tempCellItemData.RelatedId)
            else
                this.CellAboveIconTable[i].spriteName = ""
            end
            if tempCellItemData.Categry == 2 then
                this.CellNumLabelTable[i].text = "1"
            else
                this.CellNumLabelTable[i].text = tempCellDatas[2]
            end

            if nil == this.currentRareData or i > #this.currentRareData then
                this.CellRareTable[i].spriteName = ""
            else
                this.CellRareTable[i].spriteName = this.GetLevelBG(this.currentRareData[i])
            end
        end
        if nilData then
            this.CellIconTable[i].spriteName = ""
            this.CellAboveIconTable[i].spriteName = ""
            this.CellRareTable[i].spriteName = ""
            this.CellNumLabelTable[i].text = ""
        end
    end
end

function M.CreateCell()
    if nil == this.currentDispData then
        return
    end
    local tempTargetCellCount = #this.currentDispData
    for i = 1, tempTargetCellCount do
        local obj = NGUITools.AddChild(this.CellParent.gameObject, this.CellTemplete)
        obj.name = string.format("Cell_%d", i)
        obj.transform.localScale = Vector3.one
        obj.transform.localPosition = Vector3.zero
        obj.transform.localRotation = Quaternion.identity
        obj:SetActive(true)

        table.insert(this.CellTable, i, obj)
        table.insert(this.CellIconTable, i, UIUtils.FindChildComponent(obj, "Prop", UISprite))
        table.insert(this.CellAboveIconTable, i, UIUtils.FindChildComponent(obj, "Prop/AboveIcon", UISprite))
        table.insert(this.CellRareTable, i, UIUtils.FindChildComponent(obj, "Quality", UISprite))
        table.insert(this.CellNumLabelTable, i, UIUtils.FindChildComponent(obj, "NumLabel", UILabel))
    end
end

function M.CloseMore()
    PanelManager.Close(PanelId.SHOP_MORE)
end

function M.ShowTips(msg)
    local tempClickSprite = msg.target:GetComponent(typeof(UISprite))
    local tempClickNum = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
    local tempClickData = this.currentDispData[tempClickNum]
    local tempClickID = UnityClassUtils.StrSplit(tempClickData, ",")[1]
    PanelManager.CheckShow(PanelId.TIPS, {tonumber(tempClickID), 
        tempClickSprite.transform.position, tempClickSprite.width, tempClickSprite.height})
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

return UIShopMorePanel