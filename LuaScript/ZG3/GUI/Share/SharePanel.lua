local EventConstants = require("ZG3/Constants/EventConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local FacebookMgr = ZG3.Facebook.FacebookMgr
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local MessageManager = require("ZG3/Manager/MessageManager")
local ShareRewardMgr = ZG3.Manager.ShareRewardMgr.Instance

local SharePanel = {
	messageLabelLang = "1001509",
	fbButton = "facebookIcon",
}

local M = SharePanel
local this = SharePanel

function M.Awake(go)
	this.gameObject = go
	local transform = go.transform

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    this.MessageLabel = UIUtils.FindChildComponent(go, "ShareBG/BG/MessageLabel", UILabel)
    this.MessageLabelObj = this.MessageLabel.gameObject
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_DO, this.ShareDoClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CLOSE, this.ShareCloseClick)
end

function M.OnShow(msg)
	if ShareRewardMgr:CheckRewardTime() then
		this.MessageLabel.text = UnityClassUtils.LanguageString.GetLang(this.messageLabelLang, UnityClassUtils.GameConfig.ShareRewardGold) 
        if false == this.MessageLabelObj.activeSelf then
            this.MessageLabelObj:SetActive(true)
        end
    else
        if this.MessageLabelObj.activeSelf then
            this.MessageLabelObj:SetActive(false)
        end
    end
end

function M.OnClose()
	MessageManager.SendMessage(EventConstants.MESSAGE_SHARE_FINISH, nil)
end

function M.ShareDoClick(msg)
	if msg.target.name == this.fbButton then
		FacebookMgr.Instance:SharePhoto()
	end
	PanelManager.Close(PanelId.SHARE_PANEL, nil)
end

function M.ShareCloseClick(msg)
	PanelManager.Close(PanelId.SHARE_PANEL, nil)
end

return SharePanel