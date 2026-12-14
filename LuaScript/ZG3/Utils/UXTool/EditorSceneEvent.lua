local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

EditorSceneEvent = {

}

local this = EditorSceneEvent

function EditorSceneEvent.Awake(sceneEvent)
	this.table = json.decode(sceneEvent.luaData, 1).EditorSceneEvent
end

function EditorSceneEvent.Start(sceneEvent)

end

function EditorSceneEvent.DoTrigger(sceneEvent)

end

function EditorSceneEvent.OnEnter(sceneEvent)

end

function EditorSceneEvent.OnExit(sceneEvent)

end

function EditorSceneEvent.SetVal(sceneEvent)

end

function EditorSceneEvent.SetFixed(sceneEvent)

end

function EditorSceneEvent.SetTargetDistance(sceneEvent)

end

function EditorSceneEvent.SetIsInProcessing(sceneEvent)

end

function EditorSceneEvent.CameraTweenComplete(sceneEvent)

end

function EditorSceneEvent.SetCameraPosition(sceneEvent)

end

function EditorSceneEvent.SetCameraEulerAngles(sceneEvent)

end

function EditorSceneEvent.OnTriggerEnter(sceneEvent)

end

function EditorSceneEvent.OnTriggerStay(sceneEvent)

end

function EditorSceneEvent.OnTriggerExit(sceneEvent)

end

function EditorSceneEvent.SetEffect(sceneEvent)

end

function EditorSceneEvent.PlayAni(sceneEvent)

end

return EditorSceneEvent