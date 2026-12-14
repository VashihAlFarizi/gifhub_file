local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RecieverType = ZG3.Share.RecieverType
local RoomMgr = ZG3.Share.RoomMgr.Instance

CameraFocusEvent = {

}

local this = CameraFocusEvent

function CameraFocusEvent.Awake(sceneEvent)
	LogUtils.Debug("CameraFocusEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CameraFocusEvent
	this.target = GameObject.Find(this.table.target)
end

function CameraFocusEvent.OnEnter(sceneEvent)
	if not sceneEvent.enable then
		return
	end
	sceneEvent.enable = false
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("PlayAni", this.table.delayTime)
	else
		this.PlayAni(sceneEvent)
	end
end

function CameraFocusEvent.DoTrigger(sceneEvent, pid, fromClient)
	if this.table.AlreadyTrigger then
		return
	end
	if this.table.type == RecieverType.Self then

	elseif this.table.type == RecieverType.Team then

	end
	this.OnEnter(sceneEvent)
end

function CameraFocusEvent.PlayAni(sceneEvent)
	RoomMgr.uxtool:CameraFocus(this.table.focusInTime, this.table.focusStayTime, this.table.foxusOutTime
		, this.table.moveToTarget, this.target, this.table.hideUIType, this.table.moveBack, this.table.finalPath)
end

function CameraFocusEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CameraFocusEvent") then
	-- 	sceneEvent.name.."-CameraFocusEvent"
	-- end
end

return CameraFocusEvent