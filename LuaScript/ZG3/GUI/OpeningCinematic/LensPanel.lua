local UIUtils = require("ZG3/Utils/UIUtils")
local LogUtils = LTClient.Utils.LogUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local PlayerPrefs = UnityEngine.PlayerPrefs

local LensPanel = {
	
}

local M = LensPanel
local this = LensPanel

function M.Awake(go)
	this.animator = go:GetComponent(typeof(UnityEngine.Animator))

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SKIP_OPENING_CINEMATIC, this.CloseLensPanel)
end

function M.CloseLensPanel(msg)
	PlayerPrefs.SetInt(ZG3.Constants.PlayerPrefsKeyConstants.OPENING_CINEMATIC_COMPLETE, 1)
	UnityClassUtils.ZG3Main.Instance.openingCinematicComplete = true
	PanelManager.Close(PanelId.LENS_PANEL, nil)
	UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
    MessageManager.SendMessage(EventConstants.MESSAGE_LOGIN_END_OPEN_NEXT_PANEL, nil)
end

function M.Update()
	this.animatorInfo = this.animator:GetCurrentAnimatorStateInfo(0)
	if nil == this.animatorInfo then
		this.CloseLensPanel(nil)
	else
		if this.animatorInfo.normalizedTime > 1.0 then
			this.CloseLensPanel(nil)
		end
	end
end

return LensPanel