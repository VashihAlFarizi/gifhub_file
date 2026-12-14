local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

GuideEvent = {

}

local this = GuideEvent

function GuideEvent.Awake(sceneEvent)
	LogUtils.Debug("GuideEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GuideEvent
end

function GuideEvent.DoTrigger(sceneEvent, pid, fromClient)
	RoomMgr.uxtool:ShowGuide(this.table.guideType)
end

function GuideEvent.OnDrawGizmos(sceneEvent)

end

return GuideEvent