local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local LanguageString = ZG3.Language.LanguageString
local ChatOnPanel = 
{
	isChatDialog = false
}
local M = ChatOnPanel
local this = ChatOnPanel

function M.Awake(go)
    this.TitleLabel = go.transform:Find("SuccessBG/TopBG/TopLabel"):GetComponent(typeof(UILabel))
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHAT_ON_CLOSE, this.OnConfirmButtonClick)
end
--Button
function M.OnConfirmButtonClick()
    PanelManager.Close(PanelId.CHAT_ON_PANEL)
    PanelManager.CheckShow(PanelId.CHAT_MAIN)
end
function M.OnShow(msg)
    this.TitleLabel.text = LanguageString.GetLang("1001670")
end
return ChatOnPanel