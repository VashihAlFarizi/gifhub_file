local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

EscalatorEvent = {

}

local this = EscalatorEvent

function EscalatorEvent.Awake(sceneEvent)
	LogUtils.Debug("EscalatorEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EscalatorEvent
end

function EscalatorEvent.DoTrigger(sceneEvent, pid, fromClient)

end

function EscalatorEvent.OnEnter(sceneEvent)
	RoomMgr.uxtool:Escalator(this.table.start, Vector3.New(this.table.v.x, this.table.v.y, this.table.v.z))
end

return EscalatorEvent