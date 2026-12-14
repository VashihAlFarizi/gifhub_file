local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemyIntervalSpawnEvent = {

}

local this = EnemyIntervalSpawnEvent

function EnemyIntervalSpawnEvent.Awake(sceneEvent)
	LogUtils.Debug("EnemyIntervalSpawnEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnemyIntervalSpawnEvent
end

function EnemyIntervalSpawnEvent.OnDrawGizmos(sceneEvent)

end

return EnemyIntervalSpawnEvent