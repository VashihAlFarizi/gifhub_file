local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

GameEndEvent = {

}

local this = GameEndEvent

function GameEndEvent.Awake(sceneEvent)
	LogUtils.Debug("GameEndEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GameEndEvent
end

function GameEndEvent.OnDrawGizmos(sceneEvent)

end

return GameEndEvent