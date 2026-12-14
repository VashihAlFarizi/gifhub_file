local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnableRoomEvent = {

}

local this = EnableRoomEvent

function EnableRoomEvent.Awake(sceneEvent)
	LogUtils.Debug("EnableRoomEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnableRoomEvent
end

function EnableRoomEvent.OnDrawGizmos(sceneEvent)

end

return EnableRoomEvent