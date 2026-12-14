local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

WayPointEvent = {

}

local this = WayPointEvent

function WayPointEvent.Awake(sceneEvent)
	LogUtils.Debug("WayPointEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).WayPointEvent
	this.Position = GameObject.Find(this.table.Position).transform
	this.Position.gameObject:SetActive(false)
end

function WayPointEvent.DoTrigger(sceneEvent, pid, fromClient)
	if nil == this.Position then
		LogUtils.Error ("WayPointEvent 目标未指定", sceneEvent.gameObject.name)
		return
	end
	if this.table.duration > 0.1 then
		coroutine.start(this.CoSetWayPoint, this)
	else
		RoomMgr.uxtool:SetWayPoint(this.Position)
	end
end

function WayPointEvent.CoSetWayPoint(sceneEvent)
	RoomMgr.uxtool:SetWayPoint(this.Position)
	coroutine.wait(this.table.duration)
	RoomMgr.uxtool:StopWayPoint()
end

return WayPointEvent