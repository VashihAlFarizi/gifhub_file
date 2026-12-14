local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

GuideTipEvent = {

}

local this = GuideTipEvent

function GuideTipEvent.Awake(sceneEvent)
	LogUtils.Debug("GuideTipEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GuideTipEvent
end

function GuideTipEvent.DoTrigger(sceneEvent, pid, fromClient)
	RoomMgr.uxtool:ShowGuideTip(this.table.state, this.table.position, this.table.delayTime, this.table.contentId)
end

function GuideTipEvent.OnDrawGizmos(sceneEvent)

end

return GuideTipEvent