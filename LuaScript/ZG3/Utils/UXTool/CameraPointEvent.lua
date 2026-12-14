local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

CameraPointEvent = {

}

local this = CameraPointEvent

function CameraPointEvent.Awake(sceneEvent)
	LogUtils.Debug("CameraPointEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CameraPointEvent
	local position = GameObject.Find(this.table.position).transform
	if nil ~= position then
		position.gameObject:SetActive(false)
	end
end

function CameraPointEvent.SetCameraPosition(se, newVal)
	RoomMgr.uxtool:CameraPointSetPosition(newVal)
end

function CameraPointEvent.SetCameraEulerAngles(se, newVal)
	RoomMgr.uxtool:CameraPointSetEulerAngles(newVal)
end

function CameraPointEvent.CameraTweenComplete(se, sceneEvent)
	if this.table.resetCamera then
		RoomMgr.uxtool:CameraPointComplete(this.table.resetTime)
	end
	this.table.isInProcessing = false
end

function CameraPointEvent.OnEnter(se, delayTime, resetTime, sceneEvent)
	if not sceneEvent.enabled then
		return
	end
	sceneEvent.enabled = false
	this.table.isInProcessing = true
	if this.table.delayTime and this.table.delayTime > 0 then
		sceneEvent:Invoke("TweenCamera", this.table.delayTime)
	else
		this.TweenCamera(sceneEvent)
	end
	sceneEvent.enable = false
end

function CameraPointEvent.TweenCamera(sceneEvent)
	RoomMgr.uxtool:TweenCameraPoint(GameObject.Find(this.table.position).transform, this.table.changeDuration, this.table.easeType, sceneEvent)
end

function CameraPointEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CameraPointEvent") then
	-- 	sceneEvent.name.."-CameraPointEvent"
	-- end
end

function CameraEvent.SetIsInProcessing(se, isInProcessing)
	this.table.isInProcessing = isInProcessing
end

return CameraPointEvent
