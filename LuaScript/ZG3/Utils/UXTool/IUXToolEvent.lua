local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

IUXToolEvent = {

}

local this = IUXToolEvent

function IUXToolEvent.Awake(sceneEvent)
	this.table = json.decode(sceneEvent.luaData, 1).IUXToolEvent
end

function IUXToolEvent.SetVal(sceneEvent)

end

function IUXToolEvent.SetFixed(sceneEvent)

end

function IUXToolEvent.SetTargetDistance(sceneEvent)

end

function IUXToolEvent.SetIsInProcessing(sceneEvent)

end

function IUXToolEvent.CameraTweenComplete(sceneEvent)

end

function IUXToolEvent.SetCameraPosition(sceneEvent)

end

function IUXToolEvent.SetCameraEulerAngles(sceneEvent)

end

function IUXToolEvent.OnTriggerEnter(sceneEvent)

end

function IUXToolEvent.OnTriggerStay(sceneEvent)

end

function IUXToolEvent.OnTriggerExit(sceneEvent)

end

function IUXToolEvent.PlayAni(sceneEvent)

end

return IUXToolEvent