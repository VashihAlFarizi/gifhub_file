local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ClanEntryMode = require("ZG3/Clan/ClanEntryMode")
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized

local UnionEstablishPanel =
{
    ENTRY_MODE_DIRECT_ENTRY = UnityClassUtils.LanguageString.GetLang("1002534"),
    ENTRY_MODE_NEED_APPLY = UnityClassUtils.LanguageString.GetLang("1002535"),
    curPageIndex = 0,
}
local M = UnionEstablishPanel
local this = UnionEstablishPanel

function M.Awake(go)
    this.applyClanList = UnityClassUtils.ClanMgr.Instance.ApplyClanList

    this.searchClanInput = UIUtils.FindChildComponent(go, "AlianceSearch/SearchBG", UIInput)
    this.applyClanItemMap = {}
    this.applyClanListSV = UIUtils.FindChildComponent(go, "AlianceSearch/MemberBG/MemberScrollView", UIScrollView)
    this.applyClanListSV.onDragFinished = this.OnApplyClanListSVDragFinished
    this.applyClanListGrid = UIUtils.FindChildComponent(go, "AlianceSearch/MemberBG/MemberScrollView/Grid", UIGrid)
    this.applyClanTemplate = UIUtils.FindChildGo(go, "Template/AlianceSearchTemplate")
    if this.applyClanTemplate.activeSelf then
        this.applyClanTemplate:SetActive(false)
    end

    this.createClanPanel = UIUtils.FindChildGo(go, "CreateGuildBG")
    this.createClanNameInput = UIUtils.FindChildComponent(this.createClanPanel, "BG/BG/UnionInPutBG01", UIInput)
    this.createClanIntroInput = UIUtils.FindChildComponent(this.createClanPanel, "BG/BG/UnionInPutBG02", UIInput)
    this.createClanModePopupList = UIUtils.FindChildComponent(this.createClanPanel, "BG/BG/Multilingual/MultilingualBG", UIPopupList)
    EventDelegate.Add(this.createClanModePopupList.onChange, EventDelegate.Callback(this.OnClanModePopupListChange))
    this.createClanGoldSprite = UIUtils.FindChildComponent(this.createClanPanel, "BG/BG/ZGoldBG/ZGoldMoney", UISprite)
    this.createClanGoldLabel = UIUtils.FindChildComponent(this.createClanPanel, "BG/BG/ZGoldBG/Label", UILabel)
    
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_CLOSE, this.OnCloseClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_SEARCH, this.OnSearchClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_FOUND_OPEN, this.OnOpenFoundPanelClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_APPLY, this.OnApplyClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_FOUND_CLOSE, this.OnFoundPanelCloseClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_ESTABLISH_PANEL_FOUND, this.OnFoundClick)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_REFRESH_APPLY_CLAN_LIST, this.RefreshClanList)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CREATE_JOIN_CLAN_OK, this.OnCloseClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_REFRESH_ONE_APPLY_CLAN, this.RefreshOneClan)
end

function M.OnShow(msg)
    if this.createClanPanel.activeSelf then
        this.createClanPanel:SetActive(false)
    end
    this.searchClanInput.value = ""
    UnityClassUtils.ClanMgr.Instance:OnSearchClick("", 1)
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnDestroy()
    this.applyClanListSV.onDragFinished = this.applyClanListSV.onDragFinished - this.OnApplyClanListSVDragFinished
    
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.RefreshClanList(msg)
    if msg == nil or msg.Body == nil then
        return
    end
    
    this.curPageIndex = msg.Body
    
    if this.applyClanList == nil then
        return
    end

    this.applyClanItemMap = {}
    local childCount = this.applyClanListGrid.transform.childCount

    if this.applyClanList.Count > 0 then
        for i = 0, this.applyClanList.Count - 1 do
            local clanData = this.applyClanList[i]
            local cellGo = nil
            if i + 1 <= childCount then
                cellGo = this.applyClanListGrid.transform:GetChild(i).gameObject
            else
                cellGo = NGUITools.AddChild(this.applyClanListGrid.gameObject, this.applyClanTemplate)
            end

            cellGo.name = tostring(clanData.clanId)
            if not cellGo.activeSelf then
                cellGo:SetActive(true)
            end
            
            this.applyClanItemMap[tonumber(clanData.clanId)] = cellGo
            this.RefreshOneClanItem(cellGo, clanData)
        end
    end

    if childCount > this.applyClanList.Count then
        for i = this.applyClanList.Count, childCount - 1 do
            local cellGo = this.applyClanListGrid.transform:GetChild(i).gameObject
            cellGo.name = "AlianceSearchTemplate"
            if cellGo.activeSelf then
                cellGo:SetActive(false)
            end
        end
    end

    this.applyClanListGrid:Reposition()

    if this.curPageIndex == 0 or this.curPageIndex == 1 then
        this.applyClanListSV:ResetPosition()
    end
end

function M.RefreshOneClan(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    local oneClanItem = this.applyClanItemMap[tonumber(msg.Body)]
    local oneClanData = UnityClassUtils.ClanMgr.Instance:GetApplyClanInfoById(msg.Body)
    if oneClanItem == nil or oneClanData == nil then
        return
    end

    this.RefreshOneClanItem(oneClanItem, oneClanData)
end

function M.RefreshOneClanItem(itemGo, clanData)
    if itemGo == nil or clanData == nil then
        return
    end

    local applyBtnSprite = UIUtils.FindChildComponent(itemGo, "JionButtonBG", UISprite)
    local applyBtnLabel = UIUtils.FindChildComponent(itemGo, "JionButtonBG/Label", UILabel)
    local nameLabel = UIUtils.FindChildComponent(itemGo, "NameLabel", UILabel)
    local memberCountLabel = UIUtils.FindChildComponent(itemGo, "MemberLabel", UILabel)
    local entryModeLabel = UIUtils.FindChildComponent(itemGo, "StateLabel", UILabel)

    if clanData.entryMode == ClanEntryMode.NeedApply then
        if clanData.haveApplied == true then
            applyBtnSprite.spriteName = "Bag_Btn_Grey02"
        else
            applyBtnSprite.spriteName = "Bag_Btn_Blue"
        end
        applyBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1002528")
    else
        applyBtnSprite.spriteName = "Bag_Btn_Blue"
        applyBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1002529")
    end
    nameLabel.text = clanData.clanName
    memberCountLabel.text = tostring(clanData.curMemberCount) .. "/" .. tostring(clanData.totalMemberCount)
    if clanData.entryMode == ClanEntryMode.NeedApply then
        entryModeLabel.text = this.ENTRY_MODE_NEED_APPLY
    else
        entryModeLabel.text = this.ENTRY_MODE_DIRECT_ENTRY
    end
end

function M.InitCreateClanPanel()
    this.createClanNameInput.value = ""
    this.createClanIntroInput.value = ""
    this.createClanModePopupList.items:Clear()
    this.createClanModePopupList.items:Add(this.ENTRY_MODE_DIRECT_ENTRY)
    this.createClanModePopupList.items:Add(this.ENTRY_MODE_NEED_APPLY)
    this.createClanModePopupList.value = this.ENTRY_MODE_DIRECT_ENTRY
    this.clanModePopupListCurValue = this.ENTRY_MODE_DIRECT_ENTRY

    if UnityClassUtils.GameConfig.ClanCreateCostType == 2 then
        local needItem = UnityClassUtils.StrSplit(UnityClassUtils.GameConfig.ClanCreateItem, ",")
        UnityClassUtils.SetSprite(this.createClanGoldSprite, tonumber(needItem[1]))
        this.createClanGoldLabel.text = needItem[2]
    else
        this.createClanGoldSprite.spriteName = "Icon_Money"
        this.createClanGoldLabel.text = tostring(UnityClassUtils.GameConfig.ClanCreateDiamond)
    end
end

function M.OnCloseClick(msg)
    PanelManager.Close(PanelId.UNION_ESTABLISH_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

function M.OnSearchClick(msg)
    UnityClassUtils.ClanMgr.Instance:OnSearchClick(this.searchClanInput.value, 1)
end

function M.OnOpenFoundPanelClick(msg)
    if not this.createClanPanel.activeSelf then
        this.createClanPanel:SetActive(true)
    end
    this.InitCreateClanPanel()
end

function M.OnApplyClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    UnityClassUtils.ClanMgr.Instance:ApplyEntryClanRequest(tonumber(msg.target.name))
end

function M.OnFoundPanelCloseClick(msg)
    if this.createClanPanel.activeSelf then
        this.createClanPanel:SetActive(false)
    end
end

function M.OnFoundClick(msg)
    UnityClassUtils.ClanMgr.Instance:CreateClanRequest(this.createClanNameInput.value, this.createClanIntroInput.value, this.clanModePopupListCurValue)
end

function M.OnClanModePopupListChange()
    this.clanModePopupListCurValue = UIPopupList.current.value
end

function M.OnApplyClanListSVDragFinished()
    if this.curPageIndex == 0 then
        return
    end
    
    local constraint = this.applyClanListSV.panel:CalculateConstrainOffset(this.applyClanListSV.bounds.min, this.applyClanListSV.bounds.min)
    if constraint.y <= 1 then
        UnityClassUtils.ClanMgr.Instance:OnSearchClick("", this.curPageIndex + 1)
    end
end

return UnionEstablishPanel