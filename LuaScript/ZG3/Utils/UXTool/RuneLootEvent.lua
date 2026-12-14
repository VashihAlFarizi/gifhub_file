local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

RuneLootEvent = {

}

local this = RuneLootEvent

function RuneLootEvent.Awake(sceneEvent)
	LogUtils.Debug("RuneLootEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).RuneLootEvent
end

function RuneLootEvent.OnDrawGizmos(sceneEvent)

end

return RuneLootEvent