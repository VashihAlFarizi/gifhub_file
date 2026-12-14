local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

ChatEvent = {

}

local this = ChatEvent

function ChatEvent.Awake(sceneEvent)
	LogUtils.Debug("ChatEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).ChatEvent
end

function ChatEvent.DoTrigger(sceneEvent)
	LogUtils.Debug(this.table.DelayTime)
	if this.table.DelayTime > 0 then
		sceneEvent:Invoke("ShowChat", this.table.DelayTime)
	else
		this.ShowChat(sceneEvent)
	end
end

function ChatEvent.ShowChat(sceneEvent)
	LogUtils.Debug("ShowChat")
	RoomMgr.uxtool:ShowChat(this.table.ChatId, this.table.TargetId, this.table.Time)
end

function ChatEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-ChatEvent") then
	-- 	sceneEvent.name.."-ChatEvent"
	-- end
end

return ChatEvent