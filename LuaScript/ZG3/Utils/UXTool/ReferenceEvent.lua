local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

ReferenceEvent = {

}

local this = ReferenceEvent

function ReferenceEvent.Awake(sceneEvent)
	LogUtils.Debug("ReferenceEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).ReferenceEvent
end

function ReferenceEvent.OnDrawGizmos(sceneEvent)

end

return ReferenceEvent
