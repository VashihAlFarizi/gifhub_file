local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")

HangupReminder = {

}

local this = HangupReminder

function HangupReminder.Awake(go)
--LuaTemplate Start
    this.gameObject = go
    local transform = go.transform
    this.LuaComponent = go:GetComponent(typeof(LuaComponent))
    this.HangupReminderPanel = go:GetComponent(typeof(UIPanel))
    this.BackObject = transform:Find('Back').gameObject
    this.BackSprite = this.BackObject:GetComponent(typeof(UISprite))
    this.BackWidget = this.BackObject:GetComponent(typeof(UIWidget))
    this.MessageObject = transform:Find('Message').gameObject
    this.MessageLabel = this.MessageObject:GetComponent(typeof(UILabel))
    this.MessageWidget = this.MessageObject:GetComponent(typeof(UIWidget))
--LuaTemplate End
    LuaUIMgr.hangupReminder = this
end

function HangupReminder.OnShow(msg)

end

function HangupReminder.OnDestroy()
    this.gameObject = nil
end

return HangupReminder

