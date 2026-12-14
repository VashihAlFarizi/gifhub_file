local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local M = {

}
local this = M

function M.Awake(go)
     
    this.NewNameLabel = UIUtils.FindChildComponent(go, "NameBG/ChatBG/NameLabel", UILabel)

    -- this.FreeDispObj = UIUtils.FindChildGo(go, "NameBG/DetermineBG/DetermineLabel")
    -- this.ConsumeDispObj = UIUtils.FindChildGo(go, "NameBG/DetermineBG/Consume")
    -- this.ConsumeDispLabel = UIUtils.FindChildComponent(go, "NameBG/DetermineBG/Consume/ConsumeLabel", UILabel)
    
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_LOGIN_ACCOUNT_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_LOGIN_ACCOUNT_CLOSE, this.OnCloseButtonClick)

end

function M.OnDestroy()
    
end

function M.OnConfirmButtonClick(msg)
    local uidStr = this.NewNameLabel.text
    if (this.IsNumber(uidStr)) then
    	UnityClassUtils.GameDataMgr.Instance:SetLoginUid(uidStr)
        PanelManager.Close(PanelId.REVIEW_LOGIN, nil)
    end
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.REVIEW_LOGIN, nil)
end

-- 数字
function M.IsNumber(str)
    return string.match(str,"%d+") == str
end

return this
