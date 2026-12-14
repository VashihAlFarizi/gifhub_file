local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemyRandomGroupSpawnEvent = {

}

local this = EnemyRandomGroupSpawnEvent

function EnemyRandomGroupSpawnEvent.Awake(sceneEvent)
	LogUtils.Debug("EnemyRandomGroupSpawnEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnemyRandomGroupSpawnEvent
end

function EnemyRandomGroupSpawnEvent.OnDrawGizmos(sceneEvent)

end

return EnemyRandomGroupSpawnEvent