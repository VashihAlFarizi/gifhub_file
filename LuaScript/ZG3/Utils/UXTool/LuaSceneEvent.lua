local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

LuaSceneEvent = {

}

local this = LuaSceneEvent

function LuaSceneEvent.Awake(sceneEvent)
	this.table = json.decode(sceneEvent.luaData, 1).LuaSceneEvent
end

function LuaSceneEvent.DoTrigger(sceneEvent)

end

function LuaSceneEvent.OnEnter(sceneEvent)

end

function LuaSceneEvent.OnExit(sceneEvent)

end

function LuaSceneEvent.SetVal(sceneEvent)

end

function LuaSceneEvent.SetFixed(sceneEvent)

end

function LuaSceneEvent.CameraTweenComplete(sceneEvent)

end

function LuaSceneEvent.SetCameraPosition(sceneEvent)

end

function LuaSceneEvent.SetCameraEulerAngles(sceneEvent)

end

function LuaSceneEvent.OnTriggerEnter(sceneEvent)

end

function LuaSceneEvent.OnTriggerStay(sceneEvent)

end

function LuaSceneEvent.OnTriggerExit(sceneEvent)

end

return LuaSceneEvent