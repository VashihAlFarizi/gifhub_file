local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

FearFactorEndEvent = {

}

local this = FearFactorEndEvent

function FearFactorEndEvent.Awake(sceneEvent)
	LogUtils.Debug("FearFactorEndEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).FearFactorEndEvent
end

return FearFactorEndEvent