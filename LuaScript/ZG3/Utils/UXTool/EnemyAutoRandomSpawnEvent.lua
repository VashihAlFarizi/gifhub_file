local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemyAutoRandomSpawnEvent = {

}

local this = EnemyAutoRandomSpawnEvent

function EnemyAutoRandomSpawnEvent.Awake(sceneEvent)
	this.table = json.decode(sceneEvent.luaData, 1).EnemyAutoRandomSpawnEvent
end

return EnemyAutoRandomSpawnEvent