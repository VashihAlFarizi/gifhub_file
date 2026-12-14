local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

ShowUIEvent = {

}

local this = ShowUIEvent

function ShowUIEvent.Awake(sceneEvent)
	LogUtils.Debug("ShowUIEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).ShowUIEvent
end

function ShowUIEvent.OnEnter(sceneEvent)
	if not sceneEvent.enabled then
		return
	end
	sceneEvent.enabled = false
	RoomMgr.uxtool:ShowUI(this.table.uiType, this.table.isShow)
end

function ShowUIEvent.OnDrawGizmos(sceneEvent)

end

return ShowUIEvent