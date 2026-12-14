local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

AddNpcEvent = {

}

local this = AddNpcEvent

function AddNpcEvent.Awake(sceneEvent)
	LogUtils.Debug("AddNpcEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).AddNpcEvent
	GameObject.Find(this.table.Position):SetActive(false)
end

return AddNpcEvent