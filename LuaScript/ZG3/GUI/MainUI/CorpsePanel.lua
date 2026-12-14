local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local CorpsePanel =
{
    
}
local M = CorpsePanel
local this = CorpsePanel

function M.Awake(go)
    this.CountDownLabel = UIUtils.FindChildComponent(go, "MessageBG/MessageLabel", UILabel)

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CORPSE_PANEL_CLOSE, this.OnCloseClick)
end

function M.OnShow(msg)
    local PickBodySeconds = UnityClassUtils.GameConfig.PickBodyTime
    this.CountDownLabel.text = UnityClassUtils.LanguageString.GetLang("1002505", tostring(PickBodySeconds / 60))
end

function M.OnCloseClick(msg)
    PanelManager.Close(PanelId.CORPSE_PANEL, nil)
end

return CorpsePanel