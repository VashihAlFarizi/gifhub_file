local GuiUtils = ZG3.Utils.GuiUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaComponent = ZG3.Lua.LuaComponent
local GameObject = UnityEngine.GameObject
local GameConfig = LTConfig.GameConfig
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local DisplayMessageMgr = require("ZG3/GUI/Message/DisplayMessageMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local M =
{
	MSG_MAX_NUM = 3,
	msgs = {},
}

local CommonQueueMessage = M;
local this = M;

function M.Awake(go)
	LuaUIMgr.commonQueueMessage = this
	this.gameObject = go;
	this.LuaComponent = go:GetComponent(typeof(LuaComponent))
	this.label = go.transform:Find("RootView/Message")
	this.table = go.transform:Find("RootView/BackTable"):GetComponent(typeof(UITable))
	this.rootGo = go.transform:Find("RootView")
	
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.SYNC_ENTER_SCENE, this.Handler)--切场景清除消息
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_CLEAR, this.Handler)--清除现有消息
end

function M.OnDestroy()
    LuaUIMgr.commonQueueMessage = nil
end

function M.ShowAutoHideMessage( message, autoHideTime )
	M.ShowMsg(message, autoHideTime)
end

function M.ShowMsg(message, autoHideTime)
	if not autoHideTime then
		autoHideTime = GameConfig.HideMessageAfter
	end
	-- this.rootGo.gameObject:SetActive(true)
		
	--增加一个消息控件并返回
	local msgTemp = DisplayMessageMgr.QueueMsg(autoHideTime, this.MSG_MAX_NUM, this.table, this.label, this.msgs)
	
	--对该消息内容进行设置
	local label = msgTemp:GetComponent(typeof(UILabel))
	label.text = message
	local labelBgSprite = msgTemp.transform:Find("BgMsg"):GetComponent(typeof(UISprite))
	labelBgSprite.width = label.width
end

function M.OnShow(msg)
	M.ShowAutoHideMessage(msg.data)
end

local btnHandler =
{
    [EventConstants.SYNC_ENTER_SCENE] = function(msg)	--切场景时
		while this.table.transform.childCount > 0 do
        	GameObject.DestroyImmediate(this.table.gameObject.transform:GetChild(0).gameObject)
    	end
		-- this.rootGo.gameObject:SetActive(false)
		this.msgs = {}
    end,
	
	[EventConstants.MESSAGE_CLEAR] = function(msg)	--清除现有消息
		while this.table.transform.childCount > 0 do
        	GameObject.DestroyImmediate(this.table.gameObject.transform:GetChild(0).gameObject)
    	end
		this.rootGo.gameObject:SetActive(false)
		this.msgs = {}
    end,
	
}

function M.Handler(msg)
	if btnHandler == nil then
		return
	end 
    btnHandler[msg.eventId](msg)
end

function M.Initialize()
    --清除关宁消息
	--UnityClassUtils.LogUtils.Debug("specialmsg Initialize")
	while this.table.transform.childCount > 0 do
        GameObject.DestroyImmediate(this.table.gameObject.transform:GetChild(0).gameObject)
    end
	this.msgs = {}
	--开始显示消息
	this.rootGo.gameObject:SetActive(true)
end

return CommonQueueMessage
