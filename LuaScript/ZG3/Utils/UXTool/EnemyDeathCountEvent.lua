local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EnemyDeathCountEvent = {

}

local this = EnemyDeathCountEvent

function EnemyDeathCountEvent.Awake(sceneEvent)
	this.table = json.decode(sceneEvent.luaData, 1).EnemyDeathCountEvent
end

return EnemyDeathCountEvent