local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemySpawnEvent = {

}

local this = EnemySpawnEvent

function EnemySpawnEvent.Awake(sceneEvent)
	--LogUtils.Debug("EnemySpawnEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnemySpawnEvent
end

function EnemySpawnEvent.OnDrawGizmos(sceneEvent)

end

return EnemySpawnEvent