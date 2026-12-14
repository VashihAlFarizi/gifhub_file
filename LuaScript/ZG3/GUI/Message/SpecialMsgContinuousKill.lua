local GuiUtils = ZG3.Utils.GuiUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaComponent = ZG3.Lua.LuaComponent
local GameConfig = LTConfig.GameConfig
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local SpecialMsgAll = require("ZG3/GUI/Message/SpecialMsgAll")

local M =
{
	MaxKillInterval = GameConfig.MaxKillInterval,
	lastShowTime = 0,
	lastShowMessage = "",
	continuousKillNum = 1, --连续击杀别的玩家人数
	isShow = true,	--控制是否显示连杀消息
}

local SpecialMsgContinuousKill = M;
local this = M;

function M.Awake(go)
	this.gameObject = go;
	this.LuaComponent = go:GetComponent(typeof(LuaComponent))
	this.label = go.transform:Find("RootView/Message"):GetComponent(typeof(UILabel));
	this.tweener = go.transform:GetComponent(typeof(UITweener));
	this.rootGo = go.transform:Find("RootView");
	this.rootGo.gameObject:SetActive(false);
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.SUCCESS_KILL, this.Handler)
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_CLEAR, this.Handler)--清除现有消息
end

function M.OnDestroy()
    SpecialMsgContinuousKill = nil
end

function M.ShowAutoHideMessage( message )
	if this.isShow == true then
		this.lastShowTime = Time.time
		M.ShowMsg(message)
	end
end

function M.ShowMsg(message)
	this.rootGo.gameObject:SetActive(true);
	this.label.text = message;
	this.lastShowMessage = message
	this.tweener:ResetToBeginning()
	this.tweener:PlayForward()
end

function M.OnShow(msg)
	M.killOneMore()
end

function M.DelayShow(time, msg)
	coroutine.wait(time)
	M.ShowMsg(msg)
end

local btnHandler =
{
    --选择Tab
    [EventConstants.SUCCESS_KILL] = function(msg)
		this.killOneMore()
    end,
	
	[EventConstants.MESSAGE_CLEAR] = function(msg)
		this.rootGo.gameObject:SetActive(false)
		this.isShow = false
    end,
}

function M.Initialize()
    --清除关宁消息
	this.isShow = true
end

function M.Handler(msg)
	if btnHandler == nil then
		return
	end 
    btnHandler[msg.eventId](msg)
end

function M.killOneMore()
	Debugger.Log("Time.time:"..tostring(Time.time).."this.lastShowTime:"..tostring(this.lastShowTime).."this.MaxKillInterval:"..tostring(this.MaxKillInterval))
	if Time.time > this.lastShowTime + this.MaxKillInterval then
		this.continuousKillNum = 1
	else	
		this.continuousKillNum = this.continuousKillNum+1
	end
	local msg = tostring(this.continuousKillNum).."[EC1131]杀[-]"
	this.ShowAutoHideMessage(msg)
end



return SpecialMsgContinuousKill
