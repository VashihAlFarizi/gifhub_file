local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

GuideMechEvent = {

}

local this = GuideMechEvent

function GuideMechEvent.Awake(sceneEvent)
	LogUtils.Debug("GuideMechEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GuideMechEvent
end

function GuideMechEvent.OnEnter(sceneEvent)
	if not sceneEvent.enable then
		return
	end
	RoomMgr.uxtool:ShowGuideMech(this.table.delayTime, this.table.content)
	sceneEvent.enable = false
end

function GuideMechEvent.OnDrawGizmos(sceneEvent)

end

return GuideMechEvent