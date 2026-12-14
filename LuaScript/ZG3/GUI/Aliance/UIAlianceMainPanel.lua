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


local UIAlianceMainPanel = {
}

local M = UIAlianceMainPanel
local this = UIAlianceMainPanel

function M.Awake(go)
    this.obj = go

--Template
    this.TemplateObj = UIUtils.FindChildGo(go, "Template")
    this.AlianceMemberTemplate = UIUtils.FindChildGo(this.TemplateObj, "AlianceMemberTemplate")
    this.AlianceSearchTemplate = UIUtils.FindChildGo(this.TemplateObj, "AlianceSearchTemplate")
    this.AlianceManagerTemplate = UIUtils.FindChildGo(this.TemplateObj, "AlianceManagerTemplate")

--Info
    this.InfoObj = UIUtils.FindChildGo(go, "AlianceInfo")
    this.InfoAlianceName = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/UnionNameTittle/UnionNameLabel", UILabel)
    this.InfoAlianceLevel = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/UnionLevelBG/UnionLevelLabel01", UILabel)
    this.InfoAlianceDeclaration = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/DeclarationBG/DeclarationLabel", UILabel)
    this.InfoAlianceRequestObj = UIUtils.FindChildGo(this.InfoObj, "TribeBG/RequestBotton/ChatNumberIcon")
    this.InfoAlianceRequestNum = UIUtils.FindChildComponent(this.InfoAlianceRequestObj, "NumLabel", UILabel)
    this.InfoAlianceRewardTable = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/RewardLabel/RewardBG/ThreeProp", UITable)
    this.InfoAlianceRewardsObjs = {}
    for i = 1, 3 do
        table.insert(this.InfoAlianceRewards, i, UIUtils.FindChildGo
            (this.InfoAlianceRewardTable.gameObject, i))
    end
    this.InfoAlianceRewardGetBG = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/RewardLabel/RewardBG/GetBG", UISprite)
    this.InfoAlianceRewardGetLabel = UIUtils.FindChildComponent(this.InfoObj, "TribeBG/RewardLabel/RewardBG/GetBG/GetLabel", UILabel)

    this.InfoMemberNum = UIUtils.FindChildComponent(this.InfoObj, "MemberBG/MemberTittle/MemberNumberLabel", UILabel)
    this.InfoMemberGrid = UIUtils.FindChildGo(this.InfoObj, "MemberBG/MemberScrollView/Grid", UIGrid)
--Manager
    this.ManagerObj = UIUtils.FindChildGo(go, "AlianceManager")
    this.ManagerAlianceName = UIUtils.FindChildComponent(this.ManagerObj, "TribeBG/UnionNameTittle/UnionNameLabel", UILabel)
    this.ManagerAlianceLevel = UIUtils.FindChildComponent(this.ManagerObj, "TribeBG/UnionLevelBG/UnionLevelLabel01", UILabel)
    this.ManagerAlianceDeclaration = UIUtils.FindChildComponent(this.ManagerObj, "TribeBG/DeclarationBG/DeclarationLabel", UILabel)

    this.ManagerMemberNum = UIUtils.FindChildComponent(this.ManagerObj, "MemberBG/MemberTittle/MemberNumberLabel", UILabel)
    this.ManagerMemberGrid = UIUtils.FindChildComponent(this.ManagerObj, "MemberBG/MemberScrollView/Grid", UIGrid)
--Search
    this.SearchObj = UIUtils.FindChildGo(go, "AlianceSearch")
    this.SearchInput = UIUtils.FindChildComponent(this.SearchObj, "SearchBG/Label", UILabel)
    this.SearchMemberGrid = UIUtils.FindChildComponent(this.SearchObj, "MemberBG/MemberScrollView/Grid", UIGrid)
--Create
    this.CreateObj = UIUtils.FindChildGo(go, "CreateGuildBG")
    this.CreateName = UIUtils.FindChildComponent(this.CreateObj, "BG/UnionInPutBG01/Label", UILabel)
    this.CreateDeclaration = UIUtils.FindChildComponent(this.CreateObj, "BG/UnionInPutBG02/Label", UILabel)
    this.CreateJoinType = UIUtils.FindChildComponent(this.CreateObj, "BG/Multilingual/MultilingualBG/LanguageLabel", UILabel)
    this.CreateCostLabel = UIUtils.FindChildComponent(this.CreateObj, "BG/ZGoldBG/Label", UILabel)
end

function M.UnReigsterEvents()
    --MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_SHOP_MAIN, this.OnCloseButtonClick)
    --MessageManager.RemoveMessageListener(EventConstants.MESSAGE_SHOP_REFRESH_SHOP_CELL, this.RefreshShopCell)
end

function M.Initialize()

end

function M.OnShow(msg)
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    --MsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOP_TIPS, this.OnSupplyIconClick)
    --PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHOP_REFRESH_SHOP_CELL, this.RefreshShopCell)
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

return UIAlianceMainPanel