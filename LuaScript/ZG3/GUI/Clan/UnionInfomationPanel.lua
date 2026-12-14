local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ClanEntryMode = require("ZG3/Clan/ClanEntryMode")
local ClanJob = require("ZG3/Clan/ClanJob")
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local GuideController = ZG3.Controller.GuideController.Instance

local UnionInfomationPanel =
{
    curSubPanelIndex = 0,   --0:clanInfoPanel   1:applyClanInfoPanel
    isInOutMemberPanel = false, --true:isInOutMemberPanel
    ENTRY_MODE_DIRECT_ENTRY = UnityClassUtils.LanguageString.GetLang("1002534"),
    ENTRY_MODE_NEED_APPLY = UnityClassUtils.LanguageString.GetLang("1002535"),
    tempSaveOutMemberUid = 0,
}
local M = UnionInfomationPanel
local this = UnionInfomationPanel

function M.Awake(go)
    this.myClanInfo = UnityClassUtils.ClanMgr.Instance.MyClanInfo
    
    --clanInfoPanel
    this.clanInfoPanel = UIUtils.FindChildGo(go, "ClanInfo")
    this.clanNameLabel = UIUtils.FindChildComponent(this.clanInfoPanel, "TribeBG/UnionNameTittle/UnionNameLabel", UILabel)
    this.clanLevelLabel = UIUtils.FindChildComponent(this.clanInfoPanel, "TribeBG/UnionLevelBG/UnionLevelLabel01", UILabel)
    this.clanIntroLabel = UIUtils.FindChildComponent(this.clanInfoPanel, "TribeBG/DeclarationBG/DeclarationLabel", UILabel)
    this.clanMemberNumLable = UIUtils.FindChildComponent(this.clanInfoPanel, "MemberBG/MemberTittle/MemberNumberLabel", UILabel)
    this.clanModifyBtnGo = UIUtils.FindChildGo(this.clanInfoPanel, "TribeBG/DeclarationBG/EditButton")
    this.clanRequestBtnGo = UIUtils.FindChildGo(this.clanInfoPanel, "TribeBG/RequestBotton")
    this.clanRequestNumGo = UIUtils.FindChildGo(this.clanInfoPanel, "TribeBG/RequestBotton/ChatNumberIcon")
    this.clanRequestNumLabel = UIUtils.FindChildComponent(this.clanInfoPanel, "TribeBG/RequestBotton/ChatNumberIcon/NumLabel", UILabel)
    this.clanRewardGo = UIUtils.FindChildGo(this.clanInfoPanel, "TribeBG/RewardLabel")
    this.clanRewardGetBtnSprite = UIUtils.FindChildComponent(this.clanRewardGo, "RewardBG/GetBG", UISprite)
    this.clanRewardGetBtnLabel = UIUtils.FindChildComponent(this.clanRewardGo, "RewardBG/GetBG/GetLabel", UILabel)
    this.clanRewardCountDownLabel = UIUtils.FindChildComponent(this.clanRewardGo, "RewardBG/CountDownLabel", UILabel)
    this.clanRewardCountDownLabel.text = ""
    this.clanRewardSV = UIUtils.FindChildComponent(this.clanRewardGo, "RewardBG/RewardScrollView", UIScrollView)
    this.clanRewardGrid = UIUtils.FindChildComponent(this.clanRewardGo, "RewardBG/RewardScrollView/Grid", UIGrid)
    this.clanRewardTemplate = UIUtils.FindChildGo(go, "Template/UnionRewardTemplate")
    if this.clanRewardTemplate.activeSelf then
        this.clanRewardTemplate:SetActive(false)
    end
    this.clanMemberItemMap = {}
    this.clanMemberSV = UIUtils.FindChildComponent(this.clanInfoPanel, "MemberBG/MemberScrollView", UIScrollView)
    this.clanMemberGrid = UIUtils.FindChildComponent(this.clanInfoPanel, "MemberBG/MemberScrollView/Grid", UIGrid)
    this.clanMemberTemplate = UIUtils.FindChildGo(go, "Template/AlianceMemberTemplate")
    if this.clanMemberTemplate.activeSelf then
        this.clanMemberTemplate:SetActive(false)
    end
    this.clanOutBtnGo = UIUtils.FindChildGo(this.clanInfoPanel, "OutUnionBG")
    this.clanDissolveBtnGo = UIUtils.FindChildGo(this.clanInfoPanel, "DissolveBG")
    this.clanLeaveBtnGo = UIUtils.FindChildGo(this.clanInfoPanel, "LeaveBG")

    --applyClanInfoPanel
    this.applyClanInfoPanel = UIUtils.FindChildGo(go, "ApplyClanInfo")
    this.applyNameLabel = UIUtils.FindChildComponent(this.applyClanInfoPanel, "TribeBG/UnionNameTittle/UnionNameLabel", UILabel)
    this.applyLevelLabel = UIUtils.FindChildComponent(this.applyClanInfoPanel, "TribeBG/UnionLevelBG/UnionLevelLabel01", UILabel)
    this.applyIntroLabel = UIUtils.FindChildComponent(this.applyClanInfoPanel, "TribeBG/DeclarationBG/DeclarationLabel", UILabel)
    this.applyMemberNumLable = UIUtils.FindChildComponent(this.applyClanInfoPanel, "MemberBG/MemberTittle/MemberNumberLabel", UILabel)
    this.applyMemberItemMap = {}
    this.applyMemberSV = UIUtils.FindChildComponent(this.applyClanInfoPanel, "MemberBG/MemberScrollView", UIScrollView)
    this.applyMemberGrid = UIUtils.FindChildComponent(this.applyClanInfoPanel, "MemberBG/MemberScrollView/Grid", UIGrid)
    this.applyMemberTemplate = UIUtils.FindChildGo(go, "Template/AlianceApplyTemplate")
    if this.applyMemberTemplate.activeSelf then
        this.applyMemberTemplate:SetActive(false)
    end

    --modifyClanInfoPanel
    this.modifyClanInfoPanel = UIUtils.FindChildGo(go, "ModifyClanInfo")
    this.modifyClanNameLabel = UIUtils.FindChildComponent(this.modifyClanInfoPanel, "BG/BG/UnionInPutBG01/Label", UILabel)
    this.modifyClanIntroInput = UIUtils.FindChildComponent(this.modifyClanInfoPanel, "BG/BG/UnionInPutBG02", UIInput)
    this.modifyClanModePopupList = UIUtils.FindChildComponent(this.modifyClanInfoPanel, "BG/BG/Multilingual/MultilingualBG", UIPopupList)
    EventDelegate.Add(this.modifyClanModePopupList.onChange, EventDelegate.Callback(this.OnClanModePopupListChange))
    
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_CLOSE, this.OnCloseClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_MODIFY_OPEN, this.OnOpenModifyPanel)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_CHAT, this.OnChatClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_SHOW_REQUEST, this.OnOpenRequestPanel)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_GET_REWARD, this.OnGetRewardClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_SHOP, this.OnShopClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_OUT_MEMBER, this.OnOutMemberBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_DISSOLVE, this.OnDissolveClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_LEAVE, this.OnLeaveBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_ALLOW_ONE, this.OnAllowOneClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_ALLOW_ALL, this.OnAllowAllClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_REFUSE_ONE, this.OnRefuseOneClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_REFUSE_ALL, this.OnRefuseAllClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_SHOW_MEMBER_INFO, this.OnShowMemberInfo)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_MODIFY_CLOSE, this.OnCloseModifyPanel)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_MODIFY, this.OnModifyBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_UNION_INFOMATION_PANEL_OUT_ONE_MEMBER, this.OnOutOneMember)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLAN_REWARD_ITEM_CLICK, this.OnClanRewardItemClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLAN_BOSS_DROP_SHOW_CLICK, this.OnClanBossDropShowClick)
    
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_ADD_ONE_MEMBER, this.AddOneClanMember)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_REMOVE_ONE_MEMBER, this.RemoveOneClanMember)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_INFORMATION_UPDATE, this.UpdateMyClanInformation)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_ADD_ONE_APPLY_MEMBER, this.AddOneApplyMember)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_REMOVE_ONE_APPLY_MEMBER, this.RemoveOneApplyMember)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CLEAR_MY_CLAN_INFO, this.ClearMyClanInfo)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_MY_CLAN_CLEAR_ALL_APPLY_MEMBER, this.ClearAllApplyMember)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_LEAVE_CLAN_TIP, this.LeaveClanTipResp)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DISSOLVE_CLAN_TIP, this.DissolveClanTipResp)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_OUT_CLAN_MEMBER_TIP, this.OutClanMemberTipResp)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_GET_CLAN_REWARD_STATE, this.RefreshClanRewardGetState)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CLAN_REWARD_NEXT_GET_COUNT_DOWN, this.RefreshClanRewardCountDown)
end

function M.OnShow(msg)
    this.ChangeCurSubPanel(false)

    if this.modifyClanInfoPanel.activeSelf then
        this.modifyClanInfoPanel:SetActive(false)
    end

    this.InitClanInfoPanel()

    if msg ~= nil and msg.Body ~= nil and msg.Body == true then
        this.InitClanRewardList(true)
        this.RefreshClanRewardGetState()
    else
        this.InitClanRewardList(false)
    end
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.ChangeCurSubPanel(toApplyPanel)
    if this.clanInfoPanel.activeSelf == toApplyPanel then
        this.clanInfoPanel:SetActive(not toApplyPanel)
    end
    if this.applyClanInfoPanel.activeSelf ~= toApplyPanel then
        this.applyClanInfoPanel:SetActive(toApplyPanel)
    end
    this.curSubPanelIndex = toApplyPanel and 1 or 0
end

function M.InitClanInfoPanel()
    if this.myClanInfo == nil then
        return
    end

    local isMyselfPresident = UnityClassUtils.ClanMgr.Instance:IsMyselfPresident()

    this.clanNameLabel.text = this.myClanInfo.clanName
    this.clanLevelLabel.text = "1"
    this.clanIntroLabel.text = this.myClanInfo.clanIntroduce
    this.clanMemberNumLable.text = tostring(this.myClanInfo.curMemberCount) .. "/" .. tostring(this.myClanInfo.totalMemberCount)
    
    if this.clanModifyBtnGo.activeSelf == not isMyselfPresident then
        this.clanModifyBtnGo:SetActive(isMyselfPresident)
    end
    if this.clanRequestBtnGo.activeSelf == not isMyselfPresident then
        this.clanRequestBtnGo:SetActive(isMyselfPresident)
    end
    if isMyselfPresident then
        if this.myClanInfo.ApplyMembersList.Count > 0 then
            if this.clanRequestNumGo.activeSelf == false then
                this.clanRequestNumGo:SetActive(true)
            end
            this.clanRequestNumLabel.text = this.myClanInfo.ApplyMembersList.Count
        else
            if this.clanRequestNumGo.activeSelf == true then
                this.clanRequestNumGo:SetActive(false)
            end
        end
    end
    if this.clanOutBtnGo.activeSelf == not isMyselfPresident then
        this.clanOutBtnGo:SetActive(isMyselfPresident)
    end
    if this.clanDissolveBtnGo.activeSelf == not isMyselfPresident then
        this.clanDissolveBtnGo:SetActive(isMyselfPresident)
    end
    if this.clanLeaveBtnGo.activeSelf == isMyselfPresident then
        this.clanLeaveBtnGo:SetActive(not isMyselfPresident)
    end

    this.RefreshClanMemberList(false)
end

function M.RefreshClanMemberList(isOutMember)
    if this.myClanInfo == nil or this.myClanInfo.ClanMembersList == nil then
        return
    end

    this.clanMemberItemMap = {}
    local childCount = this.clanMemberGrid.transform.childCount

    if this.myClanInfo.ClanMembersList.Count > 0 then
        for i = 0, this.myClanInfo.ClanMembersList.Count - 1 do
            local clanMemberData = this.myClanInfo.ClanMembersList[i]
            local cellGo = nil
            if i + 1 <= childCount then
                cellGo = this.clanMemberGrid.transform:GetChild(i).gameObject
            else
                cellGo = NGUITools.AddChild(this.clanMemberGrid.gameObject, this.clanMemberTemplate)
            end
            cellGo.name = tostring(clanMemberData.uid)

            if not cellGo.activeSelf then
                cellGo:SetActive(true)
            end
            
            this.clanMemberItemMap[tostring(clanMemberData.uid)] = cellGo
            this.RefreshOneClanMemberItem(cellGo, clanMemberData, isOutMember)
        end
    end

    if childCount > this.myClanInfo.ClanMembersList.Count then
        for i = this.myClanInfo.ClanMembersList.Count, childCount - 1 do
            local cellGo = this.clanMemberGrid.transform:GetChild(i).gameObject
            cellGo.name = "AlianceMemberTemplate"
            if cellGo.activeSelf then
                cellGo:SetActive(false)
            end
        end
    end

    this.clanMemberGrid:Reposition()
    this.clanMemberSV:ResetPosition()
end

function M.AddOneClanMember(msg)
    this.UpdateMyClanMemberCount()
    
    if this.curSubPanelIndex ~= 0 then
        return
    end
    
    if msg == nil or msg.Body == nil then
        return
    end
    
    if this.myClanInfo == nil or this.myClanInfo:GetClanMemberByUid(msg.Body) == nil then
        return
    end

    local clanMemberData = this.myClanInfo:GetClanMemberByUid(msg.Body)
    local childCount = this.clanMemberGrid.transform.childCount
    local cellGo = nil
    for i = 0, childCount - 1 do
        if not this.clanMemberGrid.transform:GetChild(i).gameObject.activeSelf then
            cellGo = this.clanMemberGrid.transform:GetChild(i).gameObject
            break
        end
    end
    if cellGo == nil then
        cellGo = NGUITools.AddChild(this.clanMemberGrid.gameObject, this.clanMemberTemplate)
    end
    cellGo.name = tostring(msg.Body)

    if not cellGo.activeSelf then
        cellGo:SetActive(true)
    end
    
    this.clanMemberItemMap[tostring(msg.Body)] = cellGo
    this.RefreshOneClanMemberItem(cellGo, clanMemberData, this.isInOutMemberPanel)

    this.clanMemberGrid:Reposition()
end

function M.RemoveOneClanMember(msg)
    this.UpdateMyClanMemberCount()
    
    if this.curSubPanelIndex ~= 0 then
        return
    end
    
    if msg == nil or msg.Body == nil then
        return
    end

    local cellGo = this.clanMemberItemMap[tostring(msg.Body)]
    if cellGo == nil then
        return
    end

    cellGo.name = "AlianceMemberTemplate"
    if cellGo.activeSelf then
        cellGo:SetActive(false)
    end
    this.clanMemberItemMap[tostring(msg.Body)] = nil

    this.clanMemberGrid:Reposition()
end

function M.RefreshOneClanMemberItem(itemGo, clanMemberData, isOutMember)
    if itemGo == nil or clanMemberData == nil then
        return
    end

    local iconSprite = UIUtils.FindChildComponent(itemGo, "HeadPortraitBG/HeadPortrait", UISprite)
    local nameLabel = UIUtils.FindChildComponent(itemGo, "NameLabel", UILabel)
    local levelLabel = UIUtils.FindChildComponent(itemGo, "LevelLabel", UILabel)
    local presidentLabel = UIUtils.FindChildComponent(itemGo, "PresidentLabel", UILabel)
    local lookBtnGo = UIUtils.FindChildGo(itemGo, "LookBG")
    local outBtnGo = UIUtils.FindChildGo(itemGo, "OutBG")

--    iconSprite.spriteName = clanMemberData.icon
    nameLabel.text = clanMemberData.name
    levelLabel.text = tostring(clanMemberData.level)
    if clanMemberData.clanJob == ClanJob.President then
        presidentLabel.text = UnityClassUtils.LanguageString.GetLang("1002538")
    else
        presidentLabel.text = UnityClassUtils.LanguageString.GetLang("1002537")
    end
    if lookBtnGo.activeSelf == isOutMember then
        lookBtnGo:SetActive(not isOutMember)
    end
    if clanMemberData.clanJob == ClanJob.President or not isOutMember then
        if outBtnGo.activeSelf then
            outBtnGo:SetActive(false)
        end
    else
        if not outBtnGo.activeSelf then
            outBtnGo:SetActive(true)
        end
    end
end

function M.InitApplyClanInfoPanel()
    if this.myClanInfo == nil then
        return
    end

    this.applyNameLabel.text = this.myClanInfo.clanName
    this.applyLevelLabel.text = "1"
    this.applyIntroLabel.text = this.myClanInfo.clanIntroduce
    this.applyMemberNumLable.text = tostring(this.myClanInfo.ApplyMembersList.Count)

    this.RefreshApplyMemberList()
end

function M.RefreshApplyMemberList()
    if this.myClanInfo == nil or this.myClanInfo.ApplyMembersList == nil then
        return
    end

    this.applyMemberItemMap = {}
    local childCount = this.applyMemberGrid.transform.childCount

    if this.myClanInfo.ApplyMembersList.Count > 0 then
        for i = 0, this.myClanInfo.ApplyMembersList.Count - 1 do
            local applyMemberData = this.myClanInfo.ApplyMembersList[i]
            local cellGo = nil
            if i + 1 <= childCount then
                cellGo = this.applyMemberGrid.transform:GetChild(i).gameObject
            else
                cellGo = NGUITools.AddChild(this.applyMemberGrid.gameObject, this.applyMemberTemplate)
            end
            cellGo.name = tostring(applyMemberData.applyId)

            if not cellGo.activeSelf then
                cellGo:SetActive(true)
            end
            
            this.applyMemberItemMap[tostring(applyMemberData.applyId)] = cellGo
            this.RefreshOneApplyMemberItem(cellGo, applyMemberData)
        end
    end

    if childCount > this.myClanInfo.ApplyMembersList.Count then
        for i = this.myClanInfo.ApplyMembersList.Count, childCount - 1 do
            local cellGo = this.applyMemberGrid.transform:GetChild(i).gameObject
            cellGo.name = "AlianceApplyTemplate"
            if cellGo.activeSelf then
                cellGo:SetActive(false)
            end
        end
    end

    this.applyMemberGrid:Reposition()
    this.applyMemberSV:ResetPosition()
end

function M.AddOneApplyMember(msg)
    this.UpdateMyClanApplyMemberCount()
    
    if this.curSubPanelIndex ~= 1 then
        return
    end

    if msg == nil or msg.Body == nil then
        return
    end
    
    if this.myClanInfo == nil or this.myClanInfo:GetApplyMemberByApplyId(msg.Body) == nil then
        return
    end

    local applyMemberData = this.myClanInfo:GetApplyMemberByApplyId(msg.Body)
    local childCount = this.applyMemberGrid.transform.childCount
    local cellGo = nil
    for i = 0, childCount - 1 do
        if not this.applyMemberGrid.transform:GetChild(i).gameObject.activeSelf then
            cellGo = this.applyMemberGrid.transform:GetChild(i).gameObject
            break
        end
    end
    if cellGo == nil then
        cellGo = NGUITools.AddChild(this.applyMemberGrid.gameObject, this.applyMemberTemplate)
    end
    cellGo.name = tostring(msg.Body)

    if not cellGo.activeSelf then
        cellGo:SetActive(true)
    end
    
    this.applyMemberItemMap[tostring(msg.Body)] = cellGo
    this.RefreshOneApplyMemberItem(cellGo, applyMemberData)

    this.applyMemberGrid:Reposition()
end

function M.RemoveOneApplyMember(msg)
    this.UpdateMyClanApplyMemberCount()
    
    if this.curSubPanelIndex ~= 1 then
        return
    end

    if msg == nil or msg.Body == nil then
        return
    end

    local cellGo = this.applyMemberItemMap[tostring(msg.Body)]
    if cellGo == nil then
        return
    end

    cellGo.name = "AlianceApplyTemplate"
    if cellGo.activeSelf then
        cellGo:SetActive(false)
    end
    this.applyMemberItemMap[tostring(msg.Body)] = nil

    this.applyMemberGrid:Reposition()
end

function M.ClearAllApplyMember()
    this.UpdateMyClanApplyMemberCount()
    
    if this.curSubPanelIndex ~= 1 then
        return
    end
    
    this.applyMemberItemMap = {}
    local childCount = this.applyMemberGrid.transform.childCount
    for i = 0, childCount - 1 do
        local cellGo = this.applyMemberGrid.transform:GetChild(i).gameObject
        if cellGo.activeSelf then
            cellGo:SetActive(false)
            cellGo.name = "AlianceApplyTemplate"
        end
    end
end

function M.RefreshOneApplyMemberItem(itemGo, applyMemberData)
     if itemGo == nil or applyMemberData == nil then
        return
    end

    local iconSprite = UIUtils.FindChildComponent(itemGo, "HeadPortraitBG/HeadPortrait", UISprite)
    local nameLabel = UIUtils.FindChildComponent(itemGo, "NameLabel", UILabel)
    local levelLabel = UIUtils.FindChildComponent(itemGo, "LevelLabel", UILabel)

--    iconSprite.spriteName = applyMemberData.icon
    nameLabel.text = applyMemberData.name
    levelLabel.text = tostring(applyMemberData.level)
end

function M.InitClanRewardList(isShow)
    if isShow == false then
        if this.clanRewardGo.activeSelf == true then
            this.clanRewardGo:SetActive(false)
        end
        return
    end

    if this.clanRewardGo.activeSelf == false then
        this.clanRewardGo:SetActive(true)
    end
    
    if UnityClassUtils.GameConfig.ClanDayGift == nil or UnityClassUtils.GameConfig.ClanDayGift == "" then
        return
    end

    local rewardItemData = UnityClassUtils.StrSplit(UnityClassUtils.GameConfig.ClanDayGift, ";")
    for i = 1, #rewardItemData do
        local cellGo = NGUITools.AddChild(this.clanRewardGrid.gameObject, this.clanRewardTemplate)
        if not cellGo.activeSelf then
            cellGo:SetActive(true)
        end
        local rewardIcon = UIUtils.FindChildComponent(cellGo, "Prop", UISprite)
        local rewardCount = UIUtils.FindChildComponent(cellGo, "Label", UILabel)
        local rewardOneItemData = UnityClassUtils.StrSplit(rewardItemData[i], ",")
        UnityClassUtils.SetSprite(rewardIcon, tonumber(rewardOneItemData[1]))
        rewardCount.text = rewardOneItemData[2]
        cellGo.name = tostring(rewardOneItemData[1])
    end

    this.clanRewardGrid:Reposition()
    this.clanRewardSV:ResetPosition()
end

function M.RefreshClanRewardGetState()
    if UnityClassUtils.ClanMgr.Instance.HaveGetClanReward == true then
        this.clanRewardGetBtnSprite.spriteName = "Shop_Btn_Buy02"
    else
        this.clanRewardGetBtnSprite.spriteName = "Shop_Btn_Buy"
    end
end

function M.InitModifyClanInfoPanel()
    if this.myClanInfo == nil then
        return
    end
    
    this.modifyClanNameLabel.text = this.myClanInfo.clanName
    this.modifyClanIntroInput.value = this.myClanInfo.clanIntroduce
    this.modifyClanModePopupList.items:Clear()
    this.modifyClanModePopupList.items:Add(this.ENTRY_MODE_DIRECT_ENTRY)
    this.modifyClanModePopupList.items:Add(this.ENTRY_MODE_NEED_APPLY)
    if this.myClanInfo.entryMode == ClanEntryMode.NeedApply then
        this.modifyClanModePopupList.value = this.ENTRY_MODE_NEED_APPLY
        this.clanModePopupListCurValue = this.ENTRY_MODE_NEED_APPLY
    else
        this.modifyClanModePopupList.value = this.ENTRY_MODE_DIRECT_ENTRY
        this.clanModePopupListCurValue = this.ENTRY_MODE_DIRECT_ENTRY
    end
end

function M.UpdateMyClanMemberCount()
    if this.myClanInfo == nil then
        return
    end
    
    if this.curSubPanelIndex ~= 0 then
        return
    end

    this.clanMemberNumLable.text = tostring(this.myClanInfo.curMemberCount) .. "/" .. tostring(this.myClanInfo.totalMemberCount)
end

function M.UpdateMyClanApplyMemberCount()
    if this.myClanInfo == nil or this.myClanInfo.ApplyMembersList == nil then
        return
    end

    local isMyselfPresident = UnityClassUtils.ClanMgr.Instance:IsMyselfPresident()
    if not isMyselfPresident then
        return
    end

    if this.curSubPanelIndex == 0 then
        if this.myClanInfo.ApplyMembersList.Count > 0 then
            if this.clanRequestNumGo.activeSelf == false then
                this.clanRequestNumGo:SetActive(true)
            end
            this.clanRequestNumLabel.text = this.myClanInfo.ApplyMembersList.Count
        else
            if this.clanRequestNumGo.activeSelf == true then
                this.clanRequestNumGo:SetActive(false)
            end
        end
    else
        this.applyMemberNumLable.text = tostring(this.myClanInfo.ApplyMembersList.Count)
    end
end

function M.UpdateMyClanInformation()
    if this.myClanInfo == nil then
        return
    end
    
    if this.curSubPanelIndex == 1 then
        this.applyIntroLabel.text = this.myClanInfo.clanIntroduce
    else
        this.clanIntroLabel.text = this.myClanInfo.clanIntroduce
    end

    this.OnCloseModifyPanel()
end

function M.ClearMyClanInfo()
    PanelManager.Close(PanelId.UNION_INFOMATION_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

function M.OnCloseClick(msg)
    if this.curSubPanelIndex == 1 then
        this.ChangeCurSubPanel(false)
        this.InitClanInfoPanel()
    else
        PanelManager.Close(PanelId.UNION_INFOMATION_PANEL, nil)
        UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
    end
end

function M.OnOpenModifyPanel(msg)
    if not this.modifyClanInfoPanel.activeSelf then
        this.modifyClanInfoPanel:SetActive(true)
    end
    this.InitModifyClanInfoPanel()
end

function M.OnChatClick(msg)
--    local msgContent = UnityClassUtils.LanguageString.GetLang("1000367")
--    GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    
    PanelManager.Close(PanelId.UNION_INFOMATION_PANEL, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)

    if UnityClassUtils.ChatController.Instance.ChatOpen == false then
        -- 敬请期待
        if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
            local content = UnityClassUtils.LanguageString.GetLang("1001269")
            UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
        end
        return
    end
    
    if UnityClassUtils.FurnitureMgr.Instance:JudgeShowChatMain() then
        PanelManager.CheckShow(PanelId.CHAT_MAIN, nil)
    else
        --如果正在做摆放电台需要替换掉文本
        local itemId = UnityClassUtils.GameConfig.UnlockChatFurniture
        local currentGuide = GuideController:GetCurrentGuideData()
        local tipsId = "1000375"
        if currentGuide.guideType == 3 and currentGuide.configId == itemId then
            tipsId = "1001669"
        end

        local tempMessageData = 
        {
            "1000266",
            itemId,
            tipsId,
            "1000161",
            EventConstants.MESSAGE_CHAT_EJECT_CHAT,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempMessageData)
    end
end

function M.OnOpenRequestPanel(msg)
    this.ChangeCurSubPanel(true)
    this.InitApplyClanInfoPanel()
end

function M.OnGetRewardClick(msg)
    UnityClassUtils.ClanMgr.Instance:GetClanRewardRequest()
end

function M.OnShopClick(msg)
    PanelManager.CheckShow(PanelId.EXCHANGE_SHOP_PANEL, 3)
end

function M.OnClanRewardItemClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, { tonumber(msg.target.name), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height })
end

function M.OnOutMemberBtnClick(msg)
    this.isInOutMemberPanel = not this.isInOutMemberPanel
    this.RefreshClanMemberList(this.isInOutMemberPanel)
end

function M.OnDissolveClick(msg)
    local tempData =
    {
        "1000266",
        false,
        "1002556",
        EventConstants.MESSAGE_DISSOLVE_CLAN_TIP,
    }
    PanelManager.CheckShow(PanelId.MESSAGE, tempData)
end

function M.DissolveClanTipResp()
    UnityClassUtils.ClanMgr.Instance:DismissClanRequest()
end

function M.OnLeaveBtnClick(msg)
    local tempData =
    {
        "1000266",
        false,
        "1002557",
        EventConstants.MESSAGE_LEAVE_CLAN_TIP,
    }
    PanelManager.CheckShow(PanelId.MESSAGE, tempData)
end

function M.LeaveClanTipResp()
    UnityClassUtils.ClanMgr.Instance:QuitClanRequest()
end

function M.OnAllowOneClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    UnityClassUtils.ClanMgr.Instance:ApprovalEntryClanRequest(tonumber(msg.target.name))
end

function M.OnAllowAllClick(msg)
    UnityClassUtils.ClanMgr.Instance:ApprovalAllEntryClanRequest()
end

function M.OnRefuseOneClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    UnityClassUtils.ClanMgr.Instance:RefuseClanApplyRequest(tonumber(msg.target.name))
end

function M.OnRefuseAllClick(msg)
    UnityClassUtils.ClanMgr.Instance:RefuseAllClanApplyRequest()
end

function M.OnShowMemberInfo(msg)
    local msgContent = UnityClassUtils.LanguageString.GetLang("1000367")
    GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
end

function M.OnCloseModifyPanel(msg)
    if this.modifyClanInfoPanel.activeSelf then
        this.modifyClanInfoPanel:SetActive(false)
    end
end

function M.OnModifyBtnClick(msg)
    UnityClassUtils.ClanMgr.Instance:OnModifyBtnClick(this.modifyClanIntroInput.value, this.clanModePopupListCurValue)
end

function M.OnOutOneMember(msg)
    if msg == nil or msg.target == nil or this.myClanInfo == nil then
        return
    end

    local clanMemberData = this.myClanInfo:GetClanMemberByUid(tonumber(msg.target.name))
    if clanMemberData == nil then
        return
    end

    this.tempSaveOutMemberUid = tonumber(msg.target.name)
    
    local tempData =
    {
        "1000266",
        false,
        "1002555",
        EventConstants.MESSAGE_OUT_CLAN_MEMBER_TIP,
        nil,
        false,
        nil,
        nil,
        nil,
        nil,
        clanMemberData.name,
    }
    PanelManager.CheckShow(PanelId.MESSAGE, tempData)
end

function M.OutClanMemberTipResp()
    if this.tempSaveOutMemberUid <= 0 then
        return
    end

    UnityClassUtils.ClanMgr.Instance:KickClanMemberRequest(this.tempSaveOutMemberUid)
end

function M.OnClanBossDropShowClick()
    PanelManager.CheckShow(PanelId.SHOP_MORE, { 1, "1002587", UnityClassUtils.GameConfig.ClanBossDropShow })
end

function M.OnClanModePopupListChange()
    this.clanModePopupListCurValue = UIPopupList.current.value
end

function M.RefreshClanRewardCountDown(msg)
    if msg == nil or msg.Body == nil then
        this.clanRewardCountDownLabel.text = ""
        return
    end

    if UnityClassUtils.ClanMgr.Instance.HaveGetClanReward == false then
        this.clanRewardCountDownLabel.text = ""
        return
    end

    this.clanRewardCountDownLabel.text = msg.Body
end

return UnionInfomationPanel