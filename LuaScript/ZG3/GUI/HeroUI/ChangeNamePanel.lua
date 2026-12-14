--base require
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
--slc base
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
--end

local PanelManager = require("ZG3/GUI/Engine/PanelManager")

local ChangeNamePanel = {
}

local M = ChangeNamePanel
local this = ChangeNamePanel

function M.Awake(go)
    this.obj = go

    this.NewNameLabel = UIUtils.FindChildComponent(go, "NameBG/ChatBG/NameLabel", UILabel)

    this.FreeDispObj = UIUtils.FindChildGo(go, "NameBG/DetermineBG/DetermineLabel")
    this.ConsumeDispObj = UIUtils.FindChildGo(go, "NameBG/DetermineBG/Consume")
    this.ConsumeDispLabel = UIUtils.FindChildComponent(go, "NameBG/DetermineBG/Consume/ConsumeLabel", UILabel)
    
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHANGENAME_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHANGENAME_CLOSE, this.OnCloseButtonClick)
    
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_NAME_CHANGE, this.OnChangePlayerNameCallback)
    this.consumNum = tonumber(UnityClassUtils.GameConfig.ChangeNameDiamond)
end

function M.OnShow(msg)
    this.canChangeNameFree = UnityClassUtils.GameDataMgr.Instance.canChangeNameFree
    if this.FreeDispObj.activeSelf ~= this.canChangeNameFree then
        this.FreeDispObj:SetActive(this.canChangeNameFree)
    end
    if this.ConsumeDispObj.activeSelf ~= not this.canChangeNameFree then
        this.ConsumeDispObj:SetActive(not this.canChangeNameFree)
    end
    if not this.canChangeNameFree then
        this.ConsumeDispLabel.text = this.consumNum
        if UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(this.consumNum) then
            this.ConsumeDispLabel.color = UnityClassUtils.ColorWhite
        else
            this.ConsumeDispLabel.color = UnityClassUtils.ColorRed
        end
    end

    this.obj.transform.localPosition = Vector3.New(0, 0, -200)
    this.obj.transform.localScale = Vector3.New(0.7, 0.7, 1)
end

function M.Start()

end

function M.OnDestroy()

end

function M.OnConfirmButtonClick(msg)
    if not this.canChangeNameFree and not UnityClassUtils.GameDataMgr.Instance:IsGoldEnough(this.consumNum) then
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
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
        this.OnCloseButtonClick()
    else
        local newName = this.NewNameLabel.text
        if newName == "" or newName == "..." then
            if (UnityClassUtils.GuiMgr.bubbleMsgPanel ~= nil) then
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(UnityClassUtils.LanguageString.GetLang("1001056"))
            end
        else
            if UnityClassUtils.HeroMgr.Instance:CheckNameLengthLegal(newName) then
                UnityClassUtils.HeroMgr.Instance:SendChangeNameMessage(newName)
            end
        end
    end
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.CHANGE_NAME, nil)
end

function M.OnChangePlayerNameCallback()
    this.OnCloseButtonClick()
end

return ChangeNamePanel