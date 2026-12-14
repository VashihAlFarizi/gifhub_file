local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

DoorEvent = {

}

local this = DoorEvent

function DoorEvent.Awake(sceneEvent)
	LogUtils.Debug("DoorEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).DoorEvent
end

function DoorEvent.OnDrawGizmos(sceneEvent)

end

return DoorEvent