local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

HuzhongwuMiniGameEvent = {

}

local this = HuzhongwuMiniGameEvent

function HuzhongwuMiniGameEvent.Awake(sceneEvent)
	LogUtils.Debug("HuzhongwuMiniGameEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).HuzhongwuMiniGameEvent
	if nil == this.table.PlayerPositions then
		return
	end
	for i = 1, table.getn(this.table.PlayerPositions) do
		LogUtils.Debug(i)
		GameObject.Find(this.table.PlayerPositions[i]):SetActive(false)
	end
end

return HuzhongwuMiniGameEvent