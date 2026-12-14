local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local UIUtils = require("ZG3/Utils/UIUtils")

local MessageZombiePanel =
{
    
}

local M = MessageZombiePanel
local this = MessageZombiePanel

function M.Awake(go)

    -- 复用，内容提示不一样
    this.messageLbl = UIUtils.FindChildComponent(go, "MessageBG/Label", UILabel)
    this.messageLabel01 = UIUtils.FindChildComponent(go, "MessageBG/Label01", UILabel)

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MESSAGE_COMFIRM, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_MESSAGE_CLOSE, this.OnCloseButtonClick)
end

function M.OnShow(msg)
    if msg.Body ~= nil then
        this.messageLbl.text = UnityClassUtils.LanguageString.GetLang(msg.Body[1])
        this.messageLabel01.text = msg.Body[2]
    end
end

function M.Start()

end

function M.OnDestroy()

end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.MESSAGE_ZOMBIE_PANEL, nil)
    -- UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

return MessageZombiePanel