local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemyAutoSequentialSpawnEvent = {

}

local this = EnemyAutoSequentialSpawnEvent

function EnemyAutoSequentialSpawnEvent.Awake(sceneEvent)
	LogUtils.Debug("EnemyAutoSequentialSpawnEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnemyAutoSequentialSpawnEvent
end

function EnemyAutoSequentialSpawnEvent.OnDrawGizmos(sceneEvent)

end

return EnemyAutoSequentialSpawnEvent